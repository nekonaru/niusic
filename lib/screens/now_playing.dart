part of 'screens.dart';

class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({
    required this.state,
    required this.strings,
    super.key,
  });

  final AppState state;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final track = state.current;
    final max = state.duration.inSeconds > 0
        ? state.duration.inSeconds.toDouble()
        : 1.0;
    final scaffold = Scaffold(
      appBar: AppBar(
        title: Text(strings.nowPlaying),
        actions: [
          if (state.immersivePlayer) const _ImmersiveController(enabled: true),
          Builder(
            builder: (context) {
              final current = state.current;
              final favorite =
                  current != null && state.isFavoriteId(current.id);
              return IconButton(
                icon: Icon(
                  favorite ? Icons.favorite : Icons.favorite_border,
                  color: favorite ? Theme.of(context).colorScheme.error : null,
                ),
                tooltip: favorite
                    ? strings.removeFromFavorites
                    : strings.addToFavorites,
                onPressed: current == null
                    ? null
                    : () => state.toggleFavorite(current),
              );
            },
          ),
          Builder(
            builder: (context) {
              final current = state.current;
              final canDownload =
                  current != null &&
                  current.videoId != null &&
                  !(current.videoId!.startsWith('radio:')) &&
                  !current.isDownloaded &&
                  !current.isLocal;
              return IconButton(
                icon: const Icon(Icons.download_for_offline_outlined),
                tooltip: strings.download,
                onPressed: canDownload
                    ? () async {
                        final messenger = ScaffoldMessenger.of(context);
                        messenger.showSnackBar(
                          SnackBar(content: Text(strings.downloading)),
                        );
                        try {
                          await state.downloadCurrent();
                          if (context.mounted) {
                            messenger.showSnackBar(
                              SnackBar(content: Text(strings.downloadDone)),
                            );
                          }
                        } catch (_) {
                          if (context.mounted) {
                            messenger.showSnackBar(
                              SnackBar(content: Text(strings.searchError)),
                            );
                          }
                        }
                      }
                    : null,
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.share),
            tooltip: strings.share,
            onPressed: () => state.shareCurrent(),
          ),
          IconButton(
            icon: Icon(Icons.lyrics),
            tooltip: strings.lyrics,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) {
                    return LyricsScreen(state: state, strings: strings);
                  },
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.radio),
            tooltip: strings.relatedTracks,
            onPressed: () {
              final track = state.current;
              if (track != null) {
                _showRelated(context, state, strings, track);
              }
            },
          ),
          IconButton(
            icon: Icon(Icons.timer),
            tooltip: strings.sleepTimer,
            onPressed: () async {
              final minutes = await showDialog<int>(
                context: context,
                builder: (context) {
                  return SimpleDialog(
                    title: Text(strings.sleepTimer),
                    children: [
                      SimpleDialogOption(
                        onPressed: () => Navigator.pop(context, 15),
                        child: Text(strings.minutes15),
                      ),
                      SimpleDialogOption(
                        onPressed: () => Navigator.pop(context, 30),
                        child: Text(strings.minutes30),
                      ),
                      SimpleDialogOption(
                        onPressed: () => Navigator.pop(context, 45),
                        child: Text(strings.minutes45),
                      ),
                      SimpleDialogOption(
                        onPressed: () => Navigator.pop(context, 60),
                        child: Text(strings.minutes60),
                      ),
                      SimpleDialogOption(
                        onPressed: () => Navigator.pop(context, 0),
                        child: Text(strings.sleepOff),
                      ),
                    ],
                  );
                },
              );
              state.setSleepTimer(minutes == 0 ? null : minutes);
            },
          ),
          IconButton(
            icon: Icon(Icons.queue_music),
            tooltip: strings.queue,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) {
                    return QueueScreen(state: state, strings: strings);
                  },
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            tooltip: strings.trackDetails,
            onPressed: track == null
                ? null
                : () => showTrackDetails(context, state, strings, track),
          ),
          IconButton(
            icon: const Icon(Icons.bolt),
            tooltip: strings.quickActions,
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (context) {
                return SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(NiSpace.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          strings.quickActions,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: NiSpace.md),
                        Wrap(
                          spacing: NiSpace.sm,
                          children: [
                            for (final minutes in <int>[15, 30, 45, 60])
                              ActionChip(
                                label: Text('$minutes min'),
                                onPressed: () {
                                  state.setSleepTimer(minutes);
                                  Navigator.pop(context);
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: NiSpace.md),
                        Wrap(
                          spacing: NiSpace.sm,
                          children: [
                            for (final rate in <double>[1, 1.25, 1.5, 2])
                              ActionChip(
                                label: Text('${rate}x'),
                                onPressed: () {
                                  state.setPlaybackRate(rate);
                                  Navigator.pop(context);
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: NiSpace.md),
                        OutlinedButton.icon(
                          onPressed: () {
                            state.clearAbLoop();
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.loop),
                          label: Text(strings.clearLoop),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(child: _ambientArt(context, track)),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Theme.of(context).colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.6),
                  Theme.of(context).scaffoldBackgroundColor,
                ],
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: isDesktop(context)
                      ? Row(
                          children: [
                            Expanded(
                              child: Center(
                                child: GestureDetector(
                                  onHorizontalDragEnd: (details) {
                                    final velocity =
                                        details.primaryVelocity ?? 0;
                                    if (velocity < -300) {
                                      HapticFeedback.lightImpact();
                                      state.next();
                                    } else if (velocity > 300) {
                                      HapticFeedback.lightImpact();
                                      state.previous();
                                    }
                                  },
                                  child: AnimatedScale(
                                    scale: state.isPlaying ? 1.0 : 0.95,
                                    duration: NiMotion.of(
                                      state.reduceMotion,
                                      NiMotion.hero,
                                    ),
                                    curve: NiMotion.emphasized,
                                    child: _artwork(track),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 32),
                            Expanded(
                              child: _FocusGate(
                                enabled: state.focusMode,
                                strings: strings,
                                child: ValueListenableBuilder<Duration>(
                                  valueListenable: state.positionNotifier,
                                  builder: (context, position, child) =>
                                      _controls(
                                        context,
                                        track,
                                        position.inSeconds.toDouble().clamp(
                                          0.0,
                                          max,
                                        ),
                                        max,
                                      ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedScale(
                              scale: state.isPlaying ? 1.0 : 0.95,
                              duration: NiMotion.of(
                                state.reduceMotion,
                                NiMotion.hero,
                              ),
                              curve: NiMotion.emphasized,
                              child: _artwork(track, size: 260),
                            ),
                            const SizedBox(height: 28),
                            ValueListenableBuilder<Duration>(
                              valueListenable: state.positionNotifier,
                              builder: (context, position, child) => Column(
                                children: _controlRows(
                                  context,
                                  track,
                                  position.inSeconds.toDouble().clamp(0.0, max),
                                  max,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    final art = track?.thumbnailUrl;
    if (state.themeFromArt &&
        art != null &&
        Uri.tryParse(art)?.scheme == 'https') {
      return FutureBuilder<ColorScheme>(
        future: ColorScheme.fromImageProvider(provider: NetworkImage(art)),
        builder: (context, snap) {
          final scheme = snap.data;
          if (scheme == null) return scaffold;
          return Theme(
            data: Theme.of(context).copyWith(colorScheme: scheme),
            child: scaffold,
          );
        },
      );
    }
    return scaffold;
  }

  bool _isRadio(Track? track) => track?.videoId?.startsWith('radio:') ?? false;

  Widget _artwork(Track? track, {double size = 300}) {
    final radius = 28.0;
    final albumId = track?.albumId;
    if ((track?.thumbnailUrl == null ||
            Uri.tryParse(track!.thumbnailUrl!)?.scheme != 'https') &&
        albumId != null &&
        albumId > 0) {
      // Local files have no thumbnail URL. Show the MediaStore artwork.
      return Hero(
        tag: 'player-artwork',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: SizedBox(
            width: size,
            height: size,
            child: _AlbumArtImage(state: state, albumId: albumId, size: size),
          ),
        ),
      );
    }
    if (track?.thumbnailUrl != null &&
        Uri.tryParse(track!.thumbnailUrl!)?.scheme == 'https') {
      return Hero(
        tag: 'player-artwork',
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 40,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Image.network(
              track.thumbnailUrl!,
              fit: BoxFit.cover,
              cacheWidth: 640,
              errorBuilder: (context, error, stackTrace) =>
                  _placeholderArt(size, radius),
            ),
          ),
        ),
      );
    }
    return Hero(tag: 'player-artwork', child: _placeholderArt(size, radius));
  }

  Widget _placeholderArt(double size, double radius) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2E2E2E), Color(0xFF0D0D0D)],
        ),
      ),
      child: Icon(Icons.album, size: size * 0.4, color: Colors.white54),
    );
  }

  Widget _controls(
    BuildContext context,
    Track? track,
    double value,
    double max,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AnimatedSwitcher(
          duration: NiMotion.of(state.reduceMotion, NiMotion.card),
          switchInCurve: NiMotion.emphasized,
          switchOutCurve: NiMotion.accelerate,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.15),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: Text(
            track?.title ?? strings.noTrack,
            key: ValueKey<String>('title-${track?.id ?? 'none'}'),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.3),
          ),
        ),
        const SizedBox(height: 6),
        AnimatedSwitcher(
          duration: NiMotion.of(state.reduceMotion, NiMotion.card),
          child: Text(
            track?.subtitle ?? '',
            key: ValueKey<String>('sub-${track?.id ?? 'none'}'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (state.lastError != null) ...[
          SizedBox(height: 12),
          Text(
            strings.errorText(state.lastError),
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: state.retryPlayback,
            icon: const Icon(Icons.refresh),
            label: Text(strings.retry),
          ),
        ],
        if (state.sleepDeadline != null) ...[
          SizedBox(height: 12),
          _SleepCountdown(
            state: state,
            strings: strings,
            onCancel: state.setSleepTimer,
          ),
        ],
        SizedBox(height: 16),
        if (_isRadio(track))
          Chip(
            avatar: const Icon(Icons.radio, size: 18, color: Colors.white),
            label: Text(
              '${strings.live} · ${strings.radio}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            backgroundColor: Colors.redAccent.shade400,
            side: BorderSide.none,
          )
        else
          _WaveformBar(
            state: state,
            track: track,
            duration: max,
            onSeek: (v) => state.seek(v),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(fmt(state.position)), Text(fmt(state.duration))],
        ),
        if (_isRadio(track) && state.icyTitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '${strings.nowOnRadio}: ${state.icyTitle}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
          )
        else if (!_isRadio(track))
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final rate in <double>[0.75, 1, 1.25, 1.5, 2])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text('${rate}x'),
                      selected: (state.playbackRate - rate).abs() < 0.01,
                      onSelected: (_) => state.setPlaybackRate(rate),
                    ),
                  ),
              ],
            ),
          ),
        SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(
                Icons.shuffle,
                color: state.shuffle
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              tooltip: strings.shuffle,
              onPressed: state.toggleShuffle,
            ),
            IconButton(
              icon: Icon(Icons.skip_previous),
              tooltip: strings.previous,
              onPressed: state.previous,
            ),
            _PlayPauseButton(state: state, strings: strings),
            IconButton(
              icon: Icon(Icons.skip_next),
              tooltip: strings.next,
              onPressed: () => state.next(),
            ),
            IconButton(
              icon: Icon(
                Icons.repeat,
                color: state.repeat != NiRepeatMode.off
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              tooltip: strings.repeat,
              onPressed: state.cycleRepeat,
            ),
            IconButton(
              icon: Icon(
                Icons.loop,
                color: state.abLoopActive
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
              tooltip: strings.abLoop,
              onPressed: () {
                if (state.abLoopActive) {
                  state.clearAbLoop();
                } else if (state.abLoopA == null) {
                  state.markAbLoopA();
                } else {
                  state.markAbLoopB();
                }
              },
            ),
          ],
        ),
        if (state.skipIntroSeconds > 0 &&
            state.position.inSeconds < state.skipIntroSeconds &&
            !(_isRadio(track)))
          TextButton.icon(
            onPressed: () =>
                state.seek(Duration(seconds: state.skipIntroSeconds)),
            icon: const Icon(Icons.fast_forward),
            label: Text(strings.skipIntro),
          ),
        if (state.repeat != NiRepeatMode.off)
          Text(
            state.repeat == NiRepeatMode.one
                ? strings.repeatOne
                : strings.repeatAll,
          ),
      ],
    );
  }

  List<Widget> _controlRows(
    BuildContext context,
    Track? track,
    double value,
    double max,
  ) {
    final controls = _controls(context, track, value, max);
    return [
      _FocusGate(enabled: state.focusMode, strings: strings, child: controls),
    ];
  }

  /// Blurred, dimmed artwork behind the player. Decorative only, so it is
  /// excluded from hit testing and repaints.
  Widget _ambientArt(BuildContext context, Track? track) {
    final theme = Theme.of(context);
    final thumb = track?.thumbnailUrl;
    final albumId = track?.albumId;
    Widget? image;
    if (thumb != null && Uri.tryParse(thumb)?.scheme == 'https') {
      image = Image.network(
        thumb,
        fit: BoxFit.cover,
        cacheWidth: 160,
        errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      );
    } else if (albumId != null && albumId > 0) {
      image = _AlbumArtImage(state: state, albumId: albumId, size: 320);
    }
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (image != null)
            RepaintBoundary(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                child: Opacity(opacity: 0.35, child: image),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  theme.colorScheme.surface.withValues(alpha: 0.25),
                  theme.colorScheme.surface.withValues(alpha: 0.78),
                  theme.colorScheme.surface,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EqBandRow extends StatelessWidget {
  const _EqBandRow({
    required this.band,
    required this.minDecibels,
    required this.maxDecibels,
    required this.gain,
    required this.onChanged,
  });

  final AndroidEqualizerBand band;
  final double minDecibels;
  final double maxDecibels;
  final double gain;
  final ValueChanged<double> onChanged;

  String _freq(double hz) {
    if (hz >= 1000) {
      final khz = hz / 1000;
      return '${khz >= 10 ? khz.toStringAsFixed(0) : khz.toStringAsFixed(1)}k';
    }
    return hz.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final clampedGain = gain.clamp(minDecibels, maxDecibels);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              _freq(band.centerFrequency),
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          Expanded(
            child: Slider(
              min: minDecibels,
              max: maxDecibels,
              value: clampedGain,
              onChanged: onChanged,
            ),
          ),
          SizedBox(
            width: 52,
            child: Text(
              '${clampedGain >= 0 ? '+' : ''}${clampedGain.toStringAsFixed(1)}',
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _SleepCountdown extends StatefulWidget {
  const _SleepCountdown({
    required this.state,
    required this.strings,
    required this.onCancel,
  });

  final AppState state;
  final AppStrings strings;
  final void Function(int?) onCancel;

  @override
  State<_SleepCountdown> createState() => _SleepCountdownState();
}

class _SleepCountdownState extends State<_SleepCountdown> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deadline = widget.state.sleepDeadline;
    if (deadline == null) {
      return const SizedBox.shrink();
    }
    var remaining = deadline.difference(DateTime.now());
    if (remaining.isNegative) {
      remaining = Duration.zero;
    }
    final m = remaining.inMinutes;
    final s = remaining.inSeconds % 60;
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.bedtime,
            size: 18,
            color: theme.colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: 8),
          Text(
            '${widget.strings.sleepTimer}: $m:${s.toString().padLeft(2, '0')}',
            style: TextStyle(
              color: theme.colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          InkResponse(
            onTap: () => widget.onCancel(null),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.close,
                size: 18,
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens a sheet with tracks similar to [track]. Unlike the old silent
/// "add related" button, the user sees the list before anything is queued.
void _showRelated(
  BuildContext context,
  AppState state,
  AppStrings strings,
  Track track,
) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) =>
        _RelatedSheet(state: state, strings: strings, track: track),
  );
}

class _RelatedSheet extends StatefulWidget {
  const _RelatedSheet({
    required this.state,
    required this.strings,
    required this.track,
  });

  final AppState state;
  final AppStrings strings;
  final Track track;

  @override
  State<_RelatedSheet> createState() => _RelatedSheetState();
}

class _RelatedSheetState extends State<_RelatedSheet> {
  List<VideoResult> items = <VideoResult>[];
  bool loading = true;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      var found = <VideoResult>[];
      final videoId = widget.track.videoId;
      if (videoId != null && !videoId.startsWith('radio:')) {
        try {
          found = await widget.state.streamService.related(videoId);
        } catch (_) {
          found = <VideoResult>[];
        }
      }
      if (found.isEmpty) {
        found = await widget.state.streamService.search(
          '${widget.track.title} ${widget.track.author ?? ''}'.trim(),
        );
      }
      if (!mounted) return;
      setState(() {
        items = found.take(15).toList();
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final theme = Theme.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.relatedTracks,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (items.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        for (final item in items) {
                          widget.state.addToQueue(item);
                        }
                        Navigator.pop(context);
                      },
                      child: Text(strings.addAllToQueue),
                    ),
                ],
              ),
            ),
            if (loading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              )
            else if (failed || items.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(strings.searchError),
                    const SizedBox(height: 8),
                    FilledButton(onPressed: _load, child: Text(strings.retry)),
                  ],
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.music_note),
                      ),
                      title: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        item.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.playlist_add),
                            tooltip: strings.enqueue,
                            onPressed: () => widget.state.addToQueue(item),
                          ),
                          IconButton(
                            icon: const Icon(Icons.play_arrow),
                            tooltip: strings.playNow,
                            onPressed: () {
                              widget.state.playVideo(item);
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Large gradient play button. It is the visual anchor of the player, so it
/// gets its own shape, shadow, and animated icon instead of a plain icon
/// button.
class _PlayPauseButton extends StatelessWidget {
  const _PlayPauseButton({required this.state, required this.strings});

  final AppState state;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final duration = NiMotion.of(state.reduceMotion, NiMotion.button);
    return Semantics(
      button: true,
      label: state.isPlaying ? strings.pause : strings.play,
      child: Tooltip(
        message: state.isPlaying ? strings.pause : strings.play,
        child: GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            state.toggle();
          },
          child: AnimatedContainer(
            duration: duration,
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [scheme.primary, scheme.tertiary],
              ),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: state.isBuffering
                ? Padding(
                    padding: const EdgeInsets.all(22),
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: scheme.onPrimary,
                    ),
                  )
                : AnimatedSwitcher(
                    duration: duration,
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      state.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      key: ValueKey<bool>(state.isPlaying),
                      size: 42,
                      color: scheme.onPrimary,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
