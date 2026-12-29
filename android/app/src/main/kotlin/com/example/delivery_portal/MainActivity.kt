package com.example.delivery_portal

import android.content.ActivityNotFoundException
import android.content.Intent
import android.media.AudioManager
import android.media.ToneGenerator
import com.google.android.gms.common.ConnectionResult
import com.google.android.gms.maps.MapsInitializer
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val speech = MasarSpeech(this)
    private val push = MasarNotifications(this)
    private val location = MasarLocation(this)
    private var cues: ToneGenerator? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        push.bind(flutterEngine.dartExecutor.binaryMessenger)
        // Flutter asks once after the first frame. Never expose the key over the channel.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "masar/maps")
            .setMethodCallHandler { call, result ->
                if (call.method != "initialize") return@setMethodCallHandler result.notImplemented()
                val configured = getString(R.string.masar_maps_key).isNotBlank()
                result.success(configured && runCatching {
                    MapsInitializer.initialize(applicationContext) == ConnectionResult.SUCCESS
                }.getOrDefault(false))
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "masar/share")
            .setMethodCallHandler { call, result ->
                if (call.method != "invite") return@setMethodCallHandler result.notImplemented()
                val message = call.arguments as? String
                if (message.isNullOrBlank()) return@setMethodCallHandler result.success(false)
                val share = Intent(Intent.ACTION_SEND).apply {
                    type = "text/plain"
                    putExtra(Intent.EXTRA_TEXT, message)
                }
                try {
                    startActivity(Intent.createChooser(share, null))
                    result.success(true)
                } catch (_: ActivityNotFoundException) {
                    result.success(false)
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "masar/location")
            .setMethodCallHandler(location)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "masar/speech")
            .setMethodCallHandler(speech)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "masar/voice")
            .setMethodCallHandler { call, result ->
                val tone = when (call.method) {
                    "start" -> ToneGenerator.TONE_PROP_BEEP
                    "stop" -> ToneGenerator.TONE_PROP_BEEP2
                    "send" -> ToneGenerator.TONE_PROP_ACK
                    "discard" -> ToneGenerator.TONE_PROP_PROMPT
                    else -> return@setMethodCallHandler result.notImplemented()
                }
                // Keep speech working even when the system audio channel is unavailable.
                runCatching {
                    if (cues == null) cues = ToneGenerator(AudioManager.STREAM_SYSTEM, 22)
                    cues?.startTone(tone, 140)
                }
                result.success(null)
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int, permissions: Array<out String>, grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == MasarNotifications.PERMISSION_REQUEST) push.permissionResult()
        if (requestCode == MasarLocation.PERMISSION_REQUEST) location.onPermissionResult()
    }

    override fun onStop() {
        location.stopTracking()
        super.onStop()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        push.close()
        location.close()
        speech.close()
        cues?.release()
        cues = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
