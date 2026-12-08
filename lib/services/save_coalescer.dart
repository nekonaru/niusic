/// Coalesces repeated writes to the same key.
///
/// A library save can be requested many times per second, for example while a
/// scan merges tracks. Writing the whole JSON every time is slow and can also
/// finish out of order, letting an older payload overwrite a newer one. This
/// class serializes writes per key and collapses pending requests: while a
/// write is running, further requests just mark the key dirty and are served by
/// one trailing write that reads the latest state.
class SaveCoalescer {
  final Map<String, Future<void>> _pending = <String, Future<void>>{};
  final Set<String> _dirty = <String>{};
  final Map<String, int> _runs = <String, int>{};

  /// Requests a write for [key]. Returns the future of the write loop, which
  /// completes after the latest state has been persisted.
  Future<void> run(String key, Future<void> Function() write) {
    _dirty.add(key);
    final pending = _pending[key];
    if (pending != null) {
      return pending;
    }
    final future = _drain(key, write);
    _pending[key] = future;
    return future;
  }

  Future<void> _drain(String key, Future<void> Function() write) async {
    try {
      while (_dirty.contains(key)) {
        _dirty.remove(key);
        _runs[key] = (_runs[key] ?? 0) + 1;
        await write();
      }
    } finally {
      _pending.remove(key);
    }
  }

  /// Number of writes actually executed for [key]. Used by tests.
  int runsFor(String key) => _runs[key] ?? 0;

  /// True while a write for [key] is in flight.
  bool isPending(String key) => _pending.containsKey(key);
}
