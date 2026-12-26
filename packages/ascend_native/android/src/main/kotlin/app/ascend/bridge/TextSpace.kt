package app.ascend.bridge

import android.graphics.Paint
import android.graphics.Typeface
import android.os.Build
import android.text.Layout
import android.text.SpannableString
import android.text.Spanned
import android.text.StaticLayout
import android.text.TextPaint
import android.text.style.RelativeSizeSpan
import android.util.DisplayMetrics
import android.util.SizeF
import android.util.TypedValue
import kotlin.math.ceil

/** The hours and minutes in any digits, without AM or PM. */
private val CLOCK = Regex("""\p{Nd}+\P{Nd}\p{Nd}+""")

/** [time] without AM or PM. */
internal fun clockOf(time: String): String = CLOCK.find(time)?.value ?: time

/**
 * [time] with AM or PM in small letters, wherever the language puts it. For
 * the times of a whole day side by side, which have little room.
 */
internal fun withSmallMarker(time: String): CharSequence {
    val clock = CLOCK.find(time)?.range ?: return time
    val text = SpannableString(time)
    for ((from, to) in listOf(0 to clock.first, clock.last + 1 to time.length)) {
        if (from == to) continue
        text.setSpan(RelativeSizeSpan(0.7f), from, to, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
    }
    return text
}

/** The space [value] takes in dp, on one line or wrapped [within] a width. */
internal fun spaceOf(
    value: CharSequence,
    sp: Float,
    isBold: Boolean,
    within: Float?,
    metrics: DisplayMetrics,
): SizeF {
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
