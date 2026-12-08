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

/// Index to play next in sequential order, or null when the queue finished.
///
/// Auto-advance at the end of the queue stops when repeat is off. The old code
/// returned the current index, which replayed the last track forever. Manual
/// next still wraps so the button always does something.
int? sequentialNextIndex({
  required int current,
  required int length,
  required bool repeatAll,
  required bool auto,
}) {
  if (length <= 0) return null;
  final next = current + 1;
  if (next < length) return next;
  if (repeatAll) return 0;
  return auto ? null : 0;
}

/// Index the previous button should target. It restarts the current track
/// once it has played for [restartAfter], like native music players.
int previousIndex({
  required int current,
  required int length,
  required Duration position,
  Duration restartAfter = const Duration(seconds: 3),
}) {
  if (length <= 0) return 0;
  if (current >= 0 && current < length && position >= restartAfter) {
    return current;
  }
  final previous = current - 1;
  return previous < 0 ? 0 : previous;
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
