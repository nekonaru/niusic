import '../models/track.dart';

/// True when the queue can be played as one native gapless source.
///
/// Only real local files are safe here. Remote streams, radio, and tracks
/// whose file is gone must stay on the single-track playback path.
bool canUseGapless(
  List<Track> queue, {
  required bool Function(String path) fileExists,
}) {
  if (queue.isEmpty) return false;
  for (final track in queue) {
    if (track.videoId?.startsWith('radio:') ?? false) return false;
    if (!track.isLocal && !track.isDownloaded) return false;
    final path = track.path ?? track.downloadPath;
    if (path == null || path.isEmpty || !fileExists(path)) return false;
  }
  return true;
}
