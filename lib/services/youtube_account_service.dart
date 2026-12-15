import 'dart:convert';

import 'package:http/http.dart' as http;

import 'library_import.dart';
import 'oauth.dart';

/// The Google access token was rejected.
class YoutubeUnauthorized implements Exception {
  const YoutubeUnauthorized();
}

/// One playlist in the user's YouTube account.
class YoutubePlaylist {
  const YoutubePlaylist({
    required this.id,
    required this.name,
    required this.total,
  });

  final String id;
  final String name;
  final int total;
}

/// Google account access to the YouTube library, read only. Tokens stay on
/// the device.
class YoutubeAccountService {
  YoutubeAccountService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  static const String authorizeEndpoint =
      'https://accounts.google.com/o/oauth2/v2/auth';
  static const String tokenEndpoint = 'https://oauth2.googleapis.com/token';
  static const String apiBase = 'https://www.googleapis.com/youtube/v3';
  static const List<String> scopes = <String>[
    'https://www.googleapis.com/auth/youtube.readonly',
  ];

  /// Google only returns a refresh token with offline access, and repeats the
  /// consent screen so a new token is issued every time.
  static const Map<String, String> authParams = <String, String>{
    'access_type': 'offline',
    'prompt': 'consent',
  };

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
      throw const YoutubeUnauthorized();
    }
    if (response.statusCode != 200) {
      throw StateError('youtube ${response.statusCode}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// Title of the logged-in user's channel, or null when unavailable.
  Future<String?> channelName(String token) async {
    final page = await _getJson('/channels?part=snippet&mine=true', token);
    final items = page['items'] as List<dynamic>? ?? const <dynamic>[];
    if (items.isEmpty || items.first is! Map<String, dynamic>) {
      return null;
    }
    final snippet = (items.first as Map<String, dynamic>)['snippet'];
    if (snippet is! Map<String, dynamic>) {
      return null;
    }
    final title = snippet['title'] as String?;
    return title == null || title.trim().isEmpty ? null : title.trim();
  }

  /// The user's own playlists, which include YouTube Music playlists.
  Future<List<YoutubePlaylist>> playlists(String token, {int max = 50}) async {
    final page = await _getJson(
      '/playlists?part=snippet,contentDetails&mine=true&maxResults=$max',
      token,
    );
    final items = page['items'] as List<dynamic>? ?? const <dynamic>[];
    final out = <YoutubePlaylist>[];
    for (final item in items) {
      if (item is! Map<String, dynamic>) {
        continue;
      }
      final id = item['id'] as String?;
      if (id == null || id.isEmpty) {
        continue;
      }
      final snippet = item['snippet'];
      final content = item['contentDetails'];
      out.add(
        YoutubePlaylist(
          id: id,
          name: snippet is Map ? snippet['title'] as String? ?? '' : '',
          total: content is Map && content['itemCount'] is int
              ? content['itemCount'] as int
              : 0,
        ),
      );
    }
    return out;
  }

  /// Songs of one playlist, paged until [max] or the end.
  Future<List<ImportedSong>> playlistItems(
    String token,
    String playlistId, {
    int max = 500,
  }) async {
    final out = <ImportedSong>[];
    String? pageToken;
    while (out.length < max) {
      final page = await _getJson(
        '/playlistItems?part=snippet&playlistId=$playlistId&maxResults=50'
        '${pageToken == null ? '' : '&pageToken=$pageToken'}',
        token,
      );
      final items = page['items'] as List<dynamic>? ?? const <dynamic>[];
      for (final item in items) {
        if (item is! Map<String, dynamic>) {
          continue;
        }
        final snippet = item['snippet'];
        if (snippet is! Map<String, dynamic>) {
          continue;
        }
        final title = snippet['title'] as String?;
        if (title == null ||
            title.isEmpty ||
            title == 'Deleted video' ||
            title == 'Private video') {
          continue;
        }
        final artist = snippet['videoOwnerChannelTitle'] as String? ?? '';
        out.add(ImportedSong(title: title, artist: artist));
      }
      pageToken = page['nextPageToken'] as String?;
      if (pageToken == null) {
        break;
      }
    }
    return out;
  }

  static const String revokeEndpoint = 'https://oauth2.googleapis.com/revoke';

  /// Revokes an access or refresh token at Google. Best effort: a network
  /// failure must never block a local disconnect.
  Future<void> revoke(String token) async {
    try {
      await _client
          .post(
            Uri.parse(revokeEndpoint),
            headers: <String, String>{
              'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: <String, String>{'token': token},
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      // Offline or already revoked.
    }
  }

  Future<OAuthToken> completeLogin({
    required String code,
    required String verifier,
    required String redirectUri,
    required String clientId,
    required String clientSecret,
  }) {
    return exchangeCode(
      client: _client,
      tokenEndpoint: tokenEndpoint,
      clientId: clientId,
      clientSecret: clientSecret,
      code: code,
      verifier: verifier,
      redirectUri: redirectUri,
    );
  }

  Future<OAuthToken> refresh(
    OAuthToken current,
    String clientId,
    String clientSecret,
  ) {
    return refreshToken(
      client: _client,
      tokenEndpoint: tokenEndpoint,
      clientId: clientId,
      clientSecret: clientSecret,
      current: current,
    );
  }

  void dispose() {
    _client.close();
  }
}
