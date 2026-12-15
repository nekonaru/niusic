import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:niusic/services/player_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('backup carries home layout, eq presets and search history', () async {
    final state = AppState();
    addTearDown(state.dispose);
    await state.setHomeSectionVisible('chart', false);
    await state.setHomeSectionOrder(<String>['downloads', 'chart']);
    await state.addSearchQuery('lofi');
    state.customEqPresets['warm'] = <double>[3, 2, 1];

    final extras = state.backupExtras();
    expect(
      (extras['homeLayout'] as Map<String, dynamic>)['hidden'],
      contains('chart'),
    );
    expect(extras['searchHistory'], contains('lofi'));
    expect(
      (extras['customEqPresets'] as Map<String, dynamic>)['warm'],
      isNotNull,
    );

    final second = AppState();
    addTearDown(second.dispose);
    await second.load();
    // Change everything, then restore.
    await second.setHomeSectionVisible('chart', true);
    await second.clearSearchHistory();
    second.customEqPresets.clear();

    await second.applyBackupExtras(extras);
    expect(second.homeSectionVisible('chart'), isFalse);
    expect(second.homeSectionOrder.first, 'downloads');
    expect(second.searchHistory, contains('lofi'));
    expect(second.customEqPresets['warm'], <double>[3, 2, 1]);
  });
}
