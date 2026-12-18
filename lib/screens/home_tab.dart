part of 'screens.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.state,
    required this.strings,
    required this.onImport,
    required this.onOpenNowPlaying,
    super.key,
  });

  final AppState state;
  final AppStrings strings;
  final VoidCallback onImport;
  final VoidCallback onOpenNowPlaying;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> chart = <dynamic>[];
  bool chartLoaded = false;
  bool chartFailed = false;

  @override
  void initState() {
    super.initState();
    _loadChart();
  }

  Future<void> _rescanFromHome() async {
    await widget.state.rescanDeviceMusic();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _loadChart() async {
    try {
      final items = await widget.state.chartService.topTracks(limit: 10);
      if (!mounted) return;
      setState(() {
        chart = items;
        chartLoaded = true;
        chartFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        chartLoaded = true;
        chartFailed = true;
      });
    }
  }

  Future<void> _refresh() async {
    await _loadChart();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final strings = widget.strings;
    final theme = Theme.of(context);
    final recent = state.recentTracks();
    final downloads = state.downloadedTracks();
    final current = state.current;
    final topPlayed = state.topPlayed();
    final recentlyAdded = state.recentlyAdded();
    final continueTracks = state.resumePositions.entries
        .where((entry) => entry.value > 0)
        .map((entry) {
          final matches = state.library
              .where((track) => track.id == entry.key)
              .toList();
          return matches.isEmpty ? null : matches.first;
        })
        .whereType<Track>()
        .take(8)
        .toList();
    final sections = <String, Widget>{
      'dailyMix': Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(
                  Icons.auto_awesome,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              title: Text(strings.dailyMix),
              subtitle: Text(
                '${state.dailyMix().length} ${strings.tracksCount}',
              ),
              trailing: FilledButton(
                onPressed: () => state.playTracksNow(state.dailyMix()),
                child: Text(strings.playAll),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
      'continueListening': Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle(strings.continueListening, Icons.play_arrow),
          const SizedBox(height: 12),
          SizedBox(
            height: 132,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: continueTracks.length,
              itemBuilder: (context, index) {
                final track = continueTracks[index];
                final total = track.durationSeconds ?? 1;
                final saved = state.resumePositions[track.id] ?? 0;
                final progress = saved <= 0
                    ? 0.0
                    : (saved / (total * 1000)).clamp(0.0, 1.0);
                return SizedBox(
                  width: 180,
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        final queueIndex = state.queueIndexOf(track);
                        if (queueIndex >= 0) state.playAt(queueIndex);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(NiSpace.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      theme.colorScheme.primaryContainer,
                                  child: Icon(
                                    Icons.music_note,
                                    color: theme.colorScheme.onPrimaryContainer,
                                  ),
                                ),
                                const SizedBox(width: NiSpace.sm),
                                Expanded(
                                  child: Text(
                                    track.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            LinearProgressIndicator(
                              value: progress,
                              minHeight: 4,
                              borderRadius: BorderRadius.circular(NiRadius.sm),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
      'recentlyAdded': Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle(strings.recentlyAddedSection, Icons.new_releases),
          const SizedBox(height: 12),
          SizedBox(
            height: 116,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: recentlyAdded.length,
              itemBuilder: (context, index) {
                final track = recentlyAdded[index];
                return SizedBox(
                  width: 150,
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        final queueIndex = state.queueIndexOf(track);
                        if (queueIndex >= 0) {
                          state.playAt(queueIndex);
                        } else {
                          state.playTracksNow(<Track>[track]);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(NiSpace.md),
                        child: Row(
                          children: [
                            _heroArtwork(track, 48),
                            const SizedBox(width: NiSpace.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    track.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    track.subtitle ?? '',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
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
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
      'chart': Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle(strings.topToday, Icons.show_chart),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: GridView.builder(
              scrollDirection: Axis.horizontal,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                mainAxisSpacing: 8,
                childAspectRatio: 0.72,
              ),
              itemCount: chart.length,
              itemBuilder: (context, index) {
                final item = chart[index];
                final title = item.title as String;
                final artist = item.artist as String;
                final cover = item.coverUrl as String?;
                return GestureDetector(
                  onTap: () async {
                    final query = '$title $artist'.trim();
                    try {
                      final results = await state.streamService.search(query);
                      if (results.isNotEmpty) {
                        state.playVideo(results.first);
                      }
                    } catch (_) {
                      // Offline or every provider failed. Keep the screen.
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(strings.searchError)),
                        );
                      }
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: _coverArt(cover, 140),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
      'recent': Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _sectionTitle(strings.recent, Icons.history)),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) =>
                          HistoryScreen(state: state, strings: strings),
                    ),
                  );
                },
                child: Text(strings.seeAll),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: recent.take(5).map((track) {
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.music_note,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  title: Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    track.subtitle ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Icon(
                    Icons.play_arrow,
                    color: theme.colorScheme.primary,
                  ),
                  onTap: () {
                    final index = state.queueIndexOf(track);
                    if (index >= 0) {
                      state.playAt(index);
                    }
                    widget.onOpenNowPlaying();
                  },
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
      'mostPlayed': Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle(strings.mostPlayed, Icons.trending_up),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: topPlayed.take(5).map((track) {
                final plays = state.playCounts[track.id] ?? 0;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.secondaryContainer,
                    child: Icon(
                      Icons.music_note,
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                  title: Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${track.subtitle ?? ''} · $plays ${strings.playsCountSuffix}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Icon(
                    Icons.play_arrow,
                    color: theme.colorScheme.primary,
                  ),
                  onTap: () {
                    final index = state.queueIndexOf(track);
                    if (index >= 0) {
                      state.playAt(index);
                    }
                    widget.onOpenNowPlaying();
                  },
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
      'downloads': Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle(strings.downloads, Icons.download),
          const SizedBox(height: 12),
          if (state.isDownloading) ...[
            Card(
              child: ListTile(
                leading: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    value: state.downloadTotal > 0
                        ? state.downloadReceived / state.downloadTotal
                        : null,
                  ),
                ),
                title: Text(
                  state.downloadingTitle ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(strings.downloading),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (downloads.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  strings.noDownloads,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: downloads.map((track) {
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Icon(
                        Icons.download_done,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    title: Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(strings.downloaded),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: strings.deleteDownload,
                      onPressed: () => state.deleteDownload(track),
                    ),
                    onTap: () => widget.onOpenNowPlaying(),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    };
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        // Always scrollable, so pull to refresh also works when the content
        // is shorter than the screen (empty library, few sections).
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          Row(
            children: [
              Text(
                strings.appName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const Spacer(),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
                onPressed: widget.onImport,
                icon: const Icon(Icons.add, size: 18),
                label: Text(strings.addMusic),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (current != null) ...[
            Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: widget.onOpenNowPlaying,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: _heroArtwork(current, 92),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.nowPlaying.toUpperCase(),
                              style: theme.textTheme.labelSmall?.copyWith(
                                letterSpacing: 1.4,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              current.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              current.subtitle ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        iconSize: 44,
                        tooltip: state.isPlaying ? strings.pause : strings.play,
                        icon: Icon(
                          state.isPlaying
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_fill,
                        ),
                        onPressed: state.toggle,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          if (recent.isEmpty && downloads.isEmpty && state.library.isEmpty) ...[
            const SizedBox(height: 8),
            Card(
              color: theme.colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.library_music,
                      size: 40,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      strings.emptyLibrary,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      Platform.isAndroid
                          ? strings.scanDeviceMusicDesc
                          : strings.emptyLibraryHint,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (Platform.isAndroid) ...[
                      if (state.scanBusy)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (state.scanGranted)
                        FilledButton.icon(
                          onPressed: _rescanFromHome,
                          icon: const Icon(Icons.refresh),
                          label: Text(strings.scanNow),
                        )
                      else
                        FilledButton.icon(
                          onPressed: _rescanFromHome,
                          icon: const Icon(Icons.library_music),
                          label: Text(strings.scanPermissionNeeded),
                        ),
                      const SizedBox(height: 4),
                      TextButton.icon(
                        onPressed: widget.onImport,
                        icon: const Icon(Icons.folder_open),
                        label: Text(strings.addMusic),
                      ),
                    ] else
                      FilledButton.icon(
                        onPressed: widget.onImport,
                        icon: const Icon(Icons.folder_open),
                        label: Text(strings.addMusic),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          for (final key in state.homeSectionOrder)
            if (state.homeSectionVisible(key) && sections[key] != null)
              sections[key]!,
          if (chartFailed && chart.isEmpty)
            Card(
              child: ListTile(
                leading: const Icon(Icons.wifi_off),
                title: Text(strings.searchError),
                trailing: TextButton(
                  onPressed: _loadChart,
                  child: Text(strings.retry),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }

  Widget _heroArtwork(Track track, double size) {
    final url = track.thumbnailUrl;
    if (url != null && url.isNotEmpty && Uri.tryParse(url)?.scheme == 'https') {
      return Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: 256,
        errorBuilder: (context, error, stackTrace) =>
            Icon(Icons.album, size: size * 0.6),
      );
    }
    final albumId = track.albumId;
    if (albumId != null && albumId > 0) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: size,
          height: size,
          child: _AlbumArtImage(
            state: widget.state,
            albumId: albumId,
            size: size,
          ),
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(Icons.album, size: size * 0.6),
    );
  }

  Widget _coverArt(String? url, double width) {
    if (url != null && url.isNotEmpty && Uri.tryParse(url)?.scheme == 'https') {
      return Image.network(
        url,
        width: width,
        fit: BoxFit.cover,
        cacheWidth: 256,
        errorBuilder: (context, error, stackTrace) =>
            Icon(Icons.album, size: 56),
      );
    }
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(Icons.album, size: 56),
    );
  }
}
