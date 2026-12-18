part of 'screens.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({required this.state, required this.strings, super.key});

  final AppState state;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.queue),
        actions: [
          IconButton(
            icon: const Icon(Icons.playlist_add),
            tooltip: strings.saveAsPlaylist,
            onPressed: state.queue.isEmpty
                ? null
                : () => _saveAsPlaylist(context),
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_add),
            tooltip: strings.savePreset,
            onPressed: state.queue.isEmpty
                ? null
                : () => _presetNameDialog(context, save: true),
          ),
          IconButton(
            icon: const Icon(Icons.bookmark),
            tooltip: strings.loadPreset,
            onPressed: state.queuePresets.isEmpty
                ? null
                : () => _presetNameDialog(context, save: false),
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: strings.clearQueue,
            onPressed: state.queue.isEmpty ? null : () => _clearQueue(context),
          ),
        ],
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            TabBar(
              tabs: [
                Tab(text: strings.queue),
                Tab(text: strings.history),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [_queueList(context), _historyList(context)],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _queueList(BuildContext context) {
    if (state.queue.isEmpty) {
      return _EmptyState(icon: Icons.queue_music, title: strings.noTrack);
    }
    return _QueueList(state: state, strings: strings);
  }

  Widget _historyList(BuildContext context) {
    final byId = <String, Track>{
      for (final track in state.library) track.id: track,
    };
    final tracks = state.historyIds
        .map((id) => byId[id])
        .whereType<Track>()
        .toList();
    if (tracks.isEmpty) {
      return _EmptyState(icon: Icons.history, title: strings.emptyHistory);
    }
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: state.clearHistory,
            icon: const Icon(Icons.delete_sweep_outlined),
            label: Text(strings.clear),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: tracks.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final track = tracks[index];
              return ListTile(
                leading: const Icon(Icons.history),
                title: Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  track.subtitle ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () {
                  final queueIndex = state.queueIndexOf(track);
                  if (queueIndex >= 0) {
                    state.playAt(queueIndex);
                  } else {
                    state.playTracksNow(<Track>[track]);
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _presetNameDialog(
    BuildContext context, {
    required bool save,
  }) async {
    if (!save) {
      final picked = await showModalBottomSheet<int>(
        context: context,
        builder: (context) {
          return ListView.builder(
            shrinkWrap: true,
            itemCount: state.queuePresets.length,
            itemBuilder: (context, index) {
              final preset = state.queuePresets[index];
              return ListTile(
                title: Text(preset.name),
                subtitle: Text('${preset.ids.length} ${strings.tracksCount}'),
                onTap: () => Navigator.pop(context, index),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: strings.delete,
                  onPressed: () {
                    state.deleteQueuePreset(index);
                    Navigator.pop(context);
                  },
                ),
              );
            },
          );
        },
      );
      if (picked != null) await state.loadQueuePreset(picked);
      return;
    }
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(strings.savePreset),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(hintText: strings.playlistName),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: Text(strings.save),
            ),
          ],
        );
      },
    );
    if (name != null && name.trim().isNotEmpty) {
      await state.saveQueuePreset(name);
    }
  }

  Future<void> _saveAsPlaylist(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(strings.saveAsPlaylist),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(hintText: strings.playlistName),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: Text(strings.save),
            ),
          ],
        );
      },
    );
    if (name != null && name.trim().isNotEmpty) {
      await state.saveQueueAsPlaylist(name.trim());
    }
  }

  Future<void> _clearQueue(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(strings.clearQueue),
          content: Text(strings.clearQueueConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(strings.delete),
            ),
          ],
        );
      },
    );
    if (ok == true) {
      await state.clearQueue();
    }
  }
}

class PlaylistsScreen extends StatelessWidget {
  const PlaylistsScreen({
    required this.state,
    required this.strings,
    super.key,
  });

