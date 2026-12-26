package app.ascend.bridge

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.hardware.display.DisplayManager
import android.view.Display

/**
 * How the phone lies and the magnetic field around it. Dart works out the
 * heading from both. The gyroscope follows each turn at once and is blind to
 * magnets, and the field tells it, over time, where north is. Without a
 * gyroscope, Android's own direction serves.
 */
internal class Compass(
    context: Context,
    private val onHeading: (NativeHeading) -> Unit,
) : SensorEventListener {
    private val sensors = context.getSystemService(SensorManager::class.java)
    private val display = context.getSystemService(DisplayManager::class.java)
        .getDisplay(Display.DEFAULT_DISPLAY)

    /** Says how well Android knows the magnetism of the phone itself. */
    private val graded = sensors.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)

    /** Gives that magnetism apart from the rest, where there is such a sensor. */
    private val magnet = sensors.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD_UNCALIBRATED) ?: graded

    /**
     * Android's own version of this sensor turns back to where it began, by 90
     * degrees within the first seconds (seen on Android 17). So only one that
     * comes with the phone is used.
     */
    private val gyroscope = sensors.getDefaultSensor(Sensor.TYPE_GAME_ROTATION_VECTOR)
        ?.takeIf { magnet != null && it.vendor != "AOSP" }
    private val quaternion = FloatArray(4)
    private var calibration = NativeCalibration.UNKNOWN
    private var field: List<Double>? = null
    private var bias: List<Double>? = null

    /**
     * False when the device has no compass. About 50 samples a second: at the
     * rate meant for user interfaces the dial visibly trails the phone.
     */
    fun start(): Boolean {
        val rotation = gyroscope ?: sensors.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
            ?: return false
        for (sensor in setOfNotNull(graded, magnet)) {
            sensors.registerListener(this, sensor, SensorManager.SENSOR_DELAY_GAME)
        }
        return sensors.registerListener(this, rotation, SensorManager.SENSOR_DELAY_GAME)
    }

    fun stop() = sensors.unregisterListener(this)

    override fun onSensorChanged(event: SensorEvent) {
        if (event.sensor == graded) calibration = gradeOf(event.accuracy)
        if (event.sensor == magnet) {
            val values = event.values.map(Float::toDouble)
            field = values.take(3)
            // An uncalibrated sensor gives both, one after the other.
            bias = if (values.size >= 6) values.subList(3, 6) else listOf(0.0, 0.0, 0.0)
        }
        if (event.sensor == magnet || event.sensor == graded) return
        // The order it gives is w, x, y, z.
        SensorManager.getQuaternionFromVector(quaternion, event.values)
        val (w, x, y, z) = quaternion.map(Float::toDouble)
        onHeading(
            NativeHeading(
                isTrueNorth = false,
                calibration = calibration,
                // Radians. Negative or zero when the device does not know.
                errorDegrees = event.values.getOrNull(4)
                    ?.takeIf { it > 0 && gyroscope == null }
                    ?.let { Math.toDegrees(it.toDouble()) },
                motion = NativeMotion(
                    seconds = event.timestamp / 1e9,
                    rotation = listOf(x, y, z, w),
                    knowsNorth = gyroscope == null,
                    screenDegrees = (display?.rotation ?: 0) * 90L,
                    field = field,
                    bias = bias,
                ),
            ),
        )
        field = null
    }

    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) {
        if (sensor == graded) calibration = gradeOf(accuracy)
    }

    private fun gradeOf(accuracy: Int) = when (accuracy) {
        SensorManager.SENSOR_STATUS_ACCURACY_HIGH -> NativeCalibration.GOOD
        SensorManager.SENSOR_STATUS_ACCURACY_MEDIUM -> NativeCalibration.FAIR
        else -> NativeCalibration.POOR
    }
}
