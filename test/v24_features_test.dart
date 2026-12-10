import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:niusic/models/playlist.dart';
import 'package:niusic/models/track.dart';
import 'package:niusic/services/player_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('queue restores the current track by id, not by index', () async {
    final a = Track.fromPath('/a.mp3');
    final b = Track.fromPath('/b.mp3');
    final c = Track.fromPath('/c.mp3');
    SharedPreferences.setMockInitialValues(<String, Object>{
      'library_v2': jsonEncode(
        <Track>[a, b, c].map((t) => t.toJson()).toList(),
      ),
      'queue_v2': jsonEncode(<String>[b.id, c.id]),
      // Stale index that used to point at the wrong track.
      'queue_index': 0,
      'queue_current_id': c.id,
    });
    final state = AppState();
    addTearDown(state.dispose);
    await state.load();
    expect(state.queueIndex, 1);
    expect(state.current?.id, c.id);
  });

  test('a playlist can be reordered to the very end', () async {
    final state = AppState();
    addTearDown(state.dispose);
    state.playlists.addAll(<Playlist>[
      Playlist(id: '1', name: 'One'),
      Playlist(id: '2', name: 'Two'),
      Playlist(id: '3', name: 'Three'),
    ]);
    state.reorderPlaylists(0, 3);
    expect(state.playlists.map((p) => p.id).toList(), <String>['2', '3', '1']);
  });

  test('adding paths keeps the current queue', () async {
    final state = AppState();
    addTearDown(state.dispose);
    final playing = Track(id: 'q', title: 'Playing', path: '/q.mp3');
    state.library.add(playing);
    state.queue = <Track>[playing];
    state.queueIndex = 0;
    await state.addPaths(<String>['/tmp/another-song.mp3']);
    expect(state.queue.map((t) => t.id).toList(), <String>['q']);
    expect(state.library.length, 2);
  });
}
