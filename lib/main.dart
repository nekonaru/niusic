import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_strings.dart';
import 'screens/onboarding.dart';
import 'screens/screens.dart';
import 'services/audio_handler.dart';
import 'services/launch_paths.dart';
import 'services/player_service.dart';
import 'ui/ni_tokens.dart';
import 'ui/niusic_theme.dart';
import 'ui/keyboard_shortcuts.dart';
import 'ui/responsive.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  // Windows passes "Open with" and dropped-on-exe paths as arguments.
  final launchPaths = audioLaunchPaths(args);
  final bootPrefs = await SharedPreferences.getInstance();
  AppState.initialBufferPreset = bootPrefs.getInt('buffer_preset') ?? 1;
  final state = AppState();
  try {
    final handler = await AudioService.init(
      builder: () => NiusicAudioHandler(
        onSkipNext: () => state.next(),
        onSkipPrevious: () => state.previous(),
        onTogglePlay: () => state.toggle(),
        onSeek: (d) => state.seek(d),
        onStopPlayback: () => state.player.stop(),
        onToggleFavorite: state.toggleFavoriteCurrent,
      ),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.niusic.app.channel.audio',
        androidNotificationChannelName: 'Niusic playback',
        androidNotificationIcon: 'drawable/ic_notification',
        // Keeps the foreground service alive while paused so resuming from
        // the background cannot hit ForegroundServiceStartNotAllowedException.
        androidStopForegroundOnPause: false,
      ),
    );
    state.audioHandler = handler;
  } catch (_) {
    // Media notification is not available on this platform. The UI still works.
  }
  runApp(NiusicApp(state: state, launchPaths: launchPaths));
}

class NiusicApp extends StatefulWidget {
  const NiusicApp({
    required this.state,
    this.launchPaths = const <String>[],
    super.key,
  });

  final AppState state;
  final List<String> launchPaths;

  @override
  State<NiusicApp> createState() => _NiusicAppState();
}

