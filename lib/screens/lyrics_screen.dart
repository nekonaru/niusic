part of 'screens.dart';

class LyricsScreen extends StatefulWidget {
  const LyricsScreen({required this.state, required this.strings, super.key});

  final AppState state;
  final AppStrings strings;

  @override
  State<LyricsScreen> createState() => _LyricsScreenState();
}

class _LyricsScreenState extends State<LyricsScreen> {
  LyricsResult? result;
  bool loading = true;
  bool failed = false;
  List<SyncedLine> lines = <SyncedLine>[];
  int activeLine = -1;
  bool karaoke = false;
  double _offsetSeconds = 0;
  final ScrollController _scroll = ScrollController();

  /// Position with the user offset applied. A positive offset delays the
  /// lyrics, which is what the plus button does when lines appear too early.
  Duration get _effectivePosition {
    final ms =
        widget.state.position.inMilliseconds - (_offsetSeconds * 1000).round();
    return Duration(milliseconds: ms < 0 ? 0 : ms);
  }

  void _setOffset(double value) {
    setState(() => _offsetSeconds = value.clamp(-30.0, 30.0));
    final track = widget.state.current;
    if (track != null) {
      unawaited(
        widget.state.setLyricsOffset(
          track.title,
          track.subtitle ?? '',
          _offsetSeconds,
        ),
      );
    }
    _onTick();
  }

