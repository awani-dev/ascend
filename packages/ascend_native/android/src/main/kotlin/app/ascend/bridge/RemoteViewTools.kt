package app.ascend.bridge

import android.content.Context
import android.content.res.Configuration
import android.os.Build
import android.view.View
import android.widget.RemoteViews

/** A colour in light and in dark mode. */
internal class Ink(val light: Int, val dark: Int)

internal fun RemoteViews.show(view: Int, visible: Boolean) =
    setViewVisibility(view, if (visible) View.VISIBLE else View.GONE)

/** Lays out [view] in the direction in which the user of [plan] reads. */
internal fun RemoteViews.setDirection(view: Int, plan: NativePlan?) = setInt(
    view,
    "setLayoutDirection",
    if (plan?.rightToLeft == true) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR,
)

/** Gives [ink] to the [method] of [view]. */
internal fun RemoteViews.paint(context: Context, view: Int, method: String, ink: Ink) {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
        // Follows the phone when its theme changes later.
        setColorInt(view, method, ink.light, ink.dark)
    } else {
        setInt(view, method, if (context.isNight) ink.dark else ink.light)
    }
}

private val Context.isNight
    get() = resources.configuration.uiMode and
        Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES
