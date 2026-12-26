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
import android.os.SystemClock
import android.text.InputType
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.Chronometer
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.ScrollView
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

    private val ringing = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) = when (intent.action) {
            RingService.ACTION_REPLACED -> show(intent)
            else -> finishAndRemoveTask()
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        showOverLockScreen()
        ContextCompat.registerReceiver(
            this,
            ringing,
            IntentFilter(RingService.ACTION_ENDED).apply { addAction(RingService.ACTION_REPLACED) },
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
        bind(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        show(intent)
    }

    private fun show(intent: Intent) {
        setIntent(intent)
        bind(intent)
    }

    private fun bind(intent: Intent) {
        val item = intent.getStringExtra(RingService.EXTRA_ITEM) ?: return finish()
        alarm = PlanStore.decodeAlarm(JSONObject(item))
        snoozeCount = intent.getIntExtra(RingService.EXTRA_COUNT, 0)
        shakeBar = null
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
            setPadding(dp(32), dp(48), dp(32), dp(48))
        }
        column.addView(
            TextClock(this).apply {
                // It is large already. With large text it would break into two lines.
                setTextSize(TypedValue.COMPLEX_UNIT_DIP, 72 * fontScale.coerceAtMost(1f))
                maxLines = 1
                setTextColor(Color.WHITE)
                gravity = Gravity.CENTER
            },
        )
        addSubject(column)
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
        // Large text, a small screen or the keyboard may leave too little room,
        // and the buttons must stay within reach.
        return ScrollView(this).apply {
            isFillViewport = true
            fitsSystemWindows = true
            setBackgroundColor(Color.BLACK)
            addView(column)
        }
    }

    /**
     * What the alarm is for. The time left until Fajr, say, runs on, so it is
     * right however often the alarm was snoozed.
     */
    private fun addSubject(column: LinearLayout) {
        val moment = alarm.moment
        if (moment == null) {
            column.addView(label(alarm.title, 26f, Color.WHITE))
            column.addView(label(alarm.body, 17f, SECONDARY))
            return
        }
        if (alarm.label.isNotEmpty()) column.addView(label(alarm.label, 26f, Color.WHITE))
        val left = moment.atMs - System.currentTimeMillis()
        if (left <= 0) {
            column.addView(label(moment.text, 20f, SECONDARY))
            return
        }
        val name = label(moment.untilText, 20f, SECONDARY)
        column.addView(
            Chronometer(this).apply {
                isCountDown = true
                base = SystemClock.elapsedRealtime() + left
                // Large already, like the clock, but it may grow a little.
                setTextSize(TypedValue.COMPLEX_UNIT_DIP, 44 * fontScale.coerceIn(1f, 1.4f))
                maxLines = 1
                setTextColor(ACCENT)
                gravity = Gravity.CENTER
                setPadding(0, dp(16), 0, 0)
                setOnChronometerTickListener {
                    if (it.base > SystemClock.elapsedRealtime()) return@setOnChronometerTickListener
                    it.stop()
                    it.visibility = View.GONE
                    name.text = moment.text
                }
                start()
            },
        )
        column.addView(name)
    }

    private fun addShake(column: LinearLayout) {
        val sensors = getSystemService(SensorManager::class.java)
        if (sensors.getDefaultSensor(Sensor.TYPE_ACCELEROMETER) == null) {
            // Never trap the user on a device without the sensor.
            column.addView(dismissButton { dismiss() }, buttonParams())
            return
        }
        val shaking = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
        }
        shaking.addView(label(strings?.shake ?: "Shake to dismiss", 18f, Color.WHITE))
        shakeBar = ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal).apply {
            max = SHAKES_NEEDED
        }
        shaking.addView(shakeBar, buttonParams())
        // Not everyone can shake a phone, or has it in the hand.
        shaking.addView(
            button(strings?.solve ?: "Solve to dismiss", SURFACE, Color.WHITE) {
                shakeBar = null
                column.removeView(shaking)
                addMath(column)
            },
            buttonParams(),
        )
        column.addView(shaking, fullWidth())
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
        val wrong = label("", 18f, ACCENT).apply {
            accessibilityLiveRegion = View.ACCESSIBILITY_LIVE_REGION_POLITE
            visibility = View.GONE
        }
        fun check() {
            if (answer.text.toString().toIntOrNull() == a + b) return dismiss()
            answer.text.clear()
            wrong.visibility = View.VISIBLE
            wrong.text = strings?.wrongAnswer ?: "Not right. Try again."
        }
        answer.setOnEditorActionListener { _, _, _ ->
            check()
            true
        }
        column.addView(answer, buttonParams())
        column.addView(wrong)
        column.addView(dismissButton(::check), buttonParams())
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
        unregisterReceiver(ringing)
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
            minHeight = dp(64)
            isAllCaps = false
            setTextColor(textColor)
            background = android.graphics.drawable.GradientDrawable().apply {
                cornerRadius = dp(28).toFloat()
                setColor(fill)
            }
            setOnClickListener { onClick() }
        }

    private fun fullWidth() = LinearLayout.LayoutParams(
        LinearLayout.LayoutParams.MATCH_PARENT,
        LinearLayout.LayoutParams.WRAP_CONTENT,
    )

    private fun buttonParams() = fullWidth().apply { topMargin = dp(16) }

    private val fontScale get() = resources.configuration.fontScale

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
