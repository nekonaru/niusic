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

  test('clear all wipes user data but keeps settings', () async {
    final state = AppState();
    addTearDown(state.dispose);
    final track = Track.fromPath('/music/a.mp3');
    state.library.add(track);
    state.queue = <Track>[track];
    state.queueIndex = 0;
    state.playlists.add(Playlist(id: 'p', name: 'P'));
    state.historyIds.add(track.id);
    state.playCounts[track.id] = 2;
    state.trackMoods[track.id] = 'calm';
    state.lyricsCache['A|B'] = <String, dynamic>{'plain': 'x'};
    state.resumePositions[track.id] = 1000;
    state.replayGains[track.id] = 1.5;
    state.queuePresets.add(QueuePreset(name: 'q', ids: <String>[track.id]));
    state.favoriteStations.add(
      Track.remote(videoId: 'radio:1', title: 'S', url: 'http://x'),
    );
    state.listenSecondsByDay['2026-01-01'] = 60;
    state.trackListenSeconds[track.id] = 30;
    state.lastPlayedAt[track.id] = 1;
    state.searchHistory.add('lofi');
    state.customEqPresets['warm'] = <double>[1, 2];
    state.hiddenHomeSections.add('chart');
    state.language = 'id';

    await state.clearAll();

    expect(state.library, isEmpty);
    expect(state.queue, isEmpty);
    expect(state.playlists, isEmpty);
    expect(state.historyIds, isEmpty);
    expect(state.playCounts, isEmpty);
    expect(state.trackMoods, isEmpty);
    expect(state.lyricsCache, isEmpty);
    expect(state.resumePositions, isEmpty);
    expect(state.replayGains, isEmpty);
    expect(state.queuePresets, isEmpty);
    expect(state.favoriteStations, isEmpty);
    expect(state.listenSecondsByDay, isEmpty);
    expect(state.trackListenSeconds, isEmpty);
    expect(state.lastPlayedAt, isEmpty);
    expect(state.searchHistory, isEmpty);
    expect(state.customEqPresets, isEmpty);
    expect(state.hiddenHomeSections, isEmpty);
    // Settings are not content and survive.
    expect(state.language, 'id');
  });
}
