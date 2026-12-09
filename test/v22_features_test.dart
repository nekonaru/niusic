import 'package:flutter_test/flutter_test.dart';

import 'package:niusic/models/playlist.dart';
import 'package:niusic/models/smart_rule.dart';
import 'package:niusic/models/track.dart';
import 'package:niusic/services/global_search.dart';
import 'package:niusic/services/library_sort.dart';
import 'package:niusic/services/m3u_service.dart';
import 'package:niusic/services/smart_playlist.dart';

void main() {
  group('M3U', () {
    test('parses entries and skips comments', () {
      expect(
        M3uService.parse(
          '#EXTM3U\n#EXTINF:123,Artist - Title\nC:/music/a.mp3\n\nC:/music/b.mp3',
        ),
        <String>['C:/music/a.mp3', 'C:/music/b.mp3'],
      );
    });

    test('resolves relative entries against the base directory', () {
      final result = M3uService.parse('a.mp3\nsub/b.mp3', baseDir: 'C:/music');
      expect(result[0], contains('C:/music'));
      expect(result[0], endsWith('a.mp3'));
      expect(result[1], endsWith('b.mp3'));
    });

    test('keeps absolute and url entries', () {
      final result = M3uService.parse(
        'https://example.com/a.mp3\nD:/x/y.mp3',
        baseDir: 'C:/music',
      );
      expect(result[0], 'https://example.com/a.mp3');
      expect(result[1], 'D:/x/y.mp3');
    });

    test('build writes the header and skips empty entries', () {
      final doc = M3uService.build(<String>['/a.mp3', '', '/b.mp3']);
      expect(doc, startsWith('#EXTM3U'));
      expect(doc, contains('/a.mp3'));
      expect(doc, isNot(contains('\n\n')));
    });

    test('only existing local files are accepted for import', () {
      expect(
        M3uService.audioFiles(<String>[
          'C:/definitely/missing.mp3',
          'https://example.com/a.mp3',
        ]),
        isEmpty,
      );
    });

    test('file names are sanitized', () {
      expect(M3uService.fileNameFor('My: Playlist?'), 'My_ Playlist_.m3u8');
      expect(M3uService.fileNameFor(''), 'playlist.m3u8');
    });
  });

  group('global search', () {
    final library = <Track>[
      Track(
        id: 'a',
        title: 'Nights',
        author: 'Frank',
        album: 'Blonde',
        genre: 'R&B',
      ),
      Track(id: 'b', title: 'Ivy', author: 'Frank', album: 'Blonde'),
      Track(id: 'c', title: 'Solo', author: 'Other', album: 'Wave'),
    ];

    test('empty query returns nothing', () {
      final result = globalSearch(
        query: '  ',
        library: library,
        playlists: <Playlist>[],
        historyIds: <String>[],
      );
      expect(result.isEmpty, isTrue);
    });

    test('matches songs and artists', () {
      final result = globalSearch(
        query: 'frank',
        library: library,
        playlists: <Playlist>[],
        historyIds: <String>[],
      );
      expect(result.songs.length, 2);
      expect(result.artists.single.key, 'Frank');
      expect(result.albums, isEmpty);
    });

    test('matches albums with all their tracks', () {
      final result = globalSearch(
        query: 'blonde',
        library: library,
        playlists: <Playlist>[],
        historyIds: <String>[],
      );
      expect(result.albums.single.key, 'Blonde');
      expect(result.albums.single.value.length, 2);
    });

    test('matches playlists and history', () {
      final playlist = Playlist(id: 'p', name: 'Frank Mix');
      final result = globalSearch(
        query: 'frank',
        library: library,
        playlists: <Playlist>[playlist],
        historyIds: <String>['a'],
      );
      expect(result.playlists.single.name, 'Frank Mix');
      expect(result.history.single.id, 'a');
    });

    test('matches genre', () {
      final result = globalSearch(
        query: 'r&b',
        library: library,
        playlists: <Playlist>[],
        historyIds: <String>[],
      );
      expect(result.songs.single.id, 'a');
    });
  });

  group('folder grouping', () {
    test('groups by directory and labels streams', () {
      final tracks = <Track>[
        Track(id: 'a', title: 'A', path: 'C:/music/rock/a.mp3'),
        Track(id: 'b', title: 'B', path: 'C:/music/rock/b.mp3'),
        Track(id: 'c', title: 'C', path: 'C:/music/jazz/c.mp3'),
        Track.remote(videoId: 'v', title: 'Online'),
      ];
      final grouped = groupByFolder(tracks);
      expect(grouped['C:/music/rock']!.length, 2);
      expect(grouped['C:/music/jazz']!.length, 1);
      expect(grouped['Online']!.length, 1);
    });
  });

  group('smart playlist', () {
    final tracks = <Track>[
      Track(
        id: 'a',
        title: 'Alpha',
        author: 'X',
        genre: 'Rock',
        year: 2001,
        durationSeconds: 200,
      ),
      Track(
        id: 'b',
        title: 'Beta',
        author: 'Y',
        genre: 'Jazz',
        year: 2010,
        durationSeconds: 400,
      ),
    ];

    test('empty rules match nothing', () {
      expect(
        evaluateSmartPlaylist(
          rules: <SmartRule>[],
          library: tracks,
          isFavorite: (_) => false,
        ),
        isEmpty,
      );
    });

    test('all rules must match', () {
      const genre = SmartRule(
        field: SmartField.genre,
        op: SmartOp.equals,
        value: 'rock',
      );
      const year = SmartRule(
        field: SmartField.year,
        op: SmartOp.atLeast,
        value: '2005',
      );
      expect(
        evaluateSmartPlaylist(
          rules: <SmartRule>[genre, year],
          library: tracks,
          isFavorite: (_) => false,
        ),
        isEmpty,
      );
      expect(
        evaluateSmartPlaylist(
          rules: <SmartRule>[genre],
          library: tracks,
          isFavorite: (_) => false,
        ).single.id,
        'a',
      );
    });

    test('favorite rule uses the callback', () {
      const rule = SmartRule(
        field: SmartField.favorite,
        op: SmartOp.equals,
        value: 'true',
      );
      final result = evaluateSmartPlaylist(
        rules: <SmartRule>[rule],
        library: tracks,
        isFavorite: (id) => id == 'b',
      );
      expect(result.single.id, 'b');
    });

    test('rules survive JSON', () {
      final playlist = Playlist(
        id: 'p',
        name: 'P',
        rules: <SmartRule>[
          const SmartRule(
            field: SmartField.album,
            op: SmartOp.contains,
            value: 'Blonde',
          ),
        ],
      );
      final restored = Playlist.fromJson(playlist.toJson());
      expect(restored.isSmart, isTrue);
      expect(restored.rules!.single.field, SmartField.album);
      expect(restored.rules!.single.value, 'Blonde');
    });
  });

  test('extended tags survive track JSON', () {
    const track = Track(
      id: 'x',
      title: 'X',
      genre: 'Rock',
      albumArtist: 'Various',
    );
    final restored = Track.fromJson(track.toJson());
    expect(restored.genre, 'Rock');
    expect(restored.albumArtist, 'Various');
  });
}
