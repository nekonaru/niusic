import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:niusic/services/player_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('ui epoch bumps on a regular state change', () async {
    final state = AppState();
    addTearDown(state.dispose);
    final before = state.uiEpoch.value;
    await state.setShuffleMode(true);
    expect(state.uiEpoch.value, greaterThan(before));
  });
}
