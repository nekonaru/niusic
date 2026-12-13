import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:niusic/services/library_merge.dart';
import 'package:niusic/services/player_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('normalizeLocalPath ignores case and separators', () {
    expect(
      normalizeLocalPath(r'C:\Music\Album\A.mp3'),
      normalizeLocalPath('c:/music/album/a.mp3'),
    );
  });

  test(
    'adding the same file with another spelling does not duplicate',
    () async {
      final state = AppState();
      addTearDown(state.dispose);
      await state.addPaths(<String>[r'C:\Music\Song.mp3']);
      await state.addPaths(<String>['c:/music/song.mp3']);
      expect(state.library.length, 1);
    },
  );

  test('different files are still added', () async {
    final state = AppState();
    addTearDown(state.dispose);
    await state.addPaths(<String>['C:/Music/One.mp3']);
    await state.addPaths(<String>['C:/Music/Two.mp3']);
    expect(state.library.length, 2);
  });
}
