package app.ascend.bridge

import android.app.NotificationManager
import android.content.Context

/**
 * Turns Do Not Disturb on for prayers and off again afterwards. Do Not Disturb
 * that the user turned on is left alone, and if the user ends a silence early
 * it does not come back for the same prayer. Calling [refresh] is idempotent.
 */
internal class PrayerSilence(private val context: Context) {
    private val manager = context.getSystemService(NotificationManager::class.java)
    private val prefs = context.getSharedPreferences("ascend_native", Context.MODE_PRIVATE)

    val allowed: Boolean get() = manager.isNotificationPolicyAccessGranted

    fun refresh(plan: NativePlan?) {
        if (!allowed) {
            remember(handled = 0, filter = 0)
            return
        }
        val now = System.currentTimeMillis()
        val window = plan?.silences?.lastOrNull { now >= it.startMs && now < it.endMs }
        val ours = prefs.getInt(KEY_FILTER, 0)
        val current = manager.currentInterruptionFilter
        if (window == null) {
            // Anything else than what was set here is the user's own choice.
            if (ours != 0 && current == ours) {
                manager.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_ALL)
            }
            remember(handled = 0, filter = 0)
            return
        }
        if (prefs.getLong(KEY_HANDLED, 0L) == window.startMs) return
        val wanted = if (plan.silenceAlarmsOnly) {
            NotificationManager.INTERRUPTION_FILTER_ALARMS
        } else {
            NotificationManager.INTERRUPTION_FILTER_PRIORITY
        }
        when {
            current == NotificationManager.INTERRUPTION_FILTER_ALL -> {
                manager.setInterruptionFilter(wanted)
                remember(window.startMs, wanted)
            }
            // Still on from an overlapping prayer.
            ours != 0 && current == ours -> remember(window.startMs, ours)
            else -> remember(window.startMs, 0)
        }
    }

    private fun remember(handled: Long, filter: Int) =
        prefs.edit().putLong(KEY_HANDLED, handled).putInt(KEY_FILTER, filter).apply()

    private companion object {
        /** Start of the prayer already dealt with. */
        const val KEY_HANDLED = "silence_handled"

        /** The filter set by Ascend, or 0 when it set none. */
        const val KEY_FILTER = "silence_filter"
    }
}
