part of 'screens.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    required this.state,
    required this.strings,
    required this.onChanged,
    super.key,
  });

  final AppState state;
  final AppStrings strings;
  final VoidCallback onChanged;

  static const String version = '53.0.0';
  static const String buildNumber = '88';

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _scanning = false;
  String? _scanMessage;
  late final TextEditingController _spotifyController = TextEditingController(
    text: state.spotifyClientId,
  );

  @override
  void dispose() {
    _spotifyController.dispose();
    super.dispose();
  }

  Future<void> _connectSpotify() async {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(strings.spotifyWaiting)));
    final ok = await state.connectSpotify();
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.spotifyLoginFailed)));
    }
  }

  /// Shows the progress dialog while [task] runs, then the result summary.
  Future<void> _runImport(
    Future<({int matched, int failed, Playlist? playlist})> Function(
      ValueNotifier<(int, int)> progress,
    )
    task,
  ) async {
    final progress = ValueNotifier<(int, int)>((0, 0));
    final future = task(progress);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _ImportProgressDialog(
        progress: progress,
        importFuture: future,
        strings: strings,
        onCancel: state.cancelImport,
      ),
    );
    final result = await future;
    progress.dispose();
    if (!mounted) return;
    // 0 matched and 0 failed means the account token was gone, not that the
    // import succeeded with nothing.
    final message = result.matched + result.failed == 0
        ? strings.actionFailed
        : strings.importResult(result.matched, result.failed);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _importSpotifyLiked() {
    return _runImport((progress) async {
      final token = await state.validSpotifyToken();
      if (token == null) {
        return (matched: 0, failed: 0, playlist: null);
      }
      final songs = await state.spotifyService.likedSongs(token);
      return state.importExternalSongs(
        songs,
        playlistName: 'Spotify Liked',
        onProgress: (done, total) => progress.value = (done, total),
      );
    });
  }

  Future<void> _connectGoogle() async {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(strings.spotifyWaiting)));
    final ok = await state.connectGoogle();
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.spotifyLoginFailed)));
    }
  }

  Future<void> _googleConfigDialog() async {
    final idController = TextEditingController(text: state.googleClientId);
    final secretController = TextEditingController(
      text: state.googleClientSecret,
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.googleConfig),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: idController,
                decoration: InputDecoration(labelText: strings.googleClientId),
              ),
              TextField(
                controller: secretController,
                decoration: InputDecoration(
                  labelText: strings.googleClientSecret,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.save),
          ),
        ],
      ),
    );
    if (saved == true) {
      await state.setGoogleConfig(
        clientId: idController.text,
        clientSecret: secretController.text,
      );
    }
    idController.dispose();
    secretController.dispose();
  }

  Future<void> _importGooglePlaylist() async {
    final token = await state.validGoogleToken();
    if (token == null || !mounted) return;
    List<YoutubePlaylist> playlists;
    try {
      playlists = await state.youtubeAccountService.playlists(token);
    } catch (_) {
      playlists = <YoutubePlaylist>[];
    }
    if (!mounted) return;
    if (playlists.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.noResults)));
      return;
    }
    final picked = await showModalBottomSheet<YoutubePlaylist>(
      context: context,
      builder: (context) => ListView.builder(
        shrinkWrap: true,
        itemCount: playlists.length,
        itemBuilder: (context, index) {
          final playlist = playlists[index];
          return ListTile(
            title: Text(playlist.name),
            subtitle: Text('${playlist.total} ${strings.tracksCount}'),
            onTap: () => Navigator.pop(context, playlist),
          );
        },
      ),
    );
    if (picked == null || !mounted) return;
    await _runImport((progress) {
      return state.importGooglePlaylist(
        picked,
        onProgress: (done, total) => progress.value = (done, total),
      );
    });
  }

  Future<void> _importSpotifyPlaylist() async {
    final token = await state.validSpotifyToken();
    if (token == null || !mounted) return;
    List<SpotifyCollection> collections;
    try {
      collections = await state.spotifyService.playlists(token);
    } catch (_) {
      collections = <SpotifyCollection>[];
    }
    if (!mounted) return;
    if (collections.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.noResults)));
      return;
    }
    final picked = await showModalBottomSheet<SpotifyCollection>(
      context: context,
      builder: (context) => ListView.builder(
        shrinkWrap: true,
        itemCount: collections.length,
        itemBuilder: (context, index) {
          final collection = collections[index];
          return ListTile(
            title: Text(collection.name),
            subtitle: Text('${collection.total} ${strings.tracksCount}'),
            onTap: () => Navigator.pop(context, collection),
          );
        },
      ),
    );
    if (picked == null || !mounted) return;
    await _runImport((progress) async {
      final fresh = await state.validSpotifyToken();
      if (fresh == null) {
        return (matched: 0, failed: 0, playlist: null);
      }
      final songs = await state.spotifyService.playlistTracks(fresh, picked.id);
      return state.importExternalSongs(
        songs,
        playlistName: picked.name,
        onProgress: (done, total) => progress.value = (done, total),
      );
    });
  }

  AppStrings get strings => widget.strings;
  AppState get state => widget.state;

  Future<void> _rescan() async {
    setState(() {
      _scanning = true;
      _scanMessage = null;
    });
    await state.rescanDeviceMusic();
    if (!mounted) {
      return;
    }
    setState(() {
      _scanning = false;
      _scanMessage = state.scanGranted
          ? strings.scanResult(state.lastScanAdded, state.lastScanTotal)
          : (Platform.isAndroid
                ? strings.scanPermissionNeeded
                : strings.scanUnavailable);
    });
  }

  String _homeSectionLabel(String key) {
    return switch (key) {
      'dailyMix' => strings.dailyMix,
      'continueListening' => strings.continueListening,
      'recentlyAdded' => strings.recentlyAddedSection,
      'chart' => strings.topToday,
      'mostPlayed' => strings.mostPlayed,
      'recent' => strings.recent,
      'downloads' => strings.downloads,
      _ => key,
    };
  }

  Future<void> _homeLayoutDialog() async {
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(strings.homeLayout),
          content: SizedBox(
            width: double.maxFinite,
            height: 380,
            child: ReorderableListView(
              // onReorderItem already adjusts newIndex for the removed item.
              onReorderItem: (oldIndex, newIndex) async {
                final order = List<String>.of(state.homeSectionOrder);
                order.insert(newIndex, order.removeAt(oldIndex));
                await state.setHomeSectionOrder(order);
                setLocal(() {});
              },
              children: [
                for (final key in state.homeSectionOrder)
                  SwitchListTile(
                    key: ValueKey<String>(key),
                    title: Text(_homeSectionLabel(key)),
                    value: state.homeSectionVisible(key),
                    onChanged: (value) async {
                      await state.setHomeSectionVisible(key, value);
                      setLocal(() {});
                    },
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(strings.close),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _storageLimitDialog() async {
    final controller = TextEditingController(text: '${state.storageCapMb}');
    final value = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.storageLimit),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'MB',
            helperText: strings.storageLimitDesc,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, int.tryParse(controller.text.trim())),
            child: Text(strings.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null) {
      await state.setStorageCap(value);
    }
  }

  Future<void> _saveEqPresetDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.savePreset),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: strings.playlistName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(strings.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null && name.trim().isNotEmpty) {
      await state.saveCustomEqPreset(name);
    }
  }

  Future<void> _requestNotifications() async {
    try {
      await const MethodChannel('niusic/permission')
          .invokeMethod<bool>('requestNotifications');
    } on MissingPluginException {
      // Not available on this platform.
    } on PlatformException {
      // Keep the UI usable; the user can enable it in system settings.
    }
  }

  String _timeLabel(DateTime value) {
    final h = value.hour.toString().padLeft(2, '0');
    final m = value.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _scanSubtitle() {
    if (!Platform.isAndroid) {
      return strings.scanUnavailable;
    }
    if (!state.scanGranted) {
      return strings.scanPermissionNeeded;
    }
    final at = state.lastScanAt;
    if (at == null) {
      return strings.scanDeviceMusicDesc;
    }
    return '${strings.lastScanPrefix}: ${_timeLabel(at)}. '
        '${strings.scanResult(state.lastScanAdded, state.lastScanTotal)}';
  }

  Widget _label(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, indent: 56);

  Widget _settingRow({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 22,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 34, top: 10),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _accentRow(BuildContext context) {
    const colors = <String, Color>{
      'system': Color(0xFF607D8B),
      'indigo': Color(0xFF4F46E5),
      'teal': Color(0xFF0F766E),
      'purple': Color(0xFF7E22CE),
      'orange': Color(0xFFEA580C),
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final entry in colors.entries) ...[
            _AccentSwatch(
              color: entry.value,
              selected: state.accent == entry.key,
              onTap: () => state.setAccent(entry.key),
            ),
            const SizedBox(width: 14),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Image.asset('assets/niusic-mark.png', width: 56, height: 56),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Niusic',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${SettingsScreen.version} (${SettingsScreen.buildNumber})',
                        style: theme.textTheme.bodyMedium?.copyWith(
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
        _label(context, strings.appearance),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _settingRow(
                icon: Icons.translate,
                title: strings.language,
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: 'en', label: Text(strings.english)),
                    ButtonSegment(value: 'id', label: Text(strings.indonesian)),
                  ],
                  selected: {state.language},
                  onSelectionChanged: (value) async {
                    await state.setLanguage(value.first);
                    widget.onChanged();
                  },
                ),
              ),
              _divider(),
              _settingRow(
                icon: Icons.brightness_6_outlined,
                title: strings.theme,
                child: SegmentedButton<ThemeChoice>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeChoice.system,
                      label: Text(strings.themeSystem),
                    ),
                    ButtonSegment(
                      value: ThemeChoice.light,
                      label: Text(strings.themeLight),
                    ),
                    ButtonSegment(
                      value: ThemeChoice.dark,
                      label: Text(strings.themeDark),
                    ),
                  ],
                  selected: {state.theme},
                  onSelectionChanged: (value) async {
                    await state.setTheme(value.first);
                    widget.onChanged();
                  },
                ),
              ),
              _divider(),
              _settingRow(
                icon: Icons.palette_outlined,
                title: strings.accent,
                child: _accentRow(context),
              ),
              _divider(),
              SwitchListTile(
                secondary: const Icon(Icons.fullscreen),
                title: Text(strings.immersivePlayer),
                value: state.immersivePlayer,
                onChanged: state.setImmersivePlayer,
              ),
              _divider(),
              SwitchListTile(
                secondary: const Icon(Icons.grid_view),
                title: Text(strings.gridView),
                value: state.libraryGrid,
                onChanged: state.setLibraryGrid,
              ),
              _divider(),
              SwitchListTile(
                secondary: const Icon(Icons.palette),
                title: Text(strings.themeFromArt),
                subtitle: Text(strings.themeFromArtDesc),
                value: state.themeFromArt,
                onChanged: state.setThemeFromArt,
              ),
              _divider(),
              _settingRow(
                icon: Icons.text_fields,
                title: strings.textSize,
                child: Slider(
                  min: 0.85,
                  max: 1.5,
                  divisions: 13,
                  value: state.textScale,
                  onChanged: state.setTextScale,
                ),
              ),
              _divider(),
              SwitchListTile(
                secondary: const Icon(Icons.contrast),
                title: Text(strings.highContrast),
                subtitle: Text(strings.highContrastDesc),
                value: state.highContrast,
                onChanged: state.setHighContrast,
              ),
              _divider(),
              SwitchListTile(
                secondary: const Icon(Icons.motion_photos_off),
                title: Text(strings.reduceMotion),
                value: state.reduceMotion,
                onChanged: state.setReduceMotion,
              ),
              _divider(),
              ListTile(
                leading: const Icon(Icons.dashboard_customize_outlined),
                title: Text(strings.homeLayout),
                subtitle: Text(strings.homeLayoutDesc),
                trailing: const Icon(Icons.chevron_right),
                onTap: _homeLayoutDialog,
              ),
              _divider(),
              SwitchListTile(
                secondary: const Icon(Icons.directions_car),
                title: Text(strings.carMode),
                value: state.carMode,
                onChanged: state.setCarMode,
              ),
            ],
          ),
        ),
        _label(context, strings.playback),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _settingRow(
                icon: Icons.volume_up_outlined,
                title: strings.volume,
                child: _VolumeSlider(state: state),
              ),
              _divider(),
              _settingRow(
                icon: Icons.speed,
                title: strings.playbackSpeed,
                child: Row(
                  children: [
                    Expanded(
                      child: Slider(
                        min: 0.5,
                        max: 2.0,
                        divisions: 6,
                        value: state.playbackRate,
                        onChanged: (value) => state.setPlaybackRate(value),
                      ),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text(
                        '${state.playbackRate.toStringAsFixed(2)}x',
                        textAlign: TextAlign.end,
                        style: theme.textTheme.labelLarge,
                      ),
                    ),
                  ],
                ),
              ),
              _divider(),
              _settingRow(
                icon: Icons.high_quality_outlined,
                title: strings.audioQuality,
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: 'low',
                      label: Text(strings.qualityLow),
                    ),
                    ButtonSegment(
                      value: 'high',
                      label: Text(strings.qualityHigh),
                    ),
                  ],
                  selected: {state.streamService.audioQuality},
                  onSelectionChanged: (value) =>
                      state.setAudioQuality(value.first),
                ),
              ),
              _divider(),
              SwitchListTile(
                secondary: Icon(
                  Icons.bedtime_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(strings.fadeOutSleep),
                subtitle: Text(strings.fadeOutSleepDesc),
                value: state.sleepFade,
                onChanged: (value) => state.setSleepFade(value),
              ),
              _divider(),
              SwitchListTile(
                secondary: const Icon(Icons.graphic_eq),
                title: Text(strings.skipSilence),
                subtitle: Text(strings.skipSilenceDesc),
                value: state.skipSilence,
                onChanged: (value) => state.setSkipSilence(value),
              ),
              _divider(),
              SwitchListTile(
                secondary: const Icon(Icons.cached),
                title: Text(strings.cacheOnline),
                subtitle: Text(strings.cacheOnlineDesc),
                value: state.cacheOnlineAudio,
                onChanged: (value) => state.setCacheOnlineAudio(value),
              ),
              _divider(),
              SwitchListTile(
                secondary: const Icon(Icons.graphic_eq),
                title: Text(strings.gaplessPlayback),
                subtitle: Text(strings.gaplessPlaybackDesc),
                value: state.gaplessEnabled,
                onChanged: (value) => state.setGaplessEnabled(value),
              ),
              _settingRow(
                icon: Icons.tune,
                title: strings.pitch,
                child: Row(
                  children: [
                    Expanded(
                      child: Slider(
                        min: 0.5,
                        max: 2,
                        divisions: 6,
                        value: state.pitch,
                        onChanged: state.setPitch,
                      ),
                    ),
                    Text('${state.pitch.toStringAsFixed(2)}x'),
                  ],
                ),
              ),
            ],
          ),
        ),
        _label(context, strings.advancedPlayback),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _settingRow(
                icon: Icons.replay,
                title: strings.resumePosition,
                child: Text(
                  '${state.resumePositions.length} ${strings.tracksCount}',
                ),
              ),
              _divider(),
              _settingRow(
                icon: Icons.fast_forward,
                title: strings.skipIntro,
                child: Row(
                  children: [
                    Expanded(
                      child: Slider(
                        max: 60,
                        divisions: 12,
                        value: state.skipIntroSeconds.toDouble(),
                        onChanged: (v) => state.setSkipIntro(v.toInt()),
                      ),
                    ),
                    Text('${state.skipIntroSeconds}s'),
                  ],
                ),
              ),
              _divider(),
              _settingRow(
                icon: Icons.skip_next,
                title: strings.skipOutro,
                child: Row(
                  children: [
                    Expanded(
                      child: Slider(
                        max: 60,
                        divisions: 12,
                        value: state.skipOutroSeconds.toDouble(),
                        onChanged: (v) => state.setSkipOutro(v.toInt()),
                      ),
                    ),
                    Text('${state.skipOutroSeconds}s'),
                  ],
                ),
              ),
              _divider(),
              _settingRow(
                icon: Icons.storage,
                title: strings.bufferPreset,
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: 0, label: Text(strings.bufferLight)),
                    ButtonSegment(value: 1, label: Text(strings.bufferNormal)),
                    ButtonSegment(value: 2, label: Text(strings.bufferLarge)),
                  ],
                  selected: {state.bufferPreset},
                  onSelectionChanged: (v) => state.setBufferPreset(v.first),
                ),
              ),
              _divider(),
              _settingRow(
                icon: Icons.done_outline,
                title: strings.endAction,
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: 'next', label: Text(strings.endNext)),
                    ButtonSegment(
                      value: 'pause',
                      label: Text(strings.endPause),
                    ),
                    ButtonSegment(
                      value: 'repeat',
                      label: Text(strings.endRepeat),
                    ),
                  ],
                  selected: {state.endAction},
                  onSelectionChanged: (v) => state.setEndAction(v.first),
                ),
              ),
              _divider(),
              SwitchListTile(
                secondary: const Icon(Icons.bedtime),
                title: Text(strings.sleepUntilEnd),
                value: state.sleepUntilEnd,
                onChanged: state.setSleepUntilEnd,
              ),
              _divider(),
              SwitchListTile(
                secondary: const Icon(Icons.visibility_off),
                title: Text(strings.focusMode),
                value: state.focusMode,
                onChanged: state.setFocusMode,
              ),
            ],
          ),
        ),
        if (Platform.isAndroid) ...[
          _label(context, strings.equalizer),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: Icon(
                      Icons.graphic_eq,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: Text(strings.equalizer),
                    subtitle: Text(strings.equalizerDesc),
                    value: state.equalizerEnabled,
                    onChanged: (value) => state.setEqualizerEnabled(value),
                  ),
                  if (state.equalizerEnabled) ...[
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final preset in <String, String>{
                            'flat': strings.eqFlat,
                            'bass': strings.eqBass,
                            'vocal': strings.eqVocal,
                            'rock': strings.eqRock,
                            'jazz': strings.eqJazz,
                          }.entries)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: FilterChip(
                                label: Text(preset.value),
                                selected: state.eqPreset == preset.key,
                                onSelected: (_) =>
                                    state.setEqPreset(preset.key),
                              ),
                            ),
                          for (final custom in state.customEqPresets.keys)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: FilterChip(
                                label: Text(custom),
                                selected: state.eqPreset == 'custom:$custom',
                                onSelected: (_) =>
                                    state.setEqPreset('custom:$custom'),
                                onDeleted: () =>
                                    state.deleteCustomEqPreset(custom),
                              ),
                            ),
                          ActionChip(
                            avatar: const Icon(Icons.save_outlined, size: 18),
                            label: Text(strings.savePreset),
                            onPressed: _saveEqPresetDialog,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    FutureBuilder<AndroidEqualizerParameters>(
                      future: state.equalizerParameters(),
                      builder: (context, snap) {
                        final params = snap.data;
                        if (params == null) {
                          if (snap.hasError) {
                            return Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(strings.equalizerUnavailable),
                            );
                          }
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                        return Column(
                          children: [
                            for (var i = 0; i < params.bands.length; i++)
                              _EqBandRow(
                                band: params.bands[i],
                                minDecibels: params.minDecibels,
                                maxDecibels: params.maxDecibels,
                                gain: i < state.equalizerGains.length
                                    ? state.equalizerGains[i]
                                    : 0,
                                onChanged: (dB) =>
                                    state.setEqualizerBandGain(i, dB),
                              ),
                            const SizedBox(height: 4),
                            const Divider(),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              secondary: Icon(
                                Icons.volume_up,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              title: Text(strings.loudnessEnhancer),
                              value: state.loudnessEnabled,
                              onChanged: (value) =>
                                  state.setLoudnessEnabled(value),
                            ),
                            if (state.loudnessEnabled)
                              Row(
                                children: [
                                  const Icon(Icons.graphic_eq, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Slider(
                                      min: 0,
                                      max: 10,
                                      divisions: 10,
                                      value: state.loudnessGain,
                                      onChanged: state.setLoudnessGain,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 44,
                                    child: Text(
                                      '+${state.loudnessGain.toStringAsFixed(0)}',
                                      textAlign: TextAlign.end,
                                    ),
                                  ),
                                ],
                              ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: state.resetEqualizer,
                                icon: const Icon(Icons.restart_alt),
                                label: Text(strings.reset),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
        _label(context, strings.library),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_mosaic_outlined,
                      size: 22,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        strings.scanDeviceMusic,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _scanSubtitle(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (_scanMessage != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _scanMessage!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: _scanning ? null : _rescan,
                    icon: _scanning
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          )
                        : const Icon(Icons.refresh),
                    label: Text(_scanning ? strings.scanning : strings.scanNow),
                  ),
                ),
              ],
            ),
          ),
        ),
        _label(context, strings.notifications),
        Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            leading: Icon(
              Icons.notifications_outlined,
              size: 22,
              color: theme.colorScheme.primary,
            ),
            title: Text(
              strings.notifications,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(strings.enableNotificationsDesc),
            trailing: OutlinedButton(
              onPressed: _requestNotifications,
              child: Text(strings.allow),
            ),
          ),
        ),
        if (Platform.isAndroid) ...[
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: Icon(
                Icons.battery_saver_outlined,
                color: theme.colorScheme.primary,
              ),
              title: Text(strings.batteryOptimization),
              subtitle: Text(strings.batteryOptimizationDesc),
              trailing: const Icon(Icons.open_in_new),
              onTap: () async {
                try {
                  await const MethodChannel('niusic/battery')
                      .invokeMethod<void>('openSettings');
                } catch (_) {
                  // Settings intent not available on this device.
                }
              },
            ),
          ),
        ],
        _label(context, strings.networkSection),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.cloud_off),
                title: Text(strings.networkInfo),
                subtitle: Text(strings.cacheOnlineDesc),
              ),
              _divider(),
              ListTile(
                leading: const Icon(Icons.lyrics),
                title: Text(strings.cacheLyricsBatch),
                subtitle: Text(strings.cacheLyricsBatchDesc),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final scaffold = ScaffoldMessenger.of(context);
                  scaffold.showSnackBar(
                    SnackBar(content: Text(strings.lyricsCaching)),
                  );
                  final saved = await state.cacheLyricsForLibrary();
                  if (context.mounted) {
                    scaffold.showSnackBar(
                      SnackBar(content: Text(strings.lyricsCachedCount(saved))),
                    );
                  }
                },
              ),
            ],
          ),
        ),
        _label(context, strings.accountSection),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  Icons.music_note,
                  color: theme.colorScheme.primary,
                ),
                title: Text(strings.spotify),
                subtitle: Text(
                  state.spotifyConnected
                      ? (state.spotifyAccountName.isEmpty
                            ? strings.spotifyConnected
                            : strings.connectedAs(state.spotifyAccountName))
                      : strings.spotifyNotConnected,
                ),
                trailing: state.spotifyConnected
                    ? TextButton(
                        onPressed: state.disconnectSpotify,
                        child: Text(strings.spotifyDisconnect),
                      )
                    : FilledButton(
                        onPressed: state.spotifyClientId.isEmpty
                            ? null
                            : _connectSpotify,
                        child: Text(strings.spotifyConnect),
                      ),
              ),
              _divider(),
              ListTile(
                leading: const Icon(Icons.key_outlined),
                title: TextField(
                  controller: _spotifyController,
                  decoration: InputDecoration(
                    labelText: strings.spotifyClientId,
                    hintText: strings.spotifyClientIdHint,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.save_outlined),
                  tooltip: strings.save,
                  onPressed: () =>
                      state.setSpotifyClientId(_spotifyController.text),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (state.spotifyClientId.isEmpty)
                      Text(
                        strings.spotifyNotConfigured,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    else
                      Text(
                        Platform.isAndroid
                            ? strings.spotifyRedirectHintAndroid
                            : strings.spotifyRedirectHint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (state.spotifyConnected) ...[
                _divider(),
                ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: Text(strings.spotifyImportLiked),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _importSpotifyLiked,
                ),
                _divider(),
                ListTile(
                  leading: const Icon(Icons.queue_music),
                  title: Text(strings.spotifyImportPlaylist),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _importSpotifyPlaylist,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  Icons.smart_display_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: Text(strings.google),
                subtitle: Text(
                  state.googleConnected
                      ? (state.googleAccountName.isEmpty
                            ? strings.spotifyConnected
                            : strings.connectedAs(state.googleAccountName))
                      : strings.spotifyNotConnected,
                ),
                trailing: state.googleConnected
                    ? TextButton(
                        onPressed: state.disconnectGoogle,
                        child: Text(strings.spotifyDisconnect),
                      )
                    : FilledButton(
                        onPressed: state.googleClientId.isEmpty
                            ? null
                            : _connectGoogle,
                        child: Text(strings.spotifyConnect),
                      ),
              ),
              _divider(),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: Text(strings.googleConfig),
                subtitle: Text(
                  state.googleClientId.isEmpty
                      ? strings.googleNotConfigured
                      : strings.googleRedirectHint,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _googleConfigDialog,
              ),
              if (state.googleConnected) ...[
                _divider(),
                ListTile(
                  leading: const Icon(Icons.queue_music),
                  title: Text(strings.googleImportPlaylist),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _importGooglePlaylist,
                ),
              ],
            ],
          ),
        ),
        _label(context, strings.storage),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              FutureBuilder<int>(
                future: state.totalDownloadBytesCached(),
                builder: (context, snap) {
                  final mb = (snap.data ?? 0) / (1024 * 1024);
                  return ListTile(
                    leading: Icon(
                      Icons.download,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      '${strings.downloadsSize}: ${mb.toStringAsFixed(1)} MB',
                    ),
                  );
                },
              ),
              _divider(),
              FutureBuilder<int>(
                future: state.storageBytesCached(),
                builder: (context, snap) {
                  final mb = (snap.data ?? 0) / (1024 * 1024);
                  return ListTile(
                    leading: Icon(
                      Icons.sd_storage_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      '${strings.cacheSize}: ${mb.toStringAsFixed(1)} MB',
                    ),
                  );
                },
              ),
              if (state.isDownloading) ...[
                _divider(),
                ListTile(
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
                  title: Text(state.downloadingTitle ?? ''),
                  subtitle: state.downloadTotal > 0
                      ? Text(
                          '${(state.downloadReceived / 1048576).toStringAsFixed(1)}'
                          ' / ${(state.downloadTotal / 1048576).toStringAsFixed(1)} MB',
                        )
                      : null,
                ),
              ],
              _divider(),
              ListTile(
                leading: Icon(
                  Icons.straighten,
                  color: theme.colorScheme.primary,
                ),
                title: Text(strings.storageLimit),
                subtitle: Text(strings.storageLimitDesc),
                trailing: Text(
                  state.storageCapMb == 0
                      ? strings.unlimited
                      : '${state.storageCapMb} MB',
                ),
                onTap: _storageLimitDialog,
              ),
              _divider(),
              SwitchListTile(
                secondary: Icon(
                  Icons.favorite_outline,
                  color: theme.colorScheme.primary,
                ),
                title: Text(strings.autoDownloadFavorites),
                subtitle: Text(strings.autoDownloadFavoritesDesc),
                value: state.autoDownloadFavorites,
                onChanged: (value) => state.setAutoDownloadFavorites(value),
              ),
              _divider(),
              ListTile(
                leading: Icon(
                  Icons.ios_share,
                  color: theme.colorScheme.primary,
                ),
                title: Text(strings.exportDownloads),
                onTap: () async {
                  String? directory;
                  if (!Platform.isAndroid) {
                    directory = await FilePicker.getDirectoryPath();
                    if (directory == null) return;
                  }
                  final count = await state.exportDownloads(
                    directory: directory,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(strings.exportedCount(count))),
                    );
                  }
                },
              ),
              _divider(),
              ListTile(
                leading: Icon(
                  Icons.delete_sweep_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: Text(strings.clearCache),
                onTap: () => state.clearWaveformCache(),
              ),
              _divider(),
              ListTile(
                leading: Icon(
                  Icons.backup_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: Text(strings.exportBackup),
                onTap: () async {
                  await BackupService().exportJson(
                    library: state.library,
                    playlists: state.playlists,
                    metaTitle: state.metaTitle,
                    metaArtist: state.metaArtist,
                    extras: state.backupExtras(),
                  );
                },
              ),
              _divider(),
              ListTile(
                leading: Icon(
                  Icons.restore_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: Text(strings.importBackup),
                onTap: () async {
                  try {
                    final backup = await BackupService().importJson();
                    if (backup == null) return;
                    final added = await state.importBackup(
                      backup.tracks,
                      backup.playlists,
                    );
                    await state.applyBackupExtras(backup.extras);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(strings.restoreDone(added))),
                      );
                    }
                  } catch (_) {
                    // Wrong file, corrupt JSON, or unreadable path.
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(strings.backupImportFailed)),
                      );
                    }
                  }
                },
              ),
              _divider(),
              ListTile(
                leading: Icon(
                  Icons.bar_chart,
                  color: theme.colorScheme.primary,
                ),
                title: Text(strings.statsTitle),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (context) =>
                          StatsScreen(state: state, strings: strings),
                    ),
                  );
                },
              ),
              _divider(),
              ListTile(
                leading: Icon(
                  Icons.delete_sweep_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: Text(strings.clearDownloads),
                onTap: () => _confirmAndRun(
                  context,
                  title: strings.clearDownloads,
                  icon: Icons.delete_sweep_outlined,
                  action: state.clearDownloads,
                ),
              ),
              _divider(),
              ListTile(
                leading: Icon(
                  Icons.delete_forever_outlined,
                  color: theme.colorScheme.error,
                ),
                title: Text(
                  strings.clearData,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                onTap: () => _confirmAndRun(
                  context,
                  title: strings.clearData,
                  icon: Icons.delete_forever_outlined,
                  action: state.clearAll,
                ),
              ),
            ],
          ),
        ),
        _label(context, strings.about),
        Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: Icon(Icons.info_outline, color: theme.colorScheme.primary),
            title: Text(strings.version),
            trailing: Text(
              '${SettingsScreen.version} (${SettingsScreen.buildNumber})',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmAndRun(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Future<void> Function() action,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          icon: Icon(icon, color: Theme.of(context).colorScheme.error),
          title: Text(title),
          content: Text(strings.clearDataConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(strings.delete),
            ),
          ],
        );
      },
    );
    if (ok == true) {
      await action();
    }
  }
}

