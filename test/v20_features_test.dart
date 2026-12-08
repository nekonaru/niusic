import 'package:flutter_test/flutter_test.dart';

import 'package:niusic/services/launch_paths.dart';

void main() {
  test('ignores flags and non audio arguments', () {
    final paths = audioLaunchPaths(<String>[
      '--enable-dart-profiling',
      'C:/missing/song.mp3',
      'C:/docs/readme.txt',
      '',
    ]);
    expect(paths, isEmpty);
  });

  test('audio extensions are recognized case insensitively', () {
    expect(audioExtensions.contains('.mp3'), isTrue);
    expect(audioExtensions.contains('.flac'), isTrue);
    expect(audioExtensions.contains('.txt'), isFalse);
  });
}
