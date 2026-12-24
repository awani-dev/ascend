package app.ascend.bridge

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.os.Bundle

/**
 * What the launcher opens to customize a widget, after a long press on it. It
 * shows nothing itself and leads to the widget page of the app.
 */
class WidgetSetupActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val id = intent.getIntExtra(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        )
        // Before Android 12 this opens as the widget is placed, and without
        // this answer the launcher would take the widget away again.
        setResult(RESULT_OK, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id))
        val provider = AppWidgetManager.getInstance(this)?.getAppWidgetInfo(id)?.provider
        val kind = WidgetKind.entries.firstOrNull { it.component(this) == provider } ?: WidgetKind.NEXT
        startActivity(Widgets.open(this, kind.settings).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        finish()
    }
}
