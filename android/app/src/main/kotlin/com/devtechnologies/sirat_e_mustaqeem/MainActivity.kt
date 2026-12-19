package com.devtechnologies.siratemustaqeem

import android.os.Bundle
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import com.google.android.play.core.review.ReviewManagerFactory
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity() {
    private var textToSpeech: TextToSpeech? = null
    private var speechReady = false
    private var activeSpeechId: String? = null
    private var speechEvents: EventChannel.EventSink? = null
    private var pendingSpeech: Pair<MethodCall, MethodChannel.Result>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "sirat/play_review",
        ).setMethodCallHandler { call, result ->
            if (call.method == "requestReview") {
                val manager = ReviewManagerFactory.create(this)
                manager.requestReviewFlow().addOnCompleteListener { task ->
                    if (task.isSuccessful) {
                        val reviewInfo = task.result
                        manager.launchReviewFlow(this, reviewInfo).addOnCompleteListener {
                            result.success(true)
                        }
                    } else {
                        result.success(false)
                    }
                }
            } else {
                result.notImplemented()
            }
        }

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "sirat/azkar_speech_events",
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                speechEvents = events
            }

            override fun onCancel(arguments: Any?) {
                speechEvents = null
            }
        })

        val methods = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "sirat/azkar_speech_methods",
        )
        methods.setMethodCallHandler { call, result ->
            when (call.method) {
                "speak" -> {
                    if (textToSpeech == null) {
                        ensureTextToSpeech()
                    }
                    if (!speechReady) {
                        pendingSpeech?.let { pending ->
                            pending.first.argument<String>("id")?.let {
                                emitSpeechState(it, "stopped")
                            }
                            pending.second.success(null)
                        }
                        pendingSpeech = call to result
                    } else {
                        speak(call, result)
                    }
                }
                "stop" -> {
                    pendingSpeech?.let { pending ->
                        pending.first.argument<String>("id")?.let {
                            emitSpeechState(it, "stopped")
                        }
                        pending.second.success(null)
                        pendingSpeech = null
                    }
                    textToSpeech?.stop()
                    activeSpeechId?.let { emitSpeechState(it, "stopped") }
                    activeSpeechId = null
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun ensureTextToSpeech() {
        if (textToSpeech != null) return
        textToSpeech = TextToSpeech(this) { status ->
            speechReady = status == TextToSpeech.SUCCESS
            if (speechReady) configureSpeechCallbacks()
            val pending = pendingSpeech
            pendingSpeech = null
            if (pending != null) {
                if (speechReady) {
                    speak(pending.first, pending.second)
                } else {
                    pending.second.error(
                        "speech_unavailable",
                        "Android speech service could not start.",
                        null,
                    )
                }
            }
        }
    }

    private fun configureSpeechCallbacks() {
        textToSpeech?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
            override fun onStart(utteranceId: String?) {
                utteranceId?.let { emitSpeechState(it, "started") }
            }

            override fun onDone(utteranceId: String?) {
                utteranceId?.let { emitSpeechState(it, "completed") }
                if (utteranceId == activeSpeechId) activeSpeechId = null
            }

            @Deprecated("Deprecated in Java")
            override fun onError(utteranceId: String?) {
                utteranceId?.let { emitSpeechState(it, "error") }
                if (utteranceId == activeSpeechId) activeSpeechId = null
            }

            override fun onError(utteranceId: String?, errorCode: Int) {
                utteranceId?.let { emitSpeechState(it, "error") }
                if (utteranceId == activeSpeechId) activeSpeechId = null
            }

            override fun onStop(utteranceId: String?, interrupted: Boolean) {
                utteranceId?.let { emitSpeechState(it, "stopped") }
                if (utteranceId == activeSpeechId) activeSpeechId = null
            }
        })
    }

    private fun speak(call: MethodCall, result: MethodChannel.Result) {
        val id = call.argument<String>("id")
        val text = call.argument<String>("text")?.trim()
        val languageCode = call.argument<String>("languageCode") ?: "ar"
        if (id.isNullOrBlank() || text.isNullOrBlank()) {
            result.error("invalid_speech", "Text and request id are required.", null)
            return
        }

        val locale = Locale.forLanguageTag(languageCode)
        val tts = textToSpeech ?: run {
            result.error("speech_unavailable", "Android speech service is unavailable.", null)
            return
        }
        val availability = tts.isLanguageAvailable(locale)
        if (availability < TextToSpeech.LANG_AVAILABLE) {
            result.error("language_unavailable", "The requested speech language is unavailable.", null)
            return
        }

        tts.language = locale
        tts.setSpeechRate(0.88f)
        activeSpeechId = id
        val status = tts.speak(text, TextToSpeech.QUEUE_FLUSH, Bundle(), id)
        if (status == TextToSpeech.ERROR) {
            activeSpeechId = null
            result.error("speech_failed", "Android could not read this text.", null)
            return
        }
        result.success(null)
    }

    private fun emitSpeechState(id: String, state: String) {
        runOnUiThread { speechEvents?.success(mapOf("id" to id, "state" to state)) }
    }

    override fun onDestroy() {
        textToSpeech?.stop()
        textToSpeech?.shutdown()
        textToSpeech = null
        super.onDestroy()
    }
}
