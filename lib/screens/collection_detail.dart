import 'dart:io';

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/track.dart';
import '../services/player_service.dart';

class CollectionDetailScreen extends StatelessWidget {
  const CollectionDetailScreen({
    required this.title,
    required this.tracks,
    required this.state,
    required this.strings,
    super.key,
  });

  final String title;
  final List<Track> tracks;
  final AppState state;
  final AppStrings strings;

  String _duration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m ${seconds}s';
  }

  Widget _header(BuildContext context) {
    final theme = Theme.of(context);
    final albumId = tracks
        .map((track) => track.albumId)
        .where((id) => id != null)
        .cast<int>()
        .toList();
    final totalSeconds = tracks.fold<int>(
      0,
      (sum, track) => sum + (track.durationSeconds ?? 0),
    );
    final plays = tracks.fold<int>(
      0,
      (sum, track) => sum + (state.playCounts[track.id] ?? 0),
    );
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 88,
              height: 88,
              child: albumId.isEmpty
                  ? ColoredBox(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Icon(
                        Icons.album,
                        size: 44,
                        color: theme.colorScheme.primary,
                      ),
                    )
                  : FutureBuilder<String?>(
                      future: state.albumArtPath(albumId.first),
                      builder: (context, snap) {
                        final path = snap.data;
                        if (path == null || path.isEmpty) {
                          return ColoredBox(
                            color: theme.colorScheme.surfaceContainerHighest,
                            child: Icon(
                              Icons.album,
                              size: 44,
                              color: theme.colorScheme.primary,
                            ),
                          );
                        }
                        return Image.file(
                          File(path),
                          fit: BoxFit.cover,
                          cacheWidth:
                              (88 * MediaQuery.devicePixelRatioOf(context))
                                  .round(),
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.album,
                            size: 44,
                            color: theme.colorScheme.primary,
                          ),
                        );
                      },
                    ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${tracks.length} ${strings.songs}  |  '
                  '${_duration(Duration(seconds: totalSeconds))}  |  '
                  '$plays ${strings.playsShort}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_arrow),
            tooltip: strings.playAll,
            onPressed: tracks.isEmpty
                ? null
                : () => state.playTracksNow(tracks),
          ),
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: strings.shuffleAll,
            onPressed: tracks.isEmpty
                ? null
                : () async {
                    await state.setShuffleMode(true);
                    await state.playTracksNow(tracks);
                  },
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            tooltip: strings.addToFavorites,
            onPressed: tracks.isEmpty
                ? null
                : () => state.addManyToFavorites(tracks),
          ),
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: strings.downloadAlbum,
            onPressed: tracks.isEmpty
                ? null
                : () => state.enqueueDownloads(tracks),
          ),
        ],
      ),
      body: tracks.isEmpty
          ? Center(child: Text(strings.emptyPlaylist))
          : ListView.separated(
              itemCount: tracks.length + 1,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _header(context);
                }
                final trackIndex = index - 1;
                final track = tracks[trackIndex];
                final queueIndex = state.queueIndexOf(track);
                return ListTile(
                  leading: CircleAvatar(child: Text('${trackIndex + 1}')),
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
                    if (queueIndex >= 0) {
                      state.playAt(queueIndex);
                    } else {
                      state.playTracksNow(tracks.sublist(trackIndex));
                    }
                  },
                );
              },
            ),
    );
  }
}