  final AppState state;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favorite = state.favoritesPlaylist;
    final normal = state.playlists
        .where((playlist) => playlist.id != 'favorites')
        .toList();
    final byId = <String, Track>{
      for (final track in state.library) track.id: track,
    };
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _nameDialog(context, create: true),
                  icon: const Icon(Icons.playlist_add),
                  label: Text(strings.newPlaylist),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.playlist_add_check),
                tooltip: strings.createSmartPlaylist,
                onPressed: () => _smartDialog(context),
              ),
              IconButton(
                icon: const Icon(Icons.file_open_outlined),
                tooltip: strings.importM3u,
                onPressed: () => _importM3u(context),
              ),
              IconButton(
                icon: const Icon(Icons.merge_type),
                tooltip: strings.duplicates,
                onPressed: () => _showDuplicates(context),
              ),
            ],
          ),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.new_releases),
                title: Text(strings.smartPlaylists),
                subtitle: Text(strings.recentlyAdded),
                onTap: () {
                  final tracks = sortLibrary(
                    state.library,
                    LibrarySort.recentAdded,
                    state.historyIds,
                  ).take(50).toList();
                  _openSmartList(context, strings.recentlyAdded, tracks);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.play_disabled),
                title: Text(strings.neverPlayed),
                subtitle: Text(
                  '${state.library.where((t) => !state.playCounts.containsKey(t.id)).length} '
                  '${strings.tracksCount}',
                ),
                onTap: () {
                  final tracks = state.library
                      .where((t) => !state.playCounts.containsKey(t.id))
                      .toList();
                  _openSmartList(context, strings.neverPlayed, tracks);
                },
              ),
              if (state.favoriteStations.isNotEmpty) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.radio),
                  title: Text(strings.stationFavorites),
                  subtitle: Text(
                    '${state.favoriteStations.length} ${strings.tracksCount}',
                  ),
                  onTap: () => _openSmartList(
                    context,
                    strings.stationFavorites,
                    state.favoriteStations,
                  ),
                ),
              ],
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.library_add_outlined),
                title: Text(strings.importLibrary),
                subtitle: Text(strings.importLibraryDesc),
                onTap: () => _importLibrary(context),
              ),
            ],
          ),
        ),
        if (favorite != null)
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            child: ListTile(
              leading: Icon(Icons.favorite, color: theme.colorScheme.error),
              title: Text(strings.favorites),
              subtitle: Text('${favorite.length} ${strings.tracksCount}'),
              trailing: Icon(
                Icons.push_pin,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              onTap: () =>
                  _openPlaylist(context, favorite, title: strings.favorites),
            ),
          ),
        Expanded(
          child: normal.isEmpty
              ? favorite == null
                    ? _EmptyState(
                        icon: Icons.queue_music,
                        title: strings.emptyPlaylist,
                      )
                    : const SizedBox.shrink()
              : ReorderableListView.builder(
                  itemCount: normal.length,
                  onReorderItem: (oldIndex, newIndex) {
                    state.reorderPlaylists(oldIndex, newIndex);
                  },
                  itemBuilder: (context, index) {
                    final playlist = normal[index];
                    var seconds = 0;
                    for (final id in playlist.trackIds) {
                      seconds += byId[id]?.durationSeconds ?? 0;
                    }
                    final smartCount = playlist.isSmart
                        ? state.tracksOfPlaylist(playlist).length
                        : playlist.length;
                    return Card(
                      key: ValueKey<String>(playlist.id),
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      child: ListTile(
                        leading: () {
                          if (playlist.isSmart) {
                            return const CircleAvatar(
                              child: Icon(Icons.auto_awesome),
                            );
                          }
                          final coverId = playlist.coverTrackId;
                          final cover = coverId == null
                              ? null
                              : byId[coverId]?.thumbnailUrl;
                          if (cover != null &&
                              Uri.tryParse(cover)?.scheme == 'https') {
                            return CircleAvatar(
                              backgroundImage: NetworkImage(cover),
                            );
                          }
                          return const Icon(Icons.queue_music);
                        }(),
                        title: Text(playlist.name),
                        subtitle: Text(
                          '$smartCount ${strings.tracksCount}'
                          '${playlist.isSmart ? ' · ${strings.smartPlaylists}' : ''}'
                          '${seconds > 0 ? ' · ${fmt(Duration(seconds: seconds))}' : ''}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              tooltip: strings.renamePlaylist,
                              onPressed: () =>
                                  _nameDialog(context, playlist: playlist),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              tooltip: strings.delete,
                              onPressed: () => _delete(context, playlist),
                            ),
                          ],
                        ),
                        onTap: () {
                          if (playlist.isSmart) {
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (context) => CollectionDetailScreen(
                                  title: playlist.name,
                                  tracks: state.tracksOfPlaylist(playlist),
                                  state: state,
                                  strings: strings,
                                ),
                              ),
                            );
                          } else {
                            _openPlaylist(context, playlist);
                          }
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _showDuplicates(BuildContext context) async {
    final groups = state.duplicates();
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(strings.duplicates),
          content: groups.isEmpty
              ? Text(strings.noDuplicates)
              : SizedBox(
                  width: double.maxFinite,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: groups.length,
                    itemBuilder: (context, index) {
                      final group = groups[index];
                      return ListTile(
                        title: Text(group.first.title),
                        subtitle: Text(
                          '${group.length} ${strings.tracksCount}',
                        ),
                        trailing: TextButton(
                          onPressed: () async {
                            for (final duplicate in group.skip(1)) {
                              await state.removeTrack(duplicate);
                            }
                            if (context.mounted) Navigator.pop(context);
                          },
                          child: Text(strings.mergeDuplicates),
                        ),
                      );
                    },
                  ),
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(strings.cancel),
            ),
          ],
        );
      },
    );
  }

  void _openSmartList(BuildContext context, String title, List<Track> tracks) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(title: Text(title)),
            body: tracks.isEmpty
                ? Center(child: Text(strings.emptyPlaylist))
                : ListView.separated(
                    itemCount: tracks.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final track = tracks[index];
                      final queueIndex = state.queueIndexOf(track);
                      return ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.music_note),
                        ),
                        title: Text(track.title),
                        subtitle: Text(track.subtitle ?? ''),
                        onTap: () {
                          if (track.videoId?.startsWith('radio:') == true) {
                            final station = RadioStation(
                              stationUuid: track.videoId!.substring(6),
                              name: track.title,
                              streamUrl: track.url ?? '',
                              favicon: track.thumbnailUrl,
                              country: track.author,
                            );
                            state.playRadioStation(station);
                          } else if (queueIndex >= 0) {
                            state.playAt(queueIndex);
                          } else {
                            state.playTracksNow([track]);
                          }
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
          );
        },
      ),
    );
  }

  /// Reads an M3U file, adds its audio files to the library, and creates a
  /// playlist from them.
  Future<void> _importM3u(BuildContext context) async {
    List<PlatformFile> files;
    try {
      files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: <String>['m3u', 'm3u8'],
      );
    } catch (_) {
      return;
    }
    if (files.isEmpty) {
      return;
    }
    final file = files.first;
    final bytes = await file.readAsBytes();
    final content = utf8.decode(bytes, allowMalformed: true);
    final path = file.path;
    final baseDir = path == null ? null : File(path).parent.path;
    final entries = M3uService.parse(content, baseDir: baseDir);
    final audio = M3uService.audioFiles(entries);
    if (audio.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.importFailed)));
      }
      return;
    }
    await state.addPaths(audio);
    // Path spelling can differ between the M3U file and the scanner.
    final tracks = matchLibraryPaths(state.library, audio);
    final rawName = file.name.replaceAll(
      RegExp(r'\.m3u8?$', caseSensitive: false),
      '',
    );
    final playlist = await state.createPlaylist(
      rawName.isEmpty ? strings.importM3u : rawName,
    );
    await state.addTracksToPlaylist(playlist, tracks);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.importedPlaylist)));
    }
  }

  /// Imports a Spotify or YouTube Music export and matches it to YouTube.
  Future<void> _importLibrary(BuildContext context) async {
    List<PlatformFile> files;
    try {
      files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: <String>['csv', 'json', 'txt'],
      );
    } catch (_) {
      return;
    }
    if (files.isEmpty) {
      return;
    }
    final file = files.first;
    final bytes = await file.readAsBytes();
    final songs = parseLibraryExport(
      utf8.decode(bytes, allowMalformed: true),
      fileName: file.name,
    );
    if (songs.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.importFailed)));
      }
      return;
    }
    final name = file.name.replaceAll(
      RegExp(r'\.(csv|json|txt)$', caseSensitive: false),
      '',
    );
    if (!context.mounted) {
      return;
    }
    final progress = ValueNotifier<(int, int)>((0, songs.length));
    final future = state.importExternalSongs(
      songs,
      playlistName: name,
      onProgress: (done, total) => progress.value = (done, total),
    );
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _ImportProgressDialog(
        progress: progress,
        importFuture: future,
        strings: strings,
        onCancel: state.cancelImport,
      ),
    );
    final result = await future;
    progress.dispose();
    if (!context.mounted) return;
    final message = result.matched + result.failed == 0
        ? strings.actionFailed
        : strings.importResult(result.matched, result.failed);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _smartDialog(BuildContext context) async {
    final result = await showDialog<({String name, List<SmartRule> rules})>(
      context: context,
      builder: (context) => _SmartPlaylistDialog(strings: strings),
    );
    if (result == null || result.rules.isEmpty) {
      return;
    }
    await state.createSmartPlaylist(result.name, result.rules);
  }

  Future<void> _nameDialog(
    BuildContext context, {
    Playlist? playlist,
    bool create = false,
  }) async {
    final controller = TextEditingController(text: playlist?.name ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(create ? strings.newPlaylist : strings.renamePlaylist),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(hintText: strings.playlistName),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: Text(create ? strings.create : strings.save),
            ),
          ],
        );
      },
    );
    if (name == null || name.trim().isEmpty) {
      return;
    }
    if (create) {
      await state.createPlaylist(name);
    } else if (playlist != null) {
      await state.renamePlaylist(playlist, name);
    }
  }

  Future<void> _delete(BuildContext context, Playlist playlist) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(strings.deletePlaylist),
          content: Text(strings.deletePlaylistConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(strings.delete),
            ),
          ],
        );
      },
    );
    if (ok == true) {
      await state.deletePlaylist(playlist);
    }
  }

  void _openPlaylist(BuildContext context, Playlist playlist, {String? title}) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => _PlaylistDetailScreen(
          state: state,
          strings: strings,
          playlist: playlist,
          title: title,
        ),
      ),
    );
  }
}

