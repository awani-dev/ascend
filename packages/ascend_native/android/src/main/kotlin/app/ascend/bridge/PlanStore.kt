package app.ascend.bridge

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.io.IOException

/** A snoozed alarm waiting to ring again. */
data class Snooze(val alarm: NativeAlarm, val atMs: Long, val count: Int)

/** With the colours of this time of day, if the day sets them. */
internal fun NativePlan.inColorsOfNow(): NativePlan {
    val next = PlanNow(this).next?.prayerId
    val now = style.dayColors.firstOrNull { it.untilPrayerId == next } ?: return this
    return copy(
        style = style.copy(
            color = now.color,
            accentLight = now.accentLight,
            accentDark = now.accentDark,
            widgetInLight = now.widgetInLight,
            widgetInDark = now.widgetInDark,
        ),
    )
}

/**
 * The last plan Dart produced, kept on disk so that boot, clock changes and
 * alarm callbacks can work without starting a Flutter engine.
 */
class PlanStore(context: Context) {
    private val planFile = BootStorage.planFile(context)
    private val prefs = BootStorage.preferences(context)

    fun save(plan: NativePlan) = synchronized(lock) {
        val stream = planFile.startWrite()
        try {
            stream.write(encode(plan).toString().toByteArray())
            planFile.finishWrite(stream)
        } catch (error: IOException) {
            planFile.failWrite(stream)
            throw error
        }
    }

    /** The plan in the colours of this moment, so not one to save again. */
    fun load(): NativePlan? = synchronized(lock) {
        if (!planFile.baseFile.exists()) return null
        runCatching { decode(JSONObject(String(planFile.readFully()))) }.getOrNull()
            ?.inColorsOfNow()
    }

    var callbackHandle: Long
        get() = prefs.getLong("callback", 0L)
        set(value) = prefs.edit().putLong("callback", value).apply()

    var registeredUris: Set<String>
        get() = prefs.getStringSet("registered", emptySet()).orEmpty().toSet()
        set(value) = prefs.edit().putStringSet("registered", value).apply()

    /** Which start of the phone the triggers were last registered in. */
    var bootCount: Int
        get() = prefs.getInt("bootCount", 0)
        set(value) = prefs.edit().putInt("bootCount", value).apply()

    /** What the pictures in the widget picker were last drawn from. */
    var previewLook: String?
        get() = prefs.getString("previewLook", null)
        set(value) = prefs.edit().putString("previewLook", value).apply()

    /** Kept apart from the plan, which never knows about it. */
    var testAlarm: NativeAlarm?
        get() = prefs.getString("testAlarm", null)?.let { decodeAlarm(JSONObject(it)) }
        set(value) = prefs.edit().putString("testAlarm", value?.let { encodeAlarm(it).toString() }).apply()

    /** In one step, as the app and a ringing alarm may both change them. */
    fun editSnoozes(edit: (List<Snooze>) -> List<Snooze>) = synchronized(lock) {
        snoozes = edit(snoozes)
    }

    var snoozes: List<Snooze>
        get() {
            val array = JSONArray(prefs.getString("snoozes", "[]"))
            return array.objects().map {
                Snooze(decodeAlarm(it.getJSONObject("alarm")), it.getLong("at"), it.getInt("count"))
            }
        }
        set(value) {
            val array = JSONArray()
            value.forEach {
                array.put(
                    JSONObject()
                        .put("alarm", encodeAlarm(it.alarm))
                        .put("at", it.atMs)
                        .put("count", it.count),
                )
            }
            prefs.edit().putString("snoozes", array.toString()).apply()
        }

