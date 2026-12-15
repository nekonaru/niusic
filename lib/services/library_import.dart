import 'dart:convert';

/// One song read from an exported streaming library.
class ImportedSong {
  const ImportedSong({required this.title, required this.artist});

  final String title;
  final String artist;

  String get key => '${title.toLowerCase()}|${artist.toLowerCase()}';

  @override
  String toString() => artist.isEmpty ? title : '$title - $artist';
}

/// Minimal CSV reader that honors quoted fields, escaped quotes, and
/// CRLF or LF line endings.
List<List<String>> parseCsv(String content) {
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var inQuotes = false;
  for (var i = 0; i < content.length; i++) {
    final ch = content[i];
    if (inQuotes) {
      if (ch == '"') {
        if (i + 1 < content.length && content[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        field.write(ch);
      }
    } else if (ch == '"') {
      inQuotes = true;
    } else if (ch == ',') {
      row.add(field.toString());
      field.clear();
    } else if (ch == '\n' || ch == '\r') {
      if (ch == '\r' && i + 1 < content.length && content[i + 1] == '\n') {
        i++;
      }
      row.add(field.toString());
      field.clear();
      if (row.any((cell) => cell.trim().isNotEmpty)) {
        rows.add(row);
      }
      row = <String>[];
    } else {
      field.write(ch);
    }
  }
  if (field.isNotEmpty || row.isNotEmpty) {
    row.add(field.toString());
    if (row.any((cell) => cell.trim().isNotEmpty)) {
      rows.add(row);
    }
  }
  return rows;
}

int _column(List<String> header, List<String> candidates) {
  for (final candidate in candidates) {
    final index = header.indexOf(candidate);
    if (index >= 0) {
      return index;
    }
  }
  return -1;
}

List<ImportedSong> _fromRows(List<List<String>> rows) {
  if (rows.length < 2) {
    return <ImportedSong>[];
  }
  final header = rows.first.map((cell) => cell.trim().toLowerCase()).toList();
  final titleIndex = _column(header, <String>[
    'track name',
    'song title',
    'title',
  ]);
  final artistIndex = _column(header, <String>[
    'artist name(s)',
    'artist name',
    'artist',
  ]);
  if (titleIndex < 0) {
    return <ImportedSong>[];
  }
  final songs = <ImportedSong>[];
  for (final row in rows.skip(1)) {
    final title = titleIndex < row.length ? row[titleIndex].trim() : '';
    if (title.isEmpty) {
      continue;
    }
    final artist = artistIndex >= 0 && artistIndex < row.length
        ? row[artistIndex].trim()
        : '';
    songs.add(ImportedSong(title: title, artist: artist));
  }
  return songs;
}

/// Reads a Spotify playlist CSV, as exported by Exportify or Spotify's
/// own "Download" of a playlist.
List<ImportedSong> parseSpotifyCsv(String content) =>
    _fromRows(parseCsv(content));

/// Reads a YouTube Music playlist CSV from Google Takeout.
List<ImportedSong> parseYtMusicCsv(String content) =>
    _fromRows(parseCsv(content));

/// Reads YouTube Music watch history JSON from Google Takeout.
List<ImportedSong> parseTakeoutHistoryJson(String content) {
  try {
    final decoded = jsonDecode(content);
    if (decoded is! List) {
      return <ImportedSong>[];
    }
    final songs = <ImportedSong>[];
    for (final item in decoded) {
      if (item is! Map<String, dynamic>) {
        continue;
      }
      final title = item['title'];
      if (title is! String || title.trim().isEmpty) {
        continue;
      }
      var artist = '';
      final subtitles = item['subtitles'];
      if (subtitles is List && subtitles.isNotEmpty) {
        final first = subtitles.first;
        if (first is Map && first['name'] is String) {
          artist = (first['name'] as String).trim();
        }
      }
      songs.add(ImportedSong(title: title.trim(), artist: artist));
    }
    return songs;
  } catch (_) {
    return <ImportedSong>[];
  }
}

/// Picks the parser from the file name and content. Duplicates are removed.
List<ImportedSong> parseLibraryExport(
  String content, {
  required String fileName,
}) {
  final lower = fileName.toLowerCase();
  List<ImportedSong> songs;
  if (lower.endsWith('.json')) {
    songs = parseTakeoutHistoryJson(content);
  } else if (lower.endsWith('.csv')) {
    final header = content.split(RegExp(r'\r?\n')).first.toLowerCase();
    if (header.contains('song title')) {
      songs = parseYtMusicCsv(content);
    } else if (header.contains('track name')) {
      songs = parseSpotifyCsv(content);
    } else {
      songs = parseYtMusicCsv(content);
    }
  } else {
    songs = <ImportedSong>[];
  }
  final seen = <String>{};
  return songs.where((song) => seen.add(song.key)).toList();
}