  Future<void> _editLyrics() async {
    final track = widget.state.current;
    if (track == null) return;
    final plainController = TextEditingController(
      text: result?.plainLyrics ?? '',
    );
    final syncedController = TextEditingController(
      text: result?.syncedLyrics ?? '',
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.strings.editLyrics),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: syncedController,
                  maxLines: 6,
                  decoration: InputDecoration(
                    labelText: widget.strings.synced,
                    hintText: '[00:12.50] line',
                  ),
                ),
                TextField(
                  controller: plainController,
                  maxLines: 6,
                  decoration: InputDecoration(labelText: widget.strings.plain),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(widget.strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(widget.strings.save),
          ),
        ],
      ),
    );
    if (saved == true) {
      final synced = syncedController.text.trim();
      await widget.state.cacheLyrics(
        track.title,
        track.subtitle ?? '',
        <String, dynamic>{
          'title': result?.title ?? track.title,
          'artist': result?.artist ?? track.subtitle ?? '',
          'plain': plainController.text,
          'synced': synced.isEmpty ? null : synced,
          'offset': _offsetSeconds,
        },
      );
      if (mounted) {
        setState(() {
          result = LyricsResult(
            title: result?.title ?? track.title,
            artist: result?.artist ?? track.subtitle ?? '',
            plainLyrics: plainController.text,
            syncedLyrics: synced.isEmpty ? null : synced,
          );
          lines = synced.isEmpty
              ? <SyncedLine>[]
              : widget.state.lyricsService.parseSynced(synced);
        });
        _onTick();
      }
    }
    plainController.dispose();
    syncedController.dispose();
  }

  Future<void> _shareLyrics() async {
    final track = widget.state.current;
    final body =
        result?.plainLyrics ??
        (lines.isEmpty ? '' : lines.map((line) => line.text).join('\n'));
    if (body.isEmpty) return;
    final header = track == null
        ? ''
        : '${track.title} - ${track.subtitle ?? ''}\n\n';
    try {
      await SharePlus.instance.share(ShareParams(text: '$header$body'));
    } catch (_) {
      // Share sheet not available.
    }
  }

  @override
  void initState() {
    super.initState();
    widget.state.positionNotifier.addListener(_onTick);
    _load();
  }

  @override
  void dispose() {
    widget.state.positionNotifier.removeListener(_onTick);
    _scroll.dispose();
    super.dispose();
  }

  void _onTick() {
    if (lines.isEmpty || !mounted) {
      return;
    }
    final next = LyricsService.activeLineIndex(lines, _effectivePosition);
    if (next != activeLine) {
      setState(() => activeLine = next);
      _scrollToActive();
    }
  }

  void _scrollToActive() {
    if (activeLine < 0 || !mounted) {
      return;
    }
    final lineHeight = 44.0;
    final target = activeLine * lineHeight;
    _scroll.animateTo(
      target - 80,
      duration: NiMotion.of(widget.state.reduceMotion, NiMotion.micro),
      curve: Curves.easeOut,
    );
  }

  Future<void> _load() async {
    final track = widget.state.current;
    if (track == null) {
      setState(() {
        loading = false;
      });
      return;
    }
    final cached = widget.state.cachedLyrics(track.title, track.subtitle ?? '');
    if (cached != null) {
      final r = LyricsResult(
        title: cached['title'] as String? ?? track.title,
        artist: cached['artist'] as String? ?? track.subtitle ?? '',
        plainLyrics: cached['plain'] as String?,
        syncedLyrics: cached['synced'] as String?,
      );
      if (!mounted) return;
      _offsetSeconds = (cached['offset'] as num?)?.toDouble() ?? 0;
      lines = r.syncedLyrics != null
          ? widget.state.lyricsService.parseSynced(r.syncedLyrics!)
          : <SyncedLine>[];
      setState(() {
        result = r;
        loading = false;
        failed = false;
      });
      _onTick();
      return;
    }
    try {
      final r = await widget.state.lyricsService.fetch(
        track.title,
        track.subtitle ?? '',
      );
      if (!mounted) return;
      if (r != null) {
        await widget.state.cacheLyrics(
          track.title,
          track.subtitle ?? '',
          <String, dynamic>{
            'title': r.title,
            'artist': r.artist,
            'plain': r.plainLyrics,
            'synced': r.syncedLyrics,
          },
        );
      }
      lines = r?.syncedLyrics != null
          ? widget.state.lyricsService.parseSynced(r!.syncedLyrics!)
          : <SyncedLine>[];
      setState(() {
        result = r;
        loading = false;
        failed = r == null;
      });
      _onTick();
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
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.lyricsTitle),
        actions: [
          IconButton(
            icon: Icon(karaoke ? Icons.fullscreen : Icons.fullscreen_exit),
            tooltip: strings.karaokeMode,
            onPressed: () => setState(() => karaoke = !karaoke),
          ),
        ],
        bottom: result != null && result!.hasLyrics
            ? PreferredSize(
                preferredSize: const Size.fromHeight(44),
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.remove),
                      tooltip: strings.offsetEarlier,
                      onPressed: () => _setOffset(_offsetSeconds - 0.5),
                    ),
                    Text(
                      '${_offsetSeconds >= 0 ? '+' : ''}'
                      '${_offsetSeconds.toStringAsFixed(1)}s',
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      tooltip: strings.offsetLater,
                      onPressed: () => _setOffset(_offsetSeconds + 0.5),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: strings.editLyrics,
                      onPressed: _editLyrics,
                    ),
                    IconButton(
                      icon: const Icon(Icons.share),
                      tooltip: strings.shareLyrics,
                      onPressed: _shareLyrics,
                    ),
                  ],
                ),
              )
            : null,
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : failed || result == null || !result!.hasLyrics
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  failed ? strings.lyricsError : strings.noLyrics,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : karaoke && lines.isNotEmpty && activeLine >= 0
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      lines[activeLine].text,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                    if (activeLine + 1 < lines.length)
                      Padding(
                        padding: const EdgeInsets.only(top: 24),
                        child: Text(
                          lines[activeLine + 1].text,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ),
                  ],
                ),
              ),
            )
          : lines.isNotEmpty
          ? ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 120),
              itemCount: lines.length,
              itemBuilder: (context, index) {
                final isActive = index == activeLine;
                return InkWell(
                  onTap: () => widget.state.seek(
                    lines[index].time +
                        Duration(milliseconds: (_offsetSeconds * 1000).round()),
                  ),
                  child: SizedBox(
                    height: 44,
                    child: Text(
                      lines[index].text,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: isActive
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isActive
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                    ),
                  ),
                );
              },
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Text(
                result!.plainLyrics ?? '',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ),
    );
  }
}
