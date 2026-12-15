import 'package:flutter_test/flutter_test.dart';

import 'package:niusic/services/library_import.dart';

void main() {
  test('csv handles quoted fields, commas and escaped quotes', () {
    final rows = parseCsv('a,b\n"x, y","he said ""hi"""\n');
    expect(rows[1], <String>['x, y', 'he said "hi"']);
  });

  test('spotify export is read by header name', () {
    const csv =
        'Track URI,Track Name,Artist URI(s),Artist Name(s),Album Name\n'
        'spotify:track:1,Song One,spotify:artist:1,Artist One,Album\n'
        'spotify:track:2,"Song, Two",spotify:artist:2,Artist Two,Album\n';
    final songs = parseLibraryExport(csv, fileName: 'playlist.csv');
    expect(songs.length, 2);
    expect(songs[0].title, 'Song One');
    expect(songs[0].artist, 'Artist One');
    expect(songs[1].title, 'Song, Two');
  });

  test('yt music takeout csv is recognized', () {
    const csv =
        'Video ID,Song Title,Artist Name(s),Album Name\n'
        'abc,Song A,Artist A,Album\n';
    final songs = parseLibraryExport(csv, fileName: 'playlist.csv');
    expect(songs.single.title, 'Song A');
    expect(songs.single.artist, 'Artist A');
  });

  test('takeout history json is read', () {
    const json =
        '[{"title":"Song A",'
        '"titleUrl":"https://music.youtube.com/watch?v=abc",'
        '"subtitles":[{"name":"Artist A"}]},{"header":"no title"}]';
    final songs = parseLibraryExport(json, fileName: 'history.json');
    expect(songs.single.title, 'Song A');
    expect(songs.single.artist, 'Artist A');
  });

  test('duplicates are removed and unknown files are empty', () {
    const csv =
        'Track Name,Artist Name\n'
        'Same,Artist\nSame,Artist\nOther,Artist\n';
    final songs = parseLibraryExport(csv, fileName: 'x.csv');
    expect(songs.length, 2);
    expect(parseLibraryExport('anything', fileName: 'notes.md'), isEmpty);
  });

  test('malformed json returns empty', () {
    expect(parseTakeoutHistoryJson('{oops'), isEmpty);
  });

  test('empty and header-only csv return empty', () {
    expect(parseSpotifyCsv(''), isEmpty);
    expect(parseSpotifyCsv('Track Name,Artist Name\n'), isEmpty);
  });
}
