import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:niusic/models/track.dart';
import 'package:niusic/services/player_service.dart';
import 'package:niusic/services/scanner_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('isolated merge adds scanned files and prunes missing ones', () async {
    final state = AppState();
    addTearDown(state.dispose);
    state.library.addAll(<Track>[
      Track.fromPath('/definitely/missing/old.mp3'),
      Track.fromPath('/definitely/missing/keep.mp3'),
    ]);
    state.queue = List<Track>.of(state.library);
    final added = await state.mergeScannedTracksIsolated(<ScannedTrack>[
      const ScannedTrack(path: '/definitely/missing/keep.mp3', title: 'Keep'),
      const ScannedTrack(path: '/new/song.mp3', title: 'New'),
    ]);
    expect(added, 1);
    expect(state.library.any((t) => t.path == '/new/song.mp3'), isTrue);
    expect(
      state.library.any((t) => t.path == '/definitely/missing/old.mp3'),
      isFalse,
    );
    expect(
      state.queue.any((t) => t.path == '/definitely/missing/old.mp3'),
      isFalse,
    );
  });

  test('isolated merge keeps library changes made while it ran', () async {
    final state = AppState();
    addTearDown(state.dispose);
    state.library.add(Track.fromPath('/definitely/missing/old.mp3'));
    // No await: the isolate starts and the method suspends.
    final future = state.mergeScannedTracksIsolated(<ScannedTrack>[]);
    // A user action during the scan.
    state.library.add(Track.fromPath('/user/added.mp3'));
    await future;
    expect(state.library.any((t) => t.path == '/user/added.mp3'), isTrue);
    expect(
      state.library.any((t) => t.path == '/definitely/missing/old.mp3'),
      isFalse,
    );
  });
}