/// Playlist contents that refresh in place, so removing a track does not
/// close the screen.
class _PlaylistDetailScreen extends StatefulWidget {
  const _PlaylistDetailScreen({
    required this.state,
    required this.strings,
    required this.playlist,
    this.title,
  });

  final AppState state;
  final AppStrings strings;
  final Playlist playlist;
  final String? title;

  @override
  State<_PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<_PlaylistDetailScreen> {
  late List<Track> _tracks = widget.state.tracksOfPlaylist(widget.playlist);

  AppState get state => widget.state;
  AppStrings get strings => widget.strings;

  void _refresh() {
    setState(() {
      _tracks = state.tracksOfPlaylist(widget.playlist);
    });
  }

  Future<void> _export(BuildContext context) async {
    final entries = _tracks
        .map((track) => track.path ?? track.url ?? '')
        .where((entry) => entry.isNotEmpty);
    try {
      final temp = await getTemporaryDirectory();
      final file = File(
        '${temp.path}/${M3uService.fileNameFor(widget.playlist.name)}',
      );
      await file.writeAsString(M3uService.build(entries));
      await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[XFile(file.path)],
          subject: widget.playlist.name,
        ),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.exportFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final playlist = widget.playlist;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? playlist.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_arrow),
            tooltip: strings.playAll,
            onPressed: _tracks.isEmpty
                ? null
                : () => state.playAllFromPlaylist(playlist),
          ),
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: strings.shuffleAll,
            onPressed: _tracks.isEmpty
                ? null
                : () => state.playAllFromPlaylist(playlist, shuffleAll: true),
          ),
          IconButton(
            icon: const Icon(Icons.image_outlined),
            tooltip: strings.playlistCover,
            onPressed: _tracks.isEmpty
                ? null
                : () => state.setPlaylistCover(playlist, _tracks.first.id),
          ),
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: strings.downloadAlbum,
            onPressed: _tracks.isEmpty
                ? null
                : () => state.enqueueDownloads(_tracks),
          ),
          IconButton(
            icon: const Icon(Icons.ios_share),
            tooltip: strings.exportM3u,
            onPressed: _tracks.isEmpty ? null : () => _export(context),
          ),
        ],
      ),
      body: _tracks.isEmpty
          ? Center(child: Text(strings.emptyPlaylist))
          : ListView.separated(
              itemCount: _tracks.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final track = _tracks[index];
                return ListTile(
                  leading: CircleAvatar(child: Text('${index + 1}')),
                  title: Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    track.subtitle ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    tooltip: strings.removeFromPlaylist,
                    onPressed: () async {
                      await state.removeFromPlaylist(playlist, track.id);
                      _refresh();
                    },
                  ),
                  onTap: () => state.playOrStart(track, context: _tracks),
                );
              },
            ),
    );
  }
}

