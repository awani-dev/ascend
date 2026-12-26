package app.ascend.bridge

/**
 * Tells apart the pending intents that Android would take for the same one.
 * Alarms that are set already carry these, so a number must not change.
 */
internal object RequestCodes {
    const val TRIGGER = 0
    const val RING = 0
    const val OPEN_PAGE = 1
    const val ALARM_SCREEN = 2
    const val REPOST = 3
    const val OPEN_PRAYERS = 4
}
