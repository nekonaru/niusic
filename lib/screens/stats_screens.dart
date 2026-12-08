part of 'screens.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({required this.state, required this.strings, super.key});

  final AppState state;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final tracks = state.recentTracks();
    return Scaffold(
      appBar: AppBar(title: Text(strings.recent)),
      body: tracks.isEmpty
          ? Center(child: Text(strings.emptyHistory))
          : ListView.separated(
              itemCount: tracks.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final track = tracks[index];
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.history)),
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
                    icon: const Icon(Icons.more_vert),
                    tooltip: strings.trackDetails,
                    onPressed: () =>
                        showTrackDetails(context, state, strings, track),
                  ),
                  onTap: () {
                    final queueIndex = state.queueIndexOf(track);
                    if (queueIndex >= 0) {
                      state.playAt(queueIndex);
                    }
                    Navigator.pop(context);
                  },
                );
              },
            ),
    );
  }
}

class StatsScreen extends StatelessWidget {
  const StatsScreen({required this.state, required this.strings, super.key});

  final AppState state;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = state.totalListenSeconds;
    final weekly = state.weeklyStats;
    final comparison = state.weekOverWeek;
    final maxSeconds = weekly.fold<int>(
      1,
      (max, entry) => entry.value > max ? entry.value : max,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.statsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: strings.exportCsv,
            onPressed: () => BackupService().exportCsv(weekly),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.headphones,
                    size: 40,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    fmt(Duration(seconds: total)),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(strings.totalListening),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            strings.thisWeek,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (final entry in weekly)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 84,
                            child: Text(entry.key.substring(5)),
                          ),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: entry.value / maxSeconds,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('${entry.value}s'),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '${strings.thisWeek}: ${comparison.current}s  |  '
              '${strings.lastWeek}: ${comparison.previous}s',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            strings.heatmap,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(NiSpace.md),
              child: Wrap(
                spacing: NiSpace.xs,
                runSpacing: NiSpace.xs,
                children: () {
                  final now = DateTime.now();
                  final values = <int>[];
                  final days = <DateTime>[];
                  for (var i = 27; i >= 0; i--) {
                    final day = now.subtract(Duration(days: i));
                    days.add(day);
                    final key = day.toString().substring(0, 10);
                    values.add(state.listenSecondsByDay[key] ?? 0);
                  }
                  final maxAll = values.fold<int>(
                    1,
                    (max, value) => value > max ? value : max,
                  );
                  return [
                    for (var i = 0; i < days.length; i++)
                      Tooltip(
                        message:
                            '${days[i].toString().substring(0, 10)}: ${values[i]}s',
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.1 + 0.9 * values[i] / maxAll,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                  ];
                }(),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            strings.topArtists,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                for (final entry in state.topArtists())
                  ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(entry.key),
                    trailing: Text('${entry.value} ${strings.playsShort}'),
                  ),
                if (state.topArtists().isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(NiSpace.lg),
                    child: Text(strings.noTrack),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            strings.topAlbums,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                for (final entry in state.topAlbums())
                  ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.album)),
                    title: Text(entry.key),
                    trailing: Text('${entry.value} ${strings.playsShort}'),
                  ),
                if (state.topAlbums().isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(NiSpace.lg),
                    child: Text(strings.noTrack),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            strings.topTracks,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                for (final track in state.topTracksByPlays)
                  ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.audiotrack)),
                    title: Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${state.playCounts[track.id] ?? 0} ${strings.playsShort}'
                      '  |  ${fmt(Duration(seconds: state.trackListenSeconds[track.id] ?? 0))}',
                    ),
                    trailing: Text(
                      state.lastPlayedAt[track.id] == null
                          ? '-'
                          : DateTime.fromMillisecondsSinceEpoch(
                              state.lastPlayedAt[track.id]!,
                            ).toString().substring(0, 10),
                    ),
                  ),
                if (state.topTracksByPlays.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(NiSpace.lg),
                    child: Text(strings.noTrack),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
