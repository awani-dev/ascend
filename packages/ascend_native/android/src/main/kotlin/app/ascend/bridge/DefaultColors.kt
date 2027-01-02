package app.ascend.bridge

/** The colours before the app has sent its own. */
internal object DefaultColors {
    /** Of notifications. */
    const val ACCENT_LIGHT = 0xFF8F4E00
    const val ACCENT_DARK = 0xFFFFC56B

    /** Of widgets. */
    val palette = NativePalette(
        background = 0xFF0B0F0E,
        text = 0xFFFFFFFF,
        accent = 0xFF9FD8C8,
        muted = 0xFFB8C4BF,
        onAccent = 0xFF0B0F0E,
        container = 0xFF9FD8C8,
        onContainer = 0xFF0B0F0E,
    )
}
