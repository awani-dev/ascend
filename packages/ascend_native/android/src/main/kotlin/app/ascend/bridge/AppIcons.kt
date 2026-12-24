package app.ascend.bridge

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ActivityInfo
import android.content.pm.PackageManager

/**
 * The icons to choose from. Each is an alias of the app's activity whose
 * metadata names it. One is enabled at a time, which the system remembers.
 */
class AppIcons(private val context: Context) {
    private val manager = context.packageManager

    private val aliases: Map<String, ActivityInfo> by lazy {
        manager.getPackageInfo(
            context.packageName,
            PackageManager.GET_ACTIVITIES or PackageManager.GET_META_DATA or
                PackageManager.MATCH_DISABLED_COMPONENTS or
                // Without these, the activities are left out until the phone is unlocked.
                PackageManager.MATCH_DIRECT_BOOT_AWARE or
                PackageManager.MATCH_DIRECT_BOOT_UNAWARE,
        ).activities.orEmpty()
            .mapNotNull { info -> info.metaData?.getString(NAME)?.let { it to info } }
            .toMap()
    }

    /** The name of the icon in use. */
    var current: String?
        get() = aliases.entries.firstOrNull { isEnabled(it.value) }?.key
        set(name) {
            val chosen = aliases[name] ?: return
            // The new one first, so that the app never lacks an icon.
            if (!isEnabled(chosen)) enable(chosen, true)
            aliases.values.filter { it !== chosen && isEnabled(it) }.forEach { enable(it, false) }
        }

    private fun isEnabled(alias: ActivityInfo) =
        when (manager.getComponentEnabledSetting(alias.component)) {
            PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> alias.enabled
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
            else -> false
        }

    private fun enable(alias: ActivityInfo, isEnabled: Boolean) = manager.setComponentEnabledSetting(
        alias.component,
        if (isEnabled) {
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED
        } else {
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED
        },
        PackageManager.DONT_KILL_APP,
    )

    /**
     * Brings back the default if an update took away the icon in use, as the
     * app could no longer be opened.
     */
    fun repair() {
        if (current == null) current = aliases.entries.firstOrNull { it.value.enabled }?.key
    }

    /** The shape of the icon in use, in one colour. */
    val symbol: Int
        get() = when (current?.substringBefore('_')) {
            "crescent" -> R.drawable.ascend_ic_symbol_crescent
            "gateway" -> R.drawable.ascend_ic_symbol_gateway
            "star" -> R.drawable.ascend_ic_symbol_star
            else -> R.drawable.ascend_ic_symbol_dome
        }

    /**
     * Opens the app as its icon does, but names the activity itself: an intent
     * to an alias would stop working when the user picks another icon.
     */
    fun launchIntent(): Intent {
        val launch = manager.getLaunchIntentForPackage(context.packageName)
            ?: Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val activity = aliases.values.firstOrNull()?.targetActivity ?: return launch
        return launch.setClassName(context.packageName, activity)
    }

    private val ActivityInfo.component get() = ComponentName(packageName, name)

    private companion object {
        const val NAME = "app.ascend.icon"
    }
}
