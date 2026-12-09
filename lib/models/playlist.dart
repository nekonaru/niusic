import 'smart_rule.dart';
import 'track.dart';

class Playlist {
  Playlist({
    required this.id,
    required this.name,
    List<String>? trackIds,
    this.coverTrackId,
    List<SmartRule>? rules,
  }) : trackIds = trackIds ?? <String>[],
       rules = rules == null || rules.isEmpty
           ? null
           : List<SmartRule>.of(rules);

  final String id;
  String name;
  List<String> trackIds;
  String? coverTrackId;

  /// Smart playlists compute their tracks from these rules instead of the
  /// stored [trackIds].
  List<SmartRule>? rules;

  bool get isSmart => rules != null && rules!.isNotEmpty;

  int get length => trackIds.length;

  bool contains(String id) => trackIds.contains(id);

  void add(Track track) {
    if (!trackIds.contains(track.id)) {
      trackIds.add(track.id);
    }
  }

  void removeId(String id) {
    trackIds.remove(id);
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'trackIds': trackIds,
      'cover': coverTrackId,
      if (rules != null) 'rules': rules!.map((rule) => rule.toJson()).toList(),
    };
  }

  factory Playlist.fromJson(Map<String, dynamic> json) {
    final ids = <String>[];
    // Read both new key and legacy key for backward compat.
    final raw = json['trackIds'] ?? json['trackPaths'];
    if (raw is List) {
      for (final item in raw) {
        if (item is String) {
          ids.add(item);
        }
      }
    }
    final rulesRaw = json['rules'];
    final rules = <SmartRule>[];
    if (rulesRaw is List) {
      for (final item in rulesRaw) {
        if (item is Map<String, dynamic>) {
          rules.add(SmartRule.fromJson(item));
        }
      }
    }
    return Playlist(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Untitled',
      trackIds: ids,
      coverTrackId: json['cover'] as String?,
      rules: rules,
    );
  }
}
