import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:niusic/services/oauth.dart';
import 'package:niusic/services/spotify_service.dart';
import 'package:niusic/services/youtube_account_service.dart';

void main() {
  test('auth url includes provider extra params', () {
    final uri = Uri.parse(
      buildAuthUrl(
        authorizeEndpoint: 'https://a',
        clientId: 'c',
        redirectUri: 'r',
        state: 's',
        challenge: 'ch',
        extraParams: <String, String>{
          'access_type': 'offline',
          'prompt': 'consent',
        },
      ),
    );
    expect(uri.queryParameters['access_type'], 'offline');
    expect(uri.queryParameters['prompt'], 'consent');
  });

  test('exchange posts a client secret when given', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode(<String, dynamic>{'access_token': 't', 'expires_in': 10}),
        200,
      );
    });
    await exchangeCode(
      client: client,
      tokenEndpoint: 'https://t',
      clientId: 'c',
      clientSecret: 'sec',
      code: 'x',
      verifier: 'v',
      redirectUri: 'r',
    );
    expect(captured.bodyFields['client_secret'], 'sec');
  });

  test('youtube playlists are parsed', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode(<String, dynamic>{
          'items': <dynamic>[
            {
              'id': 'p1',
              'snippet': {'title': 'Liked Music'},
              'contentDetails': {'itemCount': 40},
            },
          ],
        }),
        200,
      ),
    );
    final service = YoutubeAccountService(client: client);
    final playlists = await service.playlists('token');
    expect(playlists.single.name, 'Liked Music');
    expect(playlists.single.total, 40);
  });

  test('youtube playlist items skip deleted videos and page', () async {
    var calls = 0;
    final client = MockClient((request) async {
      calls++;
      final pageToken = request.url.queryParameters['pageToken'];
      if (pageToken == null) {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'items': <dynamic>[
              {
                'snippet': {
                  'title': 'Song A',
                  'videoOwnerChannelTitle': 'Artist A',
                },
              },
              {
                'snippet': {'title': 'Deleted video'},
              },
            ],
            'nextPageToken': 'next',
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode(<String, dynamic>{
          'items': <dynamic>[
            {
              'snippet': {
                'title': 'Song B',
                'videoOwnerChannelTitle': 'Artist B',
              },
            },
          ],
        }),
        200,
      );
    });
    final service = YoutubeAccountService(client: client);
    final songs = await service.playlistItems('token', 'p1');
    expect(calls, 2);
    expect(songs.map((song) => song.title).toList(), <String>[
      'Song A',
      'Song B',
    ]);
    expect(songs.first.artist, 'Artist A');
  });

  test('spotify profile name is parsed', () async {
    final service = SpotifyService(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode(<String, dynamic>{'display_name': 'Nico'}),
          200,
        ),
      ),
    );
    expect(await service.profileName('t'), 'Nico');
  });

  test('youtube channel name is parsed', () async {
    final service = YoutubeAccountService(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode(<String, dynamic>{
            'items': <dynamic>[
              {
                'snippet': {'title': 'My Channel'},
              },
            ],
          }),
          200,
        ),
      ),
    );
    expect(await service.channelName('t'), 'My Channel');
  });

  test('youtube 401 raises unauthorized', () async {
    final service = YoutubeAccountService(
      client: MockClient((_) async => http.Response('no', 401)),
    );
    await expectLater(
      service.playlists('bad'),
      throwsA(isA<YoutubeUnauthorized>()),
    );
  });
}
