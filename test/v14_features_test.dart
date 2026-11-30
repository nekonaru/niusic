import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:niusic/models/track.dart';
import 'package:niusic/services/player_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('album id survives track json round trip', () {
    final track = Track(
      id: 'local:/music/a.mp3',
      title: 'A',
      path: '/music/a.mp3',
      album: 'Album',
      albumId: 42,
    );
    final restored = Track.fromJson(track.toJson());
    expect(restored.albumId, 42);
    expect(restored.album, 'Album');
  });

  test('top artists and albums aggregate play counts', () {
    final state = AppState();
    addTearDown(state.dispose);
    state.library.addAll([
      Track(
        id: 'a',
        title: 'A',
        kind: TrackKind.remote,
        author: 'Zebra',
        album: 'One',
      ),
      Track(
        id: 'b',
        title: 'B',
        kind: TrackKind.remote,
        author: 'Ant',
        album: 'Two',
      ),
    ]);
    state.playCounts['a'] = 4;
    state.playCounts['b'] = 2;
    expect(state.topArtists().first.key, 'Zebra');
    expect(state.topAlbums().first.key, 'One');
  });

  test('shuffle preference persists and retry clears last error', () async {
    final state = AppState();
    addTearDown(state.dispose);
    await state.setShuffleMode(true);
    await state.load();
    expect(state.shuffle, isTrue);
    state.lastError = 'stream_failed';
    await state.retryPlayback();
    expect(state.lastError, isNull);
  });
}
