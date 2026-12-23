package app.ascend.bridge

import android.app.Service
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Color
import android.os.Build
import android.os.IBinder
import android.os.SystemClock
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat

/** Everything that displays the next prayer outside the app. */
object Surfaces {
    fun refresh(context: Context) {
        PersistentService.sync(context)
        PrayerWidgetProvider.updateAll(context)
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

/** Draws the home screen widget from the stored plan. */
class PrayerViews(private val context: Context, private val plan: NativePlan) {
    private val now = PlanNow(plan)
    private val next = now.next
    private val style = plan.style

    fun widget(): RemoteViews = header(R.layout.ascend_widget).apply {
        val palette = palette()
        setInt(R.id.ascend_background, "setColorFilter", palette.background)
        setInt(R.id.ascend_background, "setImageAlpha", (style.widgetOpacity * 255 / 100).toInt())
        setTextColor(R.id.ascend_name, palette.text)
        setTextColor(R.id.ascend_countdown, palette.text)
        setTextColor(R.id.ascend_time, palette.accent)
        setTextColor(R.id.ascend_hijri, palette.muted)
        setTextColor(R.id.ascend_place, palette.muted)
        val size = style.widgetTextSize
        textSize(R.id.ascend_name, size)
        textSize(R.id.ascend_countdown, size)
        textSize(R.id.ascend_time, size + 10)
        textSize(R.id.ascend_hijri, size - 3)
        textSize(R.id.ascend_place, size - 3)
        setTextViewText(R.id.ascend_place, plan.placeName)
        show(R.id.ascend_countdown, style.widgetShowCountdown && next != null)
        show(R.id.ascend_hijri, style.widgetShowHijri)
        show(R.id.ascend_place, style.widgetShowPlace)
        show(R.id.ascend_prayers, style.widgetShowPrayers && next != null)
        removeAllViews(R.id.ascend_prayers)
        if (style.widgetShowPrayers) {
            now.coming { it.prayerId != "sunrise" }.forEach { entry ->
                val cell = RemoteViews(context.packageName, R.layout.ascend_widget_prayer)
                cell.setTextViewText(R.id.ascend_row_name, entry.name)
                cell.setTextViewText(R.id.ascend_row_time, entry.timeText)
                cell.textSize(R.id.ascend_row_name, size - 5)
                cell.textSize(R.id.ascend_row_time, size - 3)
                val isNext = entry === next
                cell.setTextColor(R.id.ascend_row_name, if (isNext) palette.accent else palette.muted)
                cell.setTextColor(R.id.ascend_row_time, if (isNext) palette.accent else palette.text)
                addView(R.id.ascend_prayers, cell)
            }
        }
        setOnClickPendingIntent(R.id.ascend_root, TriggerScheduler.openAppIntent(context))
    }

    private class Palette(val background: Int, val text: Int, val accent: Int, val muted: Int)

    private fun palette(): Palette {
        val text = style.widgetText.toInt()
        val chosen = Palette(
            style.widgetBackground.toInt(),
            text,
            style.widgetAccent.toInt(),
            style.widgetMuted.toInt(),
        )
        if (!style.usesWallpaper || Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return chosen
        return when (style.widgetTheme) {
            NativeWidgetTheme.DARK -> Palette(
                chosen.background,
                text,
                context.getColor(android.R.color.system_accent1_200),
                chosen.muted,
            )
            NativeWidgetTheme.LIGHT -> Palette(
                chosen.background,
                text,
                context.getColor(android.R.color.system_accent1_600),
                chosen.muted,
            )
            NativeWidgetTheme.ACCENT -> Palette(
                context.getColor(android.R.color.system_accent1_700),
                text,
                context.getColor(android.R.color.system_accent1_100),
                context.getColor(android.R.color.system_accent1_100),
            )
        }
    }

    private fun header(layout: Int) = RemoteViews(context.packageName, layout).apply {
        setInt(
            R.id.ascend_root,
            "setLayoutDirection",
            if (plan.rightToLeft) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR,
        )
        setTextViewText(R.id.ascend_hijri, now.hijri)
        val upcoming = next
        if (upcoming == null) {
            setTextViewText(R.id.ascend_name, plan.strings.openApp)
            setTextViewText(R.id.ascend_time, "")
            setViewVisibility(R.id.ascend_countdown, View.GONE)
        } else {
            setTextViewText(R.id.ascend_name, "${plan.strings.next} ${upcoming.name}")
            setTextViewText(R.id.ascend_time, upcoming.timeText)
            setViewVisibility(R.id.ascend_countdown, View.VISIBLE)
            setChronometerCountDown(R.id.ascend_countdown, true)
            setChronometer(
                R.id.ascend_countdown,
                SystemClock.elapsedRealtime() + (upcoming.atMs - now.atMs),
                null,
                true,
            )
        }
    }
}

internal fun RemoteViews.textSize(view: Int, sp: Long) =
    setTextViewTextSize(view, TypedValue.COMPLEX_UNIT_SP, sp.toFloat())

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
        .setSmallIcon(R.drawable.ascend_ic_notification)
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

class PrayerWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        updateAll(context)
    }

    companion object {
        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context) ?: return
            val component = ComponentName(context, PrayerWidgetProvider::class.java)
            if (manager.getAppWidgetIds(component).isEmpty()) return
            val views = PlanStore(context).load()?.let { PrayerViews(context, it).widget() }
                ?: RemoteViews(context.packageName, R.layout.ascend_widget).apply {
                    setViewVisibility(R.id.ascend_countdown, View.GONE)
                    setTextColor(R.id.ascend_name, Color.WHITE)
                    setTextViewText(R.id.ascend_name, "Ascend")
                    setOnClickPendingIntent(
                        R.id.ascend_root,
                        TriggerScheduler.openAppIntent(context),
                    )
                }
            manager.updateAppWidget(component, views)
        }
    }
}
