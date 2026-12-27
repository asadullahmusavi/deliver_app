package com.example.delivery_portal

import android.Manifest.permission.ACCESS_COARSE_LOCATION
import android.Manifest.permission.ACCESS_FINE_LOCATION
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** A foreground request ends on the first fix, timeout or leaving the app. */
class MasarLocation(private val activity: Activity) : MethodChannel.MethodCallHandler {
    companion object {
        const val PERMISSION_REQUEST = 6152
    }

    private val main = Handler(Looper.getMainLooper())
    private val deadline = Runnable { finish("timeout") }
    private val manager by lazy {
        activity.getSystemService(Context.LOCATION_SERVICE) as? LocationManager
    }
    private var pending: MethodChannel.Result? = null
    private var listener: LocationListener? = null

    private fun granted(permission: String) =
        activity.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "current") return result.notImplemented()
        if (pending != null) return result.error("busy", null, null)
        pending = result
        if (granted(ACCESS_COARSE_LOCATION)) {
            locate()
        } else {
            main.postDelayed(deadline, 30000)
            // Android 12+ requires asking for both together. Approximate is enough.
            try {
                activity.requestPermissions(
                    arrayOf(ACCESS_COARSE_LOCATION, ACCESS_FINE_LOCATION), PERMISSION_REQUEST
                )
            } catch (_: SecurityException) {
                finish("denied")
            }
        }
    }

    fun onPermissionResult() {
        if (pending == null || listener != null) return
        main.removeCallbacks(deadline)
        if (granted(ACCESS_COARSE_LOCATION)) locate() else finish("denied")
    }

    private fun locate() {
        val service = manager ?: return finish("unavailable")
        val next = object : LocationListener {
            override fun onLocationChanged(location: Location) {
                if (listener === this) finish(null, location)
            }

            override fun onProviderEnabled(provider: String) = Unit
            override fun onProviderDisabled(provider: String) = Unit

            @Deprecated("Required on older devices")
            override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) = Unit
        }
        listener = next
        try {
            val providers = service.getProviders(true).filter {
                it == LocationManager.NETWORK_PROVIDER ||
                    (it == LocationManager.GPS_PROVIDER && granted(ACCESS_FINE_LOCATION))
            }
            if (providers.isEmpty()) return finish("unavailable")
            main.postDelayed(deadline, 15000)
            // Use the same listener for both providers, including pre-Android 11.
            for (provider in providers) {
                service.requestLocationUpdates(provider, 0L, 0f, next, Looper.getMainLooper())
            }
        } catch (_: SecurityException) {
            finish("denied")
        } catch (_: IllegalArgumentException) {
            finish("unavailable")
        }
    }

    private fun finish(error: String?, fix: Location? = null) {
        val reply = pending ?: return
        pending = null
        main.removeCallbacks(deadline)
        listener?.let { runCatching { manager?.removeUpdates(it) } }
        listener = null
        if (fix != null) reply.success(listOf(
            fix.latitude, fix.longitude, fix.accuracy.toDouble(), fix.time.toDouble()
        ))
        else reply.error(error ?: "unavailable", null, null)
    }

    fun stopTracking() {
        if (listener != null) finish("unavailable")
    }

    fun close() = finish("unavailable")
}
