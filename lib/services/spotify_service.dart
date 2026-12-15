import 'dart:convert';

import 'package:http/http.dart' as http;

import 'library_import.dart';
import 'oauth.dart';

/// The access token was rejected. The caller should refresh and retry.
class SpotifyUnauthorized implements Exception {
  const SpotifyUnauthorized();

  @override
  String toString() => 'SpotifyUnauthorized';
}

/// A saved Spotify playlist shown in the import picker.
class SpotifyCollection {
  const SpotifyCollection({
    required this.id,
    required this.name,
    required this.total,
  });

  final String id;
  final String name;
  final int total;
}

/// Spotify Web API, read only. Tokens live on the device.
class SpotifyService {
  SpotifyService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String authorizeEndpoint =
      'https://accounts.spotify.com/authorize';
  static const String tokenEndpoint = 'https://accounts.spotify.com/api/token';
  static const String apiBase = 'https://api.spotify.com/v1';
  static const List<String> scopes = <String>[
    'user-library-read',
    'playlist-read-private',
    'playlist-read-collaborative',
  ];

  /// Loopback redirect used on desktop. Add it to the Spotify app settings.
  static const int desktopPort = 8888;
  static const String desktopRedirectUri =
      'http://127.0.0.1:$desktopPort/callback';

  Future<Map<String, dynamic>> _getJson(String path, String token) async {
    final response = await _client
        .get(
          Uri.parse('$apiBase$path'),
          headers: <String, String>{
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode == 401) {
      throw const SpotifyUnauthorized();
    }
    if (response.statusCode != 200) {
      throw StateError('spotify ${response.statusCode}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// One song from a Spotify track object, or null for local or missing ones.
  ImportedSong? songFromTrack(dynamic raw) {
    if (raw is! Map<String, dynamic>) {
      return null;
    }
    final title = raw['name'] as String?;
    if (title == null || title.trim().isEmpty) {
      return null;
    }
    final artists = raw['artists'];
    final artist = artists is List
        ? artists
              .whereType<Map<String, dynamic>>()
              .map((entry) => entry['name'] as String? ?? '')
              .where((name) => name.isNotEmpty)
              .join(', ')
        : '';
    final durationMs = raw['duration_ms'];
    return ImportedSong(
      title: title.trim(),
      artist: artist,
      durationSeconds: durationMs is num && durationMs > 0
          ? (durationMs / 1000).round()
          : null,
    );
  }

  Future<List<ImportedSong>> _paged(
    String path,
    String token, {
    required int max,
  }) async {
    final out = <ImportedSong>[];
    var offset = 0;
    const pageSize = 50;
    while (out.length < max) {
      final separator = path.contains('?') ? '&' : '?';
      final page = await _getJson(
        '$path${separator}limit=$pageSize&offset=$offset',
        token,
      );
      final items = page['items'] as List<dynamic>? ?? const <dynamic>[];
      if (items.isEmpty) {
        break;
      }
      for (final item in items) {
        if (item is! Map<String, dynamic>) {
          continue;
        }
        final song = songFromTrack(item['track']);
        if (song != null) {
          out.add(song);
        }
      }
      if (page['next'] == null) {
        break;
      }
      offset += pageSize;
    }
    return out;
  }

  /// Display name of the logged-in user, or null when unavailable.
  Future<String?> profileName(String token) async {
    final me = await _getJson('/me', token);
    final name = me['display_name'] as String?;
    return name == null || name.trim().isEmpty ? null : name.trim();
  }

  /// Liked songs from the user's library.
  Future<List<ImportedSong>> likedSongs(String token, {int max = 500}) {
    return _paged('/me/tracks', token, max: max);
  }

  /// The user's saved playlists.
  Future<List<SpotifyCollection>> playlists(String token) async {
    final page = await _getJson('/me/playlists?limit=50', token);
    final items = page['items'] as List<dynamic>? ?? const <dynamic>[];
    return <SpotifyCollection>[
      for (final item in items)
        if (item is Map<String, dynamic> && item['id'] is String)
          SpotifyCollection(
            id: item['id'] as String,
            name: item['name'] as String? ?? '',
            total: item['tracks'] is Map && item['tracks']['total'] is int
                ? item['tracks']['total'] as int
                : 0,
          ),
    ];
  }

  /// Tracks of one playlist.
  Future<List<ImportedSong>> playlistTracks(
    String token,
    String playlistId, {
    int max = 1000,
  }) {
    return _paged('/playlists/$playlistId/tracks', token, max: max);
  }

  /// Exchanges an authorization code using this service's client. Used by the
  /// Android custom scheme login, where the code arrives through an intent.
  Future<OAuthToken> completeLogin({
    required String code,
    required String verifier,
    required String redirectUri,
    required String clientId,
  }) {
    return exchangeCode(
      client: _client,
      tokenEndpoint: tokenEndpoint,
      clientId: clientId,
      code: code,
      verifier: verifier,
      redirectUri: redirectUri,
    );
  }

  /// Refreshes [current] with the provider token endpoint.
  Future<OAuthToken> refresh(OAuthToken current, String clientId) {
    return refreshToken(
      client: _client,
      tokenEndpoint: tokenEndpoint,
      clientId: clientId,
      current: current,
    );
  }

  void dispose() {
    _client.close();
  }
}
