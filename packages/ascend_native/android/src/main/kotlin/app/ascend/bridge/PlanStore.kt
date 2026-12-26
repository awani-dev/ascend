package app.ascend.bridge

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.io.IOException

/** A snoozed alarm waiting to ring again. */
data class Snooze(val alarm: NativeAlarm, val atMs: Long, val count: Int)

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
            stream.write(PlanJson.encodePlan(plan).toString().toByteArray())
            planFile.finishWrite(stream)
        } catch (error: IOException) {
            planFile.failWrite(stream)
            throw error
        }
    }

    /** The plan in the colours of this moment, so not one to save again. */
    fun load(): NativePlan? = synchronized(lock) {
        if (!planFile.baseFile.exists()) return null
        runCatching { PlanJson.decodePlan(JSONObject(String(planFile.readFully()))) }.getOrNull()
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
        get() = prefs.getString("testAlarm", null)?.let { PlanJson.decodeAlarm(JSONObject(it)) }
        set(value) = prefs.edit().putString("testAlarm", value?.let { PlanJson.encodeAlarm(it).toString() }).apply()

    /** In one step, as the app and a ringing alarm may both change them. */
    fun editSnoozes(edit: (List<Snooze>) -> List<Snooze>) = synchronized(lock) {
        snoozes = edit(snoozes)
    }

    var snoozes: List<Snooze>
        get() {
            val array = JSONArray(prefs.getString("snoozes", "[]"))
            return array.objects().map {
                Snooze(PlanJson.decodeAlarm(it.getJSONObject("alarm")), it.getLong("at"), it.getInt("count"))
            }
        }
        set(value) {
            val array = JSONArray()
            value.forEach {
                array.put(
                    JSONObject()
                        .put("alarm", PlanJson.encodeAlarm(it.alarm))
                        .put("at", it.atMs)
                        .put("count", it.count),
                )
            }
            prefs.edit().putString("snoozes", array.toString()).apply()
        }

    companion object {
        private val lock = Any()
    }
}
