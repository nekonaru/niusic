import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:niusic/models/track.dart';
import 'package:niusic/services/player_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('removing a queue item can be undone', () async {
    final state = AppState();
    addTearDown(state.dispose);
    state.queue = <Track>[
      Track(id: 'a', title: 'A', path: '/a.mp3'),
      Track(id: 'b', title: 'B', path: '/b.mp3'),
      Track(id: 'c', title: 'C', path: '/c.mp3'),
    ];
    state.queueIndex = 1;
    state.removeQueueItem(0);
    expect(state.queue.map((t) => t.id).toList(), <String>['b', 'c']);
    expect(state.queueIndex, 0);
    expect(state.canUndoQueueRemove, isTrue);
    await state.undoQueueRemove();
    expect(state.queue.map((t) => t.id).toList(), <String>['a', 'b', 'c']);
    expect(state.queueIndex, 1);
    expect(state.canUndoQueueRemove, isFalse);
  });

  test('undo restores an item after the current track', () async {
    final state = AppState();
    addTearDown(state.dispose);
    state.queue = <Track>[
      Track(id: 'a', title: 'A', path: '/a.mp3'),
      Track(id: 'b', title: 'B', path: '/b.mp3'),
    ];
    state.queueIndex = 0;
    state.removeQueueItem(1);
    expect(state.queueIndex, 0);
    await state.undoQueueRemove();
    expect(state.queue.map((t) => t.id).toList(), <String>['a', 'b']);
    expect(state.queueIndex, 0);
  });

  test('history can be cleared', () async {
    final state = AppState();
    addTearDown(state.dispose);
    state.historyIds.addAll(<String>['a', 'b']);
    await state.clearHistory();
    expect(state.historyIds, isEmpty);
  });
}
