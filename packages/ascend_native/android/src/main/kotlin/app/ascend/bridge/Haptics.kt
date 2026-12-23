package app.ascend.bridge

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.os.Build
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator
import android.provider.Settings
import androidx.annotation.RequiresApi

/**
 * Short pulses for counting. A new pulse replaces the one before it, so fast
 * taps cannot stack up. Does nothing on devices without a vibrator or in
 * silent mode.
 *
 * Many phones come with touch vibration off, and Android then drops every
 * pulse marked as touch. Counting has its own switch in Ascend, so its pulses
 * are marked as media unless the user wants them to follow the system.
 */
internal class Haptics(private val context: Context) {
    @Suppress("DEPRECATION")
    private val vibrator = context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator

    val supported: Boolean get() = vibrator?.hasVibrator() == true

    /** [strength] is 1 to 100. */
    fun play(pulse: NativePulse, strength: Int, followSystem: Boolean) {
        val vibrator = vibrator ?: return
        if (!vibrator.hasVibrator() || !allowed(followSystem)) return
        val usage = if (followSystem) touch else media
        val share = strength.coerceIn(1, 100) / 100f
        when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> vibrator.vibrate(
                effect(vibrator, pulse, share),
                VibrationAttributes.createForUsage(
                    if (followSystem) {
                        VibrationAttributes.USAGE_TOUCH
                    } else {
                        VibrationAttributes.USAGE_MEDIA
                    },
                ),
            )
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.O -> {
                @Suppress("DEPRECATION")
                vibrator.vibrate(effect(vibrator, pulse, share), usage)
            }
            else -> {
                @Suppress("DEPRECATION")
                vibrator.vibrate(longArrayOf(0) + timings(pulse, share), -1, usage)
            }
        }
    }

    /** Android 13 and later apply the touch vibration setting themselves. */
    private fun allowed(followSystem: Boolean): Boolean {
        val audio = context.getSystemService(AudioManager::class.java)
        if (audio.ringerMode == AudioManager.RINGER_MODE_SILENT) return false
        if (!followSystem || Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) return true
        @Suppress("DEPRECATION")
        val setting = Settings.System.HAPTIC_FEEDBACK_ENABLED
        return Settings.System.getInt(context.contentResolver, setting, 1) != 0
    }

    @RequiresApi(Build.VERSION_CODES.O)
    private fun effect(vibrator: Vibrator, pulse: NativePulse, share: Float): VibrationEffect {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val click = VibrationEffect.Composition.PRIMITIVE_CLICK
            val tick = VibrationEffect.Composition.PRIMITIVE_TICK
            if (vibrator.areAllPrimitivesSupported(click, tick)) {
                val composition = VibrationEffect.startComposition()
                when (pulse) {
                    NativePulse.COUNT -> composition.addPrimitive(tick, share)
                    NativePulse.CHANGE -> composition.addPrimitive(tick, share * 0.6f)
                    NativePulse.MILESTONE -> composition.addPrimitive(click, share)
                    NativePulse.COMPLETE -> composition
                        .addPrimitive(click, share)
                        .addPrimitive(click, share, ROUND_PAUSE_MS)
                }
                return composition.compose()
            }
        }
        if (!vibrator.hasAmplitudeControl()) {
            return VibrationEffect.createWaveform(longArrayOf(0) + timings(pulse, share), -1)
        }
        val weight = when (pulse) {
            NativePulse.COUNT -> 0.6f
            NativePulse.CHANGE -> 0.4f
            NativePulse.MILESTONE, NativePulse.COMPLETE -> 1f
        }
        val amplitude = (255 * share * weight).toInt().coerceIn(1, 255)
        return when (pulse) {
            NativePulse.COUNT -> VibrationEffect.createOneShot(18, amplitude)
            NativePulse.CHANGE -> VibrationEffect.createOneShot(14, amplitude)
            NativePulse.MILESTONE -> VibrationEffect.createOneShot(45, amplitude)
            NativePulse.COMPLETE -> VibrationEffect.createWaveform(
                longArrayOf(45, ROUND_PAUSE_MS.toLong(), 60),
                intArrayOf(amplitude, 0, amplitude),
                -1,
            )
        }
    }

    /** Motors with one strength feel weaker when they run for less time. */
    private fun timings(pulse: NativePulse, share: Float): LongArray {
        fun scaled(shortest: Int, longest: Int) =
            (shortest + (longest - shortest) * share).toLong()
        return when (pulse) {
            NativePulse.COUNT -> longArrayOf(scaled(14, 50))
            NativePulse.CHANGE -> longArrayOf(scaled(10, 34))
            NativePulse.MILESTONE -> longArrayOf(scaled(35, 90))
            NativePulse.COMPLETE ->
                longArrayOf(scaled(35, 80), ROUND_PAUSE_MS.toLong(), scaled(35, 90))
        }
    }

    private companion object {
        const val ROUND_PAUSE_MS = 90
        val touch: AudioAttributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
            .build()
        val media: AudioAttributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_MEDIA)
            .build()
    }
}
