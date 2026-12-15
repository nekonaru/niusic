package com.niusic.app

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.database.ContentObserver
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.MediaStore
import android.provider.Settings
import android.util.Base64
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import com.ryanheise.audioservice.AudioServiceActivity
import java.io.File
import java.util.concurrent.Executors

/**
 * Handles the widget update channel, the notification permission channel, and
 * the device music scanner. The scanner queries MediaStore for on-device
 * audio files and emits an event whenever the audio MediaStore changes so a
 * running app can pick up new files in real time.
 */
class MainActivity : AudioServiceActivity() {
    private val channelName = "niusic/widget"
    private val permissionChannel = "niusic/permission"
    private val scannerChannel = "niusic/scanner"
    private val scannerEventsChannel = "niusic/scanner_events"
    private val intentChannelName = "niusic/intent"
    private val artworkChannelName = "niusic/artwork"

    // Disk and MediaStore work never runs on the UI thread.
    private val ioExecutor = Executors.newSingleThreadExecutor()
    private var intentChannel: MethodChannel? = null
    private var scannerChannelRef: MethodChannel? = null

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        handleIncomingAudio(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        // singleTop: opening an audio file while the app runs lands here,
        // not in onCreate.
        handleIncomingAudio(intent)
    }

    /** Audio URI from a VIEW (file manager) or SEND (share sheet) intent. */
    private fun incomingUri(incoming: Intent?): Uri? {
        if (incoming == null) return null
        return when (incoming.action) {
            Intent.ACTION_VIEW -> incoming.data
            Intent.ACTION_SEND -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                incoming.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
            } else {
                @Suppress("DEPRECATION")
                incoming.getParcelableExtra(Intent.EXTRA_STREAM) as? Uri
            }
            else -> null
        }
    }

    private fun handleIncomingAudio(incoming: Intent?) {
        val uri = incomingUri(incoming) ?: return
        if (uri.scheme == "niusic-oauth") {
            // OAuth redirect: hand the full URL back to the login flow.
            intentChannel?.invokeMethod("oauthRedirect", uri.toString(), null)
            return
        }
        ioExecutor.execute {
            try {
                val dir = File(filesDir, "incoming")
                dir.mkdirs()
                // Stable name per URI, so reopening the same file does not
                // create a duplicate copy and a duplicate library entry.
                val name = "incoming_" +
                    Integer.toHexString(uri.toString().hashCode()) + ".audio"
                val dest = File(dir, name)
                if (!dest.exists()) {
                    contentResolver.openInputStream(uri)?.use { input ->
                        dest.outputStream().use { output -> input.copyTo(output) }
                    } ?: return@execute
                }
                getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
                    .edit()
                    .putString("flutter.pending_audio", dest.absolutePath)
                    .apply()
                runOnUiThread {
                    intentChannel?.invokeMethod("incoming", dest.absolutePath, null)
                }
            } catch (_: Exception) {
                // Unreadable URI, ignore.
            }
        }
    }

    private var audioObserver: ContentObserver? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "update" -> {
                        val manager = AppWidgetManager.getInstance(this)
                        val ids = manager.getAppWidgetIds(
                            ComponentName(this, NiusicWidgetProvider::class.java)
                        )
                        val intent = Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE).apply {
                            component = ComponentName(this@MainActivity, NiusicWidgetProvider::class.java)
                            putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                        }
                        sendBroadcast(intent)
                        val playlistIds = manager.getAppWidgetIds(
                            ComponentName(this, NiusicPlaylistsWidgetProvider::class.java)
                        )
                        val playlistIntent =
                            Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE).apply {
                                component = ComponentName(
                                    this@MainActivity,
                                    NiusicPlaylistsWidgetProvider::class.java
                                )
                                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, playlistIds)
                            }
                        sendBroadcast(playlistIntent)
                        result.success(ids.size + playlistIds.size)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, permissionChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "areNotificationsGranted" -> {
                        result.success(
                            Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
                                checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) ==
                                PackageManager.PERMISSION_GRANTED
                        )
                    }
                    "requestNotifications" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            requestPermissions(
                                arrayOf(android.Manifest.permission.POST_NOTIFICATIONS),
                                1001
                            )
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "niusic/battery")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isIgnoring" -> {
                        val power = getSystemService(POWER_SERVICE) as PowerManager
                        result.success(
                            power.isIgnoringBatteryOptimizations(packageName)
                        )
                    }
                    "openSettings" -> {
                        try {
                            startActivity(
                                Intent(
                                    Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                                    Uri.parse("package:$packageName")
                                )
                            )
                        } catch (_: Exception) {
                            // Fallback: the full battery optimization list.
                            try {
                                startActivity(
                                    Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                                )
                            } catch (_: Exception) {
                                // Nothing to open on this device.
                            }
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        val intentChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            intentChannelName
        )
        this.intentChannel = intentChannel
        intentChannel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "openUrl" -> {
                        val url = call.argument<String>("url")
                        if (url != null) {
                            try {
                                startActivity(
                                    Intent(Intent.ACTION_VIEW, Uri.parse(url))
                                )
                            } catch (_: Exception) {
                                // No browser available.
                            }
                        }
                        result.success(null)
                    }
                    "getPending" -> {
                        val prefs = getSharedPreferences(
                            "FlutterSharedPreferences",
                            MODE_PRIVATE
                        )
                        val path = prefs.getString("flutter.pending_audio", null)
                        if (path != null) {
                            prefs.edit().remove("flutter.pending_audio").apply()
                        }
                        result.success(path)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, artworkChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getAlbumArt" -> {
                        val id = call.argument<Long>("id")
                        if (id == null || id <= 0) {
                            result.success(null)
                        } else {
                            // Reading artwork touches disk, keep it off the UI thread.
                            ioExecutor.execute {
                                val art = readAlbumArt(id)
                                runOnUiThread { result.success(art) }
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        val scanner = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            scannerChannel
        )
        scannerChannelRef = scanner
        scanner.setMethodCallHandler { call, result ->
                when (call.method) {
                    "areScanGranted" -> result.success(areScanGranted())
                    "requestScanPermission" -> {
                        if (areScanGranted()) {
                            result.success(true)
                        } else {
                            requestPermissions(arrayOf(audioPermission()), 1002)
                            result.success(false)
                        }
                    }
                    "scanLibrary" -> {
                        // A full MediaStore query can take seconds on big
                        // libraries, so it runs on the IO executor.
                        ioExecutor.execute {
                            try {
                                val scanned = scanLibrary()
                                runOnUiThread { result.success(scanned) }
                            } catch (e: Exception) {
                                runOnUiThread {
                                    result.error("scan_failed", e.message, null)
                                }
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, scannerEventsChannel)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    if (audioObserver != null) {
                        return
                    }
                    audioObserver = object : ContentObserver(Handler(Looper.getMainLooper())) {
                        override fun onChange(selfChange: Boolean) {
                            events.success("changed")
                        }

                        override fun onChange(selfChange: Boolean, uri: Uri?) {
                            events.success("changed")
                        }
                    }
                    contentResolver.registerContentObserver(
                        MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                        true,
                        audioObserver!!
                    )
                }

                override fun onCancel(arguments: Any?) {
                    audioObserver?.let { contentResolver.unregisterContentObserver(it) }
                    audioObserver = null
                }
            })
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 1002) {
            // Tell Dart the answer instead of making it poll.
            scannerChannelRef?.invokeMethod(
                "scanPermissionResult",
                areScanGranted(),
                null
            )
        }
    }

    private fun audioPermission(): String {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            android.Manifest.permission.READ_MEDIA_AUDIO
        } else {
            android.Manifest.permission.READ_EXTERNAL_STORAGE
        }
    }

    private fun areScanGranted(): Boolean {
        return checkSelfPermission(audioPermission()) == PackageManager.PERMISSION_GRANTED
    }

    private fun readAlbumArt(albumId: Long): String? {
        return try {
            val uri = Uri.parse("content://media/external/audio/albumart/$albumId")
            contentResolver.openInputStream(uri)?.use { input ->
                Base64.encodeToString(input.readBytes(), Base64.NO_WRAP)
            }
        } catch (_: Exception) {
            null
        }
    }

    /**
     * Queries every on-device audio file that the MediaStore marks as music.
     * Returns maps with path, title, artist, display name and duration in
     * milliseconds. Runs on the calling thread; callers should keep the result
     * set small enough to avoid blocking the UI.
     */
    private fun scanLibrary(): List<Map<String, Any?>> {
        val projection = arrayOf(
            MediaStore.Audio.Media.DATA,
            MediaStore.Audio.Media.DISPLAY_NAME,
            MediaStore.Audio.Media.TITLE,
            MediaStore.Audio.Media.ARTIST,
            MediaStore.Audio.Media.ALBUM,
            MediaStore.Audio.Media.YEAR,
            MediaStore.Audio.Media.TRACK,
            MediaStore.Audio.Media.ALBUM_ID,
            MediaStore.Audio.Media.DATE_ADDED,
            MediaStore.Audio.Media.DURATION
        )
        val selection = "${MediaStore.Audio.Media.IS_MUSIC} != 0"
        val sortOrder = "${MediaStore.Audio.Media.TITLE} COLLATE NOCASE ASC"
        val out = ArrayList<Map<String, Any?>>()
        contentResolver.query(
            MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
            projection,
            selection,
            null,
            sortOrder
        )?.use { cursor ->
            val pathCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.DATA)
            val nameCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.DISPLAY_NAME)
            val titleCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.TITLE)
            val artistCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.ARTIST)
            val albumCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.ALBUM)
            val yearCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.YEAR)
            val trackCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.TRACK)
            val dateCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.DATE_ADDED)
            val albumIdCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.ALBUM_ID)
            val durationCol = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.DURATION)
            while (cursor.moveToNext()) {
                val path = cursor.getString(pathCol) ?: continue
                // Skip empty paths; some cloud-only entries have no local file.
                if (path.isBlank()) {
                    continue
                }
                val title = cursor.getString(titleCol)?.trim().orEmpty()
                val artist = cursor.getString(artistCol)?.trim().orEmpty()
                out.add(
                    mapOf(
                        "path" to path,
                        "name" to (cursor.getString(nameCol)?.trim() ?: ""),
                        "title" to title,
                        "artist" to artist,
                        "album" to (cursor.getString(albumCol)?.trim() ?: ""),
                        "year" to cursor.getInt(yearCol),
                        "track" to cursor.getInt(trackCol),
                        "dateAdded" to cursor.getLong(dateCol),
                        "albumId" to cursor.getLong(albumIdCol),
                        "duration" to cursor.getLong(durationCol)
                    )
                )
            }
        }
        return out
    }
}
