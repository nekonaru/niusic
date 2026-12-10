import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:niusic/models/track.dart';
import 'package:niusic/services/player_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('storage cap evicts the least recently played download', () async {
    final state = AppState();
    addTearDown(state.dispose);
    final dir = await Directory.systemTemp.createTemp('niusic_cap');
    addTearDown(() async {
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    });
    final oldFile = File('${dir.path}/old.m4a')
      ..writeAsBytesSync(List<int>.filled(600 * 1024, 1));
    final newFile = File('${dir.path}/new.m4a')
      ..writeAsBytesSync(List<int>.filled(600 * 1024, 1));
    state.library.addAll(<Track>[
      Track(
        id: 'old',
        title: 'Old',
        kind: TrackKind.remote,
        videoId: 'old',
        downloadPath: oldFile.path,
      ),
      Track(
        id: 'new',
        title: 'New',
        kind: TrackKind.remote,
        videoId: 'new',
        downloadPath: newFile.path,
      ),
    ]);
    state.lastPlayedAt['old'] = 1;
    state.lastPlayedAt['new'] = 2;

    await state.setStorageCap(1);

    expect(
      state.library.firstWhere((t) => t.id == 'old').isDownloaded,
      isFalse,
    );
    expect(state.library.firstWhere((t) => t.id == 'new').isDownloaded, isTrue);
    expect(await oldFile.exists(), isFalse);
  });

  test('storage cap of zero keeps everything', () async {
    final state = AppState();
    addTearDown(state.dispose);
    final dir = await Directory.systemTemp.createTemp('niusic_cap2');
    addTearDown(() async {
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    });
    final file = File('${dir.path}/keep.m4a')
      ..writeAsBytesSync(List<int>.filled(600 * 1024, 1));
    state.library.add(
      Track(
        id: 'keep',
        title: 'Keep',
        kind: TrackKind.remote,
        videoId: 'keep',
        downloadPath: file.path,
      ),
    );
    await state.setStorageCap(0);
    expect(state.library.single.isDownloaded, isTrue);
    expect(await file.exists(), isTrue);
  });
}
