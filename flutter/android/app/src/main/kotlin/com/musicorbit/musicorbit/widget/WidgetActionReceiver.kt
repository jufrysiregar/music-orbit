package com.musicorbit.musicorbit.widget

import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.media.session.PlaybackState
import android.os.Handler
import android.os.Looper
import android.support.v4.media.MediaBrowserCompat
import android.support.v4.media.session.MediaControllerCompat
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Receives transport taps from [MusicWidgetReceiver] and forwards them to the active media
 * session published by `audio_service` (class com.ryanheise.audioservice.AudioService, a
 * MediaBrowserServiceCompat). Keeps the widget working even when the Flutter UI is
 * backgrounded, mirroring the KMP `WidgetActionReceiver`.
 *
 * Runs fully asynchronously via goAsync() so it never blocks the main thread. A single
 * AtomicBoolean guard ensures pendingResult.finish() is called EXACTLY once — calling it
 * twice (once from the connect callback, once from the safety timeout) throws
 * "Receiver already finished" and crashes the widget tap (the "app isn't working" popup).
 */
class WidgetActionReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.getStringExtra(EXTRA_ACTION) ?: intent.action ?: return
        if (action !in setOf(ACTION_PREV, ACTION_TOGGLE, ACTION_NEXT)) return

        val pendingResult = goAsync()
        val finished = AtomicBoolean(false)
        val appContext = context.applicationContext

        fun finishOnce() {
            if (finished.compareAndSet(false, true)) {
                try { pendingResult.finish() } catch (_: Exception) {}
            }
        }

        val handler = Handler(Looper.getMainLooper())
        var browserRef: MediaBrowserCompat? = null

        val callback = object : MediaBrowserCompat.ConnectionCallback() {
            override fun onConnected() {
                val browser = browserRef
                try {
                    if (browser != null) {
                        val controller = MediaControllerCompat(appContext, browser.sessionToken)
                        when (action) {
                            ACTION_PREV -> controller.transportControls.skipToPrevious()
                            ACTION_NEXT -> controller.transportControls.skipToNext()
                            ACTION_TOGGLE -> {
                                val state = controller.playbackState?.state
                                if (state == PlaybackState.STATE_PLAYING) controller.transportControls.pause()
                                else controller.transportControls.play()
                            }
                        }
                    }
                } catch (_: Exception) {
                } finally {
                    runCatching { browser?.disconnect() }
                    // Do NOT refresh the widget here: the shared prefs are still the pre-command
                    // values at this instant. The Dart OrbitAudioHandler publishes the new
                    // track/play-state to home_widget (which redraws the widget) once the
                    // transport actually takes effect, so the widget shows the correct song.
                    finishOnce()
                }
            }

            override fun onConnectionFailed() {
                runCatching { browserRef?.disconnect() }
                finishOnce()
            }
        }

        val browser = try {
            MediaBrowserCompat(appContext, ComponentName(appContext, AUDIO_SERVICE_CLASS), callback, null)
        } catch (_: Throwable) {
            finishOnce()
            return
        }
        browserRef = browser
        runCatching { browser.connect() }

        // Safety timeout so the receiver never hangs if connect never resolves.
        handler.postDelayed({
            runCatching { if (browser.isConnected) browser.disconnect() }
            finishOnce()
        }, 3000)
    }

    companion object {
        const val ACTION_PREV = "com.musicorbit.musicorbit.WIDGET_PREV"
        const val ACTION_TOGGLE = "com.musicorbit.musicorbit.WIDGET_TOGGLE"
        const val ACTION_NEXT = "com.musicorbit.musicorbit.WIDGET_NEXT"
        const val EXTRA_ACTION = "mo_action"
        private const val AUDIO_SERVICE_CLASS = "com.ryanheise.audioservice.AudioService"
    }
}
