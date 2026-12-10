import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:niusic/services/launch_paths.dart';
import 'package:niusic/services/player_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('home section visibility persists', () async {
    final state = AppState();
    addTearDown(state.dispose);
    expect(state.homeSectionVisible('chart'), isTrue);
    await state.setHomeSectionVisible('chart', false);
    expect(state.homeSectionVisible('chart'), isFalse);

    final second = AppState();
    addTearDown(second.dispose);
    await second.load();
    expect(second.homeSectionVisible('chart'), isFalse);
    expect(second.homeSectionVisible('downloads'), isTrue);
  });

  test('home section order persists and fills missing keys', () async {
    final state = AppState();
    addTearDown(state.dispose);
    await state.setHomeSectionOrder(<String>['downloads', 'chart']);
    expect(state.homeSectionOrder.take(2).toList(), <String>[
      'downloads',
      'chart',
    ]);
    expect(state.homeSectionOrder.length, AppState.homeSections.length);

    final second = AppState();
    addTearDown(second.dispose);
    await second.load();
    expect(second.homeSectionOrder.first, 'downloads');
  });

  test('high contrast persists', () async {
    final state = AppState();
    addTearDown(state.dispose);
    await state.setHighContrast(true);
    final second = AppState();
    addTearDown(second.dispose);
    await second.load();
    expect(second.highContrast, isTrue);
  });

  test('launch paths are de-duplicated', () async {
    final dir = await Directory.systemTemp.createTemp('niusic_launch');
    addTearDown(() async {
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    });
    final file = File('${dir.path}/song.mp3')..writeAsBytesSync(<int>[0, 1]);
    final paths = audioLaunchPaths(<String>[file.path, file.path, '--flag']);
    expect(paths, <String>[file.path]);
  });
}
