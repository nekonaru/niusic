import 'package:flutter_test/flutter_test.dart';

import 'package:niusic/models/track.dart';

void main() {
  test('local track subtitle prefers the artist tag', () {
    final tagged = Track(
      id: 'local:a',
      title: 'A',
      path: '/m/a.mp3',
      author: 'Artist',
    );
    expect(tagged.subtitle, 'Artist');
  });

  test('local track without a tag falls back to the file name', () {
    final untagged = Track(id: 'local:b', title: 'B', path: '/m/b.mp3');
    expect(untagged.subtitle, 'b.mp3');
  });

  test('remote subtitle keeps the author or the video id', () {
    expect(
      Track.remote(videoId: 'v', title: 'T', author: 'Uploader').subtitle,
      'Uploader',
    );
    expect(Track.remote(videoId: 'v', title: 'T').subtitle, 'v');
  });
}