/// Volume slider that keeps its own drag value. Dragging applies the volume
/// to the player without rebuilding the whole app.
class _VolumeSlider extends StatefulWidget {
  const _VolumeSlider({required this.state});

  final AppState state;

  @override
  State<_VolumeSlider> createState() => _VolumeSliderState();
}

class _VolumeSliderState extends State<_VolumeSlider> {
  late double _value = widget.state.volume;

  @override
  void didUpdateWidget(_VolumeSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The parent rebuilds only for changes that were not initiated by this
    // slider (keyboard shortcuts, restored settings), so adopt the new value.
    _value = widget.state.volume;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Slider(
            value: _value,
            onChanged: (value) {
              setState(() => _value = value);
              widget.state.setVolume(value, notify: false);
            },
            onChangeEnd: (value) {
              setState(() => _value = value);
              widget.state.setVolume(value);
            },
          ),
        ),
        SizedBox(
          width: 48,
          child: Text(
            '${(_value * 100).round()}%',
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
      ],
    );
  }
}

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: selected
                ? Border.all(
                    color: Theme.of(context).colorScheme.onSurface,
                    width: 3,
                  )
                : Border.all(color: Colors.black12, width: 1),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.5),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ]
                : const [],
          ),
          child: selected
              ? const Icon(Icons.check, color: Colors.white, size: 22)
              : null,
        ),
      ),
    );
  }
}
