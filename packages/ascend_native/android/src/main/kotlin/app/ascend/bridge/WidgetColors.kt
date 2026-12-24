package app.ascend.bridge

import android.content.Context
import android.content.res.Configuration
import android.os.Build
import android.widget.RemoteViews

/** A colour in light and in dark mode. */
internal class Ink(val light: Int, val dark: Int)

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
            wall(light) ?: inLight ?: part(DEFAULT).toInt(),
            wall(dark) ?: inDark ?: part(DEFAULT).toInt(),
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

    private val isNight = context.resources.configuration.uiMode and
        Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES

    /** Gives [ink] to the [method] of [view]. */
    fun paint(views: RemoteViews, view: Int, method: String, ink: Ink) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Follows the phone when its theme changes later.
            views.setColorInt(view, method, ink.light, ink.dark)
        } else {
            views.setInt(view, method, if (isNight) ink.dark else ink.light)
        }
    }
}

/** Before the app has sent its own colours. */
private val DEFAULT = NativePalette(
    background = 0xFF0B0F0E,
    text = 0xFFFFFFFF,
    accent = 0xFF9FD8C8,
    muted = 0xFFB8C4BF,
)
