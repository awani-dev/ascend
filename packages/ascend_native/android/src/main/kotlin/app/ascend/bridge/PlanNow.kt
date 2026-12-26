package app.ascend.bridge

/** Where the stored plan stands at this moment. */
class PlanNow(private val plan: NativePlan) {
    val atMs = System.currentTimeMillis()
    val next: NativeTimelineEntry? = plan.timeline.firstOrNull { it.atMs > atMs }
    val hijri = plan.hijri.lastOrNull { it.fromMs <= atMs }?.text.orEmpty()
    val moonCycle = plan.timeline.lastOrNull { it.atMs <= atMs }?.moonCycle

    /** The Maghrib at which the current fast ends, or null outside a fast. */
    val iftar = plan.fasts.firstOrNull { atMs in it.startMs until it.endMs }?.let { fast ->
        plan.timeline.firstOrNull { it.atMs == fast.endMs }
    }

    /** The prayers of the day that the next one belongs to. */
    fun coming(wanted: (NativeTimelineEntry) -> Boolean) =
        plan.timeline.filter { it.day == next?.day && wanted(it) }
}

/** The icon of a time of day. */
internal fun momentIcon(prayerId: String) = when (prayerId) {
    "fajr" -> R.drawable.ascend_time_fajr
    "sunrise" -> R.drawable.ascend_time_sunrise
    "dhuhr" -> R.drawable.ascend_time_dhuhr
    "asr" -> R.drawable.ascend_time_asr
    "maghrib" -> R.drawable.ascend_time_maghrib
    else -> R.drawable.ascend_time_isha
}

/** With the colours of this time of day, if the day sets them. */
internal fun NativePlan.inColorsOfNow(): NativePlan {
    val next = PlanNow(this).next?.prayerId
    val now = style.dayColors.firstOrNull { it.untilPrayerId == next } ?: return this
    return copy(
        style = style.copy(
            color = now.color,
            accentLight = now.accentLight,
            accentDark = now.accentDark,
            widgetInLight = now.widgetInLight,
            widgetInDark = now.widgetInDark,
        ),
    )
}
