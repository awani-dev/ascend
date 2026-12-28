package app.ascend.bridge

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat

/** Builds channels and notifications. Channel ids carry the sound and a version. */
class Notifications(private val context: Context) {
    private val manager = NotificationManagerCompat.from(context)
    private val plan by lazy { PlanStore(context).load() }
    private val strings get() = plan?.strings
    private val views by lazy { NotificationViews(context, plan) }

    val allowed: Boolean
        get() = manager.areNotificationsEnabled() &&
            (
                Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
                    ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) ==
                    PackageManager.PERMISSION_GRANTED
                )

    /** Whether the user turned the alarm channel off or down, so that a ringing alarm cannot open. */
    val alarmScreenBlocked: Boolean
        get() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            manager.getNotificationChannel(ALARM_CHANNEL)
                ?.let { it.importance < NotificationManager.IMPORTANCE_HIGH } == true

    /** The app's own card. Expanded, long texts wrap. */
    private fun NotificationCompat.Builder.setMessage(
        title: String,
        body: String,
        countTo: Long? = null,
    ) = apply {
        val message = NotificationViews.Message(title, body, countTo)
        setCard(message)
        setCustomBigContentView(views.card(message, lines = 4))
    }

    private fun NotificationCompat.Builder.setCard(message: NotificationViews.Message) = apply {
        // Watches and screen readers use the plain texts.
        setContentTitle(message.title)
        setContentText(message.details.ifEmpty { null })
        setStyle(NotificationCompat.DecoratedCustomViewStyle())
        setCustomContentView(views.card(message))
    }

    /** The time left until Fajr, say, runs on while the alarm rings and after a snooze. */
    private fun NotificationCompat.Builder.setMessage(alarm: NativeAlarm) =
        when (val moment = alarm.moment) {
            null -> setMessage(alarm.title, alarm.body)
            else -> setMessage(
                title = alarm.label.ifEmpty { moment.text },
                body = if (alarm.label.isEmpty()) "" else moment.text,
                countTo = moment.atMs.takeIf { it > System.currentTimeMillis() },
            )
        }

    /** Every notification starts here, so they look like one family. */
    private fun builder(channel: String) = NotificationCompat.Builder(context, channel)
        .setSmallIcon(views.icon())
        .setColor(color())

    /** Behind the small icon. Android adjusts it for contrast. */
    private fun color(): Int {
        val style = plan?.style ?: return NotificationCompat.COLOR_DEFAULT
        return if (style.colorFromWallpaper && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getColor(android.R.color.system_accent1_600)
        } else {
            style.color?.toInt() ?: NotificationCompat.COLOR_DEFAULT
        }
    }

    /** Shows [reminder], or plays it when it is the adhan or the user's own sound. */
    fun deliver(reminder: NativeReminder) {
        val playsAudio = reminder.delivery == NativeDelivery.ADHAN ||
            (reminder.delivery == NativeDelivery.STANDARD && reminder.customSoundPath != null)
        if (playsAudio && RingService.mayPlayReminderAudio(context)) {
            RingService.startAdhan(context, reminder)
        } else {
            showReminder(reminder)
        }
    }

    fun showReminder(reminder: NativeReminder) {
        val style = plan?.style
        val left = reminder.targetMs?.minus(System.currentTimeMillis())?.takeIf { it > 0 }
        // "In 15 minutes" is wrong once the time has come.
        val timeout = listOfNotNull(
            left,
            style?.reminderMinutes?.takeIf { it > 0 }?.times(60_000),
        ).minOrNull()
        val signal = Signal(reminder, style)
        val channel = if (reminder.delivery == NativeDelivery.SILENT) {
            silentChannel()
        } else {
            reminderChannel(signal)
        }
        val notification = builder(channel)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setPriority(
                if (style?.reminderPopUp == false) {
                    NotificationCompat.PRIORITY_DEFAULT
                } else {
                    NotificationCompat.PRIORITY_HIGH
                },
            )
            .setVisibility(reminderVisibility())
            .setContentIntent(TriggerScheduler.openAppIntent(context, reminder.page))
            .setAutoCancel(true)
            .setShowWhen(true)
            .setWhen(reminder.atMs)
            .setMessage(
                reminder.title,
                reminder.body,
                reminder.targetMs.takeIf { left != null && style?.reminderCountdown != false },
            )
            // Android 8 and later take both from the channel instead.
            .setSound(signal.soundId?.let { Sounds.bundledUri(context, it) })
            .setVibrate(Vibrations.pattern(signal.vibration))
            // 0 means never.
            .setTimeoutAfter(timeout ?: 0)
            .build()
        // A separate id: Android may apply the timeout to whatever replaced
        // the notification that set it.
        if (timeout == null) cancel(TIMED_ID)
        post(if (timeout == null) REMINDER_ID else TIMED_ID, notification)
    }

    private fun reminderVisibility() = if (plan?.style?.reminderOnLockScreen == false) {
        NotificationCompat.VISIBILITY_SECRET
    } else {
        // The phone decides whether to hide the text.
        NotificationCompat.VISIBILITY_PRIVATE
    }

    fun adhan(reminder: NativeReminder): Notification {
        val channel = channel(
            "adhan_v$VERSION",
            strings?.channelAdhan ?: "Adhan",
            NotificationManager.IMPORTANCE_HIGH,
        )
        val stop = RingService.action(context, RingService.ACTION_DISMISS)
        return builder(channel)
            .setMessage(reminder.title, reminder.body)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setVisibility(reminderVisibility())
            .setContentIntent(TriggerScheduler.openAppIntent(context, reminder.page))
            .setDeleteIntent(stop)
            .addAction(0, strings?.stop ?: "Stop", stop)
            .build()
    }

    /** [isUpdate] when it is up already and only its words change. */
    fun alarm(alarm: NativeAlarm, snoozeCount: Int, isUpdate: Boolean = false): Notification {
        val channel = channel(
            ALARM_CHANNEL,
            strings?.channelAlarms ?: "Alarms",
            NotificationManager.IMPORTANCE_HIGH,
        )
        val screen = PendingIntent.getActivity(
            context,
            RequestCodes.ALARM_SCREEN,
            AlarmActivity.intent(context, alarm, snoozeCount),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        // With a challenge, the notification cannot be a way around it.
        val dismiss = if (alarm.challenge == NativeChallenge.NONE) {
            RingService.action(context, RingService.ACTION_DISMISS)
        } else {
            screen
        }
        val builder = builder(channel)
            .setMessage(alarm)
            .setOnlyAlertOnce(isUpdate)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setContentIntent(screen)
            .setFullScreenIntent(screen, true)
        if (snoozeCount < alarm.maxSnoozes) {
            builder.addAction(
                0,
                strings?.snooze ?: "Snooze",
                RingService.action(context, RingService.ACTION_SNOOZE),
            )
        }
        return builder.addAction(0, strings?.dismiss ?: "Dismiss", dismiss).build()
    }

    /** One notification for all [alarms], oldest first. The newest are named. */
    fun showMissed(alarms: List<NativeAlarm>) {
        if (alarms.isEmpty()) return
        val names = alarms.takeLast(MISSED_LINES).reversed().joinToString("\n") {
            listOf(it.title, it.body).filter(String::isNotEmpty).joinToString(" \u00B7 ")
        }
        post(
            MISSED_ID,
            builder(silentChannel())
                .setMessage(strings?.missedAlarm ?: "Missed alarm", names)
                .setContentIntent(TriggerScheduler.openAppIntent(context, "/alarms"))
                .setAutoCancel(true)
                .build(),
        )
    }

    /** Ongoing next-prayer notification. The countdown ticks in System UI. */
    fun persistent(plan: NativePlan): Notification? {
        val now = PlanNow(plan)
        val next = now.next ?: return null
        val channel = channel(
            PERSISTENT_CHANNEL,
            plan.strings.channelPersistent,
            // Android keeps anything lower off the lock screen. Without a sound
            // or a vibration it is just as quiet.
            NotificationManager.IMPORTANCE_DEFAULT,
        )
        val repost = PendingIntent.getBroadcast(
            context,
            RequestCodes.REPOST,
            Intent(context, TriggerReceiver::class.java)
                .setData(Uri.parse("ascend://${TriggerReceiver.ACTION_REPOST}/now")),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        return builder(channel)
            .setCard(views.next(plan, now, next))
            .setCustomBigContentView(views.day(plan, now, next))
            .setCategory(NotificationCompat.CATEGORY_STATUS)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setContentIntent(TriggerScheduler.openAppIntent(context))
            // Android 14+ lets people swipe this away; put it back while on.
            .setDeleteIntent(repost)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .setVisibility(
                if (plan.persistentOnLockScreen) {
                    NotificationCompat.VISIBILITY_PUBLIC
                } else {
                    NotificationCompat.VISIBILITY_SECRET
                },
            )
            .build()
    }

    fun post(id: Int, notification: Notification) {
        if (!allowed) return
        try {
            manager.notify(id, notification)
        } catch (_: SecurityException) {
            // Permission was revoked between the check and the call.
        }
    }

    fun cancel(id: Int) = manager.cancel(id)

    private fun silentChannel() = channel(
        "silent_v$VERSION",
        strings?.channelSilent ?: "Silent reminders",
        NotificationManager.IMPORTANCE_LOW,
    )

    /** How a reminder makes itself noticed. */
    private class Signal(reminder: NativeReminder, style: NativeStyle?) {
        val soundId = reminder.soundId.takeIf {
            reminder.delivery == NativeDelivery.STANDARD || reminder.delivery == NativeDelivery.ADHAN
        }
        val vibration = when {
            reminder.delivery == NativeDelivery.SILENT -> NativeVibration.OFF
            reminder.delivery == NativeDelivery.VIBRATE &&
                reminder.vibration == NativeVibration.OFF -> NativeVibration.NORMAL
            else -> reminder.vibration
        }
        val popsUp = style?.reminderPopUp != false

        /**
         * A channel cannot change its sound, its vibration or whether it pops
         * up, so each combination has its own.
         */
        val channelId = listOfNotNull(
            REMINDER_CHANNEL + (soundId ?: "none"),
            vibration.name.lowercase(),
            "quiet".takeUnless { popsUp },
            "v$REMINDER_VERSION",
        ).joinToString("_")
    }

    private fun reminderChannel(signal: Signal) = channel(
        signal.channelId,
        strings?.channelReminders ?: "Prayer reminders",
        if (signal.popsUp) {
            NotificationManager.IMPORTANCE_HIGH
        } else {
            NotificationManager.IMPORTANCE_DEFAULT
        },
        signal.soundId?.let { Sounds.bundledUri(context, it) },
        Vibrations.pattern(signal.vibration),
    )

    /**
     * Removes the channels of reminders that no reminder of [plan] uses, and
     * the one the countdown had before. Those of reminders all have the same name in the phone's settings. Android remembers what
     * the user changed about one, should it be needed again.
     */
    fun removeUnusedChannels(plan: NativePlan) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val system = context.getSystemService(NotificationManager::class.java)
        // Removing a channel would take its notifications away as well.
        val shown = system.activeNotifications.map { it.notification.channelId }
        val used = plan.reminders.map { Signal(it, plan.style).channelId } + shown
        system.notificationChannels.map { it.id }
            .filter { (it.startsWith(REMINDER_CHANNEL) || it == OLD_PERSISTENT_CHANNEL) && it !in used }
            .forEach(system::deleteNotificationChannel)
    }

    private fun channel(
        id: String,
        name: String,
        importance: Int,
        sound: Uri? = null,
        vibration: LongArray? = null,
    ): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return id
        val channel = NotificationChannel(id, name, importance)
        val attributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_NOTIFICATION_EVENT)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        channel.setSound(sound, if (sound == null) null else attributes)
        channel.vibrationPattern = vibration
        channel.enableVibration(vibration != null)
        channel.setShowBadge(false)
        context.getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        return id
    }

    companion object {
        /** Raise when a channel's fixed properties change. */
        private const val VERSION = 1
        private const val REMINDER_VERSION = 2
        private const val REMINDER_CHANNEL = "reminder_"
        const val ALARM_CHANNEL = "alarms_v$VERSION"
        const val PERSISTENT_CHANNEL = "persistent_v2"
        private const val OLD_PERSISTENT_CHANNEL = "persistent_v1"
        const val PERSISTENT_ID = 1001
        const val RING_ID = 1002
        private const val REMINDER_ID = 1003
        private const val MISSED_ID = 1004
        private const val TIMED_ID = 1005
        private const val MISSED_LINES = 4
    }
}
