import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'oauth.dart';

/// Opens [url] in the default browser without a plugin.
Future<void> openBrowser(String url) async {
  try {
    if (Platform.isWindows) {
      // The empty argument keeps 'start' from treating the URL as a title.
      await Process.run('cmd', <String>['/c', 'start', '', url]);
    } else if (Platform.isMacOS) {
      await Process.run('open', <String>[url]);
    } else if (Platform.isLinux) {
      await Process.run('xdg-open', <String>[url]);
    }
  } catch (_) {
    // The user can still copy the URL manually.
  }
}

/// Runs the PKCE authorization flow with a loopback redirect, the standard
/// approach for desktop apps. Returns null when the user cancels or the
/// callback does not match.
///
/// [port] must match [redirectUri] and be registered in the provider's app.
Future<OAuthToken?> runLoopbackLogin({
  required String authorizeEndpoint,
  required String tokenEndpoint,
  required String clientId,
  required String redirectUri,
  required int port,
  List<String> scopes = const <String>[],
  Map<String, String> extraParams = const <String, String>{},
  String? clientSecret,
  http.Client? client,
  bool browse = true,
  Duration timeout = const Duration(minutes: 5),
}) async {
  final pkce = generatePkce();
  final state = generateState();
  final url = buildAuthUrl(
    authorizeEndpoint: authorizeEndpoint,
    clientId: clientId,
    redirectUri: redirectUri,
    state: state,
    challenge: pkce.challenge,
    scopes: scopes,
    extraParams: extraParams,
  );
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  try {
    if (browse) {
      unawaited(openBrowser(url));
    }
    final request = await server.first.timeout(timeout);
    final redirect = parseRedirect(request.uri.toString());
    request.response.headers.contentType = ContentType.html;
    request.response.write(
      redirect?.error == null && redirect?.code != null
          ? '<html><body><h2>Niusic</h2>'
                '<p>Login selesai. Kembali ke aplikasi.</p></body></html>'
          : '<html><body><h2>Niusic</h2>'
                '<p>Login gagal. Kembali ke aplikasi dan coba lagi.</p>'
                '</body></html>',
    );
    await request.response.close();
    if (redirect == null || redirect.code == null || redirect.state != state) {
      return null;
    }
    return await exchangeCode(
      client: client ?? http.Client(),
      tokenEndpoint: tokenEndpoint,
      clientId: clientId,
      code: redirect.code!,
      verifier: pkce.verifier,
      redirectUri: redirectUri,
      clientSecret: clientSecret,
    );
  } on TimeoutException {
    return null;
  } finally {
    await server.close(force: true);
  }
}
