/// Runs [action] for every item with at most [concurrency] tasks in flight.
///
/// Items are started in order and each action receives its index. A
/// [isCancelled] check stops new items from starting; the ones already
/// running finish normally. An exception from [action] propagates after the
/// pool drains.
Future<void> forEachConcurrent<T>(
  List<T> items,
  Future<void> Function(T item, int index) action, {
  int concurrency = 3,
  bool Function()? isCancelled,
}) async {
  if (items.isEmpty) {
    return;
  }
  var next = 0;
  Future<void> worker() async {
    while (true) {
      if (isCancelled?.call() ?? false) {
        return;
      }
      final index = next++;
      if (index >= items.length) {
        return;
      }
      await action(items[index], index);
    }
  }

  final workers = concurrency.clamp(1, items.length);
  await Future.wait(<Future<void>>[for (var i = 0; i < workers; i++) worker()]);
}
