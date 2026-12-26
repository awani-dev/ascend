package app.ascend.bridge

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.appwidget.AppWidgetProviderInfo
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle

/** [settings] is the page of the app that customizes it. */
enum class WidgetKind(val provider: Class<out AppWidgetProvider>, val settings: Uri) {
    NEXT(PrayerWidgetProvider::class.java, Uri.parse("ascend://open/widget/next")),
    DAY(DayWidgetProvider::class.java, Uri.parse("ascend://open/widget/day")),
    ;

    fun component(context: Context) = ComponentName(context, provider)
}

/** The next prayer. Its name is part of every widget already placed. */
class PrayerWidgetProvider : WidgetProvider()

/** The prayers of the day. */
class DayWidgetProvider : WidgetProvider()

abstract class WidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) =
        Widgets.refresh(context)

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) {
        // Since Android 12 the launcher changes the arrangement by itself.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) Widgets.refresh(context)
    }
}

/** Places the home screen widgets and keeps them up to date. */
object Widgets {
    fun refresh(context: Context) {
        val manager = AppWidgetManager.getInstance(context) ?: return
        val placed = WidgetKind.entries.associateWith { manager.getAppWidgetIds(it.component(context)) }
        if (placed.values.all { it.isEmpty() }) return
        val views = WidgetViews(context, PlanStore(context).load())
        for ((kind, ids) in placed) {
            for (id in ids) {
                manager.updateAppWidget(id, views.widget(kind, manager.getAppWidgetOptions(id)))
            }
        }
    }

    /** Asks the launcher to place [kind]. False if it cannot. */
    fun pin(context: Context, kind: WidgetKind): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        val manager = AppWidgetManager.getInstance(context) ?: return false
        if (!manager.isRequestPinAppWidgetSupported) return false
        val extras = Bundle()
        WidgetViews(context, PlanStore(context).load()).preview(kind)?.let {
            extras.putParcelable(AppWidgetManager.EXTRA_APPWIDGET_PREVIEW, it)
        }
        return manager.requestPinAppWidget(kind.component(context), extras, null)
    }

    /** Since Android 15 the widget picker can show the user's own times. */
    fun publishPreviews(context: Context, plan: NativePlan) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.VANILLA_ICE_CREAM) return
        val manager = AppWidgetManager.getInstance(context) ?: return
        val store = PlanStore(context)
        val views = WidgetViews(context, plan)
        val next = PlanNow(plan).next ?: return
        // Android accepts only a few of these an hour.
        val look = "${next.day}|${plan.placeName}|${plan.rightToLeft}|${next.name}|${plan.style}"
        if (store.previewLook == look) return
        val accepted = WidgetKind.entries.all { kind ->
            manager.setWidgetPreview(
                kind.component(context),
                AppWidgetProviderInfo.WIDGET_CATEGORY_HOME_SCREEN,
                views.preview(kind) ?: return,
            )
        }
        if (accepted) store.previewLook = look
    }

    /**
     * Opens a page of the app. The activity is named, because its links are
     * closed to intents that only name the app.
     */
    fun open(context: Context, page: Uri): Intent = Intent(Intent.ACTION_VIEW, page)
        .setComponent(AppIcons(context).launchIntent().component)

    /** Opens the prayers, whichever page the app was on. */
    fun openIntent(context: Context): PendingIntent = PendingIntent.getActivity(
        context,
        RequestCodes.OPEN_PRAYERS,
        open(context, Uri.parse("ascend://open/")),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
}
