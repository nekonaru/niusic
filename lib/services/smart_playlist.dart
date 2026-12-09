import '../models/smart_rule.dart';
import '../models/track.dart';

bool _matchesBool(bool actual, String value) {
  final normalized = value.trim().toLowerCase();
  final expected =
      normalized == 'true' || normalized == 'ya' || normalized == '1';
  return actual == expected;
}

bool _matchesNumber(int? actual, SmartOp op, String value) {
  final target = int.tryParse(value.trim());
  if (actual == null || target == null) {
    return false;
  }
  switch (op) {
    case SmartOp.atLeast:
      return actual >= target;
    case SmartOp.atMost:
      return actual <= target;
    case SmartOp.contains:
    case SmartOp.equals:
      return actual == target;
  }
}

bool _matchesText(String actual, SmartOp op, String value) {
  final text = actual.toLowerCase();
  final target = value.toLowerCase().trim();
  return op == SmartOp.contains ? text.contains(target) : text == target;
}

/// True when [track] satisfies one rule. [favorite] comes from the Favorites
/// playlist because Track itself has no favorite flag.
bool matchesSmartRule(SmartRule rule, Track track, {required bool favorite}) {
  switch (rule.field) {
    case SmartField.title:
      return _matchesText(track.title, rule.op, rule.value);
    case SmartField.artist:
      return _matchesText(track.author ?? '', rule.op, rule.value);
    case SmartField.album:
      return _matchesText(track.album ?? '', rule.op, rule.value);
    case SmartField.genre:
      return _matchesText(track.genre ?? '', rule.op, rule.value);
    case SmartField.year:
      return _matchesNumber(track.year, rule.op, rule.value);
    case SmartField.duration:
      return _matchesNumber(track.durationSeconds, rule.op, rule.value);
    case SmartField.downloaded:
      return _matchesBool(track.isDownloaded, rule.value);
    case SmartField.favorite:
      return _matchesBool(favorite, rule.value);
  }
}

/// Tracks matching every rule. An empty rule list matches nothing, so a smart
/// playlist never accidentally becomes the whole library.
List<Track> evaluateSmartPlaylist({
  required List<SmartRule> rules,
  required List<Track> library,
  required bool Function(String trackId) isFavorite,
}) {
  if (rules.isEmpty) {
    return <Track>[];
  }
  return library
      .where(
        (track) => rules.every(
          (rule) =>
              matchesSmartRule(rule, track, favorite: isFavorite(track.id)),
        ),
      )
      .toList();
}
