package app.ascend.bridge

import android.content.Context
import android.content.SharedPreferences
import android.os.UserManager
import android.util.AtomicFile
import java.io.File
import java.io.IOException

/**
 * Files that can be read right after the phone starts. Everything else stays
 * locked until the user has unlocked it once, and an alarm cannot wait for
 * that. Nothing kept here may hold the user's coordinates.
 */
internal object BootStorage {
    private const val PREFERENCES = "ascend_native"
    private const val PLAN = "ascend_plan.json"
    private var hasMoved = false

    fun isUnlocked(context: Context): Boolean =
        context.getSystemService(UserManager::class.java).isUserUnlocked

    fun preferences(context: Context): SharedPreferences =
        open(context).getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)

    fun planFile(context: Context) = AtomicFile(File(open(context).filesDir, PLAN))

    @Synchronized
    private fun open(context: Context): Context {
        val storage = context.createDeviceProtectedStorageContext()
        if (!hasMoved && isUnlocked(context)) {
            move(context, storage)
            hasMoved = true
        }
        return storage
    }

    /** Earlier versions kept both files in the locked part. */
    private fun move(context: Context, storage: Context) {
        storage.moveSharedPreferencesFrom(context, PREFERENCES)
        val old = AtomicFile(File(context.filesDir, PLAN))
        if (!old.baseFile.exists()) return
        val new = AtomicFile(File(storage.filesDir, PLAN))
        try {
            if (!new.baseFile.exists()) {
                val plan = old.readFully()
                val stream = new.startWrite()
                try {
                    stream.write(plan)
                    new.finishWrite(stream)
                } catch (error: IOException) {
                    new.failWrite(stream)
                    throw error
                }
            }
            old.delete()
        } catch (_: IOException) {
            // The old file stays. The app writes a new plan when it opens.
        }
    }
}
