package com.musicorbit.musicorbit

import android.content.Context
import android.media.audiofx.Equalizer
import android.net.Uri
import android.util.Base64
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Flutter host + two platform channels that back the Dart-side port of the KMP
 * `expect/actual` platform layer.
 *
 * Extends [AudioServiceActivity] (NOT FlutterActivity) — this is required by the
 * `audio_service` plugin so it can attach to the correct FlutterEngine for background
 * playback / the media notification. Overriding `configureFlutterEngine` still works
 * because AudioServiceActivity is a FlutterActivity subclass.
 *
 *  - `musicorbit/media`     : reads a MediaStore `content://` (or file) URI into bytes so the
 *                             Dart UI can render album art (Coil's role on Android).
 *  - `musicorbit/equalizer` : wraps `android.media.audiofx.Equalizer` bound to the player's
 *                             audio session — the KMP `EqualizerEngine` port.
 */
class MainActivity : AudioServiceActivity() {

    private var equalizer: Equalizer? = null
    private var boundSessionId: Int = -1
    private var minLevel: Short = -1500
    private var maxLevel: Short = 1500

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "musicorbit/media")
            .setMethodCallHandler { call, result -> handleMedia(context, call, result) }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "musicorbit/equalizer")
            .setMethodCallHandler { call, result -> handleEqualizer(call, result) }
    }

    private fun handleMedia(context: Context, call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "readUri" -> {
                val uriStr = call.argument<String>("uri")
                if (uriStr.isNullOrBlank()) {
                    result.success(null)
                    return
                }
                try {
                    val bytes = context.contentResolver.openInputStream(Uri.parse(uriStr))?.use { it.readBytes() }
                    result.success(bytes?.let { Base64.encodeToString(it, Base64.NO_WRAP) })
                } catch (e: Exception) {
                    result.success(null)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun handleEqualizer(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "initialize" -> {
                val sessionId = call.argument<Int>("sessionId") ?: 0
                // Idempotent: keep the existing effect if already bound to this session.
                if (equalizer == null || boundSessionId != sessionId) {
                    runCatching { equalizer?.release() }
                    equalizer = runCatching { Equalizer(0, sessionId) }.getOrNull()
                    boundSessionId = sessionId
                    equalizer?.let { eq ->
                        runCatching { eq.enabled = false }
                        val range = runCatching { eq.bandLevelRange }.getOrNull()
                        if (range != null && range.size >= 2) {
                            minLevel = range[0]
                            maxLevel = range[1]
                        }
                    }
                }
                if (equalizer == null) result.success(null) else result.success(listOf(minLevel.toInt(), maxLevel.toInt()))
            }
            "getBandLevels" -> {
                val eq = equalizer
                if (eq == null) { result.success(emptyList<Int>()); return }
                val n = runCatching { eq.numberOfBands.toInt() }.getOrDefault(0)
                result.success((0 until n).map { runCatching { eq.getBandLevel(it.toShort()).toInt() }.getOrDefault(0) })
            }
            "getBandFrequencies" -> {
                val eq = equalizer
                if (eq == null) { result.success(emptyList<Int>()); return }
                val n = runCatching { eq.numberOfBands.toInt() }.getOrDefault(0)
                result.success((0 until n).map { runCatching { eq.getCenterFreq(it.toShort()) / 1000 }.getOrDefault(0) })
            }
            "setBandLevel" -> {
                val eq = equalizer ?: run { result.success(null); return }
                val band = call.argument<Int>("band") ?: 0
                val level = call.argument<Int>("level") ?: 0
                if (band in 0 until eq.numberOfBands) {
                    val clamped = level.coerceIn(minLevel.toInt(), maxLevel.toInt()).toShort()
                    runCatching { eq.setBandLevel(band.toShort(), clamped) }
                }
                result.success(null)
            }
            "setEnabled" -> {
                equalizer?.let { runCatching { it.enabled = call.argument<Boolean>("enabled") ?: false } }
                result.success(null)
            }
            "isEnabled" -> result.success(runCatching { equalizer?.enabled ?: false }.getOrDefault(false))
            "release" -> {
                runCatching { equalizer?.release() }
                equalizer = null
                boundSessionId = -1
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }
}
