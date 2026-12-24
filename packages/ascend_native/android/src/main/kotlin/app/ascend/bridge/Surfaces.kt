package app.ascend.bridge

import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.view.View
import android.widget.RemoteViews
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat

/** Everything that displays the next prayer outside the app. */
object Surfaces {
    fun refresh(context: Context) {
        // Until then neither can be shown. Unlocking the phone brings them back.
        if (!BootStorage.isUnlocked(context)) return
        PersistentService.sync(context)
        Widgets.refresh(context)
    }
}

/** Where the stored plan stands at this moment. */
class PlanNow(private val plan: NativePlan) {
    val atMs = System.currentTimeMillis()
    val next: NativeTimelineEntry? = plan.timeline.firstOrNull { it.atMs > atMs }
    val hijri = plan.hijri.lastOrNull { it.fromMs <= atMs }?.text.orEmpty()
    val moonCycle = plan.timeline.lastOrNull { it.atMs <= atMs }?.moonCycle

    /** The Maghrib at which the current fast ends, or null outside a fast. */
    val iftar = plan.fasts.firstOrNull { atMs in it.startMs until it.endMs }?.let { fast ->
        plan.timeline.firstOrNull { it.atMs == fast.endMs }
    }

    /** The prayers of the day that the next one belongs to. */
    fun coming(wanted: (NativeTimelineEntry) -> Boolean) =
        plan.timeline.filter { it.day == next?.day && wanted(it) }
}

/** The icon of a time of day. */
internal fun momentIcon(prayerId: String) = when (prayerId) {
    "fajr" -> R.drawable.ascend_time_fajr
    "sunrise" -> R.drawable.ascend_time_sunrise
    "dhuhr" -> R.drawable.ascend_time_dhuhr
    "asr" -> R.drawable.ascend_time_asr
    "maghrib" -> R.drawable.ascend_time_maghrib
    else -> R.drawable.ascend_time_isha
}

internal fun RemoteViews.show(view: Int, visible: Boolean) =
    setViewVisibility(view, if (visible) View.VISIBLE else View.GONE)

/**
 * Keeps the ongoing notification alive. Type `specialUse`: no standard type
 * covers a user-enabled status countdown, and it may start at boot.
 */
class PersistentService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val notification = PlanStore(this).load()
            ?.let { Notifications(this).persistent(it) }
        if (notification == null) {
            // startForegroundService() requires startForeground() before stopping.
            ServiceCompat.startForeground(this, Notifications.PERSISTENT_ID, placeholder(), type())
            ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
            stopSelf()
            return START_NOT_STICKY
        }
        ServiceCompat.startForeground(this, Notifications.PERSISTENT_ID, notification, type())
        return START_STICKY
    }

    private fun placeholder() = androidx.core.app.NotificationCompat
        .Builder(this, "persistent_v1")
        .setSmallIcon(R.drawable.ascend_ic_symbol_dome)
        .build()

    private fun type() = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
        ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
    } else {
        0
    }

    companion object {
        fun sync(context: Context) {
            val intent = Intent(context, PersistentService::class.java)
            val notifications = Notifications(context)
            val plan = PlanStore(context).load()
            val notification = plan
                ?.takeIf { it.persistentEnabled && notifications.allowed }
                ?.let(notifications::persistent)
            if (notification == null) {
                context.stopService(intent)
                notifications.cancel(Notifications.PERSISTENT_ID)
                return
            }
            // Posting first keeps the content right even when Android refuses
            // to start a foreground service from the background.
            notifications.post(Notifications.PERSISTENT_ID, notification)
            try {
                ContextCompat.startForegroundService(context, intent)
            } catch (_: IllegalStateException) {
                // ForegroundServiceStartNotAllowedException on Android 12+.
            }
        }
    }
}
