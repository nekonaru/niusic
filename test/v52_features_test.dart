import 'package:flutter_test/flutter_test.dart';

import 'package:niusic/models/track.dart';
import 'package:niusic/services/library_sort.dart';

void main() {
  test('letter starts follow the name sort key', () {
    // Already sorted the way sortLibrary(name) would.
    final tracks = <Track>[
      Track(id: '1', title: '123 Song'),
      Track(id: '2', title: 'Abba'),
      Track(id: '3', title: 'Apple'),
      Track(id: '4', title: 'The Beatles'),
    ];
    final starts = letterStarts(tracks);
    expect(starts['#'], 0);
    expect(starts['A'], 1);
    expect(starts['B'], 3);
  });

  test('letter starts on an empty list is empty', () {
    expect(letterStarts(<Track>[]), isEmpty);
  });

  test('folder grouping keeps remote tracks under a label', () {
    final track = Track.remote(videoId: 'v', title: 'Online');
    expect(groupByFolder(<Track>[track]).keys.single, 'Online');
  });
}
