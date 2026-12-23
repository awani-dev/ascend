package app.ascend.bridge

import android.content.Context
import android.media.AudioAttributes
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator

/** The vibrations a reminder can have. */
internal object Vibrations {
    /** Pauses and pulses in milliseconds, or null for none. */
    fun pattern(vibration: NativeVibration): LongArray? = when (vibration) {
        NativeVibration.OFF -> null
        NativeVibration.BRIEF -> longArrayOf(0, 150)
        NativeVibration.NORMAL -> longArrayOf(0, 300, 200, 300)
        NativeVibration.LONG -> longArrayOf(0, 1000)
        NativeVibration.PULSING -> longArrayOf(0, 200, 120, 200, 120, 200, 120, 200)
    }

    @Suppress("DEPRECATION")
    fun play(context: Context, vibration: NativeVibration) {
        val pattern = pattern(vibration) ?: return
        val vibrator = context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator ?: return
        val attributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_NOTIFICATION)
            .build()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(VibrationEffect.createWaveform(pattern, -1), attributes)
        } else {
            vibrator.vibrate(pattern, -1, attributes)
        }
    }
}
