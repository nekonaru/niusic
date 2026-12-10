part of 'screens.dart';

/// Artist page opened from a search result. It combines the local library
/// tracks by that artist with a link to the online channel when one is known.
class ArtistScreen extends StatelessWidget {
  const ArtistScreen({
    required this.state,
    required this.strings,
    required this.artist,
    this.channelId,
    super.key,
  });

  final AppState state;
  final AppStrings strings;
  final String artist;
  final String? channelId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final needle = artist.trim().toLowerCase();
    final local = state.library
        .where((track) => (track.author ?? '').trim().toLowerCase() == needle)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(artist)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  child: Icon(
                    Icons.person,
                    size: 32,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        artist,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${local.length} ${strings.tracksCount}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (channelId != null)
            ListTile(
              leading: const Icon(Icons.play_circle_outline),
              title: Text(strings.openChannel),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => ChannelScreen(
                    state: state,
                    strings: strings,
                    channelId: channelId!,
                  ),
                ),
              ),
            ),
          if (local.isNotEmpty) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.library_music),
              title: Text(strings.songs),
              trailing: IconButton(
                icon: const Icon(Icons.play_arrow),
                tooltip: strings.playAll,
                onPressed: () => state.playTracksNow(local),
              ),
            ),
            for (final track in local)
              ListTile(
                dense: true,
                leading: track.albumId != null
                    ? _AlbumArtImage(
                        state: state,
                        albumId: track.albumId!,
                        size: 36,
                      )
                    : const CircleAvatar(
                        child: Icon(Icons.music_note, size: 18),
                      ),
                title: Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  track.album ?? track.subtitle ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => state.playOrStart(track, context: local),
              ),
          ] else if (channelId == null)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(strings.noResults, textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }
}
