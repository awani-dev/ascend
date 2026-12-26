package app.ascend.bridge

import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.VibrationEffect
import android.os.Vibrator
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import org.json.JSONObject
import java.io.File
import java.io.IOException

object Sounds {
    private val bundled = mapOf(
        "chime" to R.raw.ascend_chime,
        "soft" to R.raw.ascend_soft,
        "dawn" to R.raw.ascend_dawn,
        "adhan" to R.raw.ascend_adhan_placeholder,
    )

    fun bundledUri(context: Context, soundId: String): Uri = Uri.parse(
        "android.resource://${context.packageName}/${bundled[soundId] ?: R.raw.ascend_chime}",
    )

    /** The user's own file when it still exists, otherwise a bundled tone. */
    fun uri(context: Context, soundId: String, path: String?): Uri =
        path?.let(::File)?.takeIf(File::exists)?.let(Uri::fromFile) ?: bundledUri(context, soundId)

    /**
     * Ready to start, with the bundled tone when the user's own file cannot be
     * played. Null when neither can.
     */
    fun player(
        context: Context,
        soundId: String,
        path: String?,
        attributes: AudioAttributes,
    ): MediaPlayer? =
        listOf(uri(context, soundId, path), bundledUri(context, soundId)).distinct()
            .firstNotNullOfOrNull { candidate ->
                val player = MediaPlayer()
                try {
                    player.setAudioAttributes(attributes)
                    player.setDataSource(context, candidate)
                    player.prepare()
                    player
                } catch (_: IOException) {
                    player.also(MediaPlayer::release).let { null }
                } catch (_: RuntimeException) {
                    // Damaged files end in several of these.
                    player.also(MediaPlayer::release).let { null }
                }
            }
}

/**
 * Plays alarms and full-length adhan audio. Type `systemExempted`, which
 * Android grants to apps holding an exact-alarm permission so that they can
 * keep an alarm going in the background.
 */
