package app.ascend.bridge

import android.app.Activity
import android.app.KeyguardManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Color
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.os.Bundle
import android.text.InputType
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.TextClock
import android.widget.TextView
import androidx.core.content.ContextCompat
import org.json.JSONObject
import kotlin.math.sqrt
import kotlin.random.Random

/** Full-screen alarm shown over the lock screen. */
class AlarmActivity : Activity(), SensorEventListener {
    private lateinit var alarm: NativeAlarm
    private var snoozeCount = 0
    private var shakeBar: ProgressBar? = null
    private var lastShakeAt = 0L
    private val strings by lazy { PlanStore(this).load()?.strings }

    private val ended = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) = finishAndRemoveTask()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        showOverLockScreen()
        ContextCompat.registerReceiver(
            this,
            ended,
            IntentFilter(RingService.ACTION_ENDED),
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
        bind(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        bind(intent)
    }

    private fun bind(intent: Intent) {
        val item = intent.getStringExtra(RingService.EXTRA_ITEM) ?: return finish()
        alarm = PlanStore.decodeAlarm(JSONObject(item))
        snoozeCount = intent.getIntExtra(RingService.EXTRA_COUNT, 0)
        setContentView(buildContent())
    }

    @Suppress("DEPRECATION")
    private fun showOverLockScreen() {
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON,
            )
        }
    }

    private fun buildContent(): View {
        val column = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.BLACK)
            setPadding(dp(32), dp(48), dp(32), dp(48))
            fitsSystemWindows = true
        }
        column.addView(
            TextClock(this).apply {
                textSize = 72f
                setTextColor(Color.WHITE)
                gravity = Gravity.CENTER
            },
        )
        column.addView(label(alarm.title, 26f, Color.WHITE))
        column.addView(label(alarm.body, 17f, SECONDARY))
        column.addView(View(this), LinearLayout.LayoutParams(0, dp(40)))
        if (snoozeCount < alarm.maxSnoozes) {
            column.addView(
                button(strings?.snooze ?: "Snooze", ACCENT, Color.BLACK) {
                    startService(serviceIntent(RingService.ACTION_SNOOZE))
                },
                buttonParams(),
            )
        }
        when (alarm.challenge) {
            NativeChallenge.NONE -> column.addView(dismissButton { dismiss() }, buttonParams())
            NativeChallenge.SHAKE -> addShake(column)
            NativeChallenge.MATH -> addMath(column)
        }
        return column
    }

    private fun addShake(column: LinearLayout) {
        val sensors = getSystemService(SensorManager::class.java)
        if (sensors.getDefaultSensor(Sensor.TYPE_ACCELEROMETER) == null) {
            // Never trap the user on a device without the sensor.
            column.addView(dismissButton { dismiss() }, buttonParams())
            return
        }
        column.addView(label(strings?.shake ?: "Shake to dismiss", 18f, Color.WHITE))
        shakeBar = ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal).apply {
            max = SHAKES_NEEDED
        }
        column.addView(shakeBar, buttonParams())
    }

    private fun addMath(column: LinearLayout) {
        val a = Random.nextInt(12, 50)
        val b = Random.nextInt(12, 50)
        column.addView(label(strings?.solve ?: "Solve to dismiss", 18f, Color.WHITE))
        column.addView(
            label("$a + $b = ?", 34f, Color.WHITE).apply {
                textDirection = View.TEXT_DIRECTION_LTR
            },
        )
        val answer = EditText(this).apply {
            inputType = InputType.TYPE_CLASS_NUMBER
            gravity = Gravity.CENTER
            textSize = 28f
            setTextColor(Color.WHITE)
            contentDescription = "$a + $b"
        }
        column.addView(answer, buttonParams())
        column.addView(
            dismissButton {
                if (answer.text.toString().toIntOrNull() == a + b) dismiss() else answer.text.clear()
            },
            buttonParams(),
        )
    }

    private fun dismiss() {
        startService(serviceIntent(RingService.ACTION_DISMISS))
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            getSystemService(KeyguardManager::class.java)
                .takeIf { it.isKeyguardLocked && !it.isKeyguardSecure }
                ?.requestDismissKeyguard(this, null)
        }
        finishAndRemoveTask()
    }

    private fun serviceIntent(action: String) =
        Intent(this, RingService::class.java).setAction(action)

    override fun onResume() {
        super.onResume()
        val sensors = getSystemService(SensorManager::class.java)
        sensors.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)?.let {
            sensors.registerListener(this, it, SensorManager.SENSOR_DELAY_UI)
        }
    }

    override fun onPause() {
        getSystemService(SensorManager::class.java).unregisterListener(this)
        super.onPause()
    }

    override fun onDestroy() {
        unregisterReceiver(ended)
        super.onDestroy()
    }

    override fun onSensorChanged(event: SensorEvent) {
        val bar = shakeBar ?: return
        val (x, y, z) = event.values
        val force = sqrt(x * x + y * y + z * z) / SensorManager.GRAVITY_EARTH
        val now = System.currentTimeMillis()
        if (force < SHAKE_FORCE || now - lastShakeAt < 200) return
        lastShakeAt = now
        bar.progress += 1
        if (bar.progress >= SHAKES_NEEDED) {
            shakeBar = null
            dismiss()
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit

    private fun label(value: String, size: Float, color: Int) = TextView(this).apply {
        text = value
        textSize = size
        setTextColor(color)
        gravity = Gravity.CENTER
        setPadding(0, dp(8), 0, dp(8))
    }

    private fun dismissButton(onClick: () -> Unit) =
        button(strings?.dismiss ?: "Dismiss", SURFACE, Color.WHITE, onClick)

    private fun button(value: String, fill: Int, textColor: Int, onClick: () -> Unit) =
        Button(this).apply {
            text = value
            textSize = 20f
            isAllCaps = false
            setTextColor(textColor)
            background = android.graphics.drawable.GradientDrawable().apply {
                cornerRadius = dp(28).toFloat()
                setColor(fill)
            }
            setOnClickListener { onClick() }
        }

    private fun buttonParams() = LinearLayout.LayoutParams(
        LinearLayout.LayoutParams.MATCH_PARENT,
        dp(64),
    ).apply { topMargin = dp(16) }

    private fun dp(value: Int) = (value * resources.displayMetrics.density).toInt()

    companion object {
        private const val SHAKES_NEEDED = 25
        private const val SHAKE_FORCE = 1.9f
        private val ACCENT = Color.parseColor("#9FD8C8")
        private val SURFACE = Color.parseColor("#262B29")
        private val SECONDARY = Color.parseColor("#B8C4BF")

        fun intent(context: Context, alarm: NativeAlarm, snoozeCount: Int): Intent =
            Intent(context, AlarmActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_NO_USER_ACTION)
                .putExtra(RingService.EXTRA_ITEM, PlanStore.encodeAlarm(alarm).toString())
                .putExtra(RingService.EXTRA_COUNT, snoozeCount)
    }
}
