import 'dart:convert';

import 'package:http/http.dart' as http;

/// Extracts suggestions from YouTube's JSONP response, for example
/// `x(["query",[["suggestion",0],["other",0]]])`.
///
/// Returns an empty list for anything unexpected instead of throwing, because
/// the endpoint sometimes answers with HTML or an error page.
List<String> parseSuggestions(String body) {
  final start = body.indexOf('(');
  final end = body.lastIndexOf(')');
  if (start < 0 || end <= start) {
    return <String>[];
  }
  try {
    final data = jsonDecode(body.substring(start + 1, end));
    if (data is! List || data.length < 2 || data[1] is! List) {
      return <String>[];
    }
    return (data[1] as List)
        .whereType<List>()
        .map((entry) => entry.isEmpty ? null : entry.first)
        .whereType<String>()
        .take(8)
        .toList();
  } catch (_) {
    return <String>[];
  }
}

class SuggestionsService {
  SuggestionsService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<String>> fetch(String query) async {
    final uri = Uri.parse(
      'https://suggestqueries-clients6.youtube.com/complete/search?client=youtube&hl=en&gl=en&q=${Uri.encodeComponent(query)}&callback=x',
    );
    final res = await _client
        .get(
          uri,
          headers: <String, String>{'User-Agent': 'Niusic/0.7 (Flutter)'},
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      return <String>[];
    }
    return parseSuggestions(res.body);
  }

  void dispose() {
    _client.close();
  }
}