    companion object {
        private val lock = Any()

        fun encodeAlarm(a: NativeAlarm): JSONObject = JSONObject()
            .put("id", a.id).put("at", a.atMs).put("title", a.title).put("body", a.body)
            .put("sound", a.soundId).putOpt("path", a.customSoundPath)
            .put("vibrate", a.vibrate).put("ramp", a.rampSeconds)
            .put("volume", a.volume)
            .put("snooze", a.snoozeMinutes).put("maxSnoozes", a.maxSnoozes)
            .put("challenge", a.challenge.name)
            .put("label", a.label)
            .putOpt(
                "moment",
                a.moment?.let {
                    JSONObject().put("at", it.atMs).put("text", it.text).put("until", it.untilText)
                },
            )

        fun decodeAlarm(o: JSONObject) = NativeAlarm(
            id = o.getString("id"),
            atMs = o.getLong("at"),
            title = o.getString("title"),
            body = o.getString("body"),
            soundId = o.getString("sound"),
            customSoundPath = o.stringOrNull("path"),
            vibrate = o.getBoolean("vibrate"),
            rampSeconds = o.getLong("ramp"),
            // Missing in plans stored before an update.
            volume = o.optLong("volume", 100),
            snoozeMinutes = o.getLong("snooze"),
            maxSnoozes = o.getLong("maxSnoozes"),
            challenge = NativeChallenge.valueOf(o.getString("challenge")),
            // Both are missing in plans stored before an update.
            label = o.optString("label"),
            moment = o.optJSONObject("moment")?.let {
                NativeMoment(
                    atMs = it.getLong("at"),
                    text = it.getString("text"),
                    untilText = it.getString("until"),
                )
            },
        )

        fun encodeReminder(r: NativeReminder): JSONObject = JSONObject()
            .put("id", r.id).put("at", r.atMs).put("title", r.title).put("body", r.body)
            .put("delivery", r.delivery.name).put("sound", r.soundId)
            .put("vibration", r.vibration.name)
            .put("volume", r.volume)
            .putOpt("path", r.customSoundPath)
            .putOpt("target", r.targetMs)
            .putOpt("page", r.page)

        fun decodeReminder(o: JSONObject) = NativeReminder(
            id = o.getString("id"),
            atMs = o.getLong("at"),
            title = o.getString("title"),
            body = o.getString("body"),
            delivery = NativeDelivery.valueOf(o.getString("delivery")),
            // Missing in plans stored before an update.
            vibration = NativeVibration.entries
                .firstOrNull { it.name == o.optString("vibration") } ?: NativeVibration.NORMAL,
            soundId = o.getString("sound"),
            volume = o.optLong("volume", 100),
            customSoundPath = o.stringOrNull("path"),
            targetMs = if (o.has("target")) o.getLong("target") else null,
            page = o.stringOrNull("page"),
        )

        private fun encode(p: NativePlan): JSONObject = JSONObject()
            .put("reminders", p.reminders.toJson(::encodeReminder))
            .put("alarms", p.alarms.toJson(::encodeAlarm))
            .put(
                "timeline",
                p.timeline.toJson {
                    JSONObject().put("id", it.prayerId).put("name", it.name)
                        .put("time", it.timeText).put("at", it.atMs).put("day", it.day)
                        .put("moon", it.moonCycle)
                },
            )
            .put(
                "fasts",
                p.fasts.toJson { JSONObject().put("start", it.startMs).put("end", it.endMs) },
            )
            .put(
                "silences",
                p.silences.toJson { JSONObject().put("start", it.startMs).put("end", it.endMs) },
            )
            .put("silenceAlarmsOnly", p.silenceAlarmsOnly)
            .put("hijri", p.hijri.toJson { JSONObject().put("from", it.fromMs).put("text", it.text) })
            .put("strings", encodeStrings(p.strings))
            .put("place", p.placeName)
            .put("persistent", p.persistentEnabled)
            .put("expanded", p.persistentExpanded)
            .put("lockScreen", p.persistentOnLockScreen)
            .put("rtl", p.rightToLeft)
            .put("style", encodeStyle(p.style))

        private fun decode(o: JSONObject) = NativePlan(
            reminders = o.getJSONArray("reminders").objects().map(::decodeReminder),
            alarms = o.getJSONArray("alarms").objects().map(::decodeAlarm),
            timeline = o.getJSONArray("timeline").objects().map {
                NativeTimelineEntry(
                    prayerId = it.getString("id"),
                    name = it.getString("name"),
                    timeText = it.getString("time"),
                    atMs = it.getLong("at"),
                    day = it.getString("day"),
                    moonCycle = it.optDouble("moon", 0.0),
                )
            },
            // Missing in plans stored before an update.
            silences = o.optJSONArray("silences")?.objects().orEmpty().map {
                NativeSilence(startMs = it.getLong("start"), endMs = it.getLong("end"))
            },
            fasts = o.optJSONArray("fasts")?.objects().orEmpty().map {
                NativeFast(startMs = it.getLong("start"), endMs = it.getLong("end"))
            },
            silenceAlarmsOnly = o.optBoolean("silenceAlarmsOnly", false),
            hijri = o.getJSONArray("hijri").objects().map {
                NativeHijriLabel(fromMs = it.getLong("from"), text = it.getString("text"))
            },
            strings = decodeStrings(o.getJSONObject("strings")),
            placeName = o.getString("place"),
            persistentEnabled = o.getBoolean("persistent"),
            persistentExpanded = o.getBoolean("expanded"),
            persistentOnLockScreen = o.getBoolean("lockScreen"),
            rightToLeft = o.getBoolean("rtl"),
            // Plans saved before styles existed must stay readable after an update.
            style = decodeStyle(o.optJSONObject("style") ?: JSONObject()),
        )

        private fun encodeStyle(s: NativeStyle) = JSONObject()
            .putOpt("color", s.color).put("colorWallpaper", s.colorFromWallpaper)
            .put("countdown", s.showCountdown).put("fasting", s.showFasting)
            .put("moon", s.showMoon).put("icon", s.icon.name).put("southern", s.isSouthern)
            .put("accentLight", s.accentLight).put("accentDark", s.accentDark)
            .put("hijri", s.showHijri).put("place", s.showPlace).put("sunrise", s.showSunrise)
            .put("wTheme", s.widgetTheme.name).put("wWallpaper", s.usesWallpaper)
            .put("wLight", encodePalette(s.widgetInLight))
            .put("wDark", encodePalette(s.widgetInDark))
            .put("wOpacity", s.widgetOpacity).put("wSize", s.widgetTextSize)
            .put("wCountdown", s.widgetShowCountdown).put("wHijri", s.widgetShowHijri)
            .put("wPlace", s.widgetShowPlace).put("wPrayers", s.widgetShowPrayers)
            .put("rCountdown", s.reminderCountdown).put("rPopUp", s.reminderPopUp)
            .put("rLockScreen", s.reminderOnLockScreen).put("rMinutes", s.reminderMinutes)
            .put(
                "day",
                s.dayColors.toJson {
                    JSONObject().put("until", it.untilPrayerId).putOpt("color", it.color)
                        .put("accentLight", it.accentLight).put("accentDark", it.accentDark)
                        .put("wLight", encodePalette(it.widgetInLight))
                        .put("wDark", encodePalette(it.widgetInDark))
                },
            )

        private fun decodeStyle(o: JSONObject) = NativeStyle(
            color = if (o.has("color")) o.getLong("color") else null,
            colorFromWallpaper = o.optBoolean("colorWallpaper", false),
            usesWallpaper = o.optBoolean("wWallpaper", false),
            showCountdown = o.optBoolean("countdown", true),
            showFasting = o.optBoolean("fasting", true),
            showMoon = o.optBoolean("moon", true),
            icon = NativeNotificationIcon.entries
                .firstOrNull { it.name == o.optString("icon") } ?: NativeNotificationIcon.APP,
            isSouthern = o.optBoolean("southern", false),
            accentLight = o.optLong("accentLight", 0xFF8F4E00),
            accentDark = o.optLong("accentDark", 0xFFFFC56B),
            showHijri = o.optBoolean("hijri", true),
            showPlace = o.optBoolean("place", true),
            showSunrise = o.optBoolean("sunrise", true),
            widgetTheme = NativeWidgetTheme.entries
                .firstOrNull { it.name == o.optString("wTheme") } ?: NativeWidgetTheme.DARK,
            widgetInLight = decodePalette(o.optJSONObject("wLight") ?: JSONObject()),
            widgetInDark = decodePalette(o.optJSONObject("wDark") ?: JSONObject()),
            widgetOpacity = o.optLong("wOpacity", 95),
            widgetTextSize = o.optLong("wSize", 16),
            widgetShowCountdown = o.optBoolean("wCountdown", true),
            widgetShowHijri = o.optBoolean("wHijri", true),
            widgetShowPlace = o.optBoolean("wPlace", true),
            widgetShowPrayers = o.optBoolean("wPrayers", false),
            reminderCountdown = o.optBoolean("rCountdown", true),
            reminderPopUp = o.optBoolean("rPopUp", true),
            reminderOnLockScreen = o.optBoolean("rLockScreen", true),
            reminderMinutes = o.optLong("rMinutes", 0),
            dayColors = o.optJSONArray("day")?.objects().orEmpty().map {
                NativeDayColors(
                    untilPrayerId = it.getString("until"),
                    color = if (it.has("color")) it.getLong("color") else null,
                    accentLight = it.getLong("accentLight"),
                    accentDark = it.getLong("accentDark"),
                    widgetInLight = decodePalette(it.getJSONObject("wLight")),
                    widgetInDark = decodePalette(it.getJSONObject("wDark")),
                )
            },
        )

        private fun encodePalette(p: NativePalette) = JSONObject()
            .put("background", p.background).put("text", p.text)
            .put("accent", p.accent).put("muted", p.muted)

        private fun decodePalette(o: JSONObject) = NativePalette(
            background = o.optLong("background", 0xFF0B0F0E),
            text = o.optLong("text", 0xFFFFFFFF),
            accent = o.optLong("accent", 0xFF9FD8C8),
            muted = o.optLong("muted", 0xFFB8C4BF),
        )

        private fun encodeStrings(s: NativeStrings) = JSONObject()
            .put("next", s.next).put("snooze", s.snooze).put("dismiss", s.dismiss)
            .put("stop", s.stop).put("shake", s.shake).put("solve", s.solve)
            .put("wrong", s.wrongAnswer)
            .put("missed", s.missedAlarm).put("city", s.chooseCity)
            .put("update", s.needsUpdate).put("tap", s.tapToOpen)
            .put("chReminders", s.channelReminders).put("chSilent", s.channelSilent)
            .put("chAdhan", s.channelAdhan).put("chAlarms", s.channelAlarms)
            .put("chPersistent", s.channelPersistent).put("iftar", s.iftar)

        private fun decodeStrings(o: JSONObject) = NativeStrings(
            next = o.getString("next"),
            snooze = o.getString("snooze"),
            dismiss = o.getString("dismiss"),
            stop = o.getString("stop"),
            shake = o.getString("shake"),
            solve = o.getString("solve"),
            missedAlarm = o.getString("missed"),
            // Missing in plans stored before an update.
            wrongAnswer = o.optString("wrong", "Not right. Try again."),
            chooseCity = o.optString("city", "Choose your city"),
            needsUpdate = o.optString("update", "Times need an update"),
            tapToOpen = o.optString("tap", "Tap to open Ascend"),
            channelReminders = o.getString("chReminders"),
            channelSilent = o.getString("chSilent"),
            channelAdhan = o.getString("chAdhan"),
            channelAlarms = o.getString("chAlarms"),
            channelPersistent = o.getString("chPersistent"),
            iftar = o.optString("iftar", "Iftar"),
        )

        private fun <T> List<T>.toJson(encode: (T) -> JSONObject) =
            JSONArray().also { array -> forEach { array.put(encode(it)) } }

        private fun JSONArray.objects(): List<JSONObject> = List(length()) { getJSONObject(it) }

        private fun JSONObject.stringOrNull(key: String): String? =
            if (isNull(key)) null else getString(key)
    }
}
