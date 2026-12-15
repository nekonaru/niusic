import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:niusic/services/async_pool.dart';
import 'package:niusic/services/library_import.dart';
import 'package:niusic/services/youtube_account_service.dart';

void main() {
  group('forEachConcurrent', () {
    test('respects the limit and processes every item once', () async {
      var active = 0;
      var maxActive = 0;
      final seen = <int>[];
      await forEachConcurrent(List<int>.generate(10, (i) => i), (
        item,
        index,
      ) async {
        active++;
        if (active > maxActive) maxActive = active;
        await Future<void>.delayed(const Duration(milliseconds: 3));
        seen.add(item);
        active--;
      }, concurrency: 3);
      expect(maxActive, lessThanOrEqualTo(3));
      expect(maxActive, greaterThan(1));
      expect(seen..sort(), List<int>.generate(10, (i) => i));
    });

    test('passes the index of each item', () async {
      final pairs = <String>[];
      await forEachConcurrent(
        <String>['a', 'b', 'c'],
        (item, index) async => pairs.add('$index:$item'),
        concurrency: 2,
      );
      expect(pairs..sort(), <String>['0:a', '1:b', '2:c']);
    });

    test('stops starting items when cancelled', () async {
      var started = 0;
      var cancelled = false;
      await forEachConcurrent(
        List<int>.generate(20, (i) => i),
        (item, index) async {
          started++;
          if (started == 2) cancelled = true;
          await Future<void>.delayed(const Duration(milliseconds: 2));
        },
        concurrency: 2,
        isCancelled: () => cancelled,
      );
      expect(started, greaterThanOrEqualTo(2));
      expect(started, lessThan(20));
    });
  });

  group('cleanSearchTitle', () {
    test('removes feat and official video noise', () {
      expect(cleanSearchTitle('Song (feat. X) [Official Video]'), 'Song');
    });

    test('removes topic and lyric suffixes', () {
      expect(cleanSearchTitle('Song - Topic'), 'Song');
      expect(cleanSearchTitle('Song - Official Audio'), 'Song');
    });

    test('keeps a plain title and never returns empty', () {
      expect(cleanSearchTitle('Plain Title'), 'Plain Title');
      expect(cleanSearchTitle('(Official Video)'), '(Official Video)');
    });
  });

  test('google revoke posts the token', () async {
    late http.Request captured;
    final service = YoutubeAccountService(
      client: MockClient((request) async {
        captured = request;
        return http.Response('', 200);
      }),
    );
    await service.revoke('refresh-token');
    expect(captured.url.host, 'oauth2.googleapis.com');
    expect(captured.bodyFields['token'], 'refresh-token');
  });
}
