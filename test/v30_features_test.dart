import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:niusic/models/track.dart';
import 'package:niusic/services/player_service.dart';
import 'package:niusic/services/sleep_timer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('sleep timer helpers', () {
    test('remaining minutes round up', () {
      final now = DateTime(2026, 1, 1, 12);
      expect(
        remainingSleepMinutes(now.add(const Duration(seconds: 61)), now),
        2,
      );
      expect(
        remainingSleepMinutes(now.add(const Duration(minutes: 5)), now),
        5,
      );
    });

    test('passed or missing deadlines return null', () {
      final now = DateTime(2026, 1, 1, 12);
      expect(remainingSleepMinutes(null, now), isNull);
      expect(
        remainingSleepMinutes(now.subtract(const Duration(minutes: 1)), now),
        isNull,
      );
    });

    test('fade starts only inside the last ten seconds', () {
      final now = DateTime(2026, 1, 1, 12);
      expect(shouldStartFade(now.add(const Duration(seconds: 5)), now), isTrue);
      expect(
        shouldStartFade(now.add(const Duration(seconds: 30)), now),
        isFalse,
      );
      expect(shouldStartFade(null, now), isFalse);
    });
  });

  test('library search matches artist, album, and genre', () async {
    final tracks = <Track>[
      Track(id: 'a', title: 'Nights', author: 'Frank', album: 'Blonde'),
      Track(
        id: 'b',
        title: 'Ivy',
        author: 'Frank',
        album: 'Blonde',
        genre: 'R&B',
      ),
      Track(id: 'c', title: 'Solo', author: 'Other', album: 'Wave'),
    ];
    SharedPreferences.setMockInitialValues(<String, Object>{
      'library_v2': jsonEncode(tracks.map((t) => t.toJson()).toList()),
    });
    final state = AppState();
    addTearDown(state.dispose);
    await state.load();
    expect(state.searchLibrary('frank').length, 2);
    expect(state.searchLibrary('blonde').length, 2);
    expect(state.searchLibrary('r&b').single.id, 'b');
    expect(state.searchLibrary('solo').single.id, 'c');
  });
}