class _RuleDraft {
  SmartField field = SmartField.title;
  SmartOp op = SmartOp.contains;
  final TextEditingController value = TextEditingController();
  bool flag = true;

  void dispose() => value.dispose();
}

/// Builds a smart playlist from field, operator and value rows.
class _SmartPlaylistDialog extends StatefulWidget {
  const _SmartPlaylistDialog({required this.strings});

  final AppStrings strings;

  @override
  State<_SmartPlaylistDialog> createState() => _SmartPlaylistDialogState();
}

class _SmartPlaylistDialogState extends State<_SmartPlaylistDialog> {
  final TextEditingController _name = TextEditingController();
  final List<_RuleDraft> _rules = <_RuleDraft>[_RuleDraft()];

  @override
  void dispose() {
    _name.dispose();
    for (final rule in _rules) {
      rule.dispose();
    }
    super.dispose();
  }

  bool _isBoolean(SmartField field) =>
      field == SmartField.downloaded || field == SmartField.favorite;

  bool _isNumber(SmartField field) =>
      field == SmartField.year || field == SmartField.duration;

  String _fieldLabel(SmartField field) {
    final strings = widget.strings;
    return switch (field) {
      SmartField.title => strings.fieldTitle,
      SmartField.artist => strings.fieldArtist,
      SmartField.album => strings.fieldAlbum,
      SmartField.genre => strings.fieldGenre,
      SmartField.year => strings.fieldYear,
      SmartField.duration => strings.fieldDuration,
      SmartField.downloaded => strings.fieldDownloaded,
      SmartField.favorite => strings.fieldFavorite,
    };
  }

