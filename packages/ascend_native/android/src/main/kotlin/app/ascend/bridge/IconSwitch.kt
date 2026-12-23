package app.ascend.bridge

import android.app.Activity
import android.app.Application
import android.os.Bundle

/**
 * Changes the app icon once [activity] is out of sight. Android closes an app
 * whose icon changes, which must not happen while the user is choosing one.
 */
class IconSwitch(private val activity: Activity, var icon: String) :
    Application.ActivityLifecycleCallbacks {
    init {
        activity.application.registerActivityLifecycleCallbacks(this)
    }

    override fun onActivityStopped(activity: Activity) {
        if (activity !== this.activity || activity.isChangingConfigurations) return
        AppIcons(activity).current = icon
        Surfaces.refresh(activity.applicationContext)
    }

    override fun onActivityDestroyed(activity: Activity) {
        if (activity === this.activity) {
            activity.application.unregisterActivityLifecycleCallbacks(this)
        }
    }

    override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) = Unit
    override fun onActivityStarted(activity: Activity) = Unit
    override fun onActivityResumed(activity: Activity) = Unit
    override fun onActivityPaused(activity: Activity) = Unit
    override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) = Unit
}
