package com.example.delivery_portal

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

/** One in-flight reply. All channel results are completed on the UI thread. */
class MasarSpeech(private val context: Context) : MethodChannel.MethodCallHandler {
    private val main = Handler(Looper.getMainLooper())
    private var engine: TextToSpeech? = null
    private var ready = false
    private var pending: MethodChannel.Result? = null
    private var serial = 0
    private var text = ""
    private var arabic = false

    private val progress = object : UtteranceProgressListener() {
        override fun onStart(id: String) = Unit
        override fun onDone(id: String) = finish(id, true)
        @Deprecated("Needed by older TTS engines")
        override fun onError(id: String) = finish(id, false)
        override fun onError(id: String, code: Int) = finish(id, false)
        override fun onStop(id: String, interrupted: Boolean) = finish(id, false)
    }

    private fun finish(id: String, success: Boolean) {
        main.post {
            if (serial.toString() == id) complete(success)
        }
    }

    private fun complete(success: Boolean) {
        pending?.success(success)
        pending = null
        text = ""
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "stop" -> {
                stop()
                result.success(null)
            }
            "speak" -> {
                stop()
                text = call.argument<String>("text").orEmpty()
                arabic = call.argument<Boolean>("arabic") == true
                pending = result
                if (ready) {
                    play()
                } else if (engine == null) {
                    engine = TextToSpeech(context.applicationContext) { status ->
                        main.post {
                            if (engine == null) return@post
                            ready = status == TextToSpeech.SUCCESS
                            if (ready) {
                                engine?.setOnUtteranceProgressListener(progress)
                                if (pending != null) play()
                            } else {
                                close()
                            }
                        }
                    }
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun play() {
        val tts = engine ?: return complete(false)
        val locales = if (arabic) listOf("ar-OM", "ar-SA", "ar-AE", "ar-EG", "ar")
                      else listOf("en-US", "en-GB", "en")
        val success = runCatching {
            locales.any { tts.setLanguage(Locale.forLanguageTag(it)) >= TextToSpeech.LANG_AVAILABLE } &&
                tts.speak(text, TextToSpeech.QUEUE_FLUSH, null, serial.toString()) == TextToSpeech.SUCCESS
        }.getOrDefault(false)
        if (!success) complete(false)
    }

    private fun stop() {
        serial++
        if (pending != null) engine?.stop()
        complete(false)
    }

    fun close() {
        stop()
        ready = false
        engine?.shutdown()
        engine = null
    }
}
