package app.ascend.bridge

import android.Manifest
import android.app.Activity
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.hardware.GeomagneticField
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.Vibrator
import android.text.format.DateFormat
import android.view.WindowManager
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.PluginRegistry
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/** Entry point. Registered in the UI engine and in background engines alike. */
class AscendNativePlugin :
    FlutterPlugin,
    ActivityAware,
    AscendHostApi,
    PluginRegistry.RequestPermissionsResultListener {
    private lateinit var context: Context
    private lateinit var messenger: BinaryMessenger
    private var binding: ActivityPluginBinding? = null
    private var permissionCallback: ((Result<Boolean>) -> Unit)? = null
    private var preview: MediaPlayer? = null
    private var iconSwitch: IconSwitch? = null
    private val activity: Activity? get() = binding?.activity

    override fun onAttachedToEngine(flutter: FlutterPlugin.FlutterPluginBinding) {
        context = flutter.applicationContext
        messenger = flutter.binaryMessenger
        AscendHostApi.setUp(flutter.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(flutter: FlutterPlugin.FlutterPluginBinding) {
        AscendHostApi.setUp(flutter.binaryMessenger, null)
        stopPreview()
    }

    override fun registerBackgroundCallback(callbackHandle: Long) {
        PlanStore(context).callbackHandle = callbackHandle
        ReplanWorker.schedulePeriodic(context)
    }

    override fun backgroundWorkFinished(success: Boolean) =
        ReplanWorker.finished(messenger, success)

    override fun applyPlan(plan: NativePlan, callback: (Result<Unit>) -> Unit) = inTurn(callback) {
        PlanStore(context).save(plan)
        TriggerScheduler(context).registerAll()
        Surfaces.refresh(context)
        Widgets.publishPreviews(context, plan)
        Notifications(context).removeUnusedChannels(plan)
    }

    override fun pendingTriggers(callback: (Result<List<NativePending>>) -> Unit) =
        inTurn(callback) { TriggerScheduler(context).pending() }

    override fun startAlarmTest(alarm: NativeAlarm, callback: (Result<Unit>) -> Unit) =
        inTurn(callback) { replaceTest(alarm) }

    override fun cancelAlarmTest(callback: (Result<Unit>) -> Unit) =
        inTurn(callback) { replaceTest(null) }

    /** Setting every alarm takes a while, so none of it runs on the thread that draws. */
    private fun <T> inTurn(callback: (Result<T>) -> Unit, work: () -> T) = worker.execute {
        val result = runCatching(work)
        Handler(Looper.getMainLooper()).post { callback(result) }
    }

    private fun replaceTest(alarm: NativeAlarm?) {
        val store = PlanStore(context)
        store.testAlarm = alarm
        // A test that rang may have been snoozed.
        store.editSnoozes { all -> all.filterNot { it.alarm.id.startsWith(TEST_ID) } }
        TriggerScheduler(context).registerAll()
    }

    override fun status(callback: (Result<NativeStatus>) -> Unit) {
        val notifications = context.getSystemService(NotificationManager::class.java)
        callback(
            Result.success(
                NativeStatus(
                    notificationsAllowed = Notifications(context).allowed,
                    exactAlarmsAllowed = TriggerScheduler(context).canScheduleExact,
                    fullScreenAllowed =
                    Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE ||
                        notifications.canUseFullScreenIntent(),
                    batteryUnrestricted = context.getSystemService(PowerManager::class.java)
                        .isIgnoringBatteryOptimizations(context.packageName),
                    systemAlarmsSupported = true,
                    doNotDisturbAllowed = PrayerSilence(context).allowed,
                    alarmVolumeLow = alarmVolumeLow(),
                    alarmsSilenced = alarmsSilenced(notifications),
                    alarmScreenBlocked = Notifications(context).alarmScreenBlocked,
                    manufacturer = Build.MANUFACTURER.lowercase(),
                ),
            ),
        )
    }

    private fun alarmVolumeLow(): Boolean {
        val audio = context.getSystemService(AudioManager::class.java)
        val lowest = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            audio.getStreamMinVolume(AudioManager.STREAM_ALARM)
        } else {
            0
        }
        return audio.getStreamVolume(AudioManager.STREAM_ALARM) <= lowest
    }

    private fun alarmsSilenced(notifications: NotificationManager): Boolean =
        when (notifications.currentInterruptionFilter) {
            NotificationManager.INTERRUPTION_FILTER_NONE -> true
            // Only Android 11 and later tell what is let through.
            NotificationManager.INTERRUPTION_FILTER_PRIORITY ->
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.R &&
                    notifications.consolidatedNotificationPolicy.priorityCategories and
                    NotificationManager.Policy.PRIORITY_CATEGORY_ALARMS == 0
            else -> false
        }

    override fun requestNotificationPermission(callback: (Result<Boolean>) -> Unit) {
        val current = activity
        if (Notifications(context).allowed || current == null ||
            Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU
        ) {
            callback(Result.success(Notifications(context).allowed))
            return
        }
        permissionCallback?.invoke(Result.success(false))
        permissionCallback = callback
        current.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQUEST_CODE)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != REQUEST_CODE) return false
        permissionCallback?.invoke(Result.success(Notifications(context).allowed))
        permissionCallback = null
        Surfaces.refresh(context)
        return true
    }

    override fun requestAlarmPermission(callback: (Result<Boolean>) -> Unit) =
        callback(Result.success(true))

    override fun uses24Hours(): Boolean = DateFormat.is24HourFormat(context)

    override fun openSettings(target: NativeSettingsTarget) =
        SettingsScreens(activity ?: context).open(target)

    override fun openLink(url: String) = context.startActivity(
        Intent(Intent.ACTION_VIEW, Uri.parse(url)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
    )

    override fun shareFile(name: String, mimeType: String, bytes: ByteArray) =
        SharedFiles.share(context, name, mimeType, bytes)

    override fun previewSound(soundId: String, customSoundPath: String?, volume: Long) {
        stopPreview()
        val attributes = AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).build()
        preview = Sounds.player(context, soundId, customSoundPath, attributes)?.apply {
            setOnCompletionListener { stopPreview() }
            setVolume(volume / 100f, volume / 100f)
            start()
        }
    }

    override fun stopPreview() {
        preview?.release()
        preview = null
    }

    override fun vibrate() {
        val audio = context.getSystemService(AudioManager::class.java)
        if (audio.ringerMode == AudioManager.RINGER_MODE_SILENT) return
        // Many phones come with touch vibration off, which drops what is marked as touch.
        Vibrations.play(context, longArrayOf(0, 45), AudioAttributes.USAGE_MEDIA)
    }

    override fun previewVibration(vibration: NativeVibration) =
        Vibrations.play(context, vibration)

    override fun showReminder(reminder: NativeReminder) = Notifications(context).deliver(reminder)

    override fun appIcon(): String? = iconSwitch?.icon ?: AppIcons(context).current

    override fun setAppIcon(name: String, callback: (Result<Unit>) -> Unit) {
        activity?.let { shown ->
            iconSwitch?.apply { icon = name } ?: run { iconSwitch = IconSwitch(shown, name) }
        }
        callback(Result.success(Unit))
    }

    override fun canVibrate(): Boolean =
        context.getSystemService(Vibrator::class.java)?.hasVibrator() == true

    override fun showStatusBar(visible: Boolean) {
        val window = activity?.window ?: return
        val controller = WindowCompat.getInsetsController(window, window.decorView)
        if (visible) {
            controller.show(WindowInsetsCompat.Type.statusBars())
            return
        }
        // Without this, the page would move below the camera when the bar leaves.
        if (Build.VERSION.SDK_INT in Build.VERSION_CODES.P until Build.VERSION_CODES.VANILLA_ICE_CREAM) {
            window.attributes = window.attributes.apply {
                layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            }
        }
        controller.systemBarsBehavior =
            WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
        controller.hide(WindowInsetsCompat.Type.statusBars())
    }

    override fun requestPinWidget(kind: NativeWidgetKind): Boolean = Widgets.pin(
        context,
        when (kind) {
            NativeWidgetKind.NEXT -> WidgetKind.NEXT
            NativeWidgetKind.DAY -> WidgetKind.DAY
        },
    )

    override fun headings(sink: MessagesPigeonEventSink<NativeHeading>): AutoCloseable? {
        val compass = Compass(context) { sink.success(it) }
        if (!compass.start()) {
            sink.error("no_compass", "This device has no compass sensor.")
            return null
        }
        return AutoCloseable { compass.stop() }
    }

    override fun satellites(sink: MessagesPigeonEventSink<NativeSatellites>): AutoCloseable {
        val satellites = Satellites(context) { sink.success(it) }
        satellites.start()
        return AutoCloseable { satellites.stop() }
    }

    override fun magneticField(latitude: Double, longitude: Double): NativeMagneticField {
        val field = GeomagneticField(
            latitude.toFloat(),
            longitude.toFloat(),
            0f,
            System.currentTimeMillis(),
        )
        return NativeMagneticField(
            declination = field.declination.toDouble(),
            inclination = field.inclination.toDouble(),
            strengthMicrotesla = field.fieldStrength / 1000.0,
        )
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        this.binding = binding
        binding.addRequestPermissionsResultListener(this)
    }

    override fun onDetachedFromActivity() {
        binding?.removeRequestPermissionsResultListener(this)
        binding = null
        iconSwitch = null
        permissionCallback?.invoke(Result.success(false))
        permissionCallback = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    private companion object {
        const val REQUEST_CODE = 7341

        /** One thing after the other, in the order they came. */
        val worker: ExecutorService = Executors.newSingleThreadExecutor()

        /** Dart begins the id of a test with this. */
        const val TEST_ID = "test|"
    }
}
