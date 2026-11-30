import 'package:flutter_test/flutter_test.dart';

import 'package:niusic/models/track.dart';
import 'package:niusic/services/playback_queue.dart';

void main() {
  Track local(String id, String path) => Track(id: id, title: id, path: path);

  test('gapless accepts a queue of existing local files', () {
    final queue = <Track>[
      local('a', '/music/a.mp3'),
      local('b', '/music/b.mp3'),
    ];
    expect(canUseGapless(queue, fileExists: (_) => true), isTrue);
  });

  test('gapless rejects a missing file', () {
    final queue = <Track>[local('a', '/music/a.mp3')];
    expect(canUseGapless(queue, fileExists: (_) => false), isFalse);
  });

  test('gapless rejects remote and radio tracks', () {
    final remote = Track.remote(videoId: 'abc', title: 'Online');
    final radio = Track.remote(videoId: 'radio:1', title: 'Radio');
    expect(canUseGapless(<Track>[remote], fileExists: (_) => true), isFalse);
    expect(canUseGapless(<Track>[radio], fileExists: (_) => true), isFalse);
  });

  test('gapless rejects an empty queue', () {
    expect(canUseGapless(<Track>[], fileExists: (_) => true), isFalse);
  });

  test('gapless accepts downloaded tracks with a download path', () {
    final downloaded = Track(
      id: 'd',
      title: 'Downloaded',
      kind: TrackKind.remote,
      videoId: 'd',
      downloadPath: '/cache/d.mp3',
    );
    expect(canUseGapless(<Track>[downloaded], fileExists: (_) => true), isTrue);
  });
}
