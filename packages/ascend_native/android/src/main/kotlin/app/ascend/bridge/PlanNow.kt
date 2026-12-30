package app.ascend.bridge

/** Where the stored plan stands at this moment. */
class PlanNow(private val plan: NativePlan) {
    val atMs = System.currentTimeMillis()
    val next: NativeTimelineEntry? = plan.timeline.firstOrNull { it.atMs > atMs }
    val hijri = plan.hijri.lastOrNull { it.fromMs <= atMs }?.text.orEmpty()
    val moonCycle = plan.timeline.lastOrNull { it.atMs <= atMs }?.moonCycle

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
