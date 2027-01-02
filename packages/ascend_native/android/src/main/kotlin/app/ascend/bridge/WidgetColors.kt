package app.ascend.bridge

import android.content.Context
import android.os.Build
import android.widget.RemoteViews

/** The colours of the home screen widgets, for the theme chosen in [style]. */
internal class WidgetColors(private val context: Context, private val style: NativeStyle?) {
    /** Which of the phone's own colours a theme takes, or null for the app's. */
    private class Shades(
        val accent: Int,
        val onAccent: Int,
        val container: Int,
        val onContainer: Int,
        val background: Int? = null,
        val muted: Int? = null,
    )

    private val hasWallpaper = style?.usesWallpaper == true &&
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.S

    /** In light and in dark mode, which only one theme tells apart. */
    private val shades = when (style?.widgetTheme) {
        NativeWidgetTheme.SYSTEM -> ON_PHONE_LIGHT to ON_PHONE_DARK
        NativeWidgetTheme.LIGHT -> ON_LIGHT to ON_LIGHT
        NativeWidgetTheme.ACCENT -> ON_ACCENT to ON_ACCENT
        else -> ON_DARK to ON_DARK
    }

    private fun ink(shade: (Shades) -> Int?, part: (NativePalette) -> Long): Ink {
        fun pick(shades: Shades, own: NativePalette?): Int =
            shade(shades)?.takeIf { hasWallpaper }?.let(context::getColor)
                ?: part(own ?: DefaultColors.palette).toInt()
        return Ink(pick(shades.first, style?.widgetInLight), pick(shades.second, style?.widgetInDark))
    }

    val background = ink({ it.background }) { it.background }
    val text = ink({ null }) { it.text }
    val muted = ink({ it.muted }) { it.muted }
    val accent = ink({ it.accent }) { it.accent }
    val onAccent = ink({ it.onAccent }) { it.onAccent }
    val container = ink({ it.container }) { it.container }
    val onContainer = ink({ it.onContainer }) { it.onContainer }

    /** Gives [ink] to the [method] of [view]. */
    fun paint(views: RemoteViews, view: Int, method: String, ink: Ink) =
        views.paint(context, view, method, ink)

    private companion object {
        val ON_LIGHT = Shades(
            accent = android.R.color.system_accent1_600,
            onAccent = android.R.color.system_accent1_0,
            container = android.R.color.system_accent1_100,
            onContainer = android.R.color.system_accent1_900,
        )
        val ON_DARK = Shades(
            accent = android.R.color.system_accent1_200,
            onAccent = android.R.color.system_accent1_800,
            container = android.R.color.system_accent1_700,
            onContainer = android.R.color.system_accent1_100,
        )
        val ON_PHONE_LIGHT = with(ON_LIGHT) {
            Shades(
                accent, onAccent, container, onContainer,
                background = android.R.color.system_neutral1_50,
                muted = android.R.color.system_neutral2_700,
            )
        }
        val ON_PHONE_DARK = with(ON_DARK) {
            Shades(
                accent, onAccent, container, onContainer,
                background = android.R.color.system_neutral1_900,
                muted = android.R.color.system_neutral2_200,
            )
        }

        /** The background is the container already. */
        val ON_ACCENT = Shades(
            accent = android.R.color.system_accent1_100,
            onAccent = android.R.color.system_accent1_700,
            container = android.R.color.system_accent1_200,
            onContainer = android.R.color.system_accent1_800,
            background = android.R.color.system_accent1_700,
            muted = android.R.color.system_accent1_100,
        )
    }
}
