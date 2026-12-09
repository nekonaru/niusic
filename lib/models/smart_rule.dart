/// Fields a smart playlist can filter on.
enum SmartField {
  title,
  artist,
  album,
  genre,
  year,
  duration,
  downloaded,
  favorite,
}

/// Comparison used by a smart playlist rule.
enum SmartOp { contains, equals, atLeast, atMost }

/// One condition of a smart playlist. Playlists with rules rebuild their
/// track list from the library every time they are opened.
class SmartRule {
  const SmartRule({required this.field, required this.op, required this.value});

  final SmartField field;
  final SmartOp op;
  final String value;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'field': field.name,
    'op': op.name,
    'value': value,
  };

  factory SmartRule.fromJson(Map<String, dynamic> json) {
    return SmartRule(
      field: SmartField.values.firstWhere(
        (field) => field.name == json['field'],
        orElse: () => SmartField.title,
      ),
      op: SmartOp.values.firstWhere(
        (op) => op.name == json['op'],
        orElse: () => SmartOp.contains,
      ),
      value: json['value'] as String? ?? '',
    );
  }
}
