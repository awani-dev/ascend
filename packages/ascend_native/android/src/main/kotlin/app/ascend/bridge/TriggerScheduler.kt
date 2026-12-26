package app.ascend.bridge

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build

/**
 * Registers the nearest triggers with AlarmManager. Android limits how many
 * alarms an app may hold, so only the next few are registered and every
 * callback tops the window up again. Calling [registerAll] is idempotent.
 */
class TriggerScheduler(private val context: Context) {
    private val alarmManager = context.getSystemService(AlarmManager::class.java)
    private val store = PlanStore(context)
    private val openApp by lazy { openAppIntent(context) }

    val canScheduleExact: Boolean
        get() = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarmManager.canScheduleExactAlarms()

    /** One at a time: a trigger may fire while the app applies a new plan. */
    fun registerAll() = synchronized(lock) {
        val now = System.currentTimeMillis()
        store.editSnoozes { all -> all.filter { it.atMs > now } }
        val upcoming = pending(now)
        val uris = upcoming.map { uriFor(it.kind, it.id) }.toSet()
        (store.registeredUris - uris).forEach(::cancel)
        upcoming.forEach(::register)
        store.registeredUris = uris
        PrayerSilence(context).refresh(store.load())
    }

    /**
     * Alarms that were due while the phone was off, oldest first. One that rang
     * is no longer registered. Ask before [registerAll], which forgets them.
     */
    fun missed(now: Long = System.currentTimeMillis()): List<Snooze> {
        val registered = store.registeredUris
        val alarms = store.load()?.alarms.orEmpty()
            .filter { uriFor(NativeTriggerKind.ALARM, it.id) in registered }
            .map { Snooze(it, it.atMs, count = 0) }
        val snoozes = store.snoozes
            .filter { uriFor(NativeTriggerKind.SNOOZE, it.alarm.id) in registered }
        return (alarms + snoozes).filter { it.atMs <= now }.sortedBy { it.atMs }
    }

    fun pending(now: Long = System.currentTimeMillis()): List<NativePending> {
        val test = store.testAlarm?.takeIf { it.atMs > now }
            ?.let { NativePending(it.id, it.atMs, NativeTriggerKind.ALARM) }
        val plan = store.load() ?: return listOfNotNull(test)
        val reminders = plan.reminders.asSequence().filter { it.atMs > now }.take(MAX_REMINDERS)
            .map { NativePending(it.id, it.atMs, NativeTriggerKind.REMINDER) }
        val alarms = plan.alarms.asSequence().filter { it.atMs > now }.take(MAX_ALARMS)
            .map { NativePending(it.id, it.atMs, NativeTriggerKind.ALARM) }
        val snoozes = store.snoozes.asSequence().filter { it.atMs > now }
            .map { NativePending(it.alarm.id, it.atMs, NativeTriggerKind.SNOOZE) }
        // Prayer changes include Maghrib, when the Hijri date also flips.
        val refresh = plan.timeline.asSequence().filter { it.atMs > now }.take(MAX_REFRESH)
            .map { NativePending("${it.day}-${it.prayerId}", it.atMs, NativeTriggerKind.REFRESH) }
        val silences = plan.silences.asSequence().filter { it.endMs > now }.take(MAX_SILENCES)
            .flatMap {
                sequenceOf(
                    NativePending("on-${it.startMs}", it.startMs, NativeTriggerKind.SILENCE),
                    NativePending("off-${it.endMs}", it.endMs, NativeTriggerKind.SILENCE),
                )
            }
            .filter { it.atMs > now }
        return (reminders + alarms + listOfNotNull(test) + snoozes + refresh + silences).sortedBy { it.atMs }.toList()
    }

    private fun register(trigger: NativePending) {
        val intent = pendingIntent(uriFor(trigger.kind, trigger.id), trigger.atMs)
        when (trigger.kind) {
            NativeTriggerKind.ALARM, NativeTriggerKind.SNOOZE ->
                if (canScheduleExact) {
                    alarmManager.setAlarmClock(
                        AlarmManager.AlarmClockInfo(trigger.atMs, openApp),
                        intent,
                    )
                } else {
                    alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, trigger.atMs, intent)
                }

            NativeTriggerKind.REMINDER, NativeTriggerKind.SILENCE ->
                if (canScheduleExact) {
                    alarmManager.setExactAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        trigger.atMs,
                        intent,
                    )
                } else {
                    alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, trigger.atMs, intent)
                }

            // Only redraws. Not "while idle", which would use up the Doze
            // quota that reminders need.
            NativeTriggerKind.REFRESH ->
                if (canScheduleExact) {
                    alarmManager.setExact(AlarmManager.RTC_WAKEUP, trigger.atMs, intent)
                } else {
                    alarmManager.set(AlarmManager.RTC_WAKEUP, trigger.atMs, intent)
                }
        }
    }

    private fun cancel(uri: String) {
        PendingIntent.getBroadcast(
            context,
            RequestCodes.TRIGGER,
            Intent(context, TriggerReceiver::class.java).setData(Uri.parse(uri)),
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        )?.let {
            alarmManager.cancel(it)
            it.cancel()
        }
    }

    private fun pendingIntent(uri: String, atMs: Long) = PendingIntent.getBroadcast(
        context,
        RequestCodes.TRIGGER,
        Intent(context, TriggerReceiver::class.java)
            .setData(Uri.parse(uri))
            .putExtra(EXTRA_AT, atMs),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    companion object {
        private val lock = Any()
        const val EXTRA_AT = "at"
        private const val MAX_REMINDERS = 60
        private const val MAX_ALARMS = 40
        private const val MAX_REFRESH = 3
        private const val MAX_SILENCES = 6

        fun uriFor(kind: NativeTriggerKind, id: String): String =
            Uri.Builder().scheme("ascend").authority(kind.name.lowercase()).appendPath(id).build().toString()

        /** Opens [page], or the app as its icon does. The manifest declares every page. */
        fun openAppIntent(context: Context, page: String? = null): PendingIntent {
            val icon = AppIcons(context).launchIntent()
            return PendingIntent.getActivity(
                context,
                RequestCodes.OPEN_PAGE,
                page?.let { Widgets.open(context, Uri.parse("ascend://open$it")) } ?: icon,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
    }
}
