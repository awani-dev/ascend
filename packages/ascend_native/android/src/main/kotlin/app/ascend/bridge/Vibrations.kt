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

    fun play(context: Context, vibration: NativeVibration) {
        val pattern = pattern(vibration) ?: return
        play(context, pattern, AudioAttributes.USAGE_NOTIFICATION)
    }

    /** Plays [pattern] once, or again and again until it is cancelled. */
    @Suppress("DEPRECATION")
    fun play(context: Context, pattern: LongArray, usage: Int, loops: Boolean = false) {
        val vibrator = context.getSystemService(Vibrator::class.java) ?: return
        val attributes = AudioAttributes.Builder().setUsage(usage).build()
        val repeatFrom = if (loops) 0 else -1
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(VibrationEffect.createWaveform(pattern, repeatFrom), attributes)
        } else {
            vibrator.vibrate(pattern, repeatFrom, attributes)
        }
    }
}
