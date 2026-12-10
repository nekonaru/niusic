import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/lyrics.dart';

/// Lyrics from LRCLIB (public, no key, HTTPS).
class LyricsService {
  LyricsService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<LyricsResult?> fetch(String title, String artist) async {
    final fromLrclib = await _fetchLrclib(title, artist);
    if (fromLrclib != null) {
      return fromLrclib;
    }
    // LRCLIB has no entry (or is down). Try the plain lyrics fallback.
    return _fetchLyricsOvh(title, artist);
  }

  Future<LyricsResult?> _fetchLrclib(String title, String artist) async {
    try {
      final query = Uri.encodeQueryComponent('$title $artist'.trim());
      final uri = Uri.parse('https://lrclib.net/api/search?q=$query');
      final res = await _client
          .get(
            uri,
            headers: <String, String>{'User-Agent': 'Niusic/0.5 (Flutter)'},
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        return null;
      }
      final decoded = jsonDecode(res.body) as List<dynamic>;
      if (decoded.isEmpty) {
        return null;
      }
      final best = decoded.first as Map<String, dynamic>;
      final plain = best['plainLyrics'] as String?;
      final synced = best['syncedLyrics'] as String?;
      if ((plain == null || plain.trim().isEmpty) &&
          (synced == null || synced.trim().isEmpty)) {
        return null;
      }
      return LyricsResult(
        title: best['trackName'] as String? ?? title,
        artist: best['artistName'] as String? ?? artist,
        plainLyrics: plain,
        syncedLyrics: synced,
      );
    } catch (_) {
      return null;
    }
  }

  /// Plain lyrics fallback from lyrics.ovh (public, no key).
  Future<LyricsResult?> _fetchLyricsOvh(String title, String artist) async {
    if (artist.trim().isEmpty || title.trim().isEmpty) {
      return null;
    }
    try {
      final uri = Uri.parse(
        'https://api.lyrics.ovh/v1/${Uri.encodeComponent(artist)}/'
        '${Uri.encodeComponent(title)}',
      );
      final res = await _client
          .get(uri, headers: <String, String>{'User-Agent': 'Niusic (Flutter)'})
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        return null;
      }
      final decoded = jsonDecode(res.body);
      final lyrics = decoded is Map<String, dynamic>
          ? decoded['lyrics'] as String?
          : null;
      if (lyrics == null || lyrics.trim().isEmpty) {
        return null;
      }
      return LyricsResult(
        title: title,
        artist: artist,
        plainLyrics: lyrics.trim(),
        syncedLyrics: null,
      );
    } catch (_) {
      return null;
    }
  }

  /// Index of the line to highlight at [position], or -1 if none yet.
  static int activeLineIndex(List<SyncedLine> lines, Duration position) {
    if (lines.isEmpty) {
      return -1;
    }
    int low = 0;
    int high = lines.length - 1;
    int answer = -1;
    while (low <= high) {
      final mid = (low + high) ~/ 2;
      if (lines[mid].time <= position) {
        answer = mid;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    return answer;
  }

  List<SyncedLine> parseSynced(String synced) {
    final lines = <SyncedLine>[];
    final pattern = RegExp(r'\[(\d+):(\d{2})(?:[.:](\d{2}))?\]\s*(.*)');
    for (final raw in synced.split('\n')) {
      final m = pattern.firstMatch(raw.trim());
      if (m == null) {
        continue;
      }
      final minutes = int.parse(m.group(1)!);
      final seconds = int.parse(m.group(2)!);
      final centis = int.tryParse(m.group(3) ?? '') ?? 0;
      final time = Duration(
        minutes: minutes,
        seconds: seconds,
        milliseconds: centis * 10,
      );
      lines.add(SyncedLine(time, m.group(4) ?? ''));
    }
    lines.sort((a, b) => a.time.compareTo(b.time));
    return lines;
  }

  void dispose() {
    _client.close();
  }
}
