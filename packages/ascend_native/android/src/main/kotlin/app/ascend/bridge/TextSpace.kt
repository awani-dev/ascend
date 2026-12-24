package app.ascend.bridge

import android.graphics.Paint
import android.graphics.Typeface
import android.os.Build
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint
import android.util.DisplayMetrics
import android.util.SizeF
import android.util.TypedValue
import kotlin.math.ceil

/** The space [value] takes in dp, on one line or wrapped [within] a width. */
internal fun spaceOf(
    value: String,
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
