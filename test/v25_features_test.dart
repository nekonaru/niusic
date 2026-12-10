import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:niusic/models/radio_station.dart';
import 'package:niusic/services/player_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('search history keeps the newest first without duplicates', () async {
    final state = AppState();
    addTearDown(state.dispose);
    await state.addSearchQuery('lofi');
    await state.addSearchQuery('jazz');
    await state.addSearchQuery('LOFI');
    expect(state.searchHistory, <String>['LOFI', 'jazz']);
    await state.removeSearchQuery('jazz');
    expect(state.searchHistory, <String>['LOFI']);
    await state.clearSearchHistory();
    expect(state.searchHistory, isEmpty);
  });

  test('search history survives a reload', () async {
    final first = AppState();
    await first.addSearchQuery('ambient');
    first.dispose();
    final second = AppState();
    addTearDown(second.dispose);
    await second.load();
    expect(second.searchHistory, <String>['ambient']);
  });

  test('radio station tags split into clean chips', () {
    const station = RadioStation(
      stationUuid: 'u',
      name: 'Station',
      streamUrl: 'https://example.com/stream',
      tags: 'jazz, chill , ,lofi',
    );
    expect(station.tagList, <String>['jazz', 'chill', 'lofi']);
  });

  test('radio station without tags has an empty list', () {
    const station = RadioStation(
      stationUuid: 'u',
      name: 'Station',
      streamUrl: 'https://example.com/stream',
    );
    expect(station.tagList, isEmpty);
  });
}
