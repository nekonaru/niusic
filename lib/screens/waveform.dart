part of 'screens.dart';

/// Seekable waveform bar for Android local files. Falls back to a plain
/// slider while the waveform is unavailable (remote streams, missing
/// playback metadata, unsupported devices).
class _WaveformBar extends StatefulWidget {
  const _WaveformBar({
    required this.state,
    required this.track,
    required this.duration,
    required this.onSeek,
  });

  final AppState state;
  final Track? track;
  final double duration;
  final ValueChanged<Duration> onSeek;

  @override
  State<_WaveformBar> createState() => _WaveformBarState();
}

class _WaveformBarState extends State<_WaveformBar> {
  List<int>? _data;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_WaveformBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.track != widget.track) {
      _data = null;
      _load();
    }
  }

  Future<void> _load() async {
    final track = widget.track;
    // Downloaded tracks are local files too, stored at downloadPath.
    final path = track?.path ?? track?.downloadPath;
    if (track == null || path == null || !Platform.isAndroid) {
      return;
    }
    final requestedId = track.id;
    try {
      final tmp = await getTemporaryDirectory();
      // Track ids contain ':' and path separators, which are invalid in a
      // file name. Sanitize before using them in the cache path.
      final safe = track.id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final waveFile = File('${tmp.path}/niusic_$safe.wave');
      final done = await JustWaveform.extract(
        audioInFile: File(path),
        waveOutFile: waveFile,
      ).firstWhere((p) => p.waveform != null);
      // The user may have switched tracks while extraction was running.
      if (!mounted || widget.track?.id != requestedId) return;
      setState(() => _data = done.waveform!.data);
    } catch (e) {
      debugPrint('waveform extraction failed: $e');
    }
  }

  void _seekTo(BuildContext context, Offset local) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || box.size.width <= 0) return;
    final fraction = (local.dx / box.size.width).clamp(0.0, 1.0);
    final duration = widget.duration <= 0 ? 1.0 : widget.duration;
    widget.onSeek(Duration(seconds: (fraction * duration).toInt()));
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data == null || data.isEmpty) {
      // Fallback to the classic slider.
      return ValueListenableBuilder<Duration>(
        valueListenable: widget.state.positionNotifier,
        builder: (context, position, child) => SizedBox(
          height: 34,
          child: Slider(
            value: position.inSeconds.toDouble(),
            max: widget.duration,
            onChanged: (v) => widget.onSeek(Duration(seconds: v.toInt())),
          ),
        ),
      );
    }
    final strings = AppStrings(widget.state.language);
    final fraction = widget.duration <= 0
        ? 0.0
        : (widget.state.position.inSeconds / widget.duration).clamp(0.0, 1.0);
    return Semantics(
      slider: true,
      label: strings.seek,
      value: '${(fraction * 100).round()}%',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (e) => _seekTo(context, e.localPosition),
        onPanStart: (d) => _seekTo(context, d.localPosition),
        onPanUpdate: (d) => _seekTo(context, d.localPosition),
        child: SizedBox(
          height: 36,
          width: double.infinity,
          child: CustomPaint(
            painter: _WaveformPainter(
              data: data,
              color: Theme.of(context).colorScheme.primary,
              // Played part is bright, the rest stays muted.
              progress: fraction,
              mutedColor: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  const _WaveformPainter({
    required this.data,
    required this.color,
    this.progress = 0,
    this.mutedColor,
  });

  final List<int> data;
  final Color color;
  final double progress;
  final Color? mutedColor;

  @override
  void paint(Canvas canvas, Size size) {
    final n = data.length;
    if (n < 2 || size.width <= 0 || size.height <= 0) return;
    final played = Paint()
      ..color = color.withValues(alpha: 0.9)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final rest = Paint()
      ..color = (mutedColor ?? color).withValues(alpha: 0.35)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final split = size.width * progress.clamp(0.0, 1.0);
    final half = size.height / 2;
    for (var i = 0; i < n; i += 2) {
      final x = i.toDouble() / (n - 1) * size.width;
      final up = (data[i] / 32768).abs().clamp(0.0, 1.0);
      final down = (data[i + 1] / 32768).abs().clamp(0.0, 1.0);
      canvas.drawLine(
        Offset(x, half - half * up),
        Offset(x, half + half * down),
        x <= split ? played : rest,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter old) {
    return identical(old.data, data) == false ||
        old.color != color ||
        old.progress != progress ||
        old.mutedColor != mutedColor;
  }
}

void showTrackDetails(
  BuildContext context,
  AppState state,
  AppStrings strings,
  Track track,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      final theme = Theme.of(context);
      final plays = state.playCounts[track.id] ?? 0;
      final isRadio = track.videoId?.startsWith('radio:') == true;
      final source = isRadio
          ? strings.sourceRadio
          : track.isDownloaded
          ? strings.sourceDownloaded
          : track.isLocal
          ? strings.sourceLocal
          : strings.sourceOnline;

      Widget info(IconData icon, String text) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        );
      }

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.4,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                track.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(track.subtitle ?? '', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 20),
              info(Icons.category, '${strings.sourceKind}: $source'),
              info(Icons.play_arrow, '$plays ${strings.playsCountSuffix}'),
              if (track.durationSeconds != null)
                info(
                  Icons.schedule,
                  fmt(Duration(seconds: track.durationSeconds!)),
                ),
              if (track.album != null && track.album!.isNotEmpty)
                info(Icons.album_outlined, track.album!),
              if (track.albumArtist != null && track.albumArtist!.isNotEmpty)
                info(
                  Icons.person_outline,
                  '${strings.albumArtist}: ${track.albumArtist}',
                ),
              if (track.genre != null && track.genre!.isNotEmpty)
                info(
                  Icons.category_outlined,
                  '${strings.genre}: ${track.genre}',
                ),
              if (track.year != null && track.year! > 0)
                info(Icons.calendar_today, '${strings.year}: ${track.year}'),
              if (track.trackNumber != null && track.trackNumber! > 0)
                info(
                  Icons.numbers,
                  '${strings.trackNumber}: ${track.trackNumber}',
                ),
              if (track.isLocal && track.path != null)
                info(Icons.folder_outlined, track.path!),
              const SizedBox(height: 12),
              Text(strings.mood, style: theme.textTheme.labelLarge),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final mood in <String, String>{
                      'calm': strings.moodCalm,
                      'focus': strings.moodFocus,
                      'energy': strings.moodEnergy,
                    }.entries)
                      Padding(
                        padding: const EdgeInsets.only(right: NiSpace.sm),
                        child: FilterChip(
                          label: Text(mood.value),
                          selected: state.trackMoods[track.id] == mood.key,
                          onSelected: (_) =>
                              state.setTrackMood(track.id, mood.key),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        state.playNext(track);
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.skip_next),
                      label: Text(strings.playNext),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(
                      state.isFavoriteId(track.id)
                          ? Icons.favorite
                          : Icons.favorite_border,
                    ),
                    tooltip: strings.favorites,
                    onPressed: () => state.toggleFavorite(track),
                  ),
                  IconButton(
                    icon: const Icon(Icons.share),
                    tooltip: strings.share,
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      state.shareTrack(track);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: strings.editMetadata,
                    onPressed: () =>
                        _editMetaDialog(context, state, strings, track),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

void _editMetaDialog(
  BuildContext context,
  AppState state,
  AppStrings strings,
  Track track,
) {
  final titleController = TextEditingController(text: track.title);
  final artistController = TextEditingController(text: track.author ?? '');
  final albumController = TextEditingController(text: track.album ?? '');
  final albumArtistController = TextEditingController(
    text: track.albumArtist ?? '',
  );
  final genreController = TextEditingController(text: track.genre ?? '');
  final yearController = TextEditingController(
    text: track.year?.toString() ?? '',
  );
  final trackNumberController = TextEditingController(
    text: track.trackNumber?.toString() ?? '',
  );
  showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(strings.editMetadata),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(labelText: strings.fieldTitle),
              ),
              TextField(
                controller: artistController,
                decoration: InputDecoration(labelText: strings.fieldArtist),
              ),
              TextField(
                controller: albumController,
                decoration: InputDecoration(labelText: strings.fieldAlbum),
              ),
              TextField(
                controller: albumArtistController,
                decoration: InputDecoration(labelText: strings.albumArtist),
              ),
              TextField(
                controller: genreController,
                decoration: InputDecoration(labelText: strings.genre),
              ),
              TextField(
                controller: yearController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: strings.year),
              ),
              TextField(
                controller: trackNumberController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: strings.trackNumber),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () async {
              await state.setTrackMeta(
                track,
                title: titleController.text,
                artist: artistController.text,
                album: albumController.text,
                albumArtist: albumArtistController.text,
                genre: genreController.text,
                year: int.tryParse(yearController.text.trim()),
                trackNumber: int.tryParse(trackNumberController.text.trim()),
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(strings.save),
          ),
        ],
      );
    },
  );
}
