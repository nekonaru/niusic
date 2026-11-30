import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:niusic/services/player_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('backup extras include hybrid user data', () async {
    final state = AppState();
    addTearDown(state.dispose);
    await state.setTrackMood('yt:1', 'calm');
    await state.setShuffleMode(true);
    final extras = state.backupExtras();
    expect(extras['moods'], isA<Map<String, String>>());
    expect(extras['settings']['shuffle'], isTrue);
    expect(extras['resumePositions'], isA<Map>());
  });

  test('backup extras restore moods and shuffle state', () async {
    final state = AppState();
    addTearDown(state.dispose);
    await state.applyBackupExtras(<String, dynamic>{
      'moods': <String, String>{'yt:9': 'focus'},
      'shuffle': true,
    });
    expect(state.trackMoods['yt:9'], 'focus');
  });

  test('online cache defaults to enabled', () async {
    final state = AppState();
    addTearDown(state.dispose);
    await state.load();
    expect(state.cacheOnlineAudio, isTrue);
  });
}
