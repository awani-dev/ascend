package app.ascend.bridge

import android.appwidget.AppWidgetManager
import android.content.Context
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.widget.RemoteViews

/**
 * Draws the home screen widgets from the stored plan.
 *
 * Each widget is offered in several arrangements, from a full one to one
 * line, as tiles or with one big shape. Every arrangement knows the space its
 * texts need in the current language, font size and text size, so the one that
 * is shown never cuts them off.
 */
internal class WidgetViews(context: Context, plan: NativePlan?) : WidgetParts(context, plan) {
    private val now = plan?.let(::PlanNow)
    private val size = plan?.style?.widgetTextSize?.toFloat() ?: USUAL_SIZE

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

    private fun choices(kind: WidgetKind): List<Choice> {
        val plan = plan
        val next = now?.next
        if (plan == null || next == null) return messages()
        val pieces = Pieces(plan, now!!, next, size)
        // A large widget is read from further away.
        val large = Pieces(plan, now, next, size + 8)
        val largest = Pieces(plan, now, next, size + 16)
        val day = plan.style.widgetShowPrayers
        val line = line("${next.name} \u00B7 ${next.timeText}")
        val choices = when (kind) {
            WidgetKind.NEXT -> when (plan.style.widgetNextStyle) {
                NativeWidgetStyle.SHAPE -> preferring(
                    listOfNotNull(
                        pieces.shape(),
                        large.shape(),
                        largest.shape(),
                        pieces.shapeAndList().takeIf { day },
                    ),
                    listOf(
                        pieces.column(hasBadge = false),
                        pieces.compact(),
                        pieces.header(),
                        pieces.header(hasBadge = false),
                    ),
                )
                NativeWidgetStyle.TILES -> listOfNotNull(
                    pieces.column(hasDetails = true),
                    pieces.column(),
                    pieces.column(hasBadge = false),
                    pieces.compact(),
                    pieces.header(hasDetails = true),
                    pieces.header(),
                    pieces.header(hasBadge = false),
                    pieces.header(hasDetails = true, day = Day.STRIP).takeIf { day },
                    pieces.header(day = Day.STRIP).takeIf { day },
                    large.column(hasDetails = true),
                    large.header(hasDetails = true),
                    largest.column(hasDetails = true),
                )
            }
            WidgetKind.DAY -> when (plan.style.widgetDayStyle) {
                NativeWidgetStyle.SHAPE -> preferring(
                    listOfNotNull(
                        pieces.shapeAndList(),
                        pieces.shapeAndList(hasIcons = false),
                        large.shapeAndList().takeIf { size <= USUAL_SIZE },
                    ),
                    listOf(
                        pieces.header(day = Day.STRIP),
                        pieces.only(Day.STRIP),
                        pieces.only(Day.NAMES),
                        pieces.only(Day.LIST),
                        pieces.only(Day.PLAIN),
                        pieces.compact(),
                    ) + smaller(plan, next),
                )
                NativeWidgetStyle.TILES -> listOf(
                    pieces.header(hasDetails = true, day = Day.STRIP),
                    pieces.header(day = Day.STRIP),
                    // A widget two rows high keeps its strip.
                    pieces.header(hasDetails = true, day = Day.LIST).let {
                        Choice(SizeF(it.size.width, maxOf(it.size.height, LIST_HEIGHT)), it.views)
                    },
                    pieces.header(day = Day.LIST, hasBadge = false),
                    pieces.only(Day.STRIP),
                    pieces.only(Day.NAMES),
                    pieces.only(Day.LIST),
                    pieces.only(Day.PLAIN),
                    pieces.compact(),
                ) + smaller(plan, next)
            }
        }
        return choices.distinctBy { it.size }.take(MOST_CHOICES - 1) + line
    }

