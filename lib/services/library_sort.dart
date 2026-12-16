import '../models/track.dart';

/// Sort orders supported by the library screen.
enum LibrarySort { name, artist, duration, recent, recentAdded }

/// Lowercases the title and strips a leading article so "The Beatles"
/// sorts under B.
String _titleKey(String title) {
  final lowered = title.toLowerCase().trim();
  return lowered.replaceFirst(RegExp(r'^(the|a|an)\s+'), '');
}

/// First index of each letter in a list that is already sorted by name.
/// Uses the same key as the name sort, so "The Beatles" falls under B.
/// Non letters are grouped under `#`. Used by the A-Z fast scroll.
Map<String, int> letterStarts(List<Track> sortedTracks) {
  final out = <String, int>{};
  for (var i = 0; i < sortedTracks.length; i++) {
    final key = _titleKey(sortedTracks[i].title);
    final first = key.isEmpty ? '#' : key[0].toUpperCase();
    final letter = RegExp(r'[A-Z]').hasMatch(first) ? first : '#';
    out.putIfAbsent(letter, () => i);
  }
  return out;
}

/// Directory that contains [track], or a label for streamed tracks.
String folderOf(Track track) {
  final path = track.path;
  if (path == null || path.isEmpty) {
    return track.isRemote ? 'Online' : 'Unknown';
  }
  final normalized = path.replaceAll('\\', '/');
  final slash = normalized.lastIndexOf('/');
  return slash <= 0 ? normalized : normalized.substring(0, slash);
}

/// Groups tracks by their containing folder. Folders are sorted by path.
Map<String, List<Track>> groupByFolder(List<Track> tracks) {
  final grouped = <String, List<Track>>{};
  for (final track in tracks) {
    grouped.putIfAbsent(folderOf(track), () => <Track>[]).add(track);
  }
  final keys = grouped.keys.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return <String, List<Track>>{for (final key in keys) key: grouped[key]!};
}

/// Returns a sorted copy of [tracks] without mutating it.
List<Track> sortLibrary(
  List<Track> tracks,
  LibrarySort sort,
  List<String> historyIds,
) {
  final list = List<Track>.of(tracks);
  switch (sort) {
    case LibrarySort.name:
      list.sort((a, b) => _titleKey(a.title).compareTo(_titleKey(b.title)));
    case LibrarySort.artist:
      list.sort(
        (a, b) => (a.author ?? a.title).toLowerCase().compareTo(
          (b.author ?? b.title).toLowerCase(),
        ),
      );
    case LibrarySort.duration:
      list.sort(
        (a, b) => (b.durationSeconds ?? 0).compareTo(a.durationSeconds ?? 0),
      );
    case LibrarySort.recentAdded:
      list.sort((a, b) => (b.dateAdded ?? 0).compareTo(a.dateAdded ?? 0));
    case LibrarySort.recent:
      final index = <String, int>{
        for (var i = 0; i < historyIds.length; i++) historyIds[i]: i,
      };
      list.sort(
        (a, b) => (index[a.id] ?? 1 << 30).compareTo(index[b.id] ?? 1 << 30),
      );
  }
  return list;
}
