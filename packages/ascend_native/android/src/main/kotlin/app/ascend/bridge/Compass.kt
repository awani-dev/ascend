package app.ascend.bridge

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.hardware.display.DisplayManager
import android.os.SystemClock
import android.view.Display
import kotlin.math.sqrt

/**
 * Headings from magnetic north. The rotation vector gives the direction, and
 * the magnetometer beside it tells how far that can be trusted.
 */
internal class Compass(
    context: Context,
    private val onHeading: (NativeHeading) -> Unit,
) : SensorEventListener {
    private val sensors = context.getSystemService(SensorManager::class.java)
    private val display = context.getSystemService(DisplayManager::class.java)
        .getDisplay(Display.DEFAULT_DISPLAY)
    private val rotation = FloatArray(9)
    private val orientation = FloatArray(3)
    private var calibration = NativeCalibration.UNKNOWN
    private var field: Double? = null

    /** Until then, headings wait for the first word on their accuracy. */
    private var waitsUntil = 0L

    /**
     * False when the device has no compass. About 50 samples a second: at the
     * rate meant for user interfaces the dial visibly trails the phone.
     */
    fun start(): Boolean {
        val direction = sensors.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR) ?: return false
        sensors.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)?.let {
            if (sensors.registerListener(this, it, SensorManager.SENSOR_DELAY_GAME)) {
                waitsUntil = SystemClock.elapsedRealtime() + LONGEST_WAIT_MS
            }
        }
        return sensors.registerListener(this, direction, SensorManager.SENSOR_DELAY_GAME)
    }

    fun stop() = sensors.unregisterListener(this)

    override fun onSensorChanged(event: SensorEvent) {
        if (event.sensor.type == Sensor.TYPE_MAGNETIC_FIELD) {
            calibration = gradeOf(event.accuracy)
            val (x, y, z) = event.values
            val strength = sqrt((x * x + y * y + z * z).toDouble())
            // Smoothed, so that noise does not come and go as a warning.
            field = field?.let { it + (strength - it) * SMOOTHING } ?: strength
            return
        }
        if (field == null && SystemClock.elapsedRealtime() < waitsUntil) return
        SensorManager.getRotationMatrixFromVector(rotation, event.values)
        SensorManager.getOrientation(rotation, orientation)
        // Measured along the phone; the screen may be turned.
        val turned = (display?.rotation ?: 0) * 90
        onHeading(
            NativeHeading(
                degrees = (Math.toDegrees(orientation[0].toDouble()) + turned + 360) % 360,
                isTrueNorth = false,
                calibration = calibration,
                // Radians. Negative or zero when the device does not know.
                errorDegrees = event.values.getOrNull(4)?.takeIf { it > 0 }
                    ?.let { Math.toDegrees(it.toDouble()) },
                fieldMicrotesla = field,
            ),
        )
    }

    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) {
        if (sensor.type == Sensor.TYPE_MAGNETIC_FIELD) calibration = gradeOf(accuracy)
    }

    private fun gradeOf(accuracy: Int) = when (accuracy) {
        SensorManager.SENSOR_STATUS_ACCURACY_HIGH -> NativeCalibration.GOOD
        SensorManager.SENSOR_STATUS_ACCURACY_MEDIUM -> NativeCalibration.FAIR
        else -> NativeCalibration.POOR
    }

    private companion object {
        const val SMOOTHING = 0.15
        const val LONGEST_WAIT_MS = 500L
    }
}
