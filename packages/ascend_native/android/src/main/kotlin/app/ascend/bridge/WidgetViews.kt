package app.ascend.bridge

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.res.Configuration
import android.graphics.Paint
import android.graphics.Typeface
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint
import android.util.SizeF
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import kotlin.math.ceil

/**
 * Draws the home screen widgets from the stored plan.
 *
 * Each widget is offered in several arrangements, from a full one to two
 * lines. Every arrangement knows the space its texts need in the current
 * language, font size and text size, so the one that is shown never cuts
 * them off.
 */
class WidgetViews(private val context: Context, private val plan: NativePlan?) {
    private val style = plan?.style
    private val now = plan?.let(::PlanNow)
    private val metrics = context.resources.displayMetrics
    private val size = style?.widgetTextSize?.toFloat() ?: USUAL_SIZE

    /** For the widget picker, where a running countdown would be wrong. */
    private var isPreview = false

    /** The widget [kind] for the space that [options] describe. */
    fun widget(kind: WidgetKind, options: Bundle): RemoteViews {
        val choices = choices(kind)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // The launcher picks again whenever the widget changes its size.
            return RemoteViews(choices.associate { it.size to it.views })
        }
        fun fitting(width: String, height: String) =
            best(choices, options.getInt(width).toFloat(), options.getInt(height).toFloat())
        val portrait = fitting(
            AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH,
            AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT,
        )
        val landscape = fitting(
            AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH,
            AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT,
        )
        return if (portrait === landscape) portrait else RemoteViews(landscape, portrait)
    }

    /** How [kind] looks at its first size, or null without any times. */
    fun preview(kind: WidgetKind): RemoteViews? {
        if (now?.next == null) return null
        isPreview = true
        val views = choices(kind).first().views
        isPreview = false
        return views
    }

    /** The same rule as the launcher has since Android 12. */
    private fun best(choices: List<Choice>, width: Float, height: Float): RemoteViews =
        choices
            .filter { it.size.width <= width + 1 && it.size.height <= height + 1 }
            .minByOrNull { choice ->
                val x = width - choice.size.width
                val y = height - choice.size.height
                x * x + y * y
            }
            .let { it ?: choices.minBy { choice -> choice.size.width * choice.size.height } }
            .views

    /** An arrangement and the least space it needs, in dp. */
    private class Choice(val size: SizeF, val views: RemoteViews)

    /** A piece of an arrangement and the space its texts take, in dp. */
    private class Part(val views: RemoteViews, val width: Float, val height: Float)

    private fun choices(kind: WidgetKind): List<Choice> {
        val plan = plan
        val next = now?.next
        if (plan == null || next == null) return messages()
        val pieces = Pieces(plan, now!!, next, size)
        // A large widget is read from further away.
        val large = Pieces(plan, now, next, size + 8)
        val largest = Pieces(plan, now, next, size + 16)
        // The plain name, where "Iftar" does not fit beside it.
        val plain = Pieces(plan, now, next, size, callsItIftar = false)
        return when (kind) {
            WidgetKind.NEXT -> listOfNotNull(
                pieces.column(hasDetails = true),
                pieces.column(),
                pieces.column(hasIcon = false),
                pieces.compact(),
                plain.column(),
                plain.column(hasIcon = false),
                plain.compact(),
                pieces.header(hasDetails = true),
                pieces.header(),
                pieces.header(hasDetails = true, day = Day.STRIP).takeIf { plan.style.widgetShowPrayers },
                pieces.header(day = Day.STRIP).takeIf { plan.style.widgetShowPrayers },
                large.column(hasDetails = true),
                large.header(hasDetails = true),
                largest.column(hasDetails = true),
            )
            WidgetKind.DAY -> listOf(
                pieces.header(hasDetails = true, day = Day.STRIP, hasIftar = true),
                pieces.header(day = Day.STRIP, hasIftar = true),
                pieces.header(hasDetails = true, day = Day.STRIP),
                pieces.header(day = Day.STRIP),
                pieces.header(hasDetails = true, day = Day.LIST, hasIftar = true),
                pieces.header(hasDetails = true, day = Day.LIST),
                pieces.header(day = Day.LIST),
                pieces.only(Day.STRIP),
                pieces.only(Day.NAMES),
                pieces.only(Day.LIST),
                pieces.only(Day.PLAIN),
                pieces.compact(),
                plain.compact(),
            ) + if (size > USUAL_SIZE) {
                // Smaller letters are better than leaving out the prayers.
                val usual = Pieces(plan, now, next, USUAL_SIZE)
                listOf(
                    usual.header(day = Day.STRIP),
                    usual.only(Day.NAMES),
                    usual.only(Day.LIST),
                    usual.only(Day.PLAIN),
                )
            } else {
                emptyList()
            }
        }.distinctBy { it.size }.take(MOST_CHOICES - 1) + line("${next.name} \u00B7 ${next.timeText}")
    }

    /** How the prayers of the day are arranged. */
    private enum class Day { STRIP, NAMES, LIST, PLAIN }

    private inner class Pieces(
        private val plan: NativePlan,
        private val now: PlanNow,
        private val next: NativeTimelineEntry,
        private val size: Float,
        callsItIftar: Boolean = true,
    ) {
        private val iftar = now.iftar
        private val small = size - 3

        // One countdown is enough when both end at Maghrib.
        private val title = if (iftar === next && callsItIftar) {
            "${plan.strings.iftar} \u00B7 ${next.name}"
        } else {
            next.name
        }
        private val hijri = now.hijri.takeIf { plan.style.widgetShowHijri }.orEmpty()
        private val place = plan.placeName.takeIf { plan.style.widgetShowPlace }.orEmpty()

        fun column(hasDetails: Boolean = false, hasIcon: Boolean = true): Choice {
            val views = views(R.layout.ascend_widget_next)
            views.show(R.id.ascend_icon, hasIcon)
            views.setImageViewResource(R.id.ascend_icon, momentIcon(next.prayerId))
            views.paint(R.id.ascend_icon, "setColorFilter", accent)
            val date = hijri.takeIf { hasDetails }.orEmpty()
            val city = place.takeIf { hasDetails }.orEmpty()
            val texts = listOf(
                views.write(R.id.ascend_name, title, size, text, isBold = true),
                views.write(R.id.ascend_time, next.timeText, size + 12, text),
                views.countDown(R.id.ascend_countdown, next.atMs, size + 1),
                views.write(R.id.ascend_hijri, date, small, muted),
                views.write(R.id.ascend_place, city, small, muted),
            )
            val gaps = (if (hasIcon) 34 else 0) +
                (if (date.isEmpty()) 0 else 6) + (if (city.isEmpty()) 0 else 2)
            return frame(
                Part(views, texts.maxOf { it.width }, gaps + texts.sumOf { it.height }),
            )
        }

        fun compact(): Choice {
            val views = views(R.layout.ascend_widget_compact)
            val texts = listOf(
                views.write(
                    R.id.ascend_name,
                    "$title \u00B7 ${next.timeText}",
                    size,
                    text,
                    isBold = true,
                ),
                views.countDown(R.id.ascend_countdown, next.atMs, size + 4),
            )
            return frame(Part(views, texts.maxOf { it.width }, texts.sumOf { it.height }))
        }

        fun header(
            hasDetails: Boolean = false,
            day: Day? = null,
            hasIftar: Boolean = false,
        ): Choice {
            val views = views(R.layout.ascend_widget_header)
            // The city and the date share a line.
            val details = listOf(hijri, place).filter { it.isNotEmpty() }
                .joinToString(" \u00B7 ").takeIf { hasDetails }.orEmpty()
            val name = views.write(
                R.id.ascend_name,
                "$title \u00B7 ${next.timeText}",
                size + 1,
                text,
                isBold = true,
            )
            val below = views.write(R.id.ascend_details, details, small, muted)
            val countdown = views.countDown(R.id.ascend_countdown, next.atMs, size + 6)
            val head = Part(
                views,
                maxOf(name.width + 12 + countdown.width, below.width),
                maxOf(name.height, countdown.height) + below.height,
            )
            return frame(
                head,
                day?.let { prayers(it, isBelow = true) },
                iftar?.takeIf { hasIftar && it !== next }?.let(::iftarLine),
            )
        }

        fun only(day: Day): Choice = frame(prayers(day))

        private fun prayers(day: Day, isBelow: Boolean = false): Part {
            val isPlain = day == Day.PLAIN
            val isList = day == Day.LIST || isPlain
            // Between the prayers and a headline.
            val gap = if (isBelow) 8 else 0
            val views = views(
                if (isList) R.layout.ascend_widget_list else R.layout.ascend_widget_strip,
            )
            views.pad(R.id.ascend_prayers, top = gap)
            val cells = now.coming { it.prayerId != "sunrise" }.map { entry ->
                val isNext = entry === next
                val cell = RemoteViews(
                    context.packageName,
                    when {
                        isPlain -> R.layout.ascend_widget_row_plain
                        isList -> R.layout.ascend_widget_row
                        else -> R.layout.ascend_widget_cell
                    },
                )
                val lettering = if (isPlain) size - 3 else if (isList) size else size - 4
                val name = cell.write(
                    R.id.ascend_cell_name,
                    entry.name,
                    lettering,
                    if (isNext) accent else if (isList) text else muted,
                )
                val time = cell.write(
                    R.id.ascend_cell_time,
                    entry.timeText,
                    if (isPlain) size - 3 else if (isList) size else size - 2,
                    if (isNext) accent else text,
                )
                if (!isPlain) {
                    cell.show(R.id.ascend_cell_icon, day != Day.NAMES)
                    cell.setImageViewResource(R.id.ascend_cell_icon, momentIcon(entry.prayerId))
                    cell.paint(R.id.ascend_cell_icon, "setColorFilter", if (isNext) accent else muted)
                }
                if (isNext) {
                    cell.show(R.id.ascend_highlight, true)
                    cell.paint(R.id.ascend_highlight, "setColorFilter", accent)
                    cell.setInt(R.id.ascend_highlight, "setImageAlpha", HIGHLIGHT_ALPHA)
                    cell.setContentDescription(
                        R.id.ascend_cell,
                        "${plan.strings.next} ${entry.name} ${entry.timeText}",
                    )
                }
                if (isPlain) {
                    Part(cell, name.width + time.width + 24, name.height + 8)
                } else if (isList) {
                    Part(cell, name.width + time.width + 68, maxOf(name.height, 20f) + 8)
                } else {
                    val icon = if (day == Day.NAMES) 0 else 24
                    Part(cell, maxOf(name.width, time.width) + 4, name.height + time.height + icon + 18)
                }
            }
            views.fill(R.id.ascend_prayers, cells)
            // In a strip all cells are as wide as the widest one.
            val widest = cells.maxOf { it.width }
            return if (isList) {
                Part(views, widest, gap + cells.size * cells.maxOf { it.height })
            } else {
                Part(views, cells.size * widest, gap + cells.maxOf { it.height })
            }
        }

        private fun iftarLine(iftar: NativeTimelineEntry): Part {
            val views = views(R.layout.ascend_widget_iftar)
            views.paint(R.id.ascend_icon, "setColorFilter", accent)
            val name = views.write(
                R.id.ascend_name,
                "${plan.strings.iftar} \u00B7 ${iftar.timeText}",
                size,
                text,
            )
            val countdown = views.countDown(R.id.ascend_countdown, iftar.atMs, size, isKept = true)
            return Part(
                views,
                name.width + countdown.width + 68,
                8 + maxOf(name.height, countdown.height, 20f),
            )
        }
    }

    /** Before the app is set up, or once its times have run out. */
    private fun messages(): List<Choice> {
        val strings = plan?.strings
        val isStale = plan != null && plan.placeName.isNotEmpty()
        val title = when {
            isStale -> strings!!.needsUpdate
            else -> strings?.chooseCity ?: context.getString(R.string.ascend_widget_choose_city)
        }
        val hint = strings?.tapToOpen ?: context.getString(R.string.ascend_widget_tap)
        return listOf(true, false).map { hasIcon ->
            val views = views(R.layout.ascend_widget_message)
            views.show(R.id.ascend_icon, hasIcon)
            views.paint(R.id.ascend_icon, "setColorFilter", accent)
            val texts = listOf(
                views.write(R.id.ascend_name, title, 16f, text, isBold = true, within = MESSAGE_WIDTH),
                views.write(R.id.ascend_details, hint, 13f, muted, within = MESSAGE_WIDTH),
            )
            frame(
                Part(
                    views,
                    MESSAGE_WIDTH,
                    texts.sumOf { it.height } + 2 + if (hasIcon) 34 else 0,
                ),
            )
        } + line(title)
    }

    /** For the smallest sizes, where nothing else fits. */
    private fun line(value: String): Choice {
        val views = views(R.layout.ascend_widget_line)
        views.write(R.id.ascend_name, value, size, text, isBold = true)
        return frame(Part(views, 40f, 16f), isTight = true)
    }

    /** Puts [parts] below each other on the chosen background. */
    private fun frame(vararg parts: Part?, isTight: Boolean = false): Choice {
        val present = parts.filterNotNull()
        val views = RemoteViews(context.packageName, R.layout.ascend_widget)
        views.setInt(
            android.R.id.background,
            "setLayoutDirection",
            if (plan?.rightToLeft == true) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR,
        )
        views.paint(R.id.ascend_background, "setColorFilter", background)
        views.setInt(
            R.id.ascend_background,
            "setImageAlpha",
            ((style?.widgetOpacity ?: 95) * 255 / 100).toInt(),
        )
        val side = if (isTight) 10 else SIDE
        val edge = if (isTight) 2 else TOP
        views.pad(R.id.ascend_content, side, edge, edge)
        views.fill(R.id.ascend_content, present)
        views.setOnClickPendingIntent(android.R.id.background, Widgets.openIntent(context))
        return Choice(
            SizeF(present.maxOf { it.width } + 2 * side, present.sumOf { it.height } + 2 * edge),
            views,
        )
    }

    private fun views(layout: Int) = RemoteViews(context.packageName, layout)

    /**
     * Puts [parts] into [view], and only them. The launcher keeps the views of a
     * widget when it is refreshed or resized, because every arrangement has the
     * same frame, so what they held before has to go first.
     */
    private fun RemoteViews.fill(view: Int, parts: List<Part>) {
        removeAllViews(view)
        parts.forEach { addView(view, it.views) }
    }

    /** The room inside [view], in dp. */
    private fun RemoteViews.pad(view: Int, side: Int = 0, top: Int = 0, bottom: Int = 0) {
        fun px(dp: Int) = (dp * metrics.density).toInt()
        setViewPadding(view, px(side), px(top), px(side), px(bottom))
    }

    /** Shows [value], or nothing if it is empty, and returns the space it takes. */
    private fun RemoteViews.write(
        view: Int,
        value: String,
        sp: Float,
        ink: Ink,
        isBold: Boolean = false,
        within: Float? = null,
    ): SizeF {
        show(view, value.isNotEmpty())
        if (value.isEmpty()) return SizeF(0f, 0f)
        setTextViewText(view, value)
        setTextViewTextSize(view, TypedValue.COMPLEX_UNIT_SP, sp)
        paint(view, "setTextColor", ink)
        return measure(value, sp, isBold, within)
    }

    /** The time left until [atMs]. [isKept] shows it even when countdowns are off. */
    private fun RemoteViews.countDown(
        view: Int,
        atMs: Long,
        sp: Float,
        isKept: Boolean = false,
    ): SizeF {
        if (!isKept && style?.widgetShowCountdown == false) {
            show(view, false)
            return SizeF(0f, 0f)
        }
        val left = (atMs - System.currentTimeMillis()).coerceAtLeast(0) / 1000
        val longest = when {
            left >= 36_000 -> "00:00:00"
            left >= 3_600 -> "0:00:00"
            else -> "00:00"
        }
        val space = write(view, longest, sp, accent, isBold = true)
        if (isPreview) {
            val (hours, minutes) = left / 3600 to left / 60 % 60
            setTextViewText(view, "%d:%02d:%02d".format(hours, minutes, left % 60))
        } else {
            setChronometerCountDown(view, true)
            setChronometer(view, SystemClock.elapsedRealtime() + left * 1000, null, true)
        }
        return space
    }

    /** The space [value] takes in dp, on one line or wrapped [within] a width. */
    private fun measure(value: String, sp: Float, isBold: Boolean, within: Float?): SizeF {
        val paint = TextPaint(Paint.ANTI_ALIAS_FLAG)
        paint.textSize = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, sp, metrics)
        paint.typeface = if (isBold) Typeface.DEFAULT_BOLD else Typeface.DEFAULT
        paint.fontFeatureSettings = "tnum"
        val natural = ceil(Layout.getDesiredWidth(value, paint)).toInt() + 1
        val width = within?.let { (it * metrics.density).toInt() } ?: natural
        val layout = StaticLayout.Builder.obtain(value, 0, value.length, paint, width)
            .setIncludePad(false)
            .apply {
                // Scripts such as Urdu's need higher lines, as in a TextView.
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    setUseLineSpacingFromFallbacks(true)
                }
            }
            .build()
        return SizeF(width / metrics.density, layout.height / metrics.density)
    }

    /** A colour in light and in dark mode. */
    private class Ink(val light: Int, val dark: Int)

    private fun ink(
        light: Int?,
        dark: Int?,
        part: (NativePalette) -> Long,
    ): Ink {
        val inLight = style?.widgetInLight?.let(part)?.toInt()
        val inDark = style?.widgetInDark?.let(part)?.toInt()
        val hasWallpaper = style?.usesWallpaper == true &&
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S
        fun wall(color: Int?) = color?.takeIf { hasWallpaper }?.let(context::getColor)
        return Ink(
            wall(light) ?: inLight ?: part(DEFAULT).toInt(),
            wall(dark) ?: inDark ?: part(DEFAULT).toInt(),
        )
    }

    /** Which of the phone's own colours each theme takes, light and dark. */
    private val background = when (style?.widgetTheme) {
        NativeWidgetTheme.SYSTEM -> ink(
            android.R.color.system_neutral1_50,
            android.R.color.system_neutral1_900,
        ) { it.background }
        NativeWidgetTheme.ACCENT -> ink(
            android.R.color.system_accent1_700,
            android.R.color.system_accent1_700,
        ) { it.background }
        else -> ink(null, null) { it.background }
    }
    private val text = ink(null, null) { it.text }
    private val accent = when (style?.widgetTheme) {
        NativeWidgetTheme.SYSTEM -> ink(
            android.R.color.system_accent1_600,
            android.R.color.system_accent1_200,
        ) { it.accent }
        NativeWidgetTheme.LIGHT -> ink(
            android.R.color.system_accent1_600,
            android.R.color.system_accent1_600,
        ) { it.accent }
        NativeWidgetTheme.ACCENT -> ink(
            android.R.color.system_accent1_100,
            android.R.color.system_accent1_100,
        ) { it.accent }
        else -> ink(
            android.R.color.system_accent1_200,
            android.R.color.system_accent1_200,
        ) { it.accent }
    }
    private val muted = when (style?.widgetTheme) {
        NativeWidgetTheme.SYSTEM -> ink(
            android.R.color.system_neutral2_700,
            android.R.color.system_neutral2_200,
        ) { it.muted }
        NativeWidgetTheme.ACCENT -> ink(
            android.R.color.system_accent1_100,
            android.R.color.system_accent1_100,
        ) { it.muted }
        else -> ink(null, null) { it.muted }
    }

    private val isNight = context.resources.configuration.uiMode and
        Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES

    private fun RemoteViews.paint(view: Int, method: String, ink: Ink) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Follows the phone when its theme changes later.
            setColorInt(view, method, ink.light, ink.dark)
        } else {
            setInt(view, method, if (isNight) ink.dark else ink.light)
        }
    }

    private fun <T> Iterable<T>.sumOf(part: (T) -> Float): Float =
        fold(0f) { sum, item -> sum + part(item) }

    private companion object {
        /** The padding of the frame, as in its layout. */
        const val SIDE = 16
        const val TOP = 12

        /** Out of 255, behind the next prayer. */
        const val HIGHLIGHT_ALPHA = 41
        const val MESSAGE_WIDTH = 96f
        const val USUAL_SIZE = 16f

        /** Android accepts no more in one RemoteViews. */
        const val MOST_CHOICES = 16

        /** Before the app has sent its own colours. */
        val DEFAULT = NativePalette(
            background = 0xFF0B0F0E,
            text = 0xFFFFFFFF,
            accent = 0xFF9FD8C8,
            muted = 0xFFB8C4BF,
        )
    }
}
