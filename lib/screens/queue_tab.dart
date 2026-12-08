part of 'screens.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({required this.state, required this.strings, super.key});

  final AppState state;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
      body: state.queue.isEmpty
          ? Center(child: Text(strings.noTrack))
          : ReorderableListView.builder(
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
                      ? theme.colorScheme.primaryContainer.withValues(
                          alpha: 0.5,
                        )
                      : null,
                  leading: Icon(
                    isCurrent ? Icons.graphic_eq : Icons.audiotrack,
                    color: isCurrent ? theme.colorScheme.primary : null,
                  ),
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
                    icon: Icon(Icons.remove_circle_outline),
                    onPressed: () => state.removeQueueItem(index),
                  ),
                  onTap: () => state.playAt(index),
                );
              },
            ),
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
                    ? Center(child: Text(strings.emptyPlaylist))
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
                    return Card(
                      key: ValueKey<String>(playlist.id),
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      child: ListTile(
                        leading: () {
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
                          '${playlist.length} ${strings.tracksCount}'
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
                        onTap: () => _openPlaylist(context, playlist),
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
    final byId = <String, Track>{for (final t in state.library) t.id: t};
    final tracks = playlist.trackIds
        .map((id) => byId[id])
        .whereType<Track>()
        .toList();
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: Text(title ?? playlist.name),
              actions: [
                IconButton(
                  icon: const Icon(Icons.play_arrow),
                  tooltip: strings.playAll,
                  onPressed: tracks.isEmpty
                      ? null
                      : () => state.playAllFromPlaylist(playlist),
                ),
                IconButton(
                  icon: const Icon(Icons.shuffle),
                  tooltip: strings.shuffleAll,
                  onPressed: tracks.isEmpty
                      ? null
                      : () => state.playAllFromPlaylist(
                          playlist,
                          shuffleAll: true,
                        ),
                ),
                IconButton(
                  icon: const Icon(Icons.image_outlined),
                  tooltip: strings.playlistCover,
                  onPressed: tracks.isEmpty
                      ? null
                      : () => state.setPlaylistCover(playlist, tracks.first.id),
                ),
              ],
            ),
            body: tracks.isEmpty
                ? Center(child: Text(strings.emptyPlaylist))
                : ListView.separated(
                    itemCount: tracks.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final track = tracks[index];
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
                            if (context.mounted) {
                              Navigator.pop(context);
                            }
                          },
                        ),
                        onTap: () {
                          final queueIndex = state.queueIndexOf(track);
                          if (queueIndex >= 0) {
                            state.playAt(queueIndex);
                          }
                        },
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}
