import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

/// A single audio file reported by the platform scanner.
class ScannedTrack {
  const ScannedTrack({
    required this.path,
    required this.title,
    this.artist,
    this.displayName,
    this.durationSeconds,
    this.album,
    this.year,
    this.trackNumber,
    this.dateAdded,
    this.albumArtUri,
    this.albumId,
  });

  final String path;
  final String title;
  final String? artist;
  final String? displayName;
  final int? durationSeconds;
  final String? album;
  final int? year;
  final int? trackNumber;
  final int? dateAdded;
  final String? albumArtUri;
  final int? albumId;
}

/// Reads the device music library through the native MediaStore scanner.
///
/// The scanner only works on Android. On other platforms the methods are
/// no-ops that report an empty library.
class ScannerService {
  static const MethodChannel _channel = MethodChannel('niusic/scanner');
  static const EventChannel _events = EventChannel('niusic/scanner_events');

  /// True when the app can read on-device audio files.
  Future<bool> areScanGranted() async {
    try {
      return await _channel.invokeMethod<bool>('areScanGranted') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  ScannerService() {
    // The native side reports the answer to the permission dialog.
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'scanPermissionResult' &&
          !_permissionController.isClosed) {
        _permissionController.add(call.arguments == true);
      }
      return null;
    });
  }

  final StreamController<bool> _permissionController =
      StreamController<bool>.broadcast();

  /// Emits once when the user answers the media permission dialog.
  Stream<bool> get permissionResults => _permissionController.stream;

  Future<void> dispose() => _permissionController.close();

  /// Asks the OS for read access to audio files.
  ///
  /// Returns true when access was already granted, so no dialog appears and
  /// [permissionResults] will not emit. Otherwise subscribe to
  /// [permissionResults] before calling this to learn the answer.
  Future<bool> requestScanPermission() async {
    try {
      return await _channel.invokeMethod<bool>('requestScanPermission') ??
          false;
    } on MissingPluginException {
      // Not supported on this platform.
      return false;
    } on PlatformException {
      // Keep going; the UI can still offer a retry.
      return false;
    }
  }

  /// Returns every audio file the system indexes as music.
  Future<List<ScannedTrack>> scanLibrary() async {
    try {
      final raw = await _channel.invokeListMethod<Object?>('scanLibrary');
      if (raw == null) {
        return <ScannedTrack>[];
      }
      final out = <ScannedTrack>[];
      for (final entry in raw) {
        if (entry is! Map) {
          continue;
        }
        final path = entry['path'] as String?;
        if (path == null || path.isEmpty) {
          continue;
        }
        final durationMs = entry['duration'];
        out.add(
          ScannedTrack(
            path: path,
            title: (entry['title'] as String? ?? '').trim(),
            artist: (entry['artist'] as String? ?? '').trim(),
            displayName: (entry['name'] as String? ?? '').trim(),
            durationSeconds: durationMs is int
                ? (durationMs / 1000).round()
                : null,
            album: (entry['album'] as String?)?.trim(),
            year: entry['year'] is int ? entry['year'] as int : null,
            trackNumber: entry['track'] is int ? entry['track'] as int : null,
            dateAdded: entry['dateAdded'] is int
                ? entry['dateAdded'] as int
                : null,
            albumArtUri: entry['albumId'] is int && entry['albumId'] > 0
                ? 'content://media/external/audio/albumart/${entry['albumId']}'
                : null,
            albumId: entry['albumId'] is int && entry['albumId'] > 0
                ? entry['albumId'] as int
                : null,
          ),
        );
      }
      return out;
    } on MissingPluginException {
      return <ScannedTrack>[];
    } on PlatformException {
      return <ScannedTrack>[];
    }
  }

  static const MethodChannel _artworkChannel = MethodChannel('niusic/artwork');

  /// Reads album artwork bytes from the native MediaStore cache.
  Future<Uint8List?> getAlbumArt(int albumId) async {
    try {
      final encoded = await _artworkChannel.invokeMethod<String>(
        'getAlbumArt',
        <String, dynamic>{'id': albumId},
      );
      if (encoded == null || encoded.isEmpty) return null;
      return base64Decode(encoded);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Emits an event whenever the audio MediaStore changes.
  Stream<void> get changes {
    return _events.receiveBroadcastStream().map((_) {});
  }
}
