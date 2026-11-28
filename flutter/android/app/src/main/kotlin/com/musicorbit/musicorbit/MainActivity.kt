package com.musicorbit.musicorbit

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.media.audiofx.Equalizer
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.MediaStore
import android.provider.Settings
import android.util.Base64
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Flutter host + two platform channels that back the Dart-side port of the KMP
 * `expect/actual` platform layer.
 *
 * Extends [AudioServiceActivity] (NOT FlutterActivity) — required by `audio_service` so it
 * can attach to the correct FlutterEngine for background playback / the media notification.
 *
 *  - `musicorbit/media`     : reads a MediaStore `content://` (or file) URI into bytes for
 *                            album art, AND permanently deletes audio files (`deleteFiles`)
 *                            using MediaStore.createDeleteRequest on Android 11+.
 *  - `musicorbit/equalizer` : wraps `android.media.audiofx.Equalizer` bound to the player's
 *                            audio session — the KMP `EqualizerEngine` port.
 */
class MainActivity : AudioServiceActivity() {

    private var equalizer: Equalizer? = null
    private var boundSessionId: Int = -1
    private var minLevel: Short = -1500
    private var maxLevel: Short = 1500

    private var pendingDeleteResult: MethodChannel.Result? = null

    private companion object {
        const val REQ_DELETE = 0x0A01
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQ_DELETE) {
            val ok = resultCode == Activity.RESULT_OK
            pendingDeleteResult?.let {
                pendingDeleteResult = null
                it.success(ok)
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: io.flutter.embedding.engine.FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "musicorbit/media")
            .setMethodCallHandler { call, result -> handleMedia(context, call, result) }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "musicorbit/equalizer")
            .setMethodCallHandler { call, result -> handleEqualizer(call, result) }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "musicorbit/power")
            .setMethodCallHandler { call, result -> handlePower(call, result) }
    }

    /**
     * Battery-optimization exemption. On aggressive OEM ROMs (Xiaomi/MIUI and friends)
     * the system freezes the app when the screen turns off UNLESS the app is exempted
     * from battery optimization — this is the usual reason "music dies on lock screen"
     * even with a correct media foreground service.
     */
    private fun handlePower(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isIgnoringBatteryOptimizations" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                    result.success(pm.isIgnoringBatteryOptimizations(packageName))
                } else {
                    result.success(true)
                }
            }
            "requestIgnoreBatteryOptimizations" -> {
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
                    result.success(false)
                    return
                }
                // Preferred: the single-app "ignore battery optimizations" dialog.
                val opened = runCatching {
                    startActivity(
                        Intent(
                            Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                            Uri.parse("package:$packageName")
                        ).apply { flags = Intent.FLAG_ACTIVITY_NEW_TASK }
                    )
                }.isSuccess ||
                    // Fallback ROMs that block the direct dialog: open the global list.
                    runCatching {
                        startActivity(
                            Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                                .apply { flags = Intent.FLAG_ACTIVITY_NEW_TASK }
                        )
                    }.isSuccess
                result.success(opened)
            }
            else -> result.notImplemented()
        }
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
            "deleteFiles" -> {
                val uris = call.argument<List<String>>("uris") ?: emptyList()
                if (uris.isEmpty()) {
                    result.success(true)
                    return
                }
                deleteFiles(context, uris, result)
            }
            else -> result.notImplemented()
        }
    }

    private fun deleteFiles(context: Context, uris: List<String>, result: MethodChannel.Result) {
        val parsed = uris.mapNotNull { runCatching { Uri.parse(it) }.getOrNull() }

        // Android 11+ (API 30): use MediaStore.createDeleteRequest (system consent dialog).
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            try {
                val pending = MediaStore.createDeleteRequest(context.contentResolver, parsed)
                pendingDeleteResult = result
                startIntentSenderForResult(pending.intentSender, REQ_DELETE, null, 0, 0, 0)
                return
            } catch (e: Exception) {
                // Fall through to the direct-delete path below.
            }
        }

        // Fallback (older Android, or createDeleteRequest unavailable): delete via the
        // content resolver, and File.delete() for plain paths.
        var anyDeleted = false
        for (u in parsed) {
            val deleted = runCatching {
                if (u.scheme == "content") context.contentResolver.delete(u, null, null) > 0
                else false
            }.getOrDefault(false)
            anyDeleted = anyDeleted || deleted
        }
        for (path in uris) {
            if (path.startsWith("content://")) continue
            runCatching {
                val f = File(path)
                if (f.exists() && f.delete()) anyDeleted = true
            }
        }
        result.success(anyDeleted)
    }

    private fun handleEqualizer(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "initialize" -> {
                val sessionId = call.argument<Int>("sessionId") ?: 0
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
