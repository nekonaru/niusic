import 'package:flutter_test/flutter_test.dart';

import 'package:niusic/models/track.dart';
import 'package:niusic/services/library_merge.dart';

void main() {
  test('matches library tracks ignoring path spelling', () {
    final library = <Track>[
      Track(id: 'local:C:/Music/A.mp3', title: 'A', path: r'C:\Music\A.mp3'),
      Track(id: 'local:C:/Music/B.mp3', title: 'B', path: 'C:/Music/B.mp3'),
      Track(id: 'yt:x', title: 'X', kind: TrackKind.remote, videoId: 'x'),
    ];
    final matched = matchLibraryPaths(library, <String>['c:/music/a.mp3']);
    expect(matched.single.title, 'A');
  });

  test('matches every imported path once', () {
    final library = <Track>[
      Track(id: 'local:C:/Music/A.mp3', title: 'A', path: 'C:/Music/A.mp3'),
      Track(id: 'local:C:/Music/B.mp3', title: 'B', path: 'C:/Music/B.mp3'),
    ];
    final matched = matchLibraryPaths(library, <String>[
      'C:/Music/A.mp3',
      r'c:\music\a.mp3',
      'C:/Music/B.mp3',
    ]);
    expect(matched.map((t) => t.title).toList(), <String>['A', 'B']);
  });

  test('remote tracks without a path never match', () {
    final library = <Track>[
      Track(id: 'yt:x', title: 'X', kind: TrackKind.remote, videoId: 'x'),
    ];
    expect(matchLibraryPaths(library, <String>['C:/x.mp3']), isEmpty);
  });
}
