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
        ],
      ),
      body: tracks.isEmpty
          ? Center(child: Text(strings.emptyPlaylist))
          : ListView.separated(
              itemCount: tracks.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final track = tracks[index];
                final queueIndex = state.queueIndexOf(track);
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
                  onTap: () {
                    if (queueIndex >= 0) {
                      state.playAt(queueIndex);
                    } else {
                      state.playTracksNow(tracks.sublist(index));
                    }
                  },
                );
              },
            ),
    );
  }
}