class _NiusicAppState extends State<NiusicApp>
    with SingleTickerProviderStateMixin {
  late final AppState state = widget.state;
  int index = 0;
  bool loaded = false;
  String? loadError;

  // Tabs mount the first time they are opened. IndexedStack used to build all
  // five at startup, firing network calls for screens the user never saw.
  final Set<int> _visitedTabs = <int>{0};

  Widget _tab(int index, Widget child) =>
      _visitedTabs.contains(index) ? child : const SizedBox.shrink();

  // Fades the new tab in. The IndexedStack itself is never recreated, so each
  // tab keeps its state.
  late final AnimationController _tabFade;
  late final Animation<double> _tabOpacity;

  void _selectTab(int value) {
    if (value != index) {
      HapticFeedback.selectionClick();
      if (!state.reduceMotion) {
        _tabFade.forward(from: 0);
      }
    }
    setState(() {
      index = value;
      _visitedTabs.add(value);
    });
  }

  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    // Created here, not lazily: dispose must never be the first access.
    _tabFade = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: 1,
    );
    _tabOpacity = CurvedAnimation(parent: _tabFade, curve: NiMotion.emphasized);
    WidgetsBinding.instance.addObserver(_lifecycleObserver);
    state.addListener(_onStateChanged);
    state.uiEpoch.addListener(_onUiChanged);
    state
        .load()
        .then((_) async {
          if (!mounted) return;
          setState(() => loaded = true);
          if (widget.launchPaths.isNotEmpty) {
            await state.openExternalFiles(widget.launchPaths);
          }
        })
        .catchError((Object error) {
          if (mounted) {
            setState(() {
              loadError = error.toString();
              loaded = true;
            });
          }
        });
  }

  late final _NiusicLifecycleObserver _lifecycleObserver =
      _NiusicLifecycleObserver(() async {
        state.resyncMediaSession();
        await state.rescanDeviceMusic(requestIfNotGranted: false);
      });

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_lifecycleObserver);
    state.removeListener(_onStateChanged);
    state.uiEpoch.removeListener(_onUiChanged);
    _tabFade.dispose();
    state.dispose();
    super.dispose();
  }

  String? _lastShownError;

  void _onStateChanged() {
    final err = state.lastError;
    if (err == null) {
      _lastShownError = null;
    } else if (err != _lastShownError) {
      _lastShownError = err;
      messengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text(_strings.errorText(err)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _onUiChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  AppStrings get _strings => AppStrings(state.language);

  ThemeMode get _themeMode {
    switch (state.theme) {
      case ThemeChoice.light:
        return ThemeMode.light;
      case ThemeChoice.dark:
        return ThemeMode.dark;
      case ThemeChoice.system:
        return ThemeMode.system;
    }
  }

  Future<void> _import() async {
    final files = await FilePicker.pickFiles(type: FileType.audio);
    if (files.isEmpty) {
      return;
    }
    await state.importPickedFiles(files);
  }

  void _openNowPlaying() {
    // A short rise and fade feels like the player unfolding from the mini
    // player, without the heaviness of a full screen slide.
    final duration = NiMotion.of(state.reduceMotion, NiMotion.page);
    Navigator.push(
      context,
      PageRouteBuilder<void>(
        transitionDuration: duration,
        reverseTransitionDuration: NiMotion.of(
          state.reduceMotion,
          NiMotion.button,
        ),
        pageBuilder: (context, animation, secondaryAnimation) {
          return NowPlayingScreen(state: state, strings: _strings);
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: NiMotion.emphasized,
            reverseCurve: NiMotion.accelerate,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.06),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Widget _miniPlayer(AppStrings strings) {
    final current = state.current;
    if (current == null) {
      return const SizedBox.shrink();
    }
    final duration = NiMotion.of(state.reduceMotion, NiMotion.card);
    final max = state.duration.inSeconds > 0 ? state.duration.inSeconds : 1;
    return AnimatedSize(
      duration: duration,
      curve: NiMotion.emphasized,
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder<Duration>(
              valueListenable: state.positionNotifier,
              builder: (context, position, child) => LinearProgressIndicator(
                value: (position.inSeconds / max).clamp(0.0, 1.0),
                minHeight: 3,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
              ),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 4,
              ),
              visualDensity: VisualDensity.compact,
              leading: Semantics(
                label: state.isPlaying ? strings.pause : strings.play,
                button: true,
                child: Hero(
                  tag: 'player-artwork',
                  child: AnimatedSwitcher(
                    duration: duration,
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      state.isPlaying ? Icons.pause_circle : Icons.play_circle,
                      key: ValueKey<bool>(state.isPlaying),
                      color: Theme.of(context).colorScheme.primary,
                      size: 30,
                    ),
                  ),
                ),
              ),
              title: AnimatedSwitcher(
                duration: duration,
                switchInCurve: NiMotion.emphasized,
                switchOutCurve: NiMotion.accelerate,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.2),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: Text(
                  current.title,
                  key: ValueKey<String>('mini-${current.id}'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              subtitle: Text(
                current.subtitle ?? current.fileName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Semantics(
                label: state.isPlaying ? strings.pause : strings.play,
                button: true,
                child: IconButton(
                  icon: AnimatedSwitcher(
                    duration: duration,
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      state.isPlaying ? Icons.pause : Icons.play_arrow,
                      key: ValueKey<bool>(state.isPlaying),
                    ),
                  ),
                  onPressed: state.toggle,
                ),
              ),
              onTap: _openNowPlaying,
            ),
          ],
        ),
      ),
    );
  }

  Widget _navBar(AppStrings strings) {
    return NavigationBar(
      selectedIndex: index,
      onDestinationSelected: _selectTab,
      destinations: [
        NavigationDestination(icon: Icon(Icons.home), label: strings.home),
        NavigationDestination(
          icon: Icon(Icons.library_music),
          label: strings.library,
        ),
        NavigationDestination(icon: Icon(Icons.search), label: strings.stream),
        NavigationDestination(
          icon: Icon(Icons.queue_music),
          label: strings.playlists,
        ),
        NavigationDestination(
          icon: Icon(Icons.settings),
          label: strings.settings,
        ),
      ],
    );
  }

  Widget _rail(AppStrings strings) {
    final wide = isDesktop(context);
    return NavigationRail(
      extended: wide,
      selectedIndex: index,
      onDestinationSelected: _selectTab,
      labelType: wide
          ? NavigationRailLabelType.none
          : NavigationRailLabelType.all,
      destinations: [
        NavigationRailDestination(
          icon: Icon(Icons.home),
          label: Text(strings.home),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.library_music),
          label: Text(strings.library),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.search),
          label: Text(strings.stream),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.queue_music),
          label: Text(strings.playlists),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.settings),
          label: Text(strings.settings),
        ),
      ],
    );
  }

  Color _seedColor(AppState state) {
    switch (state.accent) {
      case 'teal':
        return const Color(0xFF0F766E);
      case 'purple':
        return const Color(0xFF7E22CE);
      case 'orange':
        return const Color(0xFFEA580C);
      case 'indigo':
      default:
        return const Color(0xFF4F46E5);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) =>
          _buildApp(lightDynamic, darkDynamic),
    );
  }

  Widget _buildApp(ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
    final strings = _strings;
    if (loaded && !state.onboardingDone) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: niusicTheme(Brightness.dark),
        home: OnboardingScreen(
          strings: strings,
          reduceMotion: state.reduceMotion,
          onRequestAccess: Platform.isAndroid
              ? () => state.rescanDeviceMusic()
              : null,
          onDone: () => state.completeOnboarding(),
        ),
      );
    }
    final seed = _seedColor(state);
    final pages = <Widget>[
      _tab(
        0,
        HomeScreen(
          state: state,
          strings: strings,
          onImport: _import,
          onOpenNowPlaying: _openNowPlaying,
        ),
      ),
      _tab(1, LibraryScreen(state: state, strings: strings, onImport: _import)),
      _tab(2, SearchScreen(state: state, strings: strings)),
      _tab(3, PlaylistsScreen(state: state, strings: strings)),
      _tab(
        4,
        SettingsScreen(
          state: state,
          strings: strings,
          onChanged: () => setState(() {}),
        ),
      ),
    ];
    return MaterialApp(
      scaffoldMessengerKey: messengerKey,
      debugShowCheckedModeBanner: false,
      title: 'Niusic',
      theme: niusicTheme(
        Brightness.light,
        seed: seed,
        dynamicScheme: state.accent == 'system' ? lightDynamic : null,
        highContrast: state.highContrast,
      ),
      darkTheme: niusicTheme(
        Brightness.dark,
        seed: seed,
        dynamicScheme: state.accent == 'system' ? darkDynamic : null,
        highContrast: state.highContrast,
      ),
      themeMode: _themeMode,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(
              state.carMode ? 1.25 : state.textScale,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: Builder(
        builder: (context) {
          final desktop = isDesktop(context) || isTabletOrMore(context);
          final body = loaded
              ? Column(
                  children: [
                    if (loadError != null)
                      Material(
                        color: Theme.of(context).colorScheme.errorContainer,
                        child: ListTile(
                          leading: Icon(Icons.error_outline),
                          title: Text('Local data failed to load.'),
                          subtitle: Text(loadError!),
                        ),
                      ),
                    Expanded(
                      child: FadeTransition(
                        opacity: _tabOpacity,
                        child: IndexedStack(index: index, children: pages),
                      ),
                    ),
                  ],
                )
              : Center(child: CircularProgressIndicator());
          final searchAction = IconButton(
            icon: const Icon(Icons.search),
            tooltip: strings.globalSearch,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) =>
                    GlobalSearchScreen(state: state, strings: strings),
              ),
            ),
          );
          final scaffold = desktop
              ? Scaffold(
                  appBar: AppBar(
                    title: Text('Niusic'),
                    actions: [searchAction],
                  ),
                  body: Row(
                    children: [
                      _rail(strings),
                      VerticalDivider(width: 1),
                      Expanded(child: body),
                    ],
                  ),
                )
              : Scaffold(
                  appBar: AppBar(
                    title: Text('Niusic'),
                    actions: [searchAction],
                  ),
                  body: body,
                  bottomNavigationBar: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _miniPlayer(strings),
                      // Floating rounded bar instead of an edge-to-edge strip.
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(26),
                          child: _navBar(strings),
                        ),
                      ),
                    ],
                  ),
                );
          // Native Android behavior: back returns to Home first, and only
          // leaves the app from Home.
          return PopScope(
            key: const ValueKey<String>('root-pop'),
            canPop: index == 0,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                _selectTab(0);
              }
            },
            child: Focus(
              autofocus: true,
              child: Shortcuts(
                shortcuts: niusicShortcuts,
                child: Actions(
                  actions: <Type, Action<Intent>>{
                    TogglePlayIntent: CallbackAction<TogglePlayIntent>(
                      onInvoke: (_) => state.toggle(),
                    ),
                    SeekForwardIntent: CallbackAction<SeekForwardIntent>(
                      onInvoke: (i) => state.seekRelative(i.seconds),
                    ),
                    SeekBackwardIntent: CallbackAction<SeekBackwardIntent>(
                      onInvoke: (i) => state.seekRelative(-i.seconds),
                    ),
                    NextTrackIntent: CallbackAction<NextTrackIntent>(
                      onInvoke: (_) => state.next(),
                    ),
                    PreviousTrackIntent: CallbackAction<PreviousTrackIntent>(
                      onInvoke: (_) => state.previous(),
                    ),
                    VolumeUpIntent: CallbackAction<VolumeUpIntent>(
                      onInvoke: (_) => state.adjustVolume(0.05),
                    ),
                    VolumeDownIntent: CallbackAction<VolumeDownIntent>(
                      onInvoke: (_) => state.adjustVolume(-0.05),
                    ),
                  },
                  child: _DropFiles(
                    hint: strings.dropToAdd,
                    onFiles: state.openExternalFiles,
                    child: scaffold,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Accepts audio files dragged from the desktop file manager.
class _DropFiles extends StatefulWidget {
  const _DropFiles({
    required this.onFiles,
    required this.hint,
    required this.child,
  });

  final Future<void> Function(List<String> paths) onFiles;
  final String hint;
  final Widget child;

  @override
  State<_DropFiles> createState() => _DropFilesState();
}

class _DropFilesState extends State<_DropFiles> {
  bool _hovering = false;

  bool get _supported =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  @override
  Widget build(BuildContext context) {
    if (!_supported) {
      return widget.child;
    }
    return DropTarget(
      onDragEntered: (_) => setState(() => _hovering = true),
      onDragExited: (_) => setState(() => _hovering = false),
      onDragDone: (details) {
        setState(() => _hovering = false);
        final paths = details.files
            .map((file) => file.path)
            .where((path) => path.isNotEmpty)
            .toList();
        if (paths.isNotEmpty) {
          unawaited(widget.onFiles(paths));
        }
      },
      child: Stack(
        children: [
          Positioned.fill(child: widget.child),
          if (_hovering)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.45),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.file_download_outlined,
                          size: 64,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.hint,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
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
  }
}

class _NiusicLifecycleObserver extends WidgetsBindingObserver {
  _NiusicLifecycleObserver(this.onResume);

  final Future<void> Function() onResume;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(onResume());
    }
  }
}
