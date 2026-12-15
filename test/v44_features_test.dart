import 'package:flutter_test/flutter_test.dart';

import 'package:niusic/services/library_import.dart';

void main() {
  test('parseDuration handles seconds, m:ss and h:mm:ss', () {
    expect(parseDuration('225'), 225);
    expect(parseDuration('3:45'), 225);
    expect(parseDuration('1:02:03'), 3723);
    expect(parseDuration(''), isNull);
    expect(parseDuration('abc'), isNull);
  });

  test('best match prefers duration and exact title', () {
    const song = ImportedSong(
      title: 'Nights',
      artist: 'Frank Ocean',
      durationSeconds: 307,
    );
    final candidates = <({String title, String author, int? durationSeconds})>[
      (title: 'Nights - live', author: 'Someone', durationSeconds: 500),
      (title: 'Nights', author: 'Frank Ocean', durationSeconds: 308),
      (title: 'Nights', author: 'Cover Band', durationSeconds: 120),
    ];
    expect(bestMatchIndex(song, candidates), 1);
  });

  test('best match works when durations are missing', () {
    const song = ImportedSong(title: 'Ivy', artist: 'Frank Ocean');
    final candidates = <({String title, String author, int? durationSeconds})>[
      (title: 'Ivy', author: '', durationSeconds: null),
      (title: 'Different', author: '', durationSeconds: null),
    ];
    expect(bestMatchIndex(song, candidates), 0);
  });

  test('empty candidate list returns -1', () {
    expect(
      bestMatchIndex(
        const ImportedSong(title: 'x', artist: ''),
        <({String title, String author, int? durationSeconds})>[],
      ),
      -1,
    );
  });

  test('spotify csv duration in ms is converted to seconds', () {
    const csv =
        'Track Name,Artist Name(s),Track Duration (ms)\nSong,A,225000\n';
    final songs = parseLibraryExport(csv, fileName: 'x.csv');
    expect(songs.single.durationSeconds, 225);
  });

  test('yt music csv duration is parsed', () {
    const csv = 'Song Title,Artist Name(s),Video Duration\nSong,A,3:45\n';
    final songs = parseLibraryExport(csv, fileName: 'x.csv');
    expect(songs.single.durationSeconds, 225);
  });
}
