import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:niusic/models/track.dart';
import 'package:niusic/services/playback_queue.dart';
import 'package:niusic/services/player_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('PlayRequest', () {
    test('a newer request invalidates an older token', () {
      final request = PlayRequest();
      final first = request.begin();
      final second = request.begin();
      expect(request.isCurrent(first), isFalse);
      expect(request.isCurrent(second), isTrue);
    });

    test('the latest token stays current', () {
      final request = PlayRequest();
      final token = request.begin();
      expect(request.isCurrent(token), isTrue);
      expect(request.isCurrent(token + 1), isFalse);
    });
  });

  group('AdvanceGuard', () {
    test('re-entry is ignored while an advance is pending', () async {
      final guard = AdvanceGuard();
      final completer = Completer<void>();
      var runs = 0;
      final first = guard.run(() {
        runs++;
        return completer.future;
      });
      await guard.run(() async {
        runs++;
      });
      expect(runs, 1);
      expect(guard.busy, isTrue);
      completer.complete();
      await first;
      expect(guard.busy, isFalse);
    });

    test('runs again after the previous advance finishes', () async {
      final guard = AdvanceGuard();
      var runs = 0;
      await guard.run(() async {
        runs++;
      });
      await guard.run(() async {
        runs++;
      });
      expect(runs, 2);
    });

    test('releases the guard when the action throws', () async {
      final guard = AdvanceGuard();
      await expectLater(
        guard.run(() async => throw StateError('boom')),
        throwsStateError,
      );
      expect(guard.busy, isFalse);
    });
  });

  test('removing a track before the current one keeps the same track', () {
    final state = AppState();
    addTearDown(state.dispose);
    state.queue = <Track>[
      Track(id: 'a', title: 'A', path: '/a.mp3'),
      Track(id: 'b', title: 'B', path: '/b.mp3'),
      Track(id: 'c', title: 'C', path: '/c.mp3'),
    ];
    state.queueIndex = 1;
    state.removeQueueItem(0);
    expect(state.queue.length, 2);
    expect(state.queueIndex, 0);
    expect(state.queue[0].id, 'b');
  });
}
