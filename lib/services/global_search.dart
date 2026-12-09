import '../models/playlist.dart';
import '../models/track.dart';

/// Grouped results of one query across every user-visible collection.
class GlobalSearchResults {
  const GlobalSearchResults({
    required this.query,
    required this.songs,
    required this.albums,
    required this.artists,
    required this.playlists,
    required this.history,
  });

  final String query;
  final List<Track> songs;
  final List<MapEntry<String, List<Track>>> albums;
  final List<MapEntry<String, List<Track>>> artists;
  final List<Playlist> playlists;
  final List<Track> history;

  bool get isEmpty =>
      songs.isEmpty &&
      albums.isEmpty &&
      artists.isEmpty &&
      playlists.isEmpty &&
      history.isEmpty;
}

bool _matches(String? value, String query) =>
    value != null && value.toLowerCase().contains(query);

/// Searches songs, albums, artists, playlists and history in one pass.
/// [query] is matched case-insensitively against the relevant fields.
GlobalSearchResults globalSearch({
  required String query,
  required List<Track> library,
  required List<Playlist> playlists,
  required List<String> historyIds,
  int limit = 8,
}) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) {
    return const GlobalSearchResults(
      query: '',
      songs: <Track>[],
      albums: <MapEntry<String, List<Track>>>[],
      artists: <MapEntry<String, List<Track>>>[],
      playlists: <Playlist>[],
      history: <Track>[],
    );
  }

  final songs = <Track>[];
  final albums = <String, List<Track>>{};
  final artists = <String, List<Track>>{};
  for (final track in library) {
    final isSong =
        _matches(track.title, normalized) ||
        _matches(track.author, normalized) ||
        _matches(track.album, normalized) ||
        _matches(track.genre, normalized);
    if (isSong) {
      songs.add(track);
    }
    final album = track.album?.trim();
    if (album != null && album.isNotEmpty && _matches(album, normalized)) {
      albums.putIfAbsent(album, () => <Track>[]).add(track);
    }
    final artist = track.author?.trim();
    if (artist != null && artist.isNotEmpty && _matches(artist, normalized)) {
      artists.putIfAbsent(artist, () => <Track>[]).add(track);
    }
  }

  final matchedPlaylists = playlists
      .where((playlist) => _matches(playlist.name, normalized))
      .take(limit)
      .toList();

  final byId = <String, Track>{for (final track in library) track.id: track};
  final history = <Track>[];
  for (final id in historyIds) {
    final track = byId[id];
    if (track != null &&
        (_matches(track.title, normalized) ||
            _matches(track.author, normalized))) {
      history.add(track);
      if (history.length >= limit) {
        break;
      }
    }
  }

  List<MapEntry<String, List<Track>>> top(Map<String, List<Track>> map) {
    final entries = map.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));
    return entries.take(limit).toList();
  }

  return GlobalSearchResults(
    query: query.trim(),
    songs: songs.take(limit).toList(),
    albums: top(albums),
    artists: top(artists),
    playlists: matchedPlaylists,
    history: history,
  );
}
