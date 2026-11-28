package com.musicorbit.musicorbit.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.util.Log
import android.widget.RemoteViews
import com.musicorbit.musicorbit.MainActivity
import com.musicorbit.musicorbit.R

/**
 * Home-screen mini-player widget (RemoteViews port of the KMP Glance `MusicWidget`).
 *
 * Renders purely from the shared [SharedPreferences] that `home_widget` writes from Dart
 * (file name "HomeWidgetPreferences"): title, artist, play state. Transport buttons dispatch
 * to [WidgetActionReceiver]; tapping anywhere else on the card (root, art, song info) opens
 * the app through the safe launcher intent.
 */
class MusicWidgetReceiver : AppWidgetProvider() {

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (id in appWidgetIds) updateWidget(context, appWidgetManager, id)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_REFRESH) {
            val mgr = AppWidgetManager.getInstance(context)
            val ids = mgr.getAppWidgetIds(ComponentName(context, MusicWidgetReceiver::class.java))
            for (id in ids) updateWidget(context, mgr, id)
        }
    }

    companion object {
        const val ACTION_REFRESH = "com.musicorbit.musicorbit.action.WIDGET_REFRESH"

        private const val PREFS = "HomeWidgetPreferences"
        private const val KEY_TITLE = "mo_title"
        private const val KEY_ARTIST = "mo_artist"
        private const val KEY_PLAYING = "mo_playing"
        private const val KEY_HAS_SONG = "mo_has_song"
        private const val KEY_ART_URI = "mo_art_uri"
        private const val KEY_BG = "mo_bg"
        private const val KEY_TEXT = "mo_text"
        private const val KEY_TEXT2 = "mo_text2"
        private const val KEY_ICON = "mo_icon"
        private const val KEY_BTN_BG = "mo_btn_bg"

        fun updateWidget(context: Context, mgr: AppWidgetManager, widgetId: Int) {
            // Any failure here must NEVER crash the launcher / receiver process.
            try {
                updateWidgetInternal(context, mgr, widgetId)
            } catch (t: Throwable) {
                Log.e("MusicWidget", "updateWidget failed", t)
            }
        }

        private fun updateWidgetInternal(context: Context, mgr: AppWidgetManager, widgetId: Int) {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val hasSong = prefs.getBoolean(KEY_HAS_SONG, false)
            val title = if (hasSong) prefs.getString(KEY_TITLE, "") ?: "Music Orbit" else "Music Orbit"
            val artist = if (hasSong) prefs.getString(KEY_ARTIST, "") ?: "Tap play to start" else "Tap play to start"
            val isPlaying = prefs.getBoolean(KEY_PLAYING, false)

            val views = RemoteViews(context.packageName, R.layout.widget_layout)
            views.setTextViewText(R.id.widget_title, title)
            views.setTextViewText(R.id.widget_artist, artist)

            // Theme colors pushed from Dart (ARGB ints). Fall back to readable defaults.
            // NOTE: home_widget writes Dart ints into SharedPreferences as **Long** (ARGB
            // values exceed Int.MAX_VALUE), so prefs.getInt(...) throws ClassCastException
            // ("Long cannot be cast to Integer") and force-closes the widget. Read them
            // through the type-safe helper instead.
            val bg = prefs.getSafeInt(KEY_BG, 0xFF12151C.toInt())
            val titleColor = prefs.getSafeInt(KEY_TEXT, 0xFFFFFFFF.toInt())
            val artistColor = prefs.getSafeInt(KEY_TEXT2, 0xFFB8B5C9.toInt())
            val iconColor = prefs.getSafeInt(KEY_ICON, 0xFF00F0FF.toInt())
            val btnBg = prefs.getSafeInt(KEY_BTN_BG, 0xFF2A3140.toInt())

            views.setInt(R.id.widget_root, "setBackgroundColor", bg)
            views.setInt(R.id.album_art, "setBackgroundColor", btnBg)
            views.setInt(R.id.btn_prev, "setBackgroundColor", btnBg)
            views.setInt(R.id.btn_play_pause, "setBackgroundColor", btnBg)
            views.setInt(R.id.btn_next, "setBackgroundColor", btnBg)
            views.setTextColor(R.id.widget_title, titleColor)
            views.setTextColor(R.id.widget_artist, artistColor)
            views.setInt(R.id.btn_prev, "setColorFilter", iconColor)
            views.setInt(R.id.btn_play_pause, "setColorFilter", iconColor)
            views.setInt(R.id.btn_next, "setColorFilter", iconColor)

            views.setImageViewResource(
                R.id.btn_play_pause,
                if (isPlaying) R.drawable.ic_widget_pause else R.drawable.ic_widget_play
            )

            // Album art: decode the active song's content uri, downsampled to keep the
            // RemoteViews bitmap small (avoids TransactionTooLargeException / OOM crashes).
            val artUri = if (hasSong) prefs.getString(KEY_ART_URI, null) else null
            val art = loadAlbumArt(context, artUri, 128)
            if (art != null) {
                views.setImageViewBitmap(R.id.widget_art, art)
            } else {
                views.setImageViewResource(R.id.widget_art, R.drawable.ic_stat_music)
            }

            // Whole card opens the app (root + art + song-info area), while the transport
            // buttons keep their own action PendingIntents so they never overlap.
            val openApp = openAppPending(context)
            views.setOnClickPendingIntent(R.id.widget_root, openApp)
            views.setOnClickPendingIntent(R.id.album_art, openApp)
            views.setOnClickPendingIntent(R.id.widget_info, openApp)
            views.setOnClickPendingIntent(R.id.widget_title, openApp)
            views.setOnClickPendingIntent(R.id.widget_artist, openApp)
            views.setOnClickPendingIntent(R.id.btn_prev, controlPending(context, WidgetActionReceiver.ACTION_PREV, 101))
            views.setOnClickPendingIntent(R.id.btn_play_pause, controlPending(context, WidgetActionReceiver.ACTION_TOGGLE, 102))
            views.setOnClickPendingIntent(R.id.btn_next, controlPending(context, WidgetActionReceiver.ACTION_NEXT, 103))

            mgr.updateAppWidget(widgetId, views)
        }

        /**
         * Type-safe numeric read from SharedPreferences: `home_widget` stores Dart ints as
         * **Long**, older code may have stored Int, and a string is tolerated too — none of
         * them may throw ClassCastException back into the widget update path.
         */
        private fun SharedPreferences.getSafeInt(key: String, defaultValue: Int = 0): Int {
            val value = all[key] ?: return defaultValue
            return when (value) {
                is Int -> value
                is Long -> value.toInt()
                is String -> value.toIntOrNull() ?: defaultValue
                else -> defaultValue
            }
        }

        /** Decode a content:// or file album-art URI into a downscaled bitmap; null on failure. */
        private fun loadAlbumArt(context: Context, uri: String?, maxPx: Int): Bitmap? {
            if (uri.isNullOrBlank()) return null
            return try {
                val parsed = Uri.parse(uri)
                // First pass: read bounds only.
                val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                context.contentResolver.openInputStream(parsed)?.use {
                    BitmapFactory.decodeStream(it, null, bounds)
                }
                if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null
                var sample = 1
                val largest = maxOf(bounds.outWidth, bounds.outHeight)
                while (largest / sample > maxPx) sample *= 2
                // Second pass: decode downsampled.
                val opts = BitmapFactory.Options().apply { inSampleSize = sample }
                context.contentResolver.openInputStream(parsed)?.use {
                    BitmapFactory.decodeStream(it, null, opts)
                }
            } catch (_: Throwable) {
                null
            }
        }

        /**
         * Safe launch intent: use the official launcher intent of the app so tapping the
         * widget works for a COLD start (app fully killed / rebooted) and just resumes the
         * existing task when the app is in the background. Launching MainActivity directly
         * with an explicit CLEAR_TOP intent is what could force-close the app.
         */
        private fun openAppPending(context: Context): PendingIntent {
            val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)?.apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED
            } ?: Intent(context, MainActivity::class.java).apply {
                action = Intent.ACTION_MAIN
                addCategory(Intent.CATEGORY_LAUNCHER)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            return PendingIntent.getActivity(
                context, 0, launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        private fun controlPending(context: Context, action: String, reqCode: Int): PendingIntent {
            val intent = Intent(context, WidgetActionReceiver::class.java).apply {
                this.action = action
                putExtra(WidgetActionReceiver.EXTRA_ACTION, action)
            }
            return PendingIntent.getBroadcast(
                context, reqCode, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }
    }
}
