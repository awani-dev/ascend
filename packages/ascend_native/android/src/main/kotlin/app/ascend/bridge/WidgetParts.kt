package app.ascend.bridge

import android.content.Context
import android.os.SystemClock
import android.util.SizeF
import android.util.TypedValue
import android.widget.RemoteViews
import kotlin.math.hypot

/**
 * What the arrangements of a widget are made of: texts that know their size,
 * tiles, and the frame around them.
 */
internal abstract class WidgetParts(
    protected val context: Context,
    protected val plan: NativePlan?,
) {
    private val metrics = context.resources.displayMetrics
    protected val colors = WidgetColors(context, plan?.style)

    /** For the widget picker, where a running countdown would be wrong. */
    protected var isPreview = false

    /** An arrangement and the least space it needs, in dp. */
    protected class Choice(val size: SizeF, val views: RemoteViews)

    /** A piece of an arrangement and the space its texts take, in dp. */
    protected class Part(val views: RemoteViews, val width: Float, val height: Float)

    /**
     * Which corners of a tile are corners of the widget: [top], [bottom],
     * [start] and [end] say where no other tile follows.
     */
    protected fun corners(
        top: Boolean = true,
        bottom: Boolean = true,
        start: Boolean = true,
        end: Boolean = true,
    ): Int {
        val (left, right) = if (plan?.rightToLeft == true) end to start else start to end
        return when {
            left && right -> when {
                top && bottom -> R.drawable.ascend_widget_tile_all
                top -> R.drawable.ascend_widget_tile_top
                bottom -> R.drawable.ascend_widget_tile_bottom
                else -> R.drawable.ascend_widget_tile_inner
            }
            left -> if (top) R.drawable.ascend_widget_tile_left else R.drawable.ascend_widget_tile_bottom_left
            right -> if (top) R.drawable.ascend_widget_tile_right else R.drawable.ascend_widget_tile_bottom_right
            else -> R.drawable.ascend_widget_tile_inner
        }
    }

    /** Puts [part] on a ground of its own. */
    protected fun tile(
        part: Part,
        corners: Int = corners(),
        ink: Ink = colors.background,
        isFaint: Boolean = true,
        side: Int = SIDE,
        top: Int = TOP,
    ): Part {
        val views = views(R.layout.ascend_widget_tile)
        views.setImageViewResource(R.id.ascend_ground, corners)
        views.ground(R.id.ascend_ground, ink, isFaint)
        views.pad(R.id.ascend_inside, side.toFloat(), top.toFloat())
        views.fill(R.id.ascend_inside, listOf(part))
        return Part(views, part.width + 2 * side, part.height + 2 * top)
    }

    /** Colours [view]. [isFaint] lets the wallpaper through, as the user chose. */
    protected fun RemoteViews.ground(view: Int, ink: Ink, isFaint: Boolean) {
        colors.paint(this, view, "setColorFilter", ink)
        val opacity = if (isFaint) plan?.style?.widgetOpacity ?: 95 else 100
        setInt(view, "setImageAlpha", (opacity * 255 / 100).toInt())
    }

    /** How wide the big shape has to be for [lines] in its middle. */
    protected fun sideAround(lines: List<SizeF>): Float {
        var y = -lines.sumOf { it.height } / 2
        val reach = lines.maxOf { line ->
            val far = maxOf(-y, y + line.height)
            y += line.height
            hypot(line.width / 2, far)
        }
        return 2 * (reach + 2) / SHAPE_INSIDE
    }

    /** Puts [parts] below each other. */
    protected fun frame(vararg parts: Part): Choice {
        val views = views(R.layout.ascend_widget)
        views.setDirection(android.R.id.background, plan)
        views.fill(R.id.ascend_content, parts.toList())
        views.setOnClickPendingIntent(android.R.id.background, Widgets.openIntent(context))
        return Choice(
            SizeF(parts.maxOf { it.width }, parts.toList().sumOf { it.height } + GAP * (parts.size - 1)),
            views,
        )
    }

    protected fun views(layout: Int) = RemoteViews(context.packageName, layout)

    /**
     * Puts [parts] into [view], and only them. The launcher keeps the views of a
     * widget when it is refreshed or resized, because every arrangement has the
     * same frame, so what they held before has to go first.
     */
    protected fun RemoteViews.fill(view: Int, parts: List<Part>) {
        removeAllViews(view)
        parts.forEach { addView(view, it.views) }
    }

    /** The room inside [view], in dp. */
    protected fun RemoteViews.pad(view: Int, side: Float, top: Float) {
        fun px(dp: Float) = (dp * metrics.density).toInt()
        setViewPadding(view, px(side), px(top), px(side), px(top))
    }

    /** Shows [value], or nothing if it is empty, and returns the space it takes. */
    protected fun RemoteViews.write(
        view: Int,
        value: CharSequence,
        sp: Float,
        ink: Ink,
        isBold: Boolean = false,
        within: Float? = null,
    ): SizeF {
        show(view, value.isNotEmpty())
        if (value.isEmpty()) return SizeF(0f, 0f)
        setTextViewText(view, value)
        setTextViewTextSize(view, TypedValue.COMPLEX_UNIT_SP, sp)
        colors.paint(this, view, "setTextColor", ink)
        return spaceOf(value, sp, isBold, within, metrics)
    }

    /** The time left until [atMs]. */
    protected fun RemoteViews.countDown(
        view: Int,
        atMs: Long,
        sp: Float,
        ink: Ink,
    ): SizeF {
        if (plan?.style?.widgetShowCountdown == false) {
            show(view, false)
            return SizeF(0f, 0f)
        }
        val left = (atMs - System.currentTimeMillis()).coerceAtLeast(0) / 1000
        val longest = when {
            left >= 36_000 -> "00:00:00"
            left >= 3_600 -> "0:00:00"
            else -> "00:00"
        }
        val space = write(view, longest, sp, ink, isBold = true)
        if (isPreview) {
            val (hours, minutes) = left / 3600 to left / 60 % 60
            setTextViewText(view, "%d:%02d:%02d".format(hours, minutes, left % 60))
        } else {
            setChronometerCountDown(view, true)
            setChronometer(view, SystemClock.elapsedRealtime() + left * 1000, null, true)
        }
        return space
    }

    protected fun <T> Iterable<T>.sumOf(part: (T) -> Float): Float =
        fold(0f) { sum, item -> sum + part(item) }

    private companion object {
        /** The padding of a tile. */
        const val SIDE = 14
        const val TOP = 10

        /** How much of the big shape its notches leave, and a little less. */
        const val SHAPE_INSIDE = 0.87f
    }
}

/** Between tiles in dp, as in `ascend_widget_gap`. */
internal const val GAP = 2f
