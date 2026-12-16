part of 'screens.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    required this.state,
    required this.strings,
    required this.onImport,
    super.key,
  });

  final AppState state;
  final AppStrings strings;
  final VoidCallback onImport;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String query = '';
  String filter = 'all';
  String view = 'songs';
  final Set<String> _selected = <String>{};
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool get _selecting => _selected.isNotEmpty;

  void _toggleSelection(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        _selected.add(id);
      }
    });
  }

  List<Track> _selectedTracks() {
    return widget.state.library
        .where((track) => _selected.contains(track.id))
        .toList();
  }

  Future<void> _addSelectedToQueue() async {
    await widget.state.addTracksToQueue(_selectedTracks());
    setState(_selected.clear);
  }

  Future<void> _addSelectedToFavorites() async {
    await widget.state.addManyToFavorites(_selectedTracks());
    setState(_selected.clear);
  }

  Future<void> _addSelectedToPlaylist() async {
    final state = widget.state;
    final strings = widget.strings;
    final playlists = state.playlists
        .where((playlist) => playlist.id != 'favorites')
        .toList();
    Playlist? target;
    if (playlists.isEmpty) {
      target = await state.createPlaylist(strings.newPlaylist);
    } else if (playlists.length == 1) {
      target = playlists.first;
    } else {
      target = await showModalBottomSheet<Playlist>(
        context: context,
        builder: (context) {
          return ListView.builder(
            shrinkWrap: true,
            itemCount: playlists.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(playlists[index].name),
                onTap: () => Navigator.pop(context, playlists[index]),
              );
            },
          );
        },
      );
    }
    if (target != null) {
      await state.addTracksToPlaylist(target, _selectedTracks());
    }
    setState(_selected.clear);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final strings = widget.strings;
    final filtered = sortLibrary(
      state.searchLibrary(query).where((track) {
        switch (filter) {
          case 'local':
            return track.isLocal && !track.isDownloaded;
          case 'downloaded':
            return track.isDownloaded;
          case 'online':
            return track.isRemote &&
                !(track.videoId?.startsWith('radio:') ?? false);
          case 'radio':
            return track.videoId?.startsWith('radio:') ?? false;
          default:
            return true;
        }
      }).toList(),
      state.librarySort,
      state.historyIds,
    );
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: strings.searchHint,
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) => setState(() => query = value),
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: strings.sortBy,
                child: PopupMenuButton<LibrarySort>(
                  icon: const Icon(Icons.sort),
                  initialValue: state.librarySort,
                  onSelected: (value) => state.setLibrarySort(value),
                  itemBuilder: (context) => [
                    for (final sort in LibrarySort.values)
                      PopupMenuItem<LibrarySort>(
                        value: sort,
                        child: Row(
                          children: [
                            Icon(
                              sort == state.librarySort ? Icons.check : null,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(_sortLabel(sort, strings)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              for (final entry in <String, String>{
                'all': strings.all,
                'local': strings.sourceLocal,
                'downloaded': strings.downloads,
                'online': strings.sourceOnline,
                'radio': strings.radio,
              }.entries)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(entry.value),
                    selected: filter == entry.key,
                    onSelected: (_) => setState(() => filter = entry.key),
                  ),
                ),
              const SizedBox(width: 4),
              FilterChip(
                avatar: Icon(switch (view) {
                  'artists' => Icons.person,
                  'albums' => Icons.album,
                  'folders' => Icons.folder,
                  _ => Icons.music_note,
                }, size: 18),
                label: Text(switch (view) {
                  'artists' => strings.artists,
                  'albums' => strings.albums,
                  'folders' => strings.folders,
                  _ => strings.songs,
                }),
                selected: view != 'songs',
                onSelected: (_) => setState(() {
                  view = switch (view) {
                    'songs' => 'artists',
                    'artists' => 'albums',
                    'albums' => 'folders',
                    _ => 'songs',
                  };
                }),
              ),
            ],
          ),
        ),
        if (_selecting)
          Container(
            margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Text(
                  '${_selected.length} ${strings.selectedCount}',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.queue_music),
                  tooltip: strings.enqueue,
                  onPressed: _addSelectedToQueue,
                ),
                IconButton(
                  icon: const Icon(Icons.favorite_border),
                  tooltip: strings.addToFavorites,
                  onPressed: _addSelectedToFavorites,
                ),
                IconButton(
                  icon: const Icon(Icons.playlist_add),
                  tooltip: strings.addToPlaylist,
                  onPressed: _addSelectedToPlaylist,
                ),
                IconButton(
                  icon: const Icon(Icons.share),
                  tooltip: strings.shareSelected,
                  onPressed: () async {
                    final text = _selectedTracks()
                        .map((t) => t.title)
                        .join('\n');
                    try {
                      await SharePlus.instance.share(
                        ShareParams(text: text, subject: strings.library),
                      );
                    } catch (_) {
                      // Share sheet not available.
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: strings.clearSelection,
                  onPressed: () => setState(_selected.clear),
                ),
              ],
            ),
          ),
        Expanded(
          child: view != 'songs'
              ? _groupedView(filtered, view, strings)
              : filtered.isEmpty
              ? _EmptyState(
                  icon: Icons.library_music,
                  title: strings.emptyLibrary,
                  message: Platform.isAndroid
                      ? strings.scanDeviceMusicDesc
                      : strings.emptyLibraryHint,
                  action: FilledButton.icon(
                    onPressed: widget.onImport,
                    icon: const Icon(Icons.folder_open),
                    label: Text(strings.addMusic),
                  ),
                )
              : (state.libraryGrid || searchColumns(context) > 1)
              ? GridView.builder(
                  addRepaintBoundaries: true,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: state.libraryGrid
                        ? (searchColumns(context) > 1
                              ? searchColumns(context)
                              : 2)
                        : searchColumns(context),
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    return _libraryTile(filtered[index], context, filtered);
                  },
                )
              : Stack(
                  children: [
                    Scrollbar(
                      controller: _scroll,
                      thumbVisibility: isDesktop(context),
                      child: ListView.separated(
                        controller: _scroll,
                        addRepaintBoundaries: true,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: filtered.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 4),
                        itemBuilder: (context, index) =>
                            _libraryTile(filtered[index], context, filtered),
                      ),
                    ),
                    if (state.librarySort == LibrarySort.name &&
                        filtered.length >= 30)
                      Positioned(
                        right: 2,
                        top: 8,
                        bottom: 8,
                        child: _AzIndex(
                          starts: letterStarts(filtered),
                          onSelected: (letter) {
                            final index = letterStarts(filtered)[letter];
                            if (index == null || !_scroll.hasClients) {
                              return;
                            }
                            HapticFeedback.selectionClick();
                            // Rows are about 76 px tall; clamp to the real end.
                            final target = (index * 76.0).clamp(
                              0.0,
                              _scroll.position.maxScrollExtent,
                            );
                            _scroll.animateTo(
                              target,
                              duration: NiMotion.of(
                                state.reduceMotion,
                                NiMotion.card,
                              ),
                              curve: NiMotion.emphasized,
                            );
                          },
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _groupedView(List<Track> tracks, String view, AppStrings strings) {
    final state = widget.state;
    final Map<String, List<Track>> grouped;
    if (view == 'folders') {
      grouped = groupByFolder(tracks);
    } else {
      grouped = <String, List<Track>>{};
      for (final track in tracks) {
        final key = view == 'artists'
            ? (track.author ?? 'Unknown').trim().isEmpty
                  ? 'Unknown'
                  : track.author!.trim()
            : (track.album ?? 'Unknown album').trim().isEmpty
            ? 'Unknown album'
            : track.album!.trim();
        grouped.putIfAbsent(key, () => <Track>[]).add(track);
      }
    }
    final keys = grouped.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    if (keys.isEmpty) {
      return Center(child: Text(strings.emptyLibrary));
    }
    return ListView.builder(
      itemCount: keys.length,
      itemBuilder: (context, index) {
        final key = keys[index];
        final children = grouped[key]!;
        final folderName = key.replaceAll('\\', '/').split('/').last;
        return ExpansionTile(
          leading: view == 'folders'
              ? const CircleAvatar(child: Icon(Icons.folder))
              : view == 'albums' && children.first.albumId != null
              ? _AlbumArtImage(
                  state: state,
                  albumId: children.first.albumId!,
                  size: 40,
                )
              : CircleAvatar(
                  child: Icon(view == 'artists' ? Icons.person : Icons.album),
                ),
          title: Text(
            view == 'folders' ? folderName : key,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            view == 'folders'
                ? '${children.length} ${strings.tracksCount} · $key'
                : '${children.length} ${strings.tracksCount}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: IconButton(
            icon: const Icon(Icons.open_in_new),
            tooltip: strings.trackDetails,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => CollectionDetailScreen(
                    title: key,
                    tracks: children,
                    state: state,
                    strings: strings,
                  ),
                ),
              );
            },
          ),
          children: children.map((track) {
            return ListTile(
              dense: true,
              title: Text(track.title),
              subtitle: Text(track.subtitle ?? ''),
              onTap: () => state.playOrStart(track, context: children),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _libraryTile(Track track, BuildContext context, List<Track> source) {
    final state = widget.state;
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: AnimatedSwitcher(
          duration: NiMotion.of(state.reduceMotion, NiMotion.micro),
          child: _selected.contains(track.id)
              ? CircleAvatar(
                  key: const ValueKey<String>('selected'),
                  backgroundColor: theme.colorScheme.primary,
                  child: Icon(Icons.check, color: theme.colorScheme.onPrimary),
                )
              : KeyedSubtree(
                  key: const ValueKey<String>('normal'),
                  child: track.albumId != null
                      ? _AlbumArtImage(
                          state: state,
                          albumId: track.albumId!,
                          size: 44,
                        )
                      : CircleAvatar(
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Icon(
                            Icons.music_note,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                ),
        ),
        title: Text(
          track.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          track.fileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: PopupMenuButton<Track>(
          onSelected: (value) => _addToPlaylist(value),
          itemBuilder: (context) => [
            PopupMenuItem(
              onTap: () => state.toggleFavorite(track),
              child: Row(
                children: [
                  Icon(
                    state.isFavoriteId(track.id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    size: 18,
                    color: state.isFavoriteId(track.id)
                        ? Theme.of(context).colorScheme.error
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    state.isFavoriteId(track.id)
                        ? widget.strings.removeFromFavorites
                        : widget.strings.addToFavorites,
                  ),
                ],
              ),
            ),
            PopupMenuItem(child: Text(widget.strings.addToPlaylist)),
            PopupMenuItem(
              onTap: () =>
                  showTrackDetails(context, state, widget.strings, track),
              child: Text(widget.strings.trackDetails),
            ),
          ],
        ),
        onTap: () {
          if (_selecting) {
            _toggleSelection(track.id);
          } else {
            state.playOrStart(track, context: source);
          }
        },
        onLongPress: () => _toggleSelection(track.id),
      ),
    );
  }

  String _sortLabel(LibrarySort sort, AppStrings strings) {
    switch (sort) {
      case LibrarySort.name:
        return strings.sortByName;
      case LibrarySort.artist:
        return strings.sortByArtist;
      case LibrarySort.duration:
        return strings.sortByDuration;
      case LibrarySort.recent:
        return strings.sortByRecent;
      case LibrarySort.recentAdded:
        return strings.sortByRecentAdded;
    }
  }

  Future<void> _addToPlaylist(Track track) async {
    final state = widget.state;
    if (state.playlists.isEmpty) {
      // Never call it "Favorites": the pinned Favorites playlist has its own
      // identity, and a duplicate name would confuse the two.
      final playlist = await state.createPlaylist(widget.strings.newPlaylist);
      await state.addToPlaylist(playlist, track);
      return;
    }
    final picked = await showModalBottomSheet<Playlist>(
      context: context,
      builder: (context) {
        return ListView.builder(
          shrinkWrap: true,
          itemCount: state.playlists.length,
          itemBuilder: (context, index) {
            final playlist = state.playlists[index];
            return ListTile(
              title: Text(playlist.name),
              subtitle: Text(
                '${playlist.length} ${widget.strings.tracksCount}',
              ),
              onTap: () => Navigator.pop(context, playlist),
            );
          },
        );
      },
    );
    if (picked != null) {
      await state.addToPlaylist(picked, track);
    }
  }
}

/// Vertical A-Z strip for fast jumps in a long, name-sorted list. Letters
/// that exist in the list are highlighted; dragging maps the touch height to
/// a letter.
class _AzIndex extends StatelessWidget {
  const _AzIndex({required this.starts, required this.onSelected});

  final Map<String, int> starts;
  final ValueChanged<String> onSelected;

  static const List<String> _letters = <String>[
    'A',
    'B',
    'C',
    'D',
    'E',
    'F',
    'G',
    'H',
    'I',
    'J',
    'K',
    'L',
    'M',
    'N',
    'O',
    'P',
    'Q',
    'R',
    'S',
    'T',
    'U',
    'V',
    'W',
    'X',
    'Y',
    'Z',
    '#',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        void handle(Offset local) {
          final height = constraints.maxHeight;
          if (height <= 0) {
            return;
          }
          final index = (local.dy / height * _letters.length).floor().clamp(
            0,
            _letters.length - 1,
          );
          onSelected(_letters[index]);
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) => handle(details.localPosition),
          onVerticalDragUpdate: (details) => handle(details.localPosition),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: constraints.maxHeight),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: NiSpace.sm,
                  horizontal: 3,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.72,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final letter in _letters)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          child: Text(
                            letter,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: starts.containsKey(letter)
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant
                                        .withValues(alpha: 0.35),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
