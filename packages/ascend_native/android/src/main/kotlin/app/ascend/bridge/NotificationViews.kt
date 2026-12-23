package app.ascend.bridge

import android.content.Context
import android.content.res.ColorStateList
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import androidx.core.graphics.ColorUtils
import androidx.core.graphics.drawable.IconCompat
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.cos

/** Draws every notification, inside the frame the system gives it. */
class NotificationViews(private val context: Context, private val plan: NativePlan?) {
    private val style = plan?.style
    private val now = plan?.let(::PlanNow)

    /** What a notification says. The countdown runs to [countTo]. */
    data class Message(
        val title: String,
        val details: String = "",
        val countTo: Long? = null,
        val iftarAt: Long? = null,
        val hasMoon: Boolean = false,
    )

    fun card(message: Message, lines: Int = 1): RemoteViews = views(R.layout.ascend_card)
        .apply { fill(message, lines) }

    private fun RemoteViews.fill(message: Message, lines: Int = 1) {
        setTextViewText(R.id.ascend_name, message.title)
        setInt(R.id.ascend_name, "setMaxLines", lines)
        setTextViewText(R.id.ascend_details, message.details)
        setInt(R.id.ascend_details, "setMaxLines", lines)
        show(R.id.ascend_details_row, message.details.isNotEmpty())
        val moon = moon(MOON_DP).takeIf { message.hasMoon }
        show(R.id.ascend_moon, moon != null)
        if (moon != null) setImageViewBitmap(R.id.ascend_moon, moon)
        countDown(R.id.ascend_countdown, message.countTo)
        countDown(R.id.ascend_iftar_countdown, message.iftarAt)
    }

    /** The countdown notification, closed. */
    fun next(plan: NativePlan, now: PlanNow, next: NativeTimelineEntry): Message {
        val countTo = next.atMs.takeIf { plan.style.showCountdown }
        val iftar = iftar(now)
        return when {
            iftar == null -> Message(
                title = "${next.name} \u00B7 ${next.timeText}",
                details = details(plan, now),
                countTo = countTo,
                hasMoon = plan.style.showMoon && plan.style.showHijri,
            )
            // One countdown is enough when both end at Maghrib.
            iftar === next -> Message(
                title = "${plan.strings.iftar} \u00B7 ${next.name} ${next.timeText}",
                details = details(plan, now),
                countTo = next.atMs,
                hasMoon = plan.style.showMoon && plan.style.showHijri,
            )
            else -> Message(
                title = "${next.name} \u00B7 ${next.timeText}",
                details = "${plan.strings.iftar} \u00B7 ${iftar.timeText}",
                countTo = countTo,
                iftarAt = iftar.atMs,
            )
        }
    }

    /** The Maghrib that ends the current fast. */
    private fun iftar(now: PlanNow) = now.iftar?.takeIf { style?.showFasting != false }

    /** The date and the city, on one line. */
    private fun details(plan: NativePlan, now: PlanNow) = listOfNotNull(
        now.hijri.takeIf { plan.style.showHijri },
        plan.placeName.takeIf { plan.style.showPlace },
    ).filter { it.isNotEmpty() }.joinToString(" \u00B7 ")

    /** The countdown notification, open: the fast and the whole day. */
    fun day(plan: NativePlan, now: PlanNow, next: NativeTimelineEntry): RemoteViews {
        val iftar = iftar(now)?.takeIf { it !== next }
        // The fast has a row of its own here, so the date can stay.
        val message = if (iftar == null) {
            next(plan, now, next)
        } else {
            Message(
                title = "${next.name} \u00B7 ${next.timeText}",
                details = details(plan, now),
                countTo = next.atMs.takeIf { plan.style.showCountdown },
                hasMoon = plan.style.showMoon && plan.style.showHijri,
            )
        }
        return views(R.layout.ascend_day).apply {
            fill(message)
            show(R.id.ascend_fast, iftar != null)
            if (iftar != null) {
                setTextViewText(
                    R.id.ascend_fast_text,
                    "${plan.strings.iftar} \u00B7 ${iftar.timeText}",
                )
                countDown(R.id.ascend_fast_countdown, iftar.atMs)
                tint(R.id.ascend_fast_icon, "setColorFilter")
                highlight(R.id.ascend_fast)
            }
            if (plan.persistentExpanded) addDay(plan, now, next)
        }
    }

