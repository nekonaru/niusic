import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

/// Verifier and challenge for the PKCE authorization code flow.
class PkcePair {
  const PkcePair({required this.verifier, required this.challenge});

  final String verifier;
  final String challenge;
}

String _base64Url(List<int> bytes) =>
    base64Url.encode(bytes).replaceAll('=', '');

/// Creates a PKCE pair. [random] is injectable so tests are deterministic.
PkcePair generatePkce([Random? random]) {
  final rng = random ?? Random.secure();
  final verifierBytes = List<int>.generate(32, (_) => rng.nextInt(256));
  final verifier = _base64Url(verifierBytes);
  final challenge = _base64Url(sha256.convert(utf8.encode(verifier)).bytes);
  return PkcePair(verifier: verifier, challenge: challenge);
}

/// Opaque value echoed back by the provider to guard against CSRF.
String generateState([Random? random]) {
  final rng = random ?? Random.secure();
  return _base64Url(List<int>.generate(16, (_) => rng.nextInt(256)));
}

/// Builds the provider authorization URL.
String buildAuthUrl({
  required String authorizeEndpoint,
  required String clientId,
  required String redirectUri,
  required String state,
  required String challenge,
  List<String> scopes = const <String>[],
  Map<String, String> extraParams = const <String, String>{},
}) {
  final uri = Uri.parse(authorizeEndpoint).replace(
    queryParameters: <String, String>{
      'client_id': clientId,
      'response_type': 'code',
      'redirect_uri': redirectUri,
      'code_challenge_method': 'S256',
      'code_challenge': challenge,
      'state': state,
      if (scopes.isNotEmpty) 'scope': scopes.join(' '),
      ...extraParams,
    },
  );
  return uri.toString();
}

/// Access token returned by the token endpoint, kept on the device only.
class OAuthToken {
  const OAuthToken({
    required this.accessToken,
    this.refreshToken,
    this.expiresAt,
    this.scope,
  });

  final String accessToken;
  final String? refreshToken;
  final DateTime? expiresAt;
  final String? scope;

  bool get isExpired =>
      expiresAt != null &&
      DateTime.now().isAfter(expiresAt!.subtract(const Duration(minutes: 1)));

  factory OAuthToken.fromJson(
    Map<String, dynamic> json, {
    OAuthToken? previous,
  }) {
    final expiresIn = json['expires_in'];
    return OAuthToken(
      accessToken: json['access_token'] as String? ?? '',
      refreshToken: json['refresh_token'] as String? ?? previous?.refreshToken,
      expiresAt: expiresIn is num
          ? DateTime.now().add(Duration(seconds: expiresIn.toInt()))
          : null,
      scope: json['scope'] as String? ?? previous?.scope,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'access_token': accessToken,
    if (refreshToken != null) 'refresh_token': refreshToken,
    if (expiresAt != null) 'expires_at': expiresAt!.millisecondsSinceEpoch,
    if (scope != null) 'scope': scope,
  };

  /// Reads a token written by [toJson], keeping the absolute expiry.
  factory OAuthToken.fromStoredJson(Map<String, dynamic> json) {
    final expires = json['expires_at'];
    return OAuthToken(
      accessToken: json['access_token'] as String? ?? '',
      refreshToken: json['refresh_token'] as String?,
      expiresAt: expires is num
          ? DateTime.fromMillisecondsSinceEpoch(expires.toInt())
          : null,
      scope: json['scope'] as String?,
    );
  }
}

/// Exchanges an authorization code for a token.
Future<OAuthToken> exchangeCode({
  required http.Client client,
  required String tokenEndpoint,
  required String clientId,
  required String code,
  required String verifier,
  required String redirectUri,
  String? clientSecret,
  OAuthToken? previous,
}) async {
  final response = await client
      .post(
        Uri.parse(tokenEndpoint),
        headers: <String, String>{
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: <String, String>{
          'grant_type': 'authorization_code',
          'code': code,
          'redirect_uri': redirectUri,
          'client_id': clientId,
          'code_verifier': verifier,
          if (clientSecret != null && clientSecret.isNotEmpty)
            'client_secret': clientSecret,
        },
      )
      .timeout(const Duration(seconds: 20));
  if (response.statusCode != 200) {
    throw StateError('token request failed: ${response.statusCode}');
  }
  return OAuthToken.fromJson(
    jsonDecode(response.body) as Map<String, dynamic>,
    previous: previous,
  );
}

/// Refreshes an expired token. Providers that do not rotate refresh tokens
/// keep the previous one.
Future<OAuthToken> refreshToken({
  required http.Client client,
  required String tokenEndpoint,
  required String clientId,
  required OAuthToken current,
  String? clientSecret,
}) async {
  final refresh = current.refreshToken;
  if (refresh == null || refresh.isEmpty) {
    throw StateError('no refresh token');
  }
  final response = await client
      .post(
        Uri.parse(tokenEndpoint),
        headers: <String, String>{
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: <String, String>{
          'grant_type': 'refresh_token',
          'refresh_token': refresh,
          'client_id': clientId,
          if (clientSecret != null && clientSecret.isNotEmpty)
            'client_secret': clientSecret,
        },
      )
      .timeout(const Duration(seconds: 20));
  if (response.statusCode != 200) {
    throw StateError('refresh failed: ${response.statusCode}');
  }
  return OAuthToken.fromJson(
    jsonDecode(response.body) as Map<String, dynamic>,
    previous: current,
  );
}

/// Parses the redirect URL returned by the loopback server or the app link.
/// Returns null when the URL is not a valid callback.
({String? code, String? state, String? error})? parseRedirect(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) {
    return null;
  }
  final params = uri.queryParameters;
  final code = params['code'];
  final state = params['state'];
  final error = params['error'];
  if (code == null && error == null) {
    return null;
  }
  return (code: code, state: state, error: error);
}