    /**
     * Shows one of [shapes] wherever it has room, and [tiles] elsewhere. The
     * launcher takes what comes closest to the size of the widget, so the first
     * shape is offered at the sizes where tiles would come closer.
     */
    private fun preferring(shapes: List<Choice>, tiles: List<Choice>): List<Choice> {
        val first = shapes.first()
        return shapes + tiles.take(FULL_TILES).map {
            val width = maxOf(first.size.width, it.size.width)
            val height = maxOf(first.size.height, it.size.height)
            // A copy, because Android writes the size into the views.
            Choice(SizeF(width, height), RemoteViews(first.views))
        } + tiles
    }

    /**
     * Smaller letters are better than leaving out the prayers, and in the
     * end so is a time without AM or PM: the name of the prayer tells which.
     */
    private fun smaller(plan: NativePlan, next: NativeTimelineEntry): List<Choice> {
        fun sized(size: Float) = Pieces(plan, now!!, next, size)
        val usual = sized(USUAL_SIZE).takeIf { size > USUAL_SIZE }
        val least = sized(minOf(size, LEAST_SIZE))
        return listOfNotNull(
            usual?.only(Day.NAMES),
            least.only(Day.NAMES),
            least.only(Day.NAMES, hasMarker = false),
            usual?.header(day = Day.STRIP),
            usual?.only(Day.LIST),
            usual?.only(Day.PLAIN),
        )
    }

    /** How the prayers of the day are arranged. */
    private enum class Day { STRIP, NAMES, LIST, PLAIN }

