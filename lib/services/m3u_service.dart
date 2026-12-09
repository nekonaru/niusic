import 'dart:io';

/// Reads and writes M3U/M3U8 playlists so Niusic can exchange playlists with
/// other music players.
class M3uService {
  /// Extracts entries from an M3U document.
  ///
  /// Comments (`#EXTM3U`, `#EXTINF`, ...) and blank lines are ignored.
  /// Relative paths are resolved against [baseDir] when it is given.
  static List<String> parse(String content, {String? baseDir}) {
    final out = <String>[];
    for (final raw in content.split(RegExp(r'\r?\n'))) {
      final line = raw.trim();
      if (line.isEmpty || line.startsWith('#')) {
        continue;
      }
      out.add(_resolve(line, baseDir));
    }
    return out;
  }

  static String _resolve(String entry, String? baseDir) {
    if (baseDir == null || baseDir.isEmpty) {
      return entry;
    }
    if (_isAbsolute(entry)) {
      return entry;
    }
    final normalized = entry.replaceAll('/', Platform.pathSeparator);
    return '$baseDir${Platform.pathSeparator}$normalized';
  }

  static bool _isAbsolute(String entry) {
    if (entry.startsWith('/') || entry.startsWith('\\\\')) {
      return true;
    }
    if (Uri.tryParse(entry)?.scheme == 'http' ||
        Uri.tryParse(entry)?.scheme == 'https') {
      return true;
    }
    // Windows drive path such as C:\music or C:/music.
    return RegExp(r'^[A-Za-z]:[\\/]').hasMatch(entry);
  }

  /// Existing local audio files from parsed entries, de-duplicated.
  static List<String> audioFiles(Iterable<String> entries) {
    final seen = <String>{};
    final out = <String>[];
    for (final entry in entries) {
      if (!entry.startsWith('http') && File(entry).existsSync()) {
        if (seen.add(entry)) {
          out.add(entry);
        }
      }
    }
    return out;
  }

  /// Builds an M3U8 document from track locations (file paths or URLs).
  static String build(Iterable<String> entries) {
    final buffer = StringBuffer('#EXTM3U\n');
    for (final entry in entries) {
      if (entry.trim().isEmpty) {
        continue;
      }
      buffer.writeln(entry);
    }
    return buffer.toString();
  }

  /// Safe file name for an exported playlist.
  static String fileNameFor(String name) {
    final cleaned = name.replaceAll(RegExp(r'[^A-Za-z0-9._ -]'), '_').trim();
    return '${cleaned.isEmpty ? 'playlist' : cleaned}.m3u8';
  }
}
