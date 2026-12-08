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

/// Monotonic token for playback requests. A slow, older request must never
/// override a newer one, so each request carries a token and checks it after
/// every await before touching the player.
class PlayRequest {
  int _value = 0;

  /// Starts a new request and invalidates every earlier one.
  int begin() => ++_value;

  /// True while [token] is still the newest request.
  bool isCurrent(int token) => token == _value;
}

/// Prevents overlapping auto-advance. The position stream and the completion
/// stream can both ask for the next track while the previous request is still
/// loading, which used to skip several tracks at once.
class AdvanceGuard {
  bool _busy = false;

  bool get busy => _busy;

  /// Runs [action] once. Re-entry while it is pending is ignored.
  Future<void> run(Future<void> Function() action) async {
    if (_busy) {
      return;
    }
    _busy = true;
    try {
      await action();
    } finally {
      _busy = false;
    }
  }
}
