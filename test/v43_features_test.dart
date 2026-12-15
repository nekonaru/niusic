import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:niusic/services/oauth.dart';
import 'package:niusic/services/player_service.dart';
import 'package:niusic/services/spotify_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('pkce pair is deterministic for a seed and base64url', () {
    final pair = generatePkce(Random(1));
    expect(pair.verifier, isNot(contains('=')));
    expect(pair.challenge, isNot(contains('=')));
    expect(pair.verifier.length, greaterThan(30));
    expect(generatePkce(Random(1)).challenge, pair.challenge);
    expect(generatePkce(Random(2)).challenge, isNot(pair.challenge));
  });

  test('auth url carries pkce and state parameters', () {
    final uri = Uri.parse(
      buildAuthUrl(
        authorizeEndpoint: 'https://acc/authorize',
        clientId: 'cid',
        redirectUri: 'http://127.0.0.1:8888/callback',
        state: 'st',
        challenge: 'ch',
        scopes: <String>['a', 'b'],
      ),
    );
    expect(uri.queryParameters['client_id'], 'cid');
    expect(uri.queryParameters['code_challenge'], 'ch');
    expect(uri.queryParameters['code_challenge_method'], 'S256');
    expect(uri.queryParameters['scope'], 'a b');
    expect(uri.queryParameters['response_type'], 'code');
    expect(
      uri.queryParameters['redirect_uri'],
      'http://127.0.0.1:8888/callback',
    );
  });

  test('token json keeps the absolute expiry', () {
    final token = OAuthToken.fromJson(<String, dynamic>{
      'access_token': 'a',
      'refresh_token': 'r',
      'expires_in': 3600,
    });
    final restored = OAuthToken.fromStoredJson(token.toJson());
    expect(restored.accessToken, 'a');
    expect(restored.refreshToken, 'r');
    expect(
      restored.expiresAt!.difference(token.expiresAt!).inSeconds.abs() <= 2,
      isTrue,
    );
    expect(restored.isExpired, isFalse);
  });

  test('redirect urls are parsed', () {
    expect(
      parseRedirect('http://127.0.0.1:8888/callback?code=c&state=s')!.code,
      'c',
    );
    expect(
      parseRedirect('http://x/?error=access_denied')!.error,
      'access_denied',
    );
    expect(parseRedirect('http://x/'), isNull);
  });

  test('exchange code posts the verifier', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode(<String, dynamic>{'access_token': 'tok', 'expires_in': 100}),
        200,
      );
    });
    final token = await exchangeCode(
      client: client,
      tokenEndpoint: 'https://t',
      clientId: 'cid',
      code: 'c',
      verifier: 'v',
      redirectUri: 'r',
    );
    expect(token.accessToken, 'tok');
    expect(captured.bodyFields['code_verifier'], 'v');
    expect(captured.bodyFields['grant_type'], 'authorization_code');
  });

  test('refresh keeps the old refresh token when omitted', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode(<String, dynamic>{'access_token': 'new', 'expires_in': 100}),
        200,
      ),
    );
    final current = OAuthToken(
      accessToken: 'old',
      refreshToken: 'r',
      expiresAt: DateTime.now().subtract(const Duration(minutes: 5)),
    );
    final refreshed = await refreshToken(
      client: client,
      tokenEndpoint: 'https://t',
      clientId: 'cid',
      current: current,
    );
    expect(refreshed.accessToken, 'new');
    expect(refreshed.refreshToken, 'r');
  });

  test('spotify liked songs are paged and parsed', () async {
    var calls = 0;
    final client = MockClient((request) async {
      calls++;
      final offset = request.url.queryParameters['offset'];
      if (offset == '0') {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'items': <dynamic>[
              {
                'track': {
                  'name': 'One',
                  'artists': [
                    {'name': 'A'},
                    {'name': 'B'},
                  ],
                },
              },
              {'track': null},
            ],
            'next': 'yes',
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode(<String, dynamic>{
          'items': <dynamic>[
            {
              'track': {
                'name': 'Two',
                'artists': [
                  {'name': 'C'},
                ],
              },
            },
          ],
          'next': null,
        }),
        200,
      );
    });
    final service = SpotifyService(client: client);
    final songs = await service.likedSongs('token');
    expect(calls, 2);
    expect(songs.map((song) => song.title).toList(), <String>['One', 'Two']);
    expect(songs.first.artist, 'A, B');
  });

  test('spotify 401 raises unauthorized', () async {
    final client = MockClient((_) async => http.Response('no', 401));
    final service = SpotifyService(client: client);
    await expectLater(
      service.likedSongs('bad'),
      throwsA(isA<SpotifyUnauthorized>()),
    );
  });

  test('complete login exchanges the code with the service client', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode(<String, dynamic>{'access_token': 'tok', 'expires_in': 10}),
        200,
      );
    });
    final service = SpotifyService(client: client);
    final token = await service.completeLogin(
      code: 'c',
      verifier: 'v',
      redirectUri: 'r',
      clientId: 'cid',
    );
    expect(token.accessToken, 'tok');
    expect(captured.bodyFields['code'], 'c');
    expect(captured.bodyFields['code_verifier'], 'v');
  });

  test('spotify playlists are parsed', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode(<String, dynamic>{
          'items': <dynamic>[
            {
              'id': 'p1',
              'name': 'Mix',
              'tracks': {'total': 12},
            },
            {
              'id': 'p2',
              'name': 'Chill',
              'tracks': {'total': 3},
            },
          ],
        }),
        200,
      ),
    );
    final service = SpotifyService(client: client);
    final playlists = await service.playlists('token');
    expect(playlists.length, 2);
    expect(playlists.first.name, 'Mix');
    expect(playlists.first.total, 12);
  });

  test('spotify client id persists', () async {
    final state = AppState();
    addTearDown(state.dispose);
    await state.setSpotifyClientId('abc');
    final second = AppState();
    addTearDown(second.dispose);
    await second.load();
    expect(second.spotifyClientId, 'abc');
    expect(second.spotifyConnected, isFalse);
  });
}
