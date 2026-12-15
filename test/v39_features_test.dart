import 'package:flutter_test/flutter_test.dart';

import 'package:niusic/services/suggestions_service.dart';

void main() {
  test('parses a normal JSONP suggestion response', () {
    final body =
        'x(["lofi",[["lofi hip hop",0],["lofi beats",0],["lofi radio",0]]])';
    expect(parseSuggestions(body), <String>[
      'lofi hip hop',
      'lofi beats',
      'lofi radio',
    ]);
  });

  test('returns an empty list for malformed responses', () {
    expect(parseSuggestions(''), isEmpty);
    expect(parseSuggestions('<html>error</html>'), isEmpty);
    expect(parseSuggestions('x(not json)'), isEmpty);
    expect(parseSuggestions('x(["q"])'), isEmpty);
  });

  test('skips entries that are not text', () {
    final body = 'x(["q",[["ok",0],[1,0],[]]])';
    expect(parseSuggestions(body), <String>['ok']);
  });

  test('caps the list at eight suggestions', () {
    final entries = List<String>.generate(12, (i) => 'suggestion $i');
    final body = 'x(["q",[${entries.map((e) => '["$e",0]').join(',')}]])';
    expect(parseSuggestions(body).length, 8);
  });
}
