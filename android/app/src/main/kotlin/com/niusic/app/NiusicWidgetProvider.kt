package com.niusic.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.view.KeyEvent
import android.widget.RemoteViews

/** Home screen widget. Shows the current track and sends media buttons to the audio service. */
class NiusicWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val title = prefs.getString("flutter.widget_title", null) ?: "Niusic"
        val artist = prefs.getString("flutter.widget_artist", null) ?: "Tap to open"
        val playing = prefs.getString("flutter.widget_playing", "false") == "true"
        val albumId = prefs.getString("flutter.widget_album", null)?.toLongOrNull() ?: 0L
        val targetPx = (84 * context.resources.displayMetrics.density).toInt()
        val art = if (albumId > 0) loadAlbumArt(context, albumId, targetPx) else null

        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_niusic)
            views.setTextViewText(R.id.widget_title, title)
            views.setTextViewText(R.id.widget_artist, artist)
            if (art != null) {
                views.setImageViewBitmap(R.id.widget_album, art)
            } else {
                views.setImageViewResource(R.id.widget_album, R.mipmap.ic_launcher)
            }
            views.setImageViewResource(
                R.id.widget_button_play,
                if (playing) android.R.drawable.ic_media_pause else android.R.drawable.ic_media_play
            )

            // Open the app when the user taps the header area.
            val open = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
            }
            views.setOnClickPendingIntent(
                R.id.widget_title,
                activityPendingIntent(context, 1, open)
            )
            views.setOnClickPendingIntent(
                R.id.widget_album,
                activityPendingIntent(context, 2, open)
            )

            views.setOnClickPendingIntent(
                R.id.widget_button_prev,
                mediaButtonPendingIntent(context, 3, KeyEvent.KEYCODE_MEDIA_PREVIOUS)
            )
            views.setOnClickPendingIntent(
                R.id.widget_button_play,
                mediaButtonPendingIntent(context, 4, KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE)
            )
            views.setOnClickPendingIntent(
                R.id.widget_button_next,
                mediaButtonPendingIntent(context, 5, KeyEvent.KEYCODE_MEDIA_NEXT)
            )

            appWidgetManager.updateAppWidget(id, views)
        }
    }

    /** Decodes MediaStore artwork downscaled to the widget size. */
    private fun loadAlbumArt(context: Context, albumId: Long, targetPx: Int): Bitmap? {
        return try {
            val uri = Uri.parse("content://media/external/audio/albumart/$albumId")
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            context.contentResolver.openInputStream(uri)?.use {
                BitmapFactory.decodeStream(it, null, bounds)
            }
            if (bounds.outWidth <= 0) {
                return null
            }
            var sample = 1
            while (bounds.outWidth / (sample * 2) >= targetPx) {
                sample *= 2
            }
            val options = BitmapFactory.Options().apply { inSampleSize = sample }
            context.contentResolver.openInputStream(uri)?.use {
                BitmapFactory.decodeStream(it, null, options)
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun mediaButtonPendingIntent(
        context: Context,
        requestCode: Int,
        keyCode: Int
    ): PendingIntent {
        val intent = Intent(Intent.ACTION_MEDIA_BUTTON).apply {
            setPackage(context.packageName)
            setClassName(context, "com.ryanheise.audioservice.MediaButtonReceiver")
            putExtra(Intent.EXTRA_KEY_EVENT, KeyEvent(KeyEvent.ACTION_DOWN, keyCode))
        }
        return broadcastPendingIntent(context, requestCode, intent)
    }

    private fun activityPendingIntent(context: Context, requestCode: Int, intent: Intent): PendingIntent {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.getActivity(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            )
        } else {
            @Suppress("DEPRECATION")
            PendingIntent.getActivity(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT
            )
        }
    }

    private fun broadcastPendingIntent(
        context: Context,
        requestCode: Int,
        intent: Intent
    ): PendingIntent {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.getBroadcast(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            )
        } else {
            @Suppress("DEPRECATION")
            PendingIntent.getBroadcast(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT
            )
        }
    }
}
