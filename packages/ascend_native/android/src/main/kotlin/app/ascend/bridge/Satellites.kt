package app.ascend.bridge

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.GnssStatus
import android.location.Location
import android.location.LocationManager
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import androidx.core.content.ContextCompat
import androidx.core.location.LocationListenerCompat

/**
 * What the phone hears from satellites, and the position it works out from
 * them. The receiver is on between [start] and [stop] only. Needs no network.
 */
internal class Satellites(
    private val context: Context,
    private val onReading: (NativeSatellites) -> Unit,
) : LocationListenerCompat {
    private val locations = context.getSystemService(LocationManager::class.java)
    private var used: Long? = null
    private var inView: Long? = null
    private var last: Location? = null

    /** How many [last] says it comes from. Null where the phone leaves it out. */
    private var usedByLast: Long? = null

    /** Told about once a second, also while there is no position. */
    private val status = object : GnssStatus.Callback() {
        override fun onSatelliteStatusChanged(status: GnssStatus) {
            val heard = (0 until status.satelliteCount).filter { status.getCn0DbHz(it) > 0 }
            inView = heard.size.toLong()
            used = heard.count { status.usedInFix(it) }.toLong()
            report(NativeSatelliteState.ON)
        }
    }

    fun start() {
        if (LocationManager.GPS_PROVIDER !in locations.allProviders) {
            return report(NativeSatelliteState.UNAVAILABLE)
        }
        if (ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.ACCESS_FINE_LOCATION,
            ) != PackageManager.PERMISSION_GRANTED
        ) {
            return report(NativeSatelliteState.NOT_ALLOWED)
        }
        val main = Looper.getMainLooper()
        locations.requestLocationUpdates(LocationManager.GPS_PROVIDER, INTERVAL_MS, 0f, this, main)
        locations.registerGnssStatusCallback(status, Handler(main))
        val isOn = locations.isProviderEnabled(LocationManager.GPS_PROVIDER)
        report(if (isOn) NativeSatelliteState.ON else NativeSatelliteState.TURNED_OFF)
    }

    fun stop() {
        locations.removeUpdates(this)
        locations.unregisterGnssStatusCallback(status)
    }

    override fun onLocationChanged(location: Location) {
        val count = location.extras?.takeIf { it.containsKey(EXTRA_COUNT) }?.getInt(EXTRA_COUNT)
        // Some phones, Honor among them, first hand out a remembered position
        // that no satellite was part of.
        if (count == 0 && (used ?: 0) == 0L) return
        last = location
        usedByLast = count?.toLong()
        report(NativeSatelliteState.ON)
    }

    override fun onProviderEnabled(provider: String) = report(NativeSatelliteState.ON)

    override fun onProviderDisabled(provider: String) = report(NativeSatelliteState.TURNED_OFF)

    private fun report(state: NativeSatelliteState) = onReading(
        NativeSatellites(
            state = state,
            // Not every phone marks the satellites in use, or counts them in the
            // position. Without either, nothing is claimed.
            used = maxOf(used ?: 0, usedByLast ?: 0).takeIf { it > 0 },
            inView = inView,
            latitude = last?.latitude,
            longitude = last?.longitude,
            accuracyMeters = last?.takeIf { it.hasAccuracy() }?.accuracy?.toDouble(),
            ageSeconds = last?.let {
                (SystemClock.elapsedRealtimeNanos() - it.elapsedRealtimeNanos) / 1_000_000_000
            },
        ),
    )

    private companion object {
        const val INTERVAL_MS = 1000L

        /** Named in the documentation of [LocationManager.GPS_PROVIDER]. */
        const val EXTRA_COUNT = "satellites"
    }
}
