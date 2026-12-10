import 'dart:io';

/// Audio extensions accepted when the app is opened with file arguments,
/// for example Windows "Open with" or dropping a file on the exe.
const Set<String> audioExtensions = <String>{
  '.aac',
  '.aiff',
  '.flac',
  '.m4a',
  '.mp3',
  '.oga',
  '.ogg',
  '.opus',
  '.wav',
  '.webm',
  '.wma',
};

/// Picks real audio files out of the process arguments. Flags such as
/// `--enable-dart-profiling` and non-audio paths are ignored.
List<String> audioLaunchPaths(List<String> args) {
  final out = <String>[];
  final seen = <String>{};
  for (final arg in args) {
    if (arg.isEmpty || arg.startsWith('-')) {
      continue;
    }
    final dot = arg.lastIndexOf('.');
    if (dot < 0) {
      continue;
    }
    final ext = arg.substring(dot).toLowerCase();
    if (!audioExtensions.contains(ext)) {
      continue;
    }
    if (!File(arg).existsSync()) {
      continue;
    }
    if (seen.add(arg)) {
      out.add(arg);
    }
  }
  return out;
}