  String _opLabel(SmartOp op) {
    final strings = widget.strings;
    return switch (op) {
      SmartOp.contains => strings.opContains,
      SmartOp.equals => strings.opEquals,
      SmartOp.atLeast => strings.opAtLeast,
      SmartOp.atMost => strings.opAtMost,
    };
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    return AlertDialog(
      title: Text(strings.createSmartPlaylist),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _name,
                decoration: InputDecoration(labelText: strings.playlistName),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < _rules.length; i++) ...[
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: DropdownButton<SmartField>(
                        isExpanded: true,
                        value: _rules[i].field,
                        items: [
                          for (final field in SmartField.values)
                            DropdownMenuItem(
                              value: field,
                              child: Text(
                                _fieldLabel(field),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _rules[i].field = value);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: DropdownButton<SmartOp>(
                        isExpanded: true,
                        value: _rules[i].op,
                        items: [
                          for (final op in SmartOp.values)
                            DropdownMenuItem(
                              value: op,
                              child: Text(
                                _opLabel(op),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _rules[i].op = value);
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      tooltip: strings.removeRule,
                      onPressed: _rules.length == 1
                          ? null
                          : () => setState(() {
                              _rules.removeAt(i).dispose();
                            }),
                    ),
                  ],
                ),
                if (_isBoolean(_rules[i].field))
                  DropdownButton<bool>(
                    isExpanded: true,
                    value: _rules[i].flag,
                    items: const [
                      DropdownMenuItem(value: true, child: Text('true')),
                      DropdownMenuItem(value: false, child: Text('false')),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _rules[i].flag = value);
                    },
                  )
                else
                  TextField(
                    controller: _rules[i].value,
                    keyboardType: _isNumber(_rules[i].field)
                        ? TextInputType.number
                        : TextInputType.text,
                    decoration: InputDecoration(labelText: strings.ruleValue),
                  ),
                const Divider(),
              ],
              TextButton.icon(
                onPressed: () => setState(() => _rules.add(_RuleDraft())),
                icon: const Icon(Icons.add),
                label: Text(strings.addRule),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        FilledButton(
          onPressed: () {
            final rules = <SmartRule>[
              for (final rule in _rules)
                SmartRule(
                  field: rule.field,
                  op: rule.op,
                  value: _isBoolean(rule.field)
                      ? rule.flag.toString()
                      : rule.value.text.trim(),
                ),
            ].where((rule) => rule.value.isNotEmpty).toList();
            if (rules.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(strings.smartPlaylistEmpty)),
              );
              return;
            }
            Navigator.pop(context, (
              name: _name.text.trim().isEmpty
                  ? strings.smartPlaylists
                  : _name.text.trim(),
              rules: rules,
            ));
          },
          child: Text(strings.create),
        ),
      ],
    );
  }
}