    private inner class Pieces(
        private val plan: NativePlan,
        private val now: PlanNow,
        private val next: NativeTimelineEntry,
        private val size: Float,
    ) {
        private val small = size - 3

        private val hijri = now.hijri.takeIf { plan.style.widgetShowHijri }.orEmpty()
        private val place = plan.placeName.takeIf { plan.style.widgetShowPlace }.orEmpty()
        private val hasCountdown = plan.style.widgetShowCountdown

        fun column(hasDetails: Boolean = false, hasBadge: Boolean = true): Choice {
            val views = views(R.layout.ascend_widget_next)
            views.badge(hasBadge)
            val name = views.write(R.id.ascend_name, next.name, size + 2, colors.text, isBold = true)
            val below = listOf(
                views.write(R.id.ascend_time, withSmallMarker(next.timeText), size + 16, colors.text),
                views.write(R.id.ascend_hijri, hijri.takeIf { hasDetails }.orEmpty(), small, colors.muted),
                views.write(R.id.ascend_place, place.takeIf { hasDetails }.orEmpty(), small, colors.muted),
            )
            val head = Part(
                views,
                maxOf(name.width + if (hasBadge) BADGE else 0, below.maxOf { it.width }),
                maxOf(name.height, if (hasBadge) 40f else 0f) + below.sumOf { it.height } + 10,
            )
            if (!hasCountdown) return frame(tile(head))
            val left = views(R.layout.ascend_widget_countdown)
            val space = left.countDown(R.id.ascend_countdown, next.atMs, size + 4, colors.onContainer)
            return frame(
                tile(head, corners(bottom = false)),
                tile(
                    Part(left, space.width, space.height),
                    corners(top = false),
                    colors.container,
                    isFaint = false,
                ),
            )
        }

        fun compact(): Choice {
            val views = views(R.layout.ascend_widget_compact)
            val texts = listOf(
                views.write(
                    R.id.ascend_name,
                    "${next.name} \u00B7 ${next.timeText}",
                    size,
                    colors.text,
                    isBold = true,
                ),
                views.countDown(R.id.ascend_countdown, next.atMs, size + 4, colors.accent),
            )
            return frame(
                tile(Part(views, texts.maxOf { it.width }, texts.sumOf { it.height }), top = 8),
            )
        }

        fun header(
            hasDetails: Boolean = false,
            day: Day? = null,
            hasBadge: Boolean = true,
        ): Choice {
            val views = views(R.layout.ascend_widget_header)
            views.badge(hasBadge)
            // The city and the date share a line.
            val details = listOf(hijri, place).filter { it.isNotEmpty() }
                .joinToString(" \u00B7 ").takeIf { hasDetails }.orEmpty()
            val name = views.write(
                R.id.ascend_name,
                "${next.name} \u00B7 ${next.timeText}",
                size + 1,
                colors.text,
                isBold = true,
            )
            val below = views.write(R.id.ascend_details, details, small, colors.muted)
            val countdown = views.countDown(R.id.ascend_countdown, next.atMs, size + 6, colors.accent)
            val head = Part(
                views,
                maxOf(name.width + 12 + countdown.width, below.width) + if (hasBadge) BADGE else 0,
                maxOf(maxOf(name.height, countdown.height) + below.height + 2, if (hasBadge) 40f else 0f),
            )
            if (day == null) return frame(tile(head, top = 8))
            return frame(tile(head, corners(bottom = false), top = 8), prayers(day, isBelow = true))
        }

        /** [hasMarker] says whether times have their AM or PM. */
        fun only(day: Day, hasMarker: Boolean = true): Choice =
            frame(prayers(day, hasMarker = hasMarker))

        /** The next prayer in the big shape, which is the whole widget. */
        fun shape(): Choice = frame(nextInShape(isFaint = true))

        fun shapeAndList(hasIcons: Boolean = true): Choice {
            val shape = nextInShape()
            val list = prayers(if (hasIcons) Day.LIST else Day.PLAIN, isInside = true)
            val views = views(R.layout.ascend_widget_beside)
            views.fill(R.id.ascend_start, listOf(shape))
            views.fill(R.id.ascend_end, listOf(list))
            return frame(
                tile(
                    Part(views, shape.width + 8 + list.width, maxOf(shape.height, list.height)),
                    side = 8,
                    top = 8,
                ),
            )
        }

        private fun nextInShape(isFaint: Boolean = false): Part {
            val views = views(R.layout.ascend_widget_shape)
            views.ground(R.id.ascend_shape, colors.container, isFaint)
            views.setImageViewResource(R.id.ascend_icon, momentIcon(next.prayerId))
            colors.paint(views, R.id.ascend_icon, "setColorFilter", colors.onContainer)
            val lines = listOf(
                SizeF(24f, 26f),
                views.write(R.id.ascend_name, next.name, size, colors.onContainer, isBold = true),
                views.write(R.id.ascend_time, withSmallMarker(next.timeText), size + 14, colors.onContainer),
                views.countDown(R.id.ascend_countdown, next.atMs, size, colors.onContainer),
            )
            val side = sideAround(lines)
            views.pad(
                R.id.ascend_inside,
                side = (side - lines.maxOf { it.width }) / 2,
                top = (side - lines.sumOf { it.height }) / 2,
            )
            return Part(views, side, side)
        }

        private fun prayers(
            day: Day,
            isBelow: Boolean = false,
            isInside: Boolean = false,
            hasMarker: Boolean = true,
        ): Part {
            val isPlain = day == Day.PLAIN
            val isList = day == Day.LIST || isPlain
            val views = views(
                if (isList) R.layout.ascend_widget_list else R.layout.ascend_widget_strip,
            )
            val entries = now.coming { it.prayerId != "sunrise" }
            val cells = entries.mapIndexed { index, entry ->
                val isNext = entry === next
                val isFirst = index == 0
                val isLast = index == entries.lastIndex
                val cell = views(if (isList) R.layout.ascend_widget_row else R.layout.ascend_widget_cell)
                val quiet = if (isNext) colors.onAccent else colors.muted
                val ink = if (isNext) colors.onAccent else colors.text
                val name = cell.write(
                    R.id.ascend_cell_name,
                    entry.name,
                    if (isPlain) size - 3 else if (isList) size - 1 else size - 4,
                    if (isList) ink else quiet,
                )
                val time = cell.write(
                    R.id.ascend_cell_time,
                    when {
                        !hasMarker -> clockOf(entry.timeText)
                        else -> withSmallMarker(entry.timeText)
                    },
                    if (isPlain) size - 3 else if (isList) size - 1 else size - 2,
                    ink,
                    isBold = true,
                )
                val hasIcon = day == Day.LIST || day == Day.STRIP
                cell.show(R.id.ascend_cell_icon, hasIcon)
                cell.setImageViewResource(R.id.ascend_cell_icon, momentIcon(entry.prayerId))
                colors.paint(cell, R.id.ascend_cell_icon, "setColorFilter", quiet)
                cell.show(R.id.ascend_ground, isNext || !isInside)
                // The next prayer is round on every side, whatever is beside it.
                cell.setImageViewResource(
                    R.id.ascend_ground,
                    when {
                        isNext -> corners()
                        isList -> corners(top = isFirst && !isBelow, bottom = isLast)
                        else -> corners(top = !isBelow, start = isFirst, end = isLast)
                    },
                )
                cell.ground(
                    R.id.ascend_ground,
                    if (isNext) colors.accent else colors.background,
                    isFaint = !isNext,
                )
                if (isNext) {
                    cell.setContentDescription(
                        R.id.ascend_cell,
                        "${plan.strings.next} ${entry.name} ${entry.timeText}",
                    )
                } else if (!hasMarker) {
                    cell.setContentDescription(R.id.ascend_cell, "${entry.name} ${entry.timeText}")
                }
                val icon = if (hasIcon) 26f else 0f
                if (isList) {
                    Part(cell, name.width + time.width + 32 + icon, maxOf(name.height, time.height, if (hasIcon) 18f else 0f) + 6)
                } else {
                    Part(cell, maxOf(name.width, time.width) + 6, name.height + time.height + icon + 18)
                }
            }
            views.fill(R.id.ascend_prayers, cells)
            val gaps = GAP * (cells.size - 1)
            // In a strip all cells are as wide as the widest one.
            val widest = cells.maxOf { it.width }
            val highest = cells.maxOf { it.height }
            return if (isList) {
                Part(views, widest, cells.size * highest + gaps)
            } else {
                Part(views, cells.size * widest + gaps, highest)
            }
        }

        /** The icon of the next prayer in the shape that marks it in the app. */
        private fun RemoteViews.badge(isShown: Boolean) {
            show(R.id.ascend_badge, isShown)
            setImageViewResource(R.id.ascend_icon, momentIcon(next.prayerId))
            colors.paint(this, R.id.ascend_badge_ground, "setColorFilter", colors.accent)
            colors.paint(this, R.id.ascend_icon, "setColorFilter", colors.onAccent)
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
            colors.paint(views, R.id.ascend_icon, "setColorFilter", colors.accent)
            val texts = listOf(
                views.write(R.id.ascend_name, title, 16f, colors.text, isBold = true, within = MESSAGE_WIDTH),
                views.write(R.id.ascend_details, hint, 13f, colors.muted, within = MESSAGE_WIDTH),
            )
            frame(
                tile(
                    Part(
                        views,
                        MESSAGE_WIDTH,
                        texts.sumOf { it.height } + 2 + if (hasIcon) 34 else 0,
                    ),
                ),
            )
        } + line(title)
    }

    /** For the smallest sizes, where nothing else fits. */
    private fun line(value: String): Choice {
        val views = views(R.layout.ascend_widget_line)
        views.write(R.id.ascend_name, value, size, colors.text, isBold = true)
        return frame(tile(Part(views, 40f, 16f), side = 10, top = 2))
    }

    private companion object {
        /** How many arrangements can be larger than a shape. */
        const val FULL_TILES = 4

        /** The badge with its margin, as in its layouts. */
        const val BADGE = 50

        /** Between two and three rows of a launcher, in dp. */
        const val LIST_HEIGHT = 260f
        const val MESSAGE_WIDTH = 96f
        const val USUAL_SIZE = 16f

        /** Names beside each other are 4 smaller than this, and still read. */
        const val LEAST_SIZE = 14f

        /** Android accepts no more in one RemoteViews. */
        const val MOST_CHOICES = 16
    }
}