    private fun RemoteViews.addDay(plan: NativePlan, now: PlanNow, next: NativeTimelineEntry) {
        val day = now.coming { it.prayerId != "sunrise" || plan.style.showSunrise }
        val sideBySide = context.resources.configuration.fontScale <= LARGEST_SCALE &&
            day.sumOf { it.name.length } <= LONGEST_STRIP
        removeAllViews(R.id.ascend_strip)
        removeAllViews(R.id.ascend_lines)
        for (entry in day) {
            val cell = RemoteViews(
                context.packageName,
                if (sideBySide) R.layout.ascend_cell else R.layout.ascend_line,
            )
            cell.setImageViewResource(R.id.ascend_cell_icon, drawableOf(entry.prayerId))
            cell.setTextViewText(R.id.ascend_cell_name, entry.name)
            cell.setTextViewText(R.id.ascend_cell_time, entry.timeText)
            if (entry === next) {
                cell.setInt(
                    R.id.ascend_cell,
                    "setBackgroundResource",
                    R.drawable.ascend_highlight,
                )
                cell.highlight(R.id.ascend_cell)
                cell.tint(R.id.ascend_cell_icon, "setColorFilter")
                cell.tint(R.id.ascend_cell_name, "setTextColor")
                cell.tint(R.id.ascend_cell_time, "setTextColor")
            }
            addView(if (sideBySide) R.id.ascend_strip else R.id.ascend_lines, cell)
        }
    }

    /** The small icon the user chose. */
    fun icon(): IconCompat {
        val moon = moon(ICON_DP).takeIf { style?.icon == NativeNotificationIcon.MOON }
        val prayer = now?.next?.takeIf { style?.icon == NativeNotificationIcon.PRAYER }
        return when {
            moon != null -> IconCompat.createWithBitmap(moon)
            prayer != null -> IconCompat.createWithResource(context, drawableOf(prayer.prayerId))
            else -> IconCompat.createWithResource(context, R.drawable.ascend_ic_notification)
        }
    }

    private fun drawableOf(prayerId: String) = when (prayerId) {
        "fajr" -> R.drawable.ascend_time_fajr
        "sunrise" -> R.drawable.ascend_time_sunrise
        "dhuhr" -> R.drawable.ascend_time_dhuhr
        "asr" -> R.drawable.ascend_time_asr
        "maghrib" -> R.drawable.ascend_time_maghrib
        else -> R.drawable.ascend_time_isha
    }

    /**
     * Tonight's moon in white, for the system to colour. The dark side stays
     * faintly visible, so that a new moon is not an empty icon.
     */
    private fun moon(dp: Int): Bitmap? {
        val cycle = now?.moonCycle ?: return null
        val size = (dp * context.resources.displayMetrics.density).toInt()
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val center = size / 2f
        val radius = size * 0.44f
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.WHITE }
        paint.alpha = 77
        canvas.drawCircle(center, center, radius, paint)
        paint.alpha = 255
        // North of the equator a waxing moon is lit on the right.
        if ((cycle > 0.5) != (style?.isSouthern == true)) {
            canvas.scale(-1f, 1f, center, center)
        }
        val edge = cos(2 * PI * cycle).toFloat()
        val width = abs(edge) * radius
        val lit = Path().apply {
            arcTo(
                RectF(center - radius, center - radius, center + radius, center + radius),
                -90f,
                180f,
            )
            arcTo(
                RectF(center - width, center - radius, center + width, center + radius),
                90f,
                if (edge > 0) -180f else 180f,
            )
            close()
        }
        canvas.drawPath(lit, paint)
        return bitmap
    }

    private fun views(layout: Int) = RemoteViews(context.packageName, layout).apply {
        setInt(
            R.id.ascend_root,
            "setLayoutDirection",
            if (plan?.rightToLeft == true) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR,
        )
    }

    private fun RemoteViews.countDown(view: Int, toMs: Long?) {
        show(view, toMs != null)
        if (toMs == null) return
        setChronometerCountDown(view, true)
        setChronometer(
            view,
            SystemClock.elapsedRealtime() + (toMs - System.currentTimeMillis()),
            null,
            true,
        )
        tint(view, "setTextColor")
    }

    /** The accent on a light and on a dark notification. */
    private val accents: Pair<Int, Int> by lazy {
        if (style?.colorFromWallpaper == true && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getColor(android.R.color.system_accent1_700) to
                context.getColor(android.R.color.system_accent1_200)
        } else {
            (style?.accentLight ?: AMBER_LIGHT).toInt() to (style?.accentDark ?: AMBER_DARK).toInt()
        }
    }

    private val isNight = context.resources.configuration.uiMode and
        Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES

    private fun RemoteViews.tint(view: Int, method: String) {
        val (light, dark) = accents
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Follows the phone when its theme changes later.
            setColorInt(view, method, light, dark)
        } else {
            setInt(view, method, if (isNight) dark else light)
        }
    }

    private fun RemoteViews.highlight(view: Int) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return
        val (light, dark) = accents
        // The shape itself is faint, so the tint replaces it whole.
        setColorStateList(
            view,
            "setBackgroundTintList",
            ColorStateList.valueOf(ColorUtils.setAlphaComponent(light, 31)),
            ColorStateList.valueOf(ColorUtils.setAlphaComponent(dark, 46)),
        )
    }

    private companion object {
        const val ICON_DP = 24
        const val MOON_DP = 14
        const val AMBER_LIGHT = 0xFF8F4E00
        const val AMBER_DARK = 0xFFFFC56B

        /** With larger text, or longer names as in French, a list fits better. */
        const val LARGEST_SCALE = 1.2f
        const val LONGEST_STRIP = 34
    }
}
