package app.ascend.bridge

import android.content.Context
import android.os.Build
import android.widget.RemoteViews

/** The colours of the home screen widgets, for the theme chosen in [style]. */
internal class WidgetColors(private val context: Context, private val style: NativeStyle?) {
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
            wall(light) ?: inLight ?: part(DefaultColors.palette).toInt(),
            wall(dark) ?: inDark ?: part(DefaultColors.palette).toInt(),
        )
    }

    /** Which of the phone's own colours each theme takes, light and dark. */
    val background = when (style?.widgetTheme) {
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
    val text = ink(null, null) { it.text }
    val accent = when (style?.widgetTheme) {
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
    val muted = when (style?.widgetTheme) {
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

    /** Gives [ink] to the [method] of [view]. */
    fun paint(views: RemoteViews, view: Int, method: String, ink: Ink) =
        views.paint(context, view, method, ink)
}
