import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:niusic/models/track.dart';
import 'package:niusic/services/download_service.dart';
import 'package:niusic/services/player_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('week over week compares two seven day windows', () async {
    final state = AppState();
    addTearDown(state.dispose);
    final now = DateTime.now();
    final recent = now.toString().substring(0, 10);
    final older = now
        .subtract(const Duration(days: 8))
        .toString()
        .substring(0, 10);
    state.listenSecondsByDay[recent] = 120;
    state.listenSecondsByDay[older] = 45;
    final result = state.weekOverWeek;
    expect(result.current, 120);
    expect(result.previous, 45);
  });

  test('top tracks sorts by play count and drops unknown ids', () async {
    final state = AppState();
    addTearDown(state.dispose);
    final a = Track(id: 'a', title: 'A', path: '/a.mp3');
    final b = Track(id: 'b', title: 'B', path: '/b.mp3');
    state.library
      ..add(a)
      ..add(b);
    state.playCounts['a'] = 3;
    state.playCounts['b'] = 9;
    state.playCounts['missing'] = 100;
    expect(state.topTracksByPlays.map((t) => t.id).toList(), <String>[
      'b',
      'a',
    ]);
  });

  test('download ids are sanitized', () {
    expect(DownloadService.sanitizeId('yt:abc-123?x=1'), 'yt_abc-123_x_1');
  });

  test('track listen seconds and last played are backed up', () async {
    final state = AppState();
    addTearDown(state.dispose);
    state.trackListenSeconds['a'] = 42;
    state.lastPlayedAt['a'] = 1234;
    final extras = state.backupExtras();
    expect(extras['trackStats']['a'], 42);
    expect(extras['lastPlayed']['a'], 1234);
    await state.applyBackupExtras(<String, dynamic>{
      'trackStats': <String, int>{'b': 7},
      'lastPlayed': <String, int>{'b': 99},
    });
    expect(state.trackListenSeconds['b'], 7);
    expect(state.lastPlayedAt['b'], 99);
  });
}