class RingService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private var player: MediaPlayer? = null
    private var focus: AudioFocusRequest? = null
    private var wakeLock: PowerManager.WakeLock? = null
    private var ringing: Snooze? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_ALARM -> {
                val alarm = PlanStore.decodeAlarm(JSONObject(intent.getStringExtra(EXTRA_ITEM)!!))
                ringAlarm(alarm, intent.getIntExtra(EXTRA_COUNT, 0))
            }
            ACTION_ADHAN ->
                playAdhan(PlanStore.decodeReminder(JSONObject(intent.getStringExtra(EXTRA_ITEM)!!)))
            ACTION_SNOOZE -> snooze()
            else -> finish()
        }
        return START_NOT_STICKY
    }

    private fun ringAlarm(alarm: NativeAlarm, count: Int) {
        // The system does not open a screen that is open already.
        if (ringing != null) {
            sendBroadcast(
                AlarmActivity.intent(this, alarm, count)
                    .setComponent(null)
                    .setPackage(packageName)
                    .setAction(ACTION_REPLACED),
            )
        }
        silence()
        foreground(Notifications(this).alarm(alarm, count))
        ringing = Snooze(alarm, alarm.atMs, count)
        wakeLock = getSystemService(PowerManager::class.java)
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "ascend:ring")
            .apply { acquire(RING_LIMIT_MS + 5_000) }
        play(
            alarm.soundId,
            alarm.customSoundPath,
            AudioAttributes.USAGE_ALARM,
            loop = true,
        )
        ramp(alarm.rampSeconds * 1000, alarm.volume / 100f)
        if (alarm.vibrate) vibrate()
        handler.postDelayed(::onUnanswered, RING_LIMIT_MS)
        // Once Fajr is there, nothing is left to count down.
        val left = alarm.moment?.let { it.atMs - System.currentTimeMillis() } ?: return
        if (left in 1..RING_LIMIT_MS) {
            handler.postDelayed(
                { foreground(Notifications(this).alarm(alarm, count, isUpdate = true)) },
                left,
            )
        }
    }

    private fun playAdhan(reminder: NativeReminder) {
        // An alarm that is already ringing wins.
        if (ringing != null) {
            Notifications(this).showReminder(reminder)
            return
        }
        silence()
        foreground(Notifications(this).adhan(reminder))
        val soundId = if (reminder.delivery == NativeDelivery.ADHAN) "adhan" else reminder.soundId
        play(
            soundId,
            reminder.customSoundPath,
            AudioAttributes.USAGE_NOTIFICATION_RINGTONE,
            loop = false,
        )
        val playing = player
        if (playing == null) {
            // The reminder matters more than its sound.
            finish()
            Notifications(this).showReminder(reminder)
            return
        }
        playing.setVolume(reminder.volume / 100f, reminder.volume / 100f)
        Vibrations.play(this, reminder.vibration)
        playing.setOnCompletionListener {
            // Leave the notification behind once the audio ends.
            silence()
            ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_DETACH)
            stopSelf()
        }
    }

    private fun play(soundId: String, path: String?, usage: Int, loop: Boolean) {
        val attributes = AudioAttributes.Builder()
            .setUsage(usage)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        requestFocus(attributes)
        player = Sounds.player(this, soundId, path, attributes)?.apply {
            setWakeMode(this@RingService, PowerManager.PARTIAL_WAKE_LOCK)
            isLooping = loop
            start()
        }
    }

    private fun requestFocus(attributes: AudioAttributes) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        focus = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
            .setAudioAttributes(attributes)
            .build()
            .also { getSystemService(AudioManager::class.java).requestAudioFocus(it) }
    }

    /** Raises the volume to [loudest], a share of the alarm stream's own. */
    private fun ramp(durationMs: Long, loudest: Float) {
        if (durationMs <= 0) {
            player?.setVolume(loudest, loudest)
            return
        }
        val start = System.currentTimeMillis()
        val step = object : Runnable {
            override fun run() {
                val progress = ((System.currentTimeMillis() - start).toFloat() / durationMs)
                    .coerceIn(0f, 1f)
                val volume = MIN_VOLUME + (loudest - MIN_VOLUME) * progress
                player?.setVolume(volume, volume)
                if (progress < 1f) handler.postDelayed(this, 250)
            }
        }
        step.run()
    }

    private fun vibrator() = getSystemService(Vibrator::class.java)

    @Suppress("DEPRECATION")
    private fun vibrate() {
        val pattern = longArrayOf(0, 600, 700)
        val attributes = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator().vibrate(VibrationEffect.createWaveform(pattern, 0), attributes)
        } else {
            vibrator().vibrate(pattern, 0, attributes)
        }
    }

    private fun onUnanswered() {
        val current = ringing ?: return finish()
        if (current.count < current.alarm.maxSnoozes) {
            snooze()
        } else {
            Notifications(this).showMissed(listOf(current.alarm))
            finish()
        }
    }

    private fun snooze() {
        ringing?.takeIf { it.count < it.alarm.maxSnoozes }?.let { current ->
            val store = PlanStore(this)
            val at = System.currentTimeMillis() + current.alarm.snoozeMinutes * 60_000
            store.editSnoozes { all ->
                all.filter { it.alarm.id != current.alarm.id } + Snooze(current.alarm, at, current.count + 1)
            }
            TriggerScheduler(this).registerAll()
        }
        finish()
    }

    private fun foreground(notification: android.app.Notification) {
        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            ServiceInfo.FOREGROUND_SERVICE_TYPE_SYSTEM_EXEMPTED
        } else {
            0
        }
        ServiceCompat.startForeground(this, Notifications.RING_ID, notification, type)
    }

    private fun silence() {
        handler.removeCallbacksAndMessages(null)
        player?.release()
        player = null
        vibrator().cancel()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focus?.let { getSystemService(AudioManager::class.java).abandonAudioFocusRequest(it) }
        }
        focus = null
        wakeLock?.takeIf { it.isHeld }?.release()
        wakeLock = null
        ringing = null
    }

    private fun finish() {
        silence()
        sendBroadcast(Intent(ACTION_ENDED).setPackage(packageName))
        ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    override fun onDestroy() {
        silence()
        super.onDestroy()
    }

    companion object {
        const val ACTION_ALARM = "app.ascend.ALARM"
        const val ACTION_ADHAN = "app.ascend.ADHAN"
        const val ACTION_SNOOZE = "app.ascend.SNOOZE"
        const val ACTION_DISMISS = "app.ascend.DISMISS"

        /** Broadcast inside the app when ringing ends for any reason. */
        const val ACTION_ENDED = "app.ascend.RING_ENDED"

        /** Another alarm began while one was ringing. */
        const val ACTION_REPLACED = "app.ascend.RING_REPLACED"
        const val EXTRA_ITEM = "item"
        const val EXTRA_COUNT = "count"
        const val RING_LIMIT_MS = 10 * 60 * 1000L
        private const val MIN_VOLUME = 0.08f

        fun startAlarm(context: Context, alarm: NativeAlarm, snoozeCount: Int) = start(
            context,
            Intent(context, RingService::class.java).setAction(ACTION_ALARM)
                .putExtra(EXTRA_ITEM, PlanStore.encodeAlarm(alarm).toString())
                .putExtra(EXTRA_COUNT, snoozeCount),
        ) { Notifications(context).let { it.post(Notifications.RING_ID, it.alarm(alarm, snoozeCount)) } }

        fun startAdhan(context: Context, reminder: NativeReminder) = start(
            context,
            Intent(context, RingService::class.java).setAction(ACTION_ADHAN)
                .putExtra(EXTRA_ITEM, PlanStore.encodeReminder(reminder).toString()),
        ) { Notifications(context).showReminder(reminder) }

        private fun start(context: Context, intent: Intent, onRefused: () -> Unit) {
            try {
                ContextCompat.startForegroundService(context, intent)
            } catch (_: IllegalStateException) {
                // Happens only without exact-alarm access on Android 12+.
                onRefused()
            }
        }

        /** Adhan audio, unlike alarms, respects silent mode and Do Not Disturb. */
        fun mayPlayReminderAudio(context: Context): Boolean {
            val audio = context.getSystemService(AudioManager::class.java)
            val filter = context.getSystemService(NotificationManager::class.java)
                .currentInterruptionFilter
            return audio.ringerMode == AudioManager.RINGER_MODE_NORMAL &&
                filter <= NotificationManager.INTERRUPTION_FILTER_ALL &&
                Notifications(context).allowed
        }

        fun action(context: Context, action: String): PendingIntent = PendingIntent.getService(
            context,
            0,
            Intent(context, RingService::class.java).setAction(action),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