/// Blocks the screen while an imported library is matched to YouTube and
/// closes itself when the import finishes.
class _ImportProgressDialog extends StatefulWidget {
  const _ImportProgressDialog({
    required this.progress,
    required this.importFuture,
    required this.strings,
    this.onCancel,
  });

  final ValueNotifier<(int, int)> progress;
  final Future<({int matched, int failed, Playlist? playlist})> importFuture;
  final AppStrings strings;
  final VoidCallback? onCancel;

  @override
  State<_ImportProgressDialog> createState() => _ImportProgressDialogState();
}

class _ImportProgressDialogState extends State<_ImportProgressDialog> {
  @override
  void initState() {
    super.initState();
    widget.importFuture.whenComplete(() {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.strings.importingLibrary),
      content: ValueListenableBuilder<(int, int)>(
        valueListenable: widget.progress,
        builder: (context, value, child) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(
                value: value.$2 > 0 ? value.$1 / value.$2 : null,
              ),
              const SizedBox(height: 12),
              Text('${value.$1} / ${value.$2}'),
            ],
          );
        },
      ),
      actions: [
        if (widget.onCancel != null)
          TextButton(
            onPressed: () {
              widget.onCancel!();
              Navigator.of(context).pop();
            },
            child: Text(widget.strings.cancel),
          ),
      ],
    );
  }
}

/// Queue list that opens scrolled to the track that is playing, so a long
/// queue does not start at the top.
class _QueueList extends StatefulWidget {
  const _QueueList({required this.state, required this.strings});

  final AppState state;
  final AppStrings strings;

  @override
  State<_QueueList> createState() => _QueueListState();
}

class _QueueListState extends State<_QueueList> {
  final ScrollController _scroll = ScrollController();

  // Approximate height of one ListTile with a subtitle.
  static const double _rowExtent = 72;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final index = widget.state.queueIndex;
      if (!_scroll.hasClients || index <= 0) {
        return;
      }
      final target = (index * _rowExtent).clamp(
        0.0,
        _scroll.position.maxScrollExtent,
      );
      _scroll.jumpTo(target);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final strings = widget.strings;
    final theme = Theme.of(context);
    return ReorderableListView.builder(
      scrollController: _scroll,
      itemCount: state.queue.length,
      onReorderItem: (oldIndex, newIndex) {
        state.moveQueueItem(oldIndex, newIndex);
      },
      itemBuilder: (context, index) {
        final track = state.queue[index];
        final isCurrent = index == state.queueIndex;
        return ListTile(
          // Include the index so duplicate tracks get distinct keys.
          key: ValueKey<String>('${track.id}#$index'),
          tileColor: isCurrent
              ? theme.colorScheme.primaryContainer.withValues(alpha: 0.5)
              : null,
          leading: isCurrent
              ? _PlayingBars(animate: !state.reduceMotion)
              : const Icon(Icons.audiotrack),
          title: Text(
            track.title,
            style: isCurrent
                ? TextStyle(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  )
                : null,
          ),
          subtitle: Text(track.subtitle ?? ''),
          trailing: IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            tooltip: strings.delete,
            onPressed: () {
              state.removeQueueItem(index);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(track.title),
                  action: SnackBarAction(
                    label: strings.undo,
                    onPressed: state.undoQueueRemove,
                  ),
                ),
              );
            },
          ),
          onTap: () => state.playAt(index),
        );
      },
    );
  }
}
