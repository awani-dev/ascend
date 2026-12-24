package app.ascend.bridge

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Settings

/** Fires at the exact moment of a reminder, alarm, snooze or redraw. */
class TriggerReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val uri = intent.data ?: return
        val id = uri.lastPathSegment ?: return
        val store = PlanStore(context)
        val now = System.currentTimeMillis()
        when (uri.authority) {
            "reminder" -> store.load()?.reminders?.firstOrNull { it.id == id }
                ?.takeIf { now - it.atMs < STALE_AFTER_MS }
                ?.let { Notifications(context).deliver(it) }

            "alarm" -> {
                val test = store.testAlarm?.takeIf { it.id == id }
                if (test != null) store.testAlarm = null
                (test ?: store.load()?.alarms?.firstOrNull { it.id == id })
                    ?.let { RingService.startAlarm(context, it, snoozeCount = 0) }
            }

            "snooze" -> store.snoozes.firstOrNull { it.alarm.id == id }?.let { snooze ->
                store.editSnoozes { it - snooze }
                RingService.startAlarm(context, snooze.alarm, snooze.count)
            }

            ACTION_REPOST -> Unit // The redraw below puts it back.
            // Triggers of a silence need nothing more than registerAll.
        }
        TriggerScheduler(context).registerAll()
        Surfaces.refresh(context)
    }

    companion object {
        const val ACTION_REPOST = "repost"
        private const val STALE_AFTER_MS = 15 * 60 * 1000L
    }
}

/** Restores the schedule after reboots, updates and clock changes. */
class SystemEventReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action !in HANDLED) return
        if (intent.action == Intent.ACTION_MY_PACKAGE_REPLACED) AppIcons(context).repair()
        catchUp(context)
        TriggerScheduler(context).registerAll()
        Surfaces.refresh(context)
        // WorkManager and Dart need the files that are still locked.
        // BOOT_COMPLETED follows once the user has unlocked the phone.
        if (!BootStorage.isUnlocked(context)) return
        // Localized times and the rolling window need Dart to re-plan.
        ReplanWorker.runSoon(context)
    }

    /** Deals once with the alarms that were due while the phone was off. */
    private fun catchUp(context: Context) {
        val store = PlanStore(context)
        val boot = Settings.Global.getInt(context.contentResolver, Settings.Global.BOOT_COUNT, 0)
        if (store.bootCount == boot) return
        store.bootCount = boot
        val missed = TriggerScheduler(context).missed()
        val latest = missed.lastOrNull() ?: return
        // It would still be ringing if the phone had been on.
        val isStillDue = System.currentTimeMillis() - latest.atMs < RingService.RING_LIMIT_MS
        if (isStillDue) RingService.startAlarm(context, latest.alarm, latest.count)
        Notifications(context).showMissed(
            (if (isStillDue) missed.dropLast(1) else missed).map { it.alarm },
        )
    }

    private companion object {
        val HANDLED = setOf(
            Intent.ACTION_LOCKED_BOOT_COMPLETED,
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            "android.app.action.SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED",
        )
    }
}
