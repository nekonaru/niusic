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
  final ScrollController _scroll = ScrollController();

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
    final next = LyricsService.activeLineIndex(lines, widget.state.position);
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
                  onTap: () => widget.state.seek(lines[index].time),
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
