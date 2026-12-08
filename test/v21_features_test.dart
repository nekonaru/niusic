import 'package:flutter_test/flutter_test.dart';

import 'package:niusic/services/playback_queue.dart';

void main() {
  group('sequentialNextIndex', () {
    test('moves to the next track in the middle of the queue', () {
      expect(
        sequentialNextIndex(
          current: 1,
          length: 4,
          repeatAll: false,
          auto: true,
        ),
        2,
      );
    });

    test('auto advance stops at the end with repeat off', () {
      expect(
        sequentialNextIndex(
          current: 3,
          length: 4,
          repeatAll: false,
          auto: true,
        ),
        isNull,
      );
    });

    test('auto advance wraps with repeat all', () {
      expect(
        sequentialNextIndex(current: 3, length: 4, repeatAll: true, auto: true),
        0,
      );
    });

    test('manual next wraps at the end', () {
      expect(
        sequentialNextIndex(
          current: 3,
          length: 4,
          repeatAll: false,
          auto: false,
        ),
        0,
      );
    });

    test('empty queue has no next', () {
      expect(
        sequentialNextIndex(
          current: 0,
          length: 0,
          repeatAll: true,
          auto: false,
        ),
        isNull,
      );
    });
  });

  group('previousIndex', () {
    test('restarts the current track after three seconds', () {
      expect(
        previousIndex(
          current: 2,
          length: 5,
          position: const Duration(seconds: 10),
        ),
        2,
      );
    });

    test('goes back within the first seconds', () {
      expect(
        previousIndex(
          current: 2,
          length: 5,
          position: const Duration(seconds: 1),
        ),
        1,
      );
    });

    test('clamps to the first track', () {
      expect(
        previousIndex(
          current: 0,
          length: 5,
          position: const Duration(seconds: 30),
        ),
        0,
      );
      expect(previousIndex(current: 0, length: 5, position: Duration.zero), 0);
    });
  });
}
