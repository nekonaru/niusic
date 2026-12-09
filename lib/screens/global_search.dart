part of 'screens.dart';

/// One search box across songs, albums, artists, playlists and history.
class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({
    required this.state,
    required this.strings,
    super.key,
  });

  final AppState state;
  final AppStrings strings;

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _playTrack(Track track) {
    final index = widget.state.queueIndexOf(track);
    if (index >= 0) {
      widget.state.playAt(index);
    } else {
      widget.state.playTracksNow(<Track>[track]);
    }
  }

  Widget _section(String title, List<Widget> children) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        ...children,
      ],
    );
  }

  Widget _trackTile(Track track, {VoidCallback? onTap}) {
    return ListTile(
      leading: track.albumId != null
          ? _AlbumArtImage(
              state: widget.state,
              albumId: track.albumId!,
              size: 40,
            )
          : const CircleAvatar(child: Icon(Icons.music_note)),
      title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        track.subtitle ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: onTap ?? () => _playTrack(track),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final state = widget.state;
    final results = globalSearch(
      query: _query,
      library: state.library,
      playlists: state.playlists,
      historyIds: state.historyIds,
    );
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: strings.searchAllHint,
            border: InputBorder.none,
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              tooltip: strings.clear,
              onPressed: () {
                _controller.clear();
                setState(() => _query = '');
              },
            ),
        ],
      ),
      body: _query.trim().isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(strings.searchAllHint, textAlign: TextAlign.center),
              ),
            )
          : results.isEmpty
          ? Center(child: Text(strings.noResults))
          : ListView(
              children: [
                _section(strings.songs, [
                  for (final track in results.songs) _trackTile(track),
                ]),
                _section(strings.albums, [
                  for (final entry in results.albums)
                    ListTile(
                      leading: entry.value.first.albumId != null
                          ? _AlbumArtImage(
                              state: state,
                              albumId: entry.value.first.albumId!,
                              size: 40,
                            )
                          : const CircleAvatar(child: Icon(Icons.album)),
                      title: Text(entry.key),
                      subtitle: Text(
                        '${entry.value.length} ${strings.tracksCount}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) => CollectionDetailScreen(
                            title: entry.key,
                            tracks: entry.value,
                            state: state,
                            strings: strings,
                          ),
                        ),
                      ),
                    ),
                ]),
                _section(strings.artists, [
                  for (final entry in results.artists)
                    ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(entry.key),
                      subtitle: Text(
                        '${entry.value.length} ${strings.tracksCount}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) => CollectionDetailScreen(
                            title: entry.key,
                            tracks: entry.value,
                            state: state,
                            strings: strings,
                          ),
                        ),
                      ),
                    ),
                ]),
                _section(strings.playlists, [
                  for (final playlist in results.playlists)
                    ListTile(
                      leading: Icon(
                        playlist.isSmart
                            ? Icons.auto_awesome
                            : Icons.queue_music,
                      ),
                      title: Text(playlist.name),
                      subtitle: Text(
                        '${state.tracksOfPlaylist(playlist).length} '
                        '${strings.tracksCount}',
                      ),
                      trailing: const Icon(Icons.play_arrow),
                      onTap: () =>
                          state.playTracksNow(state.tracksOfPlaylist(playlist)),
                    ),
                ]),
                _section(strings.history, [
                  for (final track in results.history)
                    _trackTile(track, onTap: () => _playTrack(track)),
                ]),
              ],
            ),
    );
  }
}
