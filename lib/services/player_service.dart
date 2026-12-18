import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

import '../models/playlist.dart';
import '../models/radio_station.dart';
import '../models/smart_rule.dart';
import '../models/track.dart';
import '../models/video_result.dart';
import 'async_pool.dart';
import 'audio_handler.dart';
import 'chart_service.dart';
import 'download_service.dart';
import 'library_import.dart';
import 'library_merge.dart';
import 'library_sort.dart';
import 'oauth.dart';
import 'oauth_flow.dart';
import 'secure_token_store.dart';
import 'spotify_service.dart';
import 'youtube_account_service.dart';
import 'lyrics_service.dart';
import 'playback_queue.dart';
import 'save_coalescer.dart';
import 'sleep_timer.dart';
import 'smart_playlist.dart';
import 'radio_service.dart';
import 'scanner_service.dart';
import 'stream_service.dart';
import 'suggestions_service.dart';

enum NiRepeatMode { off, all, one }

class QueuePreset {
  const QueuePreset({required this.name, required this.ids});

  final String name;
  final List<String> ids;

  Map<String, dynamic> toJson() => <String, dynamic>{'name': name, 'ids': ids};

  factory QueuePreset.fromJson(Map<String, dynamic> json) {
    return QueuePreset(
      name: json['name'] as String? ?? 'Preset',
      ids:
          (json['ids'] as List<dynamic>?)?.whereType<String>().toList() ??
          <String>[],
    );
  }
}

enum ThemeChoice { system, light, dark }

const String _keyLibrary = 'library_v1';
const String _keyPlaylists = 'playlists_v1';
const String _keyHistory = 'history_v1';
const String _keyLanguage = 'language';
const String _keyTheme = 'theme';
const String _keyVolume = 'volume';
const String _keyQuality = 'audio_quality';
const String _keyRate = 'playback_rate';
const String _keyAccent = 'accent';
const String _keyLibraryV2 = 'library_v2';
const String _keyHistoryV2 = 'history_v2';
const String _keyScanAsked = 'scan_permission_asked';
const String _keyPlayCounts = 'play_counts_v1';
const String _keySleepFade = 'sleep_fade_enabled';
const String _keyMetaOverrides = 'meta_overrides_v1';
const String _keyStats = 'stats_v1';
const String _keySkipSilence = 'skip_silence_enabled';
const String _keyPitch = 'pitch';
const String _keyCacheOnline = 'cache_online_audio';
const String _keyFavoriteStations = 'favorite_stations_v1';
const String _keyImmersive = 'immersive_player';
const String _keyLibraryGrid = 'library_grid';
const String _keyResumePositions = 'resume_positions_v1';
const String _keySkipIntro = 'skip_intro_seconds';
const String _keySkipOutro = 'skip_outro_seconds';
const String _keyReplayGain = 'replay_gain_v1';
const String _keyBufferPreset = 'buffer_preset';
const String _keyFocusMode = 'focus_mode';
const String _keyEndAction = 'end_action';
const String _keyAbLoop = 'ab_loop_v1';
const String _keyEqPreset = 'eq_preset';
const String _keyCustomEqPresets = 'eq_custom_presets_v1';
const String _keyGapless = 'gapless_enabled';
const String _keyTrackStats = 'track_stats_v1';
const String _keyLastPlayed = 'last_played_v1';
const String _keySearchHistory = 'search_history_v1';
const String _keyStorageCap = 'storage_cap_mb';
const String _keySpotifyClientId = 'spotify_client_id';
const String _spotifyTokenKey = 'niusic_spotify_token';
const String _keyGoogleClientId = 'google_client_id';
const String _keySpotifyAccountName = 'spotify_account_name';
const String _keyGoogleAccountName = 'google_account_name';
const String _googleTokenKey = 'niusic_google_token';
const String _googleSecretKey = 'niusic_google_client_secret';
const String _keyHighContrast = 'high_contrast';
const String _keyHiddenHome = 'home_hidden_sections';
const String _keyHomeOrder = 'home_section_order';
const String _keySleepDeadline = 'sleep_deadline_ms';
const String _keyAutoDownloadFav = 'auto_download_favorites';
const String _keyThemeFromArt = 'theme_from_art';
const String _keySleepUntilEnd = 'sleep_until_end';
const String _keyQueuePresets = 'queue_presets_v1';
const String _keyTextScale = 'text_scale';
const String _keyReduceMotion = 'reduce_motion';
const String _keyOnboardingDone = 'onboarding_done_v1';
const String _keyMoods = 'track_moods_v1';
const String _keyLyricsCache = 'lyrics_cache_v1';
const String _keyCarMode = 'car_mode';
const String _keyShuffle = 'shuffle_enabled';
const String _keyLibrarySort = 'library_sort';
const String _keyEqEnabled = 'equalizer_enabled';
const String _keyEqGains = 'equalizer_gains';
const String _keyLoudnessEnabled = 'loudness_enhancer_enabled';
const String _keyLoudnessGain = 'loudness_enhancer_gain';
const int _maxHistory = 100;

class AppState extends ChangeNotifier {
  AppState({StreamService? stream, DownloadService? downloads})
    : streamService = stream ?? StreamService(),
      downloadService = downloads ?? DownloadService(),
      lyricsService = LyricsService(),
      chartService = ChartService(),
      suggestionsService = SuggestionsService() {
    _playerStateSub = player.playerStateStream.listen((s) {
      final completed = s.processingState == ProcessingState.completed;
      if (completed) {
        if (sleepUntilEnd) {
          sleepUntilEnd = false;
          unawaited(player.pause());
          unawaited(
            _getPrefs().then(
              (prefs) => prefs.setBool(_keySleepUntilEnd, false),
            ),
          );
          notifyListeners();
          return;
        }
        if (_gaplessActive) {
          // With a concatenated source just_audio only emits completed after
          // the final item. Auto-advance between items already happened via
          // currentIndexStream, so only end actions remain here.
          unawaited(_advance.run(_handleGaplessCompleted));
          return;
        }
        unawaited(_advance.run(() => next(auto: true)));
        return;
      }
      final buffering =
          s.processingState == ProcessingState.loading ||
          s.processingState == ProcessingState.buffering;
      if (buffering != isBuffering) {
        isBuffering = buffering;
        notifyListeners();
      }
      final playing = s.playing;
      if (playing != isPlaying) {
        isPlaying = playing;
        notifyListeners();
      }
    });
    _positionSub = player.positionStream.listen((d) {
      final nextSecond = d.inSeconds;
      if (abLoopActive &&
          abLoopB != null &&
          !_abSeeking &&
          d.inSeconds >= abLoopB!) {
        // One seek at a time. Ticks keep arriving while the seek is pending.
        _abSeeking = true;
        unawaited(
          player
              .seek(Duration(seconds: abLoopA!))
              .whenComplete(() => _abSeeking = false),
        );
      }
      if (isPlaying &&
          skipOutroSeconds > 0 &&
          duration > Duration.zero &&
          !(current?.videoId?.startsWith('radio:') ?? false) &&
          duration - d <= Duration(seconds: skipOutroSeconds)) {
        // The position stream fires several times inside the outro window.
        // The guard keeps it to a single advance.
        unawaited(_advance.run(() => next(auto: true)));
      }
      final changed =
          nextSecond != position.inSeconds || duration == Duration.zero;
      position = d;
      positionNotifier.value = d;
      _syncNotification();
      if (changed) {
        _recordListenSecond();
      }
    });
    _durationSub = player.durationStream.listen((d) {
      final newDuration = d ?? Duration.zero;
      if (newDuration != duration) {
        duration = newDuration;
        notifyListeners();
      }
    });
    _errorSub = player.errorStream.listen((e) {
      debugPrint('playback error: ${e.message}');
      lastError = 'playback_failed';
      notifyListeners();
      final track = current;
      final videoId = track?.videoId;
      if (track == null ||
          videoId == null ||
          videoId.startsWith('radio:') ||
          track.isDownloaded) {
        return;
      }
      // A Googlevideo URL can expire during a long session. Retry once with
      // a freshly resolved URL before asking the user.
      if (_lastAutoRetry != track.id) {
        _lastAutoRetry = track.id;
        streamService.invalidateUrl(videoId);
        unawaited(retryPlayback());
      }
    });
    _icySub = player.icyMetadataStream.listen((metadata) {
      final title = metadata?.info?.title;
      if (title != null && title != icyTitle) {
        icyTitle = title;
        notifyListeners();
      }
    });
    _currentIndexSub = player.currentIndexStream.listen((index) {
      if (!_gaplessActive || index == null || index >= queue.length) {
        return;
      }
      if (index == queueIndex) {
        return;
      }
      // just_audio advanced to the next source on its own. Mirror that into
      // the app queue so history, play counts and the notification stay in
      // sync without reloading the source.
      queueIndex = index;
      final track = queue[index];
      historyIds.remove(track.id);
      historyIds.insert(0, track.id);
      _recordPlay(track);
      unawaited(_saveHistory());
      unawaited(_applyStartOptions(track));
      notifyListeners();
    });
  }

  final AndroidEqualizer equalizer = AndroidEqualizer();
  final AndroidLoudnessEnhancer loudnessEnhancer = AndroidLoudnessEnhancer();
  late final AudioPlayer player = AudioPlayer(
    audioPipeline: AudioPipeline(
      androidAudioEffects: [loudnessEnhancer, equalizer],
    ),
    audioLoadConfiguration: AudioLoadConfiguration(
      androidLoadControl: _loadControlFor(initialBufferPreset),
    ),
  );

  /// Set by main() before construction so the buffering preset is applied.
  static int initialBufferPreset = 1;

  static AndroidLoadControl _loadControlFor(int preset) {
    switch (preset) {
      case 0:
        return const AndroidLoadControl(
          minBufferDuration: Duration(seconds: 15),
          maxBufferDuration: Duration(seconds: 30),
          bufferForPlaybackDuration: Duration(milliseconds: 1000),
        );
      case 2:
        return const AndroidLoadControl(
          minBufferDuration: Duration(seconds: 120),
          maxBufferDuration: Duration(seconds: 300),
          bufferForPlaybackDuration: Duration(milliseconds: 5000),
        );
      default:
        return const AndroidLoadControl();
    }
  }

  final StreamService streamService;
  final DownloadService downloadService;
  final LyricsService lyricsService;
  final ChartService chartService;
  final RadioService radioService = RadioService();
  final SuggestionsService suggestionsService;
  final SpotifyService spotifyService = SpotifyService();
  final YoutubeAccountService youtubeAccountService = YoutubeAccountService();
  final SecureTokenStore _secureStore = SecureTokenStore();
  final ScannerService scannerService = ScannerService();

  /// Handler that mirrors playback into the OS media notification.
  /// Assigned by main() after AudioService.init; null on unsupported platforms.
  NiusicAudioHandler? audioHandler;

  static const MethodChannel _widgetChannel = MethodChannel('niusic/widget');
  String? _widgetTitle;
  String? _widgetArtist;
  String? _widgetPlaying;
  String? _widgetAlbum;
  final List<Track> library = <Track>[];
  final List<Playlist> playlists = <Playlist>[];
  final List<String> historyIds = <String>[];
  List<Track> queue = <Track>[];
  // Incremented whenever the queue content changes; lets _syncNotification
  // skip rebuilding the media notification items every second.
  int queueVersion = 0;
  int queueIndex = -1;
  bool shuffle = false;
  NiRepeatMode repeat = NiRepeatMode.off;
  double volume = 1;
  String language = 'en';
  ThemeChoice theme = ThemeChoice.system;
  bool isPlaying = false;
  bool isBuffering = false;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;

  /// Position ticks go through this notifier so a once-per-second update does
  /// not rebuild the whole app. Only the mini player and Now Playing listen.
  final ValueNotifier<Duration> positionNotifier = ValueNotifier<Duration>(
    Duration.zero,
  );

  /// Bumped for changes that actually affect the page tree.
  final ValueNotifier<int> uiEpoch = ValueNotifier<int>(0);
  void rebuildUi() => uiEpoch.value++;
  String? lastError;
  double playbackRate = 1;
  String accent = 'indigo';
  Timer? _sleepTimer;
  Timer? _fadeTimer;
  int? sleepMinutes;
  DateTime? sleepDeadline;
  bool sleepFade = true;
  bool skipSilence = false;
  double pitch = 1.0;
  bool cacheOnlineAudio = false;
  bool immersivePlayer = false;
  bool libraryGrid = false;
  final Map<String, int> resumePositions = <String, int>{};
  final Map<String, double> replayGains = <String, double>{};
  int skipIntroSeconds = 0;
  int skipOutroSeconds = 0;
  int bufferPreset = 1;
  bool focusMode = false;
  String endAction = 'next';
  String? abLoopTrackId;
  int? abLoopA;
  int? abLoopB;
  String eqPreset = 'flat';
  final Map<String, List<double>> customEqPresets = <String, List<double>>{};
  bool themeFromArt = false;
  bool sleepUntilEnd = false;
  final List<QueuePreset> queuePresets = <QueuePreset>[];
  double textScale = 1;
  bool reduceMotion = false;
  bool highContrast = false;

  /// Home sections the user hid. Keys are stable across languages.
  final Set<String> hiddenHomeSections = <String>{};

  /// Every section that can be shown or hidden on Home.
  static const List<String> homeSections = <String>[
    'dailyMix',
    'continueListening',
    'recentlyAdded',
    'chart',
    'mostPlayed',
    'recent',
    'downloads',
  ];

  /// Display order of the Home sections.
  List<String> homeSectionOrder = List<String>.of(homeSections);

  bool homeSectionVisible(String key) => !hiddenHomeSections.contains(key);

  /// Reorders the Home sections. Unknown keys are dropped and missing ones
  /// are appended, so an upgrade never hides a new section.
  Future<void> setHomeSectionOrder(List<String> order) async {
    final seen = <String>{};
    final cleaned = <String>[
      for (final key in order)
        if (homeSections.contains(key) && seen.add(key)) key,
      for (final key in homeSections)
        if (seen.add(key)) key,
    ];
    homeSectionOrder = cleaned;
    final prefs = await _getPrefs();
    await prefs.setString(_keyHomeOrder, jsonEncode(cleaned));
    notifyListeners();
  }

  Future<void> setHomeSectionVisible(String key, bool visible) async {
    if (visible) {
      hiddenHomeSections.remove(key);
    } else {
      hiddenHomeSections.add(key);
    }
    final prefs = await _getPrefs();
    await prefs.setString(
      _keyHiddenHome,
      jsonEncode(hiddenHomeSections.toList()),
    );
    notifyListeners();
  }

  Future<void> setHighContrast(bool value) async {
    highContrast = value;
    final prefs = await _getPrefs();
    await prefs.setBool(_keyHighContrast, value);
    notifyListeners();
  }

  // Gapless uses ConcatenatingAudioSource and changes auto-advance semantics.
  // It is opt-in until it can be verified on a real device.
  bool gaplessEnabled = false;
  bool _gaplessActive = false;
  List<String> _gaplessSignature = const <String>[];
  final PlayRequest _playRequest = PlayRequest();
  final AdvanceGuard _advance = AdvanceGuard();
  // Tracks already played in the current shuffle cycle.
  final Set<String> _shufflePlayed = <String>{};
  Future<void> _playChain = Future<void>.value();
  final SaveCoalescer _saves = SaveCoalescer();
  bool onboardingDone = false;
  bool carMode = false;
  final Map<String, String> trackMoods = <String, String>{};
  final Map<String, Map<String, dynamic>> lyricsCache =
      <String, Map<String, dynamic>>{};
  final Map<int, Uint8List?> albumArtCache = <int, Uint8List?>{};
  String? icyTitle;
  final List<Track> favoriteStations = <Track>[];
  LibrarySort librarySort = LibrarySort.name;
  final Map<String, String> metaTitle = <String, String>{};
  final Map<String, String> metaArtist = <String, String>{};
  final Map<String, String> metaAlbum = <String, String>{};
  final Map<String, int> listenSecondsByDay = <String, int>{};
  final Map<String, int> playCounts = <String, int>{};
  final Map<String, int> trackListenSeconds = <String, int>{};
  final Map<String, int> lastPlayedAt = <String, int>{};
  final List<String> searchHistory = <String>[];
  bool equalizerEnabled = false;
  List<double> equalizerGains = <double>[];
  bool loudnessEnabled = false;
  double loudnessGain = 0;

  /// Scanner state for the UI.
  bool scanGranted = false;
  bool scanBusy = false;
  int lastScanAdded = 0;
  int lastScanTotal = 0;
  DateTime? lastScanAt;

  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<PlayerException>? _errorSub;
  StreamSubscription<IcyMetadata?>? _icySub;
  StreamSubscription<int?>? _currentIndexSub;
  StreamSubscription<void>? _noisySub;
  StreamSubscription<void>? _scanSub;
  Timer? _scanDebounce;

  Timer? _equalizerTimer;
  bool _equalizerApplied = false;
  bool _sourceLoaded = false;
  bool _abSeeking = false;
  // Track id that already used its one automatic stream retry.
  String? _lastAutoRetry;
  SharedPreferences? _prefs;
  Timer? _volumeTimer;
  final Random _random = Random();

  final Map<String, int> _libraryIndex = <String, int>{};
  final Map<String, String> _lowerTitles = <String, String>{};

  @override
  void notifyListeners() {
    _syncNotification();
    unawaited(_persistWidget());
    unawaited(_persistPlaylistWidget());
    super.notifyListeners();
    // Position ticks bypass this method. Every other change refreshes pages.
    uiEpoch.value++;
  }

  String? _widgetPlaylistNames;

  Future<void> _persistPlaylistWidget() async {
    final names = playlists
        .where((playlist) => playlist.id != 'favorites')
        .take(4)
        .map((playlist) => playlist.name)
        .toList();
    final key = names.join('|');
    if (key == _widgetPlaylistNames) return;
    _widgetPlaylistNames = key;
    final prefs = await _getPrefs();
    for (var i = 0; i < 4; i++) {
      await prefs.setString(
        'widget_playlist_${i + 1}',
        i < names.length ? names[i] : 'Niusic',
      );
    }
    try {
      await _widgetChannel.invokeMethod<void>('update');
    } catch (_) {
      // Widget channel is Android only.
    }
  }

  Future<void> _persistWidget() async {
    final cur = current;
    final title = cur?.title;
    final artist = cur?.subtitle;
    final playing = isPlaying.toString();
    final albumId = cur?.albumId?.toString();
    if (title == _widgetTitle &&
        artist == _widgetArtist &&
        playing == _widgetPlaying &&
        albumId == _widgetAlbum) {
      return;
    }
    try {
      final prefs = await _getPrefs();
      await prefs.setString('widget_title', title ?? 'Niusic');
      await prefs.setString('widget_artist', artist ?? 'Tap to open');
      await prefs.setString('widget_playing', playing);
      await prefs.setString('widget_album', albumId ?? '');
      _widgetTitle = title;
      _widgetArtist = artist;
      _widgetPlaying = playing;
      _widgetAlbum = albumId;
      await _widgetChannel.invokeMethod<void>('update');
    } catch (_) {
      // Widget channel is only available on Android.
    }
  }

  final List<MediaItem> _cachedItems = <MediaItem>[];
  int _cachedQueueVersion = -1;
  String _lastSyncKey = '';

  /// Re-publishes playback state after Android recreates the media service.
  /// Called when the app resumes so the notification matches the player again.
  void resyncMediaSession() {
    _lastSyncKey = '';
    audioHandler?.resync();
    _syncNotification();
  }

  void _syncNotification() {
    final handler = audioHandler;
    if (handler == null) {
      return;
    }
    final cur = current;
    if (cur == null) {
      return;
    }
    if (queueVersion != _cachedQueueVersion || _cachedItems.isEmpty) {
      _cachedItems
        ..clear()
        ..addAll(queue.map(_toMediaItem));
      _cachedQueueVersion = queueVersion;
    }
    final syncKey =
        '${cur.id}|$queueIndex|${isPlaying ? 1 : 0}|${position.inSeconds}';
    if (syncKey == _lastSyncKey) {
      return;
    }
    _lastSyncKey = syncKey;
    handler.sync(
      playing: isPlaying,
      position: position,
      duration: duration,
      title: cur.title,
      artist: cur.subtitle,
      id: cur.id,
      queueIndex: queueIndex,
      items: _cachedItems,
    );
  }

  MediaItem _toMediaItem(Track track) {
    return MediaItem(
      id: track.id,
      title: track.title,
      artist: track.subtitle,
      duration: track.durationSeconds != null && track.durationSeconds! > 0
          ? Duration(seconds: track.durationSeconds!)
          : null,
      artUri: () {
        final thumb = track.thumbnailUrl;
        if (thumb != null && Uri.tryParse(thumb)?.scheme == 'https') {
          return Uri.tryParse(thumb);
        }
        final art = track.albumArtUri;
        if (art != null && Uri.tryParse(art)?.scheme == 'content') {
          return Uri.tryParse(art);
        }
        // Local files: hand the MediaStore artwork URI straight to the
        // notification. audio_service passes content:// URIs to Android
        // without fetching them in Dart.
        final albumId = track.albumId;
        if (albumId != null && albumId > 0) {
          return Uri.parse('content://media/external/audio/albumart/$albumId');
        }
        return null;
      }(),
    );
  }

  Track? get current {
    if (queueIndex < 0 || queueIndex >= queue.length) {
      return null;
    }
    return queue[queueIndex];
  }

  int queueIndexOf(Track track) => queue.indexWhere((t) => t.id == track.id);

  /// Tracks of a playlist. Smart playlists are evaluated from their rules
  /// against the current library, so their content is always fresh.
  List<Track> tracksOfPlaylist(Playlist playlist) {
    if (playlist.isSmart) {
      return evaluateSmartPlaylist(
        rules: playlist.rules!,
        library: library,
        isFavorite: isFavoriteId,
      );
    }
    final byId = <String, Track>{for (final t in library) t.id: t};
    return playlist.trackIds.map((id) => byId[id]).whereType<Track>().toList();
  }

  /// Matches title, artist, album, and genre, so typing an artist or album
  /// name finds its songs too.
  List<Track> searchLibrary(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      return library;
    }
    return library.where((t) {
      return (_lowerTitles[t.id] ?? '').contains(needle) ||
          (t.author ?? '').toLowerCase().contains(needle) ||
          (t.album ?? '').toLowerCase().contains(needle) ||
          (t.genre ?? '').toLowerCase().contains(needle);
    }).toList();
  }

  Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<void> load() async {
    // load() must be idempotent: reloading (for example in tests or after a
    // settings change) must not duplicate stored tracks or playlists.
    library.clear();
    playlists.clear();
    historyIds.clear();
    _libraryIndex.clear();
    _lowerTitles.clear();
    _cachedItems.clear();
    _lastSyncKey = '';
    final prefs = await _getPrefs();
    final libRaw =
        prefs.getString(_keyLibraryV2) ?? prefs.getString(_keyLibrary);
    if (libRaw != null) {
      final decoded = jsonDecode(libRaw) as List<dynamic>;
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          library.add(Track.fromJson(item));
        }
      }
      _rebuildIndexes();
    }
    final plRaw = prefs.getString(_keyPlaylists);
    if (plRaw != null) {
      final decoded = jsonDecode(plRaw) as List<dynamic>;
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          playlists.add(Playlist.fromJson(item));
        }
      }
    }
    final histRaw =
        prefs.getString(_keyHistoryV2) ?? prefs.getString(_keyHistory);
    if (histRaw != null) {
      final decoded = jsonDecode(histRaw) as List<dynamic>;
      for (final item in decoded) {
        if (item is String) {
          historyIds.add(
            item.startsWith('local:') || item.startsWith('yt:')
                ? item
                : 'local:$item',
          );
        }
      }
    }
    language = prefs.getString(_keyLanguage) ?? 'en';
    theme =
        ThemeChoice.values.asNameMap()[prefs.getString(_keyTheme)] ??
        ThemeChoice.dark;
    volume = prefs.getDouble(_keyVolume) ?? 1;
    streamService.audioQuality = prefs.getString(_keyQuality) ?? 'high';
    playbackRate = prefs.getDouble(_keyRate) ?? 1;
    accent = prefs.getString(_keyAccent) ?? 'indigo';
    sleepFade = prefs.getBool(_keySleepFade) ?? true;
    skipSilence = prefs.getBool(_keySkipSilence) ?? false;
    pitch = prefs.getDouble(_keyPitch) ?? 1;
    cacheOnlineAudio = prefs.getBool(_keyCacheOnline) ?? true;
    storageCapMb = prefs.getInt(_keyStorageCap) ?? 0;
    spotifyClientId = prefs.getString(_keySpotifyClientId) ?? '';
    googleClientId = prefs.getString(_keyGoogleClientId) ?? '';
    spotifyAccountName = prefs.getString(_keySpotifyAccountName) ?? '';
    googleAccountName = prefs.getString(_keyGoogleAccountName) ?? '';
    autoDownloadFavorites = prefs.getBool(_keyAutoDownloadFav) ?? false;
    immersivePlayer = prefs.getBool(_keyImmersive) ?? false;
    libraryGrid = prefs.getBool(_keyLibraryGrid) ?? false;
    skipIntroSeconds = prefs.getInt(_keySkipIntro) ?? 0;
    skipOutroSeconds = prefs.getInt(_keySkipOutro) ?? 0;
    bufferPreset = prefs.getInt(_keyBufferPreset) ?? 1;
    focusMode = prefs.getBool(_keyFocusMode) ?? false;
    endAction = prefs.getString(_keyEndAction) ?? 'next';
    eqPreset = prefs.getString(_keyEqPreset) ?? 'flat';
    final customEqRaw = prefs.getString(_keyCustomEqPresets);
    if (customEqRaw != null) {
      try {
        final decoded = jsonDecode(customEqRaw) as Map<String, dynamic>;
        customEqPresets
          ..clear()
          ..addAll(
            decoded.map(
              (key, value) => MapEntry(
                key,
                (value as List).map((v) => (v as num).toDouble()).toList(),
              ),
            ),
          );
      } catch (_) {
        customEqPresets.clear();
      }
    }
    gaplessEnabled = prefs.getBool(_keyGapless) ?? false;
    themeFromArt = prefs.getBool(_keyThemeFromArt) ?? false;
    sleepUntilEnd = prefs.getBool(_keySleepUntilEnd) ?? false;
    textScale = prefs.getDouble(_keyTextScale) ?? 1;
    reduceMotion = prefs.getBool(_keyReduceMotion) ?? false;
    highContrast = prefs.getBool(_keyHighContrast) ?? false;
    final hiddenHomeRaw = prefs.getString(_keyHiddenHome);
    if (hiddenHomeRaw != null) {
      try {
        hiddenHomeSections
          ..clear()
          ..addAll((jsonDecode(hiddenHomeRaw) as List).whereType<String>());
      } catch (_) {
        hiddenHomeSections.clear();
      }
    }
    final savedSleep = prefs.getInt(_keySleepDeadline);
    if (savedSleep != null) {
      final deadline = DateTime.fromMillisecondsSinceEpoch(savedSleep);
      if (deadline.isAfter(DateTime.now())) {
        // Restore a sleep timer that was running before the app restarted.
        sleepDeadline = deadline;
        sleepMinutes = remainingSleepMinutes(deadline, DateTime.now());
        _armSleepTimers();
      } else {
        await prefs.remove(_keySleepDeadline);
      }
    }
    final homeOrderRaw = prefs.getString(_keyHomeOrder);
    if (homeOrderRaw != null) {
      try {
        final decoded = (jsonDecode(homeOrderRaw) as List)
            .whereType<String>()
            .toList();
        homeSectionOrder = <String>[
          ...decoded.where(homeSections.contains),
          ...homeSections.where((key) => !decoded.contains(key)),
        ];
      } catch (_) {
        homeSectionOrder = List<String>.of(homeSections);
      }
    }
    onboardingDone = prefs.getBool(_keyOnboardingDone) ?? false;
    carMode = prefs.getBool(_keyCarMode) ?? false;
    shuffle = prefs.getBool(_keyShuffle) ?? false;
    final moodsRaw = prefs.getString(_keyMoods);
    if (moodsRaw != null) {
      try {
        final decoded = jsonDecode(moodsRaw) as Map<String, dynamic>;
        trackMoods
          ..clear()
          ..addAll(decoded.map((k, v) => MapEntry(k, v as String)));
      } catch (_) {
        trackMoods.clear();
      }
    }
    final lyricsRaw = prefs.getString(_keyLyricsCache);
    if (lyricsRaw != null) {
      try {
        final decoded = jsonDecode(lyricsRaw) as Map<String, dynamic>;
        lyricsCache
          ..clear()
          ..addAll(
            decoded.map((k, v) => MapEntry(k, v as Map<String, dynamic>)),
          );
      } catch (_) {
        lyricsCache.clear();
      }
    }
    final presetsRaw = prefs.getString(_keyQueuePresets);
    if (presetsRaw != null) {
      try {
        final decoded = jsonDecode(presetsRaw) as List<dynamic>;
        queuePresets
          ..clear()
          ..addAll(
            decoded.whereType<Map<String, dynamic>>().map(QueuePreset.fromJson),
          );
      } catch (_) {
        queuePresets.clear();
      }
    }
    final resumeRaw = prefs.getString(_keyResumePositions);
    if (resumeRaw != null) {
      try {
        final decoded = jsonDecode(resumeRaw) as Map<String, dynamic>;
        resumePositions
          ..clear()
          ..addAll(decoded.map((k, v) => MapEntry(k, (v as num).toInt())));
      } catch (_) {
        resumePositions.clear();
      }
    }
    final gainRaw = prefs.getString(_keyReplayGain);
    if (gainRaw != null) {
      try {
        final decoded = jsonDecode(gainRaw) as Map<String, dynamic>;
        replayGains
          ..clear()
          ..addAll(decoded.map((k, v) => MapEntry(k, (v as num).toDouble())));
      } catch (_) {
        replayGains.clear();
      }
    }
    final loopRaw = prefs.getString(_keyAbLoop);
    if (loopRaw != null) {
      try {
        final decoded = jsonDecode(loopRaw) as Map<String, dynamic>;
        abLoopTrackId = decoded['id'] as String?;
        abLoopA = decoded['a'] as int?;
        abLoopB = decoded['b'] as int?;
      } catch (_) {
        abLoopTrackId = null;
        abLoopA = null;
        abLoopB = null;
      }
    }
    final stationsRaw = prefs.getString(_keyFavoriteStations);
    if (stationsRaw != null) {
      try {
        final decoded = jsonDecode(stationsRaw) as List<dynamic>;
        favoriteStations
          ..clear()
          ..addAll(
            decoded.whereType<Map<String, dynamic>>().map(Track.fromJson),
          );
      } catch (_) {
        favoriteStations.clear();
      }
    }
    librarySort =
        LibrarySort.values.asNameMap()[prefs.getString(_keyLibrarySort)] ??
        LibrarySort.name;
    final countsRaw = prefs.getString(_keyPlayCounts);
    if (countsRaw != null) {
      try {
        final decoded = jsonDecode(countsRaw) as Map<String, dynamic>;
        playCounts
          ..clear()
          ..addAll(
            decoded.map((key, value) => MapEntry(key, (value as num).toInt())),
          );
      } catch (_) {
        playCounts.clear();
      }
    }
    final metaRaw = prefs.getString(_keyMetaOverrides);
    if (metaRaw != null) {
      try {
        final decoded = jsonDecode(metaRaw) as Map<String, dynamic>;
        metaTitle.clear();
        metaArtist.clear();
        metaAlbum.clear();
        for (final entry in decoded.entries) {
          final value = entry.value;
          if (value is! Map<String, dynamic>) continue;
          final t = value['title'] as String?;
          final a = value['artist'] as String?;
          final al = value['album'] as String?;
          if (t != null && t.isNotEmpty) metaTitle[entry.key] = t;
          if (a != null && a.isNotEmpty) metaArtist[entry.key] = a;
          if (al != null && al.isNotEmpty) metaAlbum[entry.key] = al;
        }
      } catch (_) {
        metaTitle.clear();
        metaArtist.clear();
        metaAlbum.clear();
      }
    }
    final statsRaw = prefs.getString(_keyStats);
    if (statsRaw != null) {
      try {
        final decoded = jsonDecode(statsRaw) as Map<String, dynamic>;
        listenSecondsByDay
          ..clear()
          ..addAll(
            decoded.map((key, value) => MapEntry(key, (value as num).toInt())),
          );
      } catch (_) {
        listenSecondsByDay.clear();
      }
    }
    final trackStatsRaw = prefs.getString(_keyTrackStats);
    if (trackStatsRaw != null) {
      try {
        final decoded = jsonDecode(trackStatsRaw) as Map<String, dynamic>;
        trackListenSeconds
          ..clear()
          ..addAll(
            decoded.map((key, value) => MapEntry(key, (value as num).toInt())),
          );
      } catch (_) {
        trackListenSeconds.clear();
      }
    }
    final lastPlayedRaw = prefs.getString(_keyLastPlayed);
    if (lastPlayedRaw != null) {
      try {
        final decoded = jsonDecode(lastPlayedRaw) as Map<String, dynamic>;
        lastPlayedAt
          ..clear()
          ..addAll(
            decoded.map((key, value) => MapEntry(key, (value as num).toInt())),
          );
      } catch (_) {
        lastPlayedAt.clear();
      }
    }
    // just_audio's platform is created on first playback. Volume, speed,
    // and equalizer state are applied in _playTrack once it exists.
    await loadEqualizer();
    final queueRaw = prefs.getString('queue_v2') ?? prefs.getString('queue_v1');
    if (queueRaw != null) {
      final decoded = jsonDecode(queueRaw) as List<dynamic>;
      final byId = <String, Track>{for (final t in library) t.id: t};
      final restored = <Track>[];
      for (final id in decoded) {
        if (id is! String) {
          continue;
        }
        final normalized = id.startsWith('local:') || id.startsWith('yt:')
            ? id
            : 'local:$id';
        final match = byId[normalized] ?? byId[id];
        if (match != null) {
          restored.add(match);
        }
      }
      queue = restored.isEmpty ? List<Track>.of(library) : restored;
      queueVersion++;
      // Prefer the saved track id. An index becomes wrong as soon as a
      // restored id is missing and the list shifts.
      final savedId = prefs.getString('queue_current_id');
      var restoredIndex = false;
      if (savedId != null) {
        final idx = queue.indexWhere((t) => t.id == savedId);
        if (idx >= 0) {
          queueIndex = idx;
          restoredIndex = true;
        }
      }
      final savedIndex = prefs.getInt('queue_index');
      if (!restoredIndex &&
          savedIndex != null &&
          savedIndex >= 0 &&
          savedIndex < queue.length) {
        queueIndex = savedIndex;
      }
    } else {
      queue = List<Track>.of(library);
      queueVersion++;
    }
    final searchRaw = prefs.getString(_keySearchHistory);
    if (searchRaw != null) {
      try {
        searchHistory
          ..clear()
          ..addAll((jsonDecode(searchRaw) as List).whereType<String>());
      } catch (_) {
        searchHistory.clear();
      }
    }
    notifyListeners();
    unawaited(_loadSpotifyToken());
    unawaited(_loadGoogleToken());
    unawaited(_pruneStreamCache());
    unawaited(_configureAudioSession());
    unawaited(initScanner());
    _listenIncomingAudio();
    _listenMediaCommands();
    unawaited(_consumeIncomingAudio());
  }

  static const MethodChannel _intentChannel = MethodChannel('niusic/intent');
  static const MethodChannel _permissionChannel = MethodChannel(
    'niusic/permission',
  );
  bool _notificationAsked = false;

  static const MethodChannel _mediaCommandChannel = MethodChannel(
    'niusic/media_commands',
  );

  /// Handles hardware media keys that the Windows runner forwards as
  /// WM_APPCOMMAND. Windows sends these to the window instead of delivering
  /// plain key events, so a Flutter shortcut alone would never fire.
  void _listenMediaCommands() {
    _mediaCommandChannel.setMethodCallHandler((call) async {
      if (call.method != 'mediaCommand' || call.arguments is! int) {
        return null;
      }
      // APPCOMMAND_* values from winuser.h.
      final command = call.arguments as int;
      if (command == 14) {
        await toggle(); // play or pause
      } else if (command == 11) {
        await next();
      } else if (command == 12) {
        await previous();
      } else if (command == 13) {
        await player.pause(); // stop
      }
      return null;
    });
  }

  /// Listens for audio files opened while the app is already running.
  /// The native side pushes the copied path after an ACTION_VIEW intent.
  void _listenIncomingAudio() {
    _intentChannel.setMethodCallHandler((call) async {
      if ((call.method == 'incoming' || call.method == 'incomingPath') &&
          call.arguments is String) {
        // 'incoming' is a copied Android file, 'incomingPath' is a real
        // Windows path forwarded by a second launch.
        await openExternalFiles(<String>[call.arguments as String]);
      } else if (call.method == 'oauthRedirect' && call.arguments is String) {
        final pending = _oauthRedirect;
        _oauthRedirect = null;
        if (pending != null && !pending.isCompleted) {
          pending.complete(call.arguments as String);
        }
      }
    });
  }

  Future<void> _consumeIncomingAudio() async {
    try {
      final path = await _intentChannel.invokeMethod<String>('getPending');
      if (path != null && path.isNotEmpty) {
        await openExternalFiles(<String>[path]);
      }
    } catch (_) {
      // Channel only exists on Android.
    }
  }

  /// Declares the app as a music app to the OS and pauses when headphones
  /// are unplugged. Interruptions such as calls are already handled by
  /// just_audio's default audio focus handling.
  Future<void> _configureAudioSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      _noisySub ??= session.becomingNoisyEventStream.listen((_) {
        unawaited(player.pause());
      });
    } catch (_) {
      // Audio session is not available on this platform.
    }
  }

  /// Asks for the media notification permission once, on the first playback.
  /// Without it Android 13+ hides the playback controls.
  Future<void> _ensureNotificationPermission() async {
    if (_notificationAsked || !Platform.isAndroid) {
      return;
    }
    _notificationAsked = true;
    try {
      final granted = await _permissionChannel.invokeMethod<bool>(
        'areNotificationsGranted',
      );
      if (granted != true) {
        await _permissionChannel.invokeMethod<void>('requestNotifications');
      }
    } catch (_) {
      // Older Android versions do not need it.
    }
  }

  /// Restores equalizer preferences into memory and enables the effects.
  /// The band gains are applied to the platform by [_ensureEqualizerApplied]
  /// once it exists, which happens on first playback.
  Future<void> loadEqualizer() async {
    if (!Platform.isAndroid) {
      return;
    }
    try {
      final prefs = await _getPrefs();
      equalizerEnabled = prefs.getBool(_keyEqEnabled) ?? false;
      loudnessEnabled = prefs.getBool(_keyLoudnessEnabled) ?? false;
      loudnessGain = prefs.getDouble(_keyLoudnessGain) ?? 0;
      final gainsRaw = prefs.getString(_keyEqGains);
      if (gainsRaw != null) {
        try {
          equalizerGains = (jsonDecode(gainsRaw) as List<dynamic>)
              .map((e) => (e as num).toDouble())
              .toList();
        } catch (_) {
          equalizerGains = <double>[];
        }
      }
      // setEnabled only flips an in-memory flag until the platform exists.
      await equalizer.setEnabled(equalizerEnabled);
      await loudnessEnhancer.setEnabled(loudnessEnabled);
      await loudnessEnhancer.setTargetGain(loudnessGain);
    } catch (_) {
      // Effects are not supported here. Sliders stay at their stored values.
    }
  }

  /// Applies the stored band gains to the platform the first time audio
  /// exists. Safe to call any number of times.
  Future<void> _ensureEqualizerApplied() async {
    if (_equalizerApplied) {
      return;
    }
    _equalizerApplied = true;
    await _applyEqualizerControls();
  }

  Future<void> _applyEqualizerControls() async {
    if (!Platform.isAndroid) {
      return;
    }
    try {
      final params = await equalizer.parameters;
      final bandCount = params.bands.length;
      if (equalizerGains.length != bandCount) {
        equalizerGains = List<double>.generate(
          bandCount,
          (i) => i < equalizerGains.length ? equalizerGains[i] : 0,
        );
        await _saveEqualizerGains();
      }
      for (var i = 0; i < bandCount; i++) {
        await params.bands[i].setGain(equalizerGains[i]);
      }
      if (loudnessEnabled) {
        await loudnessEnhancer.setTargetGain(loudnessGain);
      }
    } catch (_) {
      // Unsupported device or activation not finished. Try again on play.
      _equalizerApplied = false;
    }
  }

  Future<void> setEqualizerEnabled(bool value) async {
    equalizerEnabled = value;
    try {
      await equalizer.setEnabled(value);
    } catch (_) {
      // Unsupported device. Keep the preference.
    }
    final prefs = await _getPrefs();
    await prefs.setBool(_keyEqEnabled, value);
    notifyListeners();
  }

  /// Sets the gain (in dB) for [index] and debounces the prefs write.
  Future<void> setEqualizerBandGain(int index, double dB) async {
    if (index < 0) {
      return;
    }
    if (equalizerGains.length <= index) {
      equalizerGains = List<double>.filled(index + 1, 0, growable: true);
    }
    equalizerGains[index] = dB;
    _equalizerTimer?.cancel();
    _equalizerTimer = Timer(const Duration(milliseconds: 300), () {
      unawaited(_saveEqualizerGains());
    });
    notifyListeners();
    // Apply to the platform when it exists. Before first playback the gains
    // are applied on activation instead.
    try {
      final params = await equalizer.parameters;
      if (index < params.bands.length) {
        await params.bands[index].setGain(dB);
      }
    } catch (_) {
      // Activation not done yet. Gains live in equalizerGains.
    }
  }

  Future<void> resetEqualizer() async {
    equalizerGains = List<double>.filled(
      equalizerGains.length,
      0,
      growable: true,
    );
    await _saveEqualizerGains();
    notifyListeners();
    try {
      final params = await equalizer.parameters;
      for (final band in params.bands) {
        await band.setGain(0);
      }
    } catch (_) {
      // Activation not done yet. Gains live in equalizerGains.
    }
  }

  Future<void> _saveEqualizerGains() async {
    final prefs = await _getPrefs();
    await prefs.setString(_keyEqGains, jsonEncode(equalizerGains));
  }

  Future<void> setLoudnessEnabled(bool value) async {
    loudnessEnabled = value;
    try {
      await loudnessEnhancer.setEnabled(value);
    } catch (_) {
      // Unsupported device. Keep the preference.
    }
    final prefs = await _getPrefs();
    await prefs.setBool(_keyLoudnessEnabled, value);
    notifyListeners();
  }

  Future<void> setLoudnessGain(double value) async {
    loudnessGain = value.clamp(0, 10).toDouble();
    try {
      await loudnessEnhancer.setTargetGain(loudnessGain);
    } catch (_) {
      // Unsupported device. Keep the preference.
    }
    _equalizerTimer?.cancel();
    _equalizerTimer = Timer(const Duration(milliseconds: 300), () async {
      final prefs = await _getPrefs();
      await prefs.setDouble(_keyLoudnessGain, loudnessGain);
    });
    notifyListeners();
  }

  /// Sets the library sort order and persists it.
  Future<void> setLibrarySort(LibrarySort sort) async {
    librarySort = sort;
    final prefs = await _getPrefs();
    await prefs.setString(_keyLibrarySort, sort.name);
    notifyListeners();
  }

  /// Tracks most played by this install. Not sent anywhere.
  List<Track> topPlayed({int limit = 8}) {
    final byId = <String, Track>{for (final t in library) t.id: t};
    final entries = playCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final out = <Track>[];
    for (final entry in entries) {
      final track = byId[entry.key];
      if (track != null) {
        out.add(track);
      }
      if (out.length >= limit) {
        break;
      }
    }
    return out;
  }

  void _recordPlay(Track track) {
    playCounts[track.id] = (playCounts[track.id] ?? 0) + 1;
    lastPlayedAt[track.id] = DateTime.now().millisecondsSinceEpoch;
    _savePlayCountsSoon();
  }

  /// Applies a user edit to a track in library and queue.
  Future<void> setTrackMeta(
    Track track, {
    String? title,
    String? artist,
    String? album,
    String? albumArtist,
    String? genre,
    int? year,
    int? trackNumber,
  }) async {
    if (title != null && title.trim().isNotEmpty) {
      metaTitle[track.id] = title.trim();
    } else {
      metaTitle.remove(track.id);
    }
    if (artist != null && artist.trim().isNotEmpty) {
      metaArtist[track.id] = artist.trim();
    } else {
      metaArtist.remove(track.id);
    }
    if (album != null && album.trim().isNotEmpty) {
      metaAlbum[track.id] = album.trim();
    } else {
      metaAlbum.remove(track.id);
    }
    final updated = track.copyWith(
      titleOverride: metaTitle[track.id],
      authorOverride: metaArtist[track.id],
      albumOverride: metaAlbum[track.id],
      albumArtist: albumArtist?.trim(),
      genre: genre?.trim(),
      year: year,
      trackNumber: trackNumber,
    );
    final li = library.indexWhere((t) => t.id == track.id);
    if (li >= 0) library[li] = updated;
    queue = queue.map((t) => t.id == track.id ? updated : t).toList();
    queueVersion++;
    _rebuildIndexes();
    final prefs = await _getPrefs();
    final allMetaIds = <String>{
      ...metaTitle.keys,
      ...metaArtist.keys,
      ...metaAlbum.keys,
    };
    await prefs.setString(
      _keyMetaOverrides,
      jsonEncode(<String, Map<String, String>>{
        for (final id in allMetaIds)
          id: <String, String>{
            'title': metaTitle[id] ?? '',
            'artist': metaArtist[id] ?? '',
            'album': metaAlbum[id] ?? '',
          },
      }),
    );
    await _saveLibrary();
    notifyListeners();
  }

  /// Records one second of listening for the statistics screen.
  void _recordListenSecond() {
    if (!isPlaying) return;
    final key = DateTime.now().toString().substring(0, 10);
    listenSecondsByDay[key] = (listenSecondsByDay[key] ?? 0) + 1;
    final curTrack = current;
    if (curTrack != null &&
        !(curTrack.videoId?.startsWith('radio:') ?? false)) {
      trackListenSeconds[curTrack.id] =
          (trackListenSeconds[curTrack.id] ?? 0) + 1;
    }
    if (_resumeTick++ % 10 == 0) {
      final cur = current;
      if (cur != null && !(cur.videoId?.startsWith('radio:') ?? false)) {
        resumePositions[cur.id] = position.inMilliseconds;
        _saveResumeSoon();
      }
    }
    _statsTimer ??= Timer(const Duration(seconds: 5), () {
      _statsTimer = null;
      unawaited(_saveStats());
    });
  }

  /// Persists all listening data in one coalesced write. The latest values are
  /// read when the write runs, so repeated requests cannot overwrite newer
  /// data with an older snapshot.
  Future<void> _saveStats() {
    return _saves.run('stats', () async {
      final prefs = await _getPrefs();
      await prefs.setString(_keyStats, jsonEncode(listenSecondsByDay));
      await prefs.setString(_keyTrackStats, jsonEncode(trackListenSeconds));
      await prefs.setString(_keyLastPlayed, jsonEncode(lastPlayedAt));
      await prefs.setString(_keyPlayCounts, jsonEncode(playCounts));
    });
  }

  Timer? _statsTimer;
  Timer? _resumeTimer;
  int _resumeTick = 0;

  void _saveResumeSoon() {
    _resumeTimer?.cancel();
    _resumeTimer = Timer(const Duration(seconds: 2), () async {
      final prefs = await _getPrefs();
      await prefs.setString(_keyResumePositions, jsonEncode(resumePositions));
    });
  }

  int get totalListenSeconds =>
      listenSecondsByDay.values.fold(0, (sum, value) => sum + value);

  List<MapEntry<String, int>> get weeklyStats {
    final now = DateTime.now();
    final out = <MapEntry<String, int>>[];
    for (var i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i)).toString().substring(0, 10);
      out.add(MapEntry(day, listenSecondsByDay[day] ?? 0));
    }
    return out;
  }

  /// Listening seconds for the last seven days versus the seven days before.
  ({int current, int previous}) get weekOverWeek {
    final now = DateTime.now();
    var current = 0;
    var previous = 0;
    for (var i = 0; i < 7; i++) {
      final recent = now
          .subtract(Duration(days: i))
          .toString()
          .substring(0, 10);
      final older = now
          .subtract(Duration(days: i + 7))
          .toString()
          .substring(0, 10);
      current += listenSecondsByDay[recent] ?? 0;
      previous += listenSecondsByDay[older] ?? 0;
    }
    return (current: current, previous: previous);
  }

  /// Most played tracks with their listening time and last play timestamp.
  List<Track> get topTracksByPlays {
    final byId = <String, Track>{for (final track in library) track.id: track};
    final ids = playCounts.keys.toList()
      ..sort((a, b) => (playCounts[b] ?? 0).compareTo(playCounts[a] ?? 0));
    return ids.where(byId.containsKey).take(10).map((id) => byId[id]!).toList();
  }

  Future<void>? _playCountsSaveFuture;

  void _savePlayCountsSoon() {
    _playCountsSaveFuture ??= Future<void>.delayed(
      const Duration(seconds: 1),
      () async {
        _playCountsSaveFuture = null;
        await _saveStats();
      },
    );
  }

  /// Shares the current track. Uses the platform share sheet.
  Future<void> shareCurrent() async {
    final cur = current;
    if (cur != null) {
      await shareTrack(cur);
    }
  }

  /// Shares any track, with a YouTube link for online tracks.
  Future<void> shareTrack(Track track) async {
    final parts = <String>[
      if (track.author != null && track.author!.isNotEmpty)
        '${track.title} - ${track.author}'
      else
        track.title,
    ];
    if (track.isRemote &&
        track.videoId != null &&
        !track.videoId!.startsWith('radio:')) {
      parts.add('https://www.youtube.com/watch?v=${track.videoId}');
    }
    if (track.isRemote && track.videoId?.startsWith('radio:') == true) {
      final url = track.url;
      if (url != null) {
        parts.add(url);
      }
    }
    try {
      await SharePlus.instance.share(
        ShareParams(text: parts.join('\n'), subject: track.title),
      );
    } catch (_) {
      // Share sheet is not available on this platform.
    }
  }

  /// Android only: grants access if needed, starts the real-time observer,
  /// and runs the first scan.
  Future<void> initScanner() async {
    if (!Platform.isAndroid) {
      return;
    }
    scanGranted = await scannerService.areScanGranted();
    _startScanObserver();
    if (scanGranted) {
      await scanDeviceMusic();
      return;
    }
    final prefs = await _getPrefs();
    final asked = prefs.getBool(_keyScanAsked) ?? false;
    if (!asked) {
      // One automatic prompt on first launch. The UI stays usable underneath.
      await prefs.setBool(_keyScanAsked, true);
      await _requestScanPermissionAndWait();
      if (scanGranted) {
        await scanDeviceMusic();
      }
    }
    notifyListeners();
  }

  /// Re-checks the permission and rescans. Used by the Settings action and
  /// the app-resume hook. The resume hook passes
  /// [requestIfNotGranted] = false so a denied permission is not re-asked
  /// every time the app comes to the foreground.
  Future<void> rescanDeviceMusic({bool requestIfNotGranted = true}) async {
    scanGranted = await scannerService.areScanGranted();
    if (!scanGranted && requestIfNotGranted && Platform.isAndroid) {
      await _requestScanPermissionAndWait();
    }
    if (scanGranted) {
      await scanDeviceMusic();
    } else {
      notifyListeners();
    }
  }

  /// Requests the media permission and waits for the user's answer, which the
  /// native side pushes back through [ScannerService.permissionResults].
  Future<void> _requestScanPermissionAndWait() async {
    final answer = scannerService.permissionResults.first.timeout(
      const Duration(seconds: 60),
      onTimeout: () => false,
    );
    final alreadyGranted = await scannerService.requestScanPermission();
    if (!alreadyGranted) {
      await answer;
    }
    scanGranted = await scannerService.areScanGranted();
  }

  void _startScanObserver() {
    if (_scanSub != null) {
      return;
    }
    try {
      _scanSub = scannerService.changes.listen(
        (_) => _queueScanRefresh(),
        onError: (_) {},
      );
    } catch (_) {
      _scanSub = null;
    }
  }

  void _queueScanRefresh() {
    _scanDebounce?.cancel();
    _scanDebounce = Timer(const Duration(milliseconds: 1200), () {
      unawaited(scanDeviceMusic());
    });
  }

  /// Merges scanned device files into the library off the UI isolate.
  /// Disk existence checks for thousands of files would otherwise freeze the
  /// interface. Returns the number of newly added tracks.
  Future<int> mergeScannedTracksIsolated(List<ScannedTrack> scanned) async {
    final playingId = current?.id;
    final libraryCopy = List<Track>.of(library);
    final queueCopy = List<Track>.of(queue);
    // Snapshot before the merge: the synchronous fallback mutates libraryCopy
    // in place, so the ids must be captured first.
    final beforeIds = <String>{for (final track in libraryCopy) track.id};
    late ({int added, int pruned, List<Track> library, List<Track> queue})
    outcome;
    try {
      outcome = await Isolate.run(() {
        final result = mergeScannedTracksInto(
          libraryCopy,
          queueCopy,
          scanned,
          fileExists: (path) => File(path).existsSync(),
        );
        return (
          added: result.added,
          pruned: result.pruned,
          library: libraryCopy,
          queue: queueCopy,
        );
      });
    } catch (_) {
      // Fall back to the UI isolate if an isolate cannot be spawned.
      final result = mergeScannedTracksInto(
        libraryCopy,
        queueCopy,
        scanned,
        fileExists: (path) => File(path).existsSync(),
      );
      outcome = (
        added: result.added,
        pruned: result.pruned,
        library: libraryCopy,
        queue: queueCopy,
      );
    }
    // Apply only the difference. Replacing the whole lists would undo any
    // edit, deletion, or queue change the user made while the isolate ran.
    final afterIds = <String>{for (final track in outcome.library) track.id};
    final removed = beforeIds.difference(afterIds);
    final addedTracks = outcome.library
        .where((track) => !beforeIds.contains(track.id))
        .toList();
    if (removed.isNotEmpty) {
      library.removeWhere((track) => removed.contains(track.id));
    }
    for (final track in addedTracks) {
      if (!library.any((t) => t.id == track.id)) {
        library.add(track);
      }
    }
    if (removed.isNotEmpty) {
      // Stale queue entries of pruned tracks, same as the merge would do.
      queue.removeWhere((track) => !library.contains(track));
    }
    final result = (added: outcome.added, pruned: outcome.pruned);
    if (result.pruned > 0) {
      if (queue.isEmpty) {
        queueIndex = -1;
      } else if (queueIndex >= queue.length) {
        queueIndex = queue.length - 1;
      }
    }
    if (result.added > 0 || result.pruned > 0) {
      _rebuildIndexes();
      queueVersion++;
      if (queue.isEmpty && library.isNotEmpty) {
        queue = List<Track>.of(library);
      }
    }
    if (playingId != null && !queue.any((t) => t.id == playingId)) {
      // The file that was playing disappeared. Do not leave its audio running
      // while the UI points at another track.
      if (queue.isEmpty) {
        queueIndex = -1;
        _sourceLoaded = false;
        await player.stop();
      } else {
        queueIndex = queueIndex.clamp(0, queue.length - 1);
        unawaited(playAt(queueIndex));
      }
    }
    return result.added;
  }

  /// Scans the device for music files and merges them into the library.
  Future<bool> scanDeviceMusic() async {
    if (scanBusy) {
      return false;
    }
    scanBusy = true;
    notifyListeners();
    try {
      final granted = await scannerService.areScanGranted();
      scanGranted = granted;
      if (!granted) {
        return false;
      }
      final scanned = await scannerService.scanLibrary();
      lastScanTotal = scanned.length;
      lastScanAt = DateTime.now();
      final added = await mergeScannedTracksIsolated(scanned);
      lastScanAdded = added;
      // Always persist the post-merge library. It is small and the scan is
      // infrequent (debounced), so the cost is negligible.
      await _saveLibrary();
      return true;
    } finally {
      scanBusy = false;
      notifyListeners();
    }
  }

  Future<void> _saveQueue() {
    return _saves.run('queue', () async {
      final prefs = await _getPrefs();
      await prefs.setString(
        'queue_v2',
        jsonEncode(queue.map((t) => t.id).toList()),
      );
      await prefs.setInt('queue_index', queueIndex);
      final currentId = current?.id;
      if (currentId != null) {
        await prefs.setString('queue_current_id', currentId);
      }
    });
  }

  /// Opens files handed over by the OS, for example Windows "Open with" or a
  /// file dropped on the executable. Existing library entries are reused and
  /// the first file starts playing.
  Future<void> openExternalFiles(List<String> paths) async {
    final tracks = <Track>[];
    for (final path in paths) {
      if (path.isEmpty || !await File(path).exists()) {
        continue;
      }
      final key = normalizeLocalPath(path);
      final existing = library
          .where((t) => t.path != null && normalizeLocalPath(t.path!) == key)
          .toList();
      if (existing.isNotEmpty) {
        tracks.add(existing.first);
        continue;
      }
      final track = Track.fromPath(path);
      if (library.any((t) => t.id == track.id)) {
        tracks.add(library.firstWhere((t) => t.id == track.id));
        continue;
      }
      library.add(track);
      _libraryIndex[track.id] = library.length - 1;
      _lowerTitles[track.id] = track.title.toLowerCase();
      tracks.add(track);
    }
    if (tracks.isEmpty) {
      return;
    }
    await _saveLibrary();
    await playTracksNow(tracks);
  }

  Future<void> addPaths(List<String> paths) async {
    final existing = library.map((t) => t.id).toSet();
    // Path spelling can differ (case, separators, 8.3 names) for one file.
    final existingPaths = library
        .map((t) => t.path)
        .whereType<String>()
        .map(normalizeLocalPath)
        .toSet();
    var added = false;
    for (final path in paths) {
      final id = 'local:$path';
      if (existing.contains(id) ||
          existingPaths.contains(normalizeLocalPath(path))) {
        continue;
      }
      final track = Track.fromPath(path);
      library.add(track);
      existing.add(id);
      existingPaths.add(normalizeLocalPath(path));
      _libraryIndex[track.id] = library.length - 1;
      _lowerTitles[track.id] = track.title.toLowerCase();
      added = true;
    }
    if (added) {
      await _saveLibrary();
      // Only seed an empty queue. Importing files must not stop or replace
      // what is currently playing.
      if (queue.isEmpty) {
        queue = List<Track>.of(library);
      }
      queueVersion++;
      notifyListeners();
    }
  }

  /// Imports picked files by copying them into the app's documents directory.
  /// On Android the picker grants temporary access to the source path, so a raw
  /// path reference breaks playback. Copying guarantees a permanent, readable
  /// local path.
  Future<int> importPickedFiles(List<dynamic> files) async {
    var added = 0;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/library');
    await dir.create(recursive: true);
    final existing = library.map((t) => t.path).whereType<String>().toSet();
    for (final file in files) {
      try {
        final bytes = await file.readAsBytes() as Uint8List?;
        if (bytes == null || bytes.isEmpty) {
          continue;
        }
        final name =
            file.name as String? ??
            'track_${DateTime.now().microsecondsSinceEpoch}';
        final safe = name.replaceAll(RegExp(r'[^A-Za-z0-9._ -]'), '_');
        var dest = File('${dir.path}/$safe');
        var counter = 1;
        while (await dest.exists()) {
          final base = safe.contains('.')
              ? safe.substring(0, safe.lastIndexOf('.'))
              : safe;
          final ext = safe.contains('.')
              ? safe.substring(safe.lastIndexOf('.'))
              : '';
          dest = File('${dir.path}/${base}_$counter$ext');
          counter++;
        }
        await dest.writeAsBytes(bytes, flush: true);
        final track = Track.fromPath(dest.path);
        if (existing.contains(track.path)) {
          continue;
        }
        library.add(track);
        _libraryIndex[track.id] = library.length - 1;
        _lowerTitles[track.id] = track.title.toLowerCase();
        existing.add(track.path!);
        added++;
      } catch (_) {
        // Skip unreadable files, keep importing the rest.
      }
    }
    if (added > 0) {
      await _saveLibrary();
      // Importing must not replace a queue that is already playing. Only an
      // empty queue is seeded with the whole library.
      if (queue.isEmpty) {
        queue = List<Track>.of(library);
      }
      queueVersion++;
      notifyListeners();
    }
    return added;
  }

  Future<void> playAt(int index) async {
    if (index < 0 || index >= queue.length) {
      return;
    }
    // Every request gets a token. Older, slower requests are dropped so they
    // can never override the track the user picked last.
    final token = _playRequest.begin();
    unawaited(_ensureNotificationPermission());
    _prefetchAfter(index);
    // A gapless source is already loaded. Move inside it instead of rebuilding
    // the whole audio source. The currentIndex stream mirrors the move.
    if (_gaplessActive && _gaplessSignatureMatches()) {
      // Wait for any in-flight request. The token above already made it a
      // no-op if it has not started yet.
      await _playChain;
      if (!_playRequest.isCurrent(token)) {
        return;
      }
      if (index == queueIndex) {
        final track = queue[index];
        historyIds.remove(track.id);
        historyIds.insert(0, track.id);
        _recordPlay(track);
        await _saveHistory();
        // Tapping the track that is already loaded restarts it.
        await player.seek(Duration.zero);
        await player.play();
      } else {
        await player.seek(Duration.zero, index: index);
      }
      notifyListeners();
      return;
    }
    if (_gaplessActive) {
      // Queue changed since the source was built. The next branch rebuilds
      // the audio source, so the old flag must not survive.
      _gaplessActive = false;
      _gaplessSignature = const <String>[];
    }
    queueVersion++;
    queueIndex = index;
    final track = queue[index];
    if (_lastAutoRetry != track.id) {
      _lastAutoRetry = null;
    }
    historyIds.remove(track.id);
    historyIds.insert(0, track.id);
    _recordPlay(track);
    await _saveHistory();
    await _saveQueue();
    await _enqueuePlay(token, () async {
      if (gaplessEnabled && !shuffle && await _startGapless(index)) {
        return;
      }
      await _playTrack(track);
    });
    notifyListeners();
  }

  /// Warms the URL cache for the track after [index], so pressing next on an
  /// online track does not wait for the manifest request.
  void _prefetchAfter(int index) {
    if (queue.length < 2) return;
    final nextTrack = queue[(index + 1) % queue.length];
    final videoId = nextTrack.videoId;
    if (videoId == null ||
        videoId.startsWith('radio:') ||
        nextTrack.isDownloaded) {
      return;
    }
    unawaited(streamService.prefetch(videoId));
  }

  /// Runs playback work one request at a time. A queued request whose token is
  /// stale is skipped, so rapid taps end on the last track the user chose.
  Future<void> _enqueuePlay(int token, Future<void> Function() action) {
    _playChain = _playChain
        .then((_) async {
          if (!_playRequest.isCurrent(token)) {
            return;
          }
          await action();
        })
        .catchError((Object error) {
          debugPrint('playback chain: $error');
        });
    return _playChain;
  }

  bool _gaplessSignatureMatches() {
    if (_gaplessSignature.length != queue.length) return false;
    for (var i = 0; i < queue.length; i++) {
      if (_gaplessSignature[i] != queue[i].id) return false;
    }
    return true;
  }

  /// Loads the whole local queue as one native source when it is safe.
  /// Returns false so the caller falls back to the single-track path.
  Future<bool> _startGapless(int index) async {
    if (!canUseGapless(queue, fileExists: (path) => File(path).existsSync())) {
      return false;
    }
    final signature = queue.map((t) => t.id).toList();
    try {
      final sources = <AudioSource>[
        for (final t in queue) AudioSource.file(t.path ?? t.downloadPath!),
      ];
      _gaplessSignature = signature;
      _gaplessActive = true;
      await player.setAudioSources(sources, initialIndex: index);
      await _applySessionPrefs();
      await _applyStartOptions(queue[index]);
      await player.play();
      _sourceLoaded = true;
      unawaited(_ensureEqualizerApplied());
      lastError = null;
      return true;
    } catch (e) {
      debugPrint('gapless failed: $e');
      _gaplessActive = false;
      _gaplessSignature = const <String>[];
      return false;
    }
  }

  /// Drops a stale concatenated source after the queue changes. The current
  /// track is reloaded on the single-track path so auto-advance stays correct.
  Future<void> _invalidateGapless() async {
    if (!_gaplessActive) return;
    _gaplessActive = false;
    _gaplessSignature = const <String>[];
    final idx = queueIndex;
    if (idx < 0 || idx >= queue.length) return;
    final pos = player.position;
    final token = _playRequest.begin();
    await _enqueuePlay(token, () async {
      await _playTrack(queue[idx]);
      try {
        await player.seek(pos);
      } catch (_) {
        // Source not seekable.
      }
    });
  }

  Future<void> _handleGaplessCompleted() async {
    if (sleepUntilEnd) {
      sleepUntilEnd = false;
      await player.pause();
      final prefs = await _getPrefs();
      await prefs.setBool(_keySleepUntilEnd, false);
      notifyListeners();
      return;
    }
    if (endAction == 'pause') {
      await player.pause();
      notifyListeners();
      return;
    }
    if (repeat == NiRepeatMode.one) {
      await player.seek(Duration.zero);
      await player.play();
      return;
    }
    if (endAction == 'repeat' || repeat == NiRepeatMode.all) {
      await player.seek(Duration.zero, index: 0);
      await player.play();
      return;
    }
    await player.pause();
    notifyListeners();
  }

  Future<void> setGaplessEnabled(bool value) async {
    gaplessEnabled = value;
    final prefs = await _getPrefs();
    await prefs.setBool(_keyGapless, value);
    if (!value) await _invalidateGapless();
    notifyListeners();
  }

  Future<void> _playTrack(Track track) async {
    if (track.isLocal) {
      final path = track.path;
      if (path == null) {
        lastError = 'missing_path';
        notifyListeners();
        return;
      }
      if (!await File(path).exists()) {
        lastError = 'file_not_found';
        notifyListeners();
        return;
      }
      try {
        await player.setFilePath(path);
        await _applySessionPrefs();
        await _applyStartOptions(track);
        await player.play();
        _sourceLoaded = true;
        unawaited(_ensureEqualizerApplied());
        lastError = null;
      } catch (e) {
        debugPrint('playback failed: $e');
        lastError = 'playback_failed';
        notifyListeners();
      }
      return;
    }
    if (track.isDownloaded) {
      final path = track.downloadPath!;
      if (!await File(path).exists()) {
        lastError = 'file_not_found';
        notifyListeners();
        return;
      }
      try {
        await player.setFilePath(path);
        await _applySessionPrefs();
        await _applyStartOptions(track);
        await player.play();
        _sourceLoaded = true;
        unawaited(_ensureEqualizerApplied());
        lastError = null;
      } catch (e) {
        debugPrint('playback failed: $e');
        lastError = 'playback_failed';
        notifyListeners();
      }
      return;
    }
    // Remote: resolve a fresh audio URL (cache lives in StreamService).
    final videoId = track.videoId;
    if (videoId == null) {
      lastError = 'missing_video_id';
      notifyListeners();
      return;
    }
    if (videoId.startsWith('radio:')) {
      // Live radio: the stream URL is stored on the track, no resolution.
      final url = track.url;
      if (url == null || url.isEmpty) {
        lastError = 'stream_failed';
        notifyListeners();
        return;
      }
      try {
        await player.setUrl(url);
        await _applySessionPrefs();
        await _applyStartOptions(track);
        await player.play();
        _sourceLoaded = true;
        unawaited(_ensureEqualizerApplied());
        lastError = null;
      } catch (e) {
        debugPrint('radio failed: $e');
        lastError = 'stream_failed';
        notifyListeners();
      }
      return;
    }
    try {
      final url = await streamService.resolveAudioUrl(videoId);
      if (queueIndex >= 0 && queueIndex < queue.length) {
        queue[queueIndex] = queue[queueIndex].copyWithUrl(url);
      }
      try {
        if (cacheOnlineAudio) {
          // ignore: experimental_member_use
          await player.setAudioSource(LockCachingAudioSource(Uri.parse(url)));
        } else {
          await player.setUrl(url);
        }
      } catch (_) {
        // Cache proxy unavailable (for example on Windows). Play directly.
        await player.setUrl(url);
      }
      await _applySessionPrefs();
      await _applyStartOptions(track);
      await player.play();
      _sourceLoaded = true;
      unawaited(_ensureEqualizerApplied());
      lastError = null;
    } catch (e) {
      debugPrint('stream failed: $e');
      lastError = 'stream_failed';
      notifyListeners();
    }
  }

  /// Applies volume and speed to the player. Called after the source is set,
  /// when the platform exists. The calls are safe no-ops if the platform is
  /// not ready yet.
  Future<void> _applyStartOptions(Track track) async {
    if (track.videoId?.startsWith('radio:') ?? false) return;
    var target = resumePositions[track.id] ?? 0;
    if (skipIntroSeconds > 0 && target < skipIntroSeconds * 1000) {
      target = skipIntroSeconds * 1000;
    }
    if (target <= 0) return;
    try {
      await player.seek(Duration(milliseconds: target));
    } catch (_) {
      // Source not seekable.
    }
  }

  Future<void> _applySessionPrefs() async {
    try {
      await player.setVolume(effectiveGain);
      await player.setSpeed(playbackRate);
      await player.setPitch(pitch);
      await player.setSkipSilenceEnabled(skipSilence);
    } catch (_) {
      // Platform not ready yet. Defaults are used until the next play.
    }
  }

  void playVideo(VideoResult video) {
    final track = Track.remote(
      videoId: video.videoId,
      title: video.title,
      author: video.author,
      thumbnailUrl: video.thumbnailUrl,
      durationSeconds: video.durationSeconds,
    );
    final existing = queue.indexWhere((t) => t.id == track.id);
    if (existing >= 0) {
      unawaited(playAt(existing));
      return;
    }
    queue.add(track);
    library.add(track);
    _libraryIndex[track.id] = library.length - 1;
    _lowerTitles[track.id] = track.title.toLowerCase();
    queueVersion++;
    unawaited(_saveLibrary());
    unawaited(playAt(queue.length - 1));
  }

  /// Plays a live radio station. The station is queued and tracked like any
  /// stream. The stream URL is stored on the track so restarts can replay it.
  void playRadioStation(RadioStation station) {
    final detail = <String?>[
      station.country,
      if (station.codec != null && station.codec!.isNotEmpty)
        station.codec!.toUpperCase(),
      if (station.bitrate != null && station.bitrate! > 0)
        '${station.bitrate} kbps',
    ].where((e) => e != null && e.isNotEmpty).join(' · ');
    final track = Track.remote(
      videoId: 'radio:${station.stationUuid}',
      title: station.name,
      author: detail.isEmpty ? null : detail,
      thumbnailUrl: station.favicon,
      url: station.streamUrl,
    );
    final existing = queue.indexWhere((t) => t.id == track.id);
    if (existing >= 0) {
      unawaited(playAt(existing));
      return;
    }
    queue.add(track);
    library.add(track);
    _libraryIndex[track.id] = library.length - 1;
    _lowerTitles[track.id] = track.title.toLowerCase();
    queueVersion++;
    unawaited(_saveLibrary());
    unawaited(playAt(queue.length - 1));
  }

  /// The Favorites playlist is managed by the app under a fixed id and is
  /// pinned in the Playlists screen.
  Playlist? get favoritesPlaylist {
    for (final playlist in playlists) {
      if (playlist.id == 'favorites') {
        return playlist;
      }
    }
    return null;
  }

  bool isFavoriteId(String id) => favoritesPlaylist?.contains(id) ?? false;

  /// When enabled, favoriting an online track downloads it for offline use.
  bool autoDownloadFavorites = false;

  Future<void> setAutoDownloadFavorites(bool value) async {
    autoDownloadFavorites = value;
    final prefs = await _getPrefs();
    await prefs.setBool(_keyAutoDownloadFav, value);
    if (value) {
      await enqueueDownloads(favoriteTracks());
    }
    notifyListeners();
  }

  /// Tracks in the Favorites playlist, resolved against the library.
  List<Track> favoriteTracks() {
    final playlist = favoritesPlaylist;
    if (playlist == null) {
      return <Track>[];
    }
    final byId = <String, Track>{for (final track in library) track.id: track};
    return playlist.trackIds.map((id) => byId[id]).whereType<Track>().toList();
  }

  /// Toggles Favorites for the track that is playing. Used by the media
  /// notification action.
  Future<void> toggleFavoriteCurrent() async {
    final track = current;
    if (track != null) {
      await toggleFavorite(track);
    }
  }

  Future<void> toggleFavorite(Track track) async {
    var favorite = favoritesPlaylist;
    if (favorite == null) {
      favorite = Playlist(id: 'favorites', name: 'Favorites');
      playlists.insert(0, favorite);
    }
    if (favorite.contains(track.id)) {
      favorite.removeId(track.id);
    } else {
      favorite.add(track);
      if (autoDownloadFavorites &&
          track.videoId != null &&
          !track.isDownloaded &&
          !track.videoId!.startsWith('radio:')) {
        unawaited(enqueueDownloads(<Track>[track]));
      }
    }
    await _savePlaylists();
    notifyListeners();
  }

  /// Adds several tracks to the queue without duplicating ids.
  Future<void> addTracksToQueue(List<Track> tracks) async {
    var changed = false;
    for (final track in tracks) {
      if (queue.any((t) => t.id == track.id)) {
        continue;
      }
      queue.add(track);
      if (!library.any((t) => t.id == track.id)) {
        library.add(track);
        _libraryIndex[track.id] = library.length - 1;
        _lowerTitles[track.id] = track.title.toLowerCase();
      }
      changed = true;
    }
    if (!changed) {
      return;
    }
    queueVersion++;
    unawaited(_saveLibrary());
    unawaited(_invalidateGapless());
    await _saveQueue();
    notifyListeners();
  }

  /// Groups local tracks by artist name for the Artists screen.
  Map<String, List<Track>> artists() {
    final out = <String, List<Track>>{};
    for (final track in library) {
      final key = (track.author ?? 'Unknown').trim().isEmpty
          ? 'Unknown'
          : track.author!.trim();
      out.putIfAbsent(key, () => <Track>[]).add(track);
    }
    final keys = out.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return <String, List<Track>>{for (final key in keys) key: out[key]!};
  }

  /// Groups local tracks by album name for the Albums screen.
  Map<String, List<Track>> albums() {
    final out = <String, List<Track>>{};
    for (final track in library) {
      final key = (track.album ?? 'Unknown album').trim().isEmpty
          ? 'Unknown album'
          : track.album!.trim();
      out.putIfAbsent(key, () => <Track>[]).add(track);
    }
    final keys = out.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return <String, List<Track>>{for (final key in keys) key: out[key]!};
  }

  /// Finds groups of tracks with the same title, artist, and duration.
  List<List<Track>> duplicates() {
    final groups = <String, List<Track>>{};
    for (final track in library) {
      final key =
          '${track.title.toLowerCase()}|'
          '${(track.author ?? '').toLowerCase()}|${track.durationSeconds ?? 0}';
      groups.putIfAbsent(key, () => <Track>[]).add(track);
    }
    return groups.values.where((group) => group.length > 1).toList();
  }

  /// Removes a track from library, queue, and playlists.
  Future<void> removeTrack(Track track) async {
    final wasCurrent = current?.id == track.id;
    library.removeWhere((t) => t.id == track.id);
    queue = queue.where((t) => t.id != track.id).toList();
    queueIndex = queue.isEmpty
        ? -1
        : (queueIndex >= queue.length ? queue.length - 1 : queueIndex);
    queueVersion++;
    for (final playlist in playlists) {
      playlist.removeId(track.id);
    }
    _rebuildIndexes();
    unawaited(_saveLibrary());
    unawaited(_savePlaylists());
    if (!wasCurrent) {
      unawaited(_invalidateGapless());
    }
    await _saveQueue();
    notifyListeners();
    if (wasCurrent) {
      // The file was deleted. Do not keep its audio running while the UI
      // already points at another track.
      if (queue.isEmpty) {
        _sourceLoaded = false;
        _gaplessActive = false;
        _gaplessSignature = const <String>[];
        await player.stop();
      } else {
        await playAt(queueIndex);
      }
    }
  }

  /// Merges a backup into the current library without duplicates.
  /// All user data beyond library and playlists, for portable backups.
  Map<String, dynamic> backupExtras() {
    return <String, dynamic>{
      'metaAlbum': metaAlbum,
      'moods': trackMoods,
      'lyricsCache': lyricsCache,
      'resumePositions': resumePositions,
      'replayGains': replayGains,
      'queuePresets': queuePresets.map((preset) => preset.toJson()).toList(),
      'favoriteStations': favoriteStations
          .map((track) => track.toJson())
          .toList(),
      'playCounts': playCounts,
      'listenStats': listenSecondsByDay,
      'trackStats': trackListenSeconds,
      'lastPlayed': lastPlayedAt,
      'searchHistory': searchHistory,
      'customEqPresets': customEqPresets,
      'homeLayout': <String, dynamic>{
        'hidden': hiddenHomeSections.toList(),
        'order': homeSectionOrder,
      },
      'settings': <String, dynamic>{
        'language': language,
        'theme': theme.name,
        'accent': accent,
        'volume': volume,
        'playbackRate': playbackRate,
        'pitch': pitch,
        'skipIntroSeconds': skipIntroSeconds,
        'skipOutroSeconds': skipOutroSeconds,
        'bufferPreset': bufferPreset,
        'endAction': endAction,
        'sleepFade': sleepFade,
        'sleepUntilEnd': sleepUntilEnd,
        'focusMode': focusMode,
        'reduceMotion': reduceMotion,
        'highContrast': highContrast,
        'carMode': carMode,
        'shuffle': shuffle,
        'cacheOnlineAudio': cacheOnlineAudio,
        'gapless': gaplessEnabled,
        'textScale': textScale,
        'librarySort': librarySort.name,
        'eqPreset': eqPreset,
      },
    };
  }

  /// Restores optional data from a v2 backup.
  Future<void> applyBackupExtras(Map<String, dynamic> extras) async {
    final prefs = await _getPrefs();
    if (extras['metaAlbum'] is Map<String, dynamic>) {
      metaAlbum.clear();
      (extras['metaAlbum'] as Map<String, dynamic>).forEach((key, value) {
        if (value is String && value.isNotEmpty) metaAlbum[key] = value;
      });
      await prefs.setString(
        _keyMetaOverrides,
        jsonEncode(<String, dynamic>{
          for (final entry in metaTitle.entries)
            entry.key: {'title': entry.value},
          for (final entry in metaArtist.entries)
            entry.key: {
              'title': metaTitle[entry.key] ?? '',
              'artist': entry.value,
            },
          for (final entry in metaAlbum.entries)
            entry.key: {
              'title': metaTitle[entry.key] ?? '',
              'artist': metaArtist[entry.key] ?? '',
              'album': entry.value,
            },
        }),
      );
    }
    if (extras['moods'] is Map<String, dynamic>) {
      trackMoods
        ..clear()
        ..addAll(
          (extras['moods'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(key, value as String),
          ),
        );
      await prefs.setString(_keyMoods, jsonEncode(trackMoods));
    }
    if (extras['lyricsCache'] is Map<String, dynamic>) {
      lyricsCache
        ..clear()
        ..addAll(
          (extras['lyricsCache'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(key, value as Map<String, dynamic>),
          ),
        );
      await prefs.setString(_keyLyricsCache, jsonEncode(lyricsCache));
    }
    if (extras['resumePositions'] is Map<String, dynamic>) {
      resumePositions
        ..clear()
        ..addAll(
          (extras['resumePositions'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(key, (value as num).toInt()),
          ),
        );
      await prefs.setString(_keyResumePositions, jsonEncode(resumePositions));
    }
    if (extras['playCounts'] is Map<String, dynamic>) {
      playCounts
        ..clear()
        ..addAll(
          (extras['playCounts'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(key, (value as num).toInt()),
          ),
        );
      await prefs.setString(_keyPlayCounts, jsonEncode(playCounts));
    }
    if (extras['replayGains'] is Map<String, dynamic>) {
      replayGains
        ..clear()
        ..addAll(
          (extras['replayGains'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(key, (value as num).toDouble()),
          ),
        );
      await prefs.setString(_keyReplayGain, jsonEncode(replayGains));
    }
    if (extras['listenStats'] is Map<String, dynamic>) {
      listenSecondsByDay
        ..clear()
        ..addAll(
          (extras['listenStats'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(key, (value as num).toInt()),
          ),
        );
      await prefs.setString(_keyStats, jsonEncode(listenSecondsByDay));
    }
    if (extras['trackStats'] is Map<String, dynamic>) {
      trackListenSeconds
        ..clear()
        ..addAll(
          (extras['trackStats'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(key, (value as num).toInt()),
          ),
        );
      await prefs.setString(_keyTrackStats, jsonEncode(trackListenSeconds));
    }
    if (extras['lastPlayed'] is Map<String, dynamic>) {
      lastPlayedAt
        ..clear()
        ..addAll(
          (extras['lastPlayed'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(key, (value as num).toInt()),
          ),
        );
      await prefs.setString(_keyLastPlayed, jsonEncode(lastPlayedAt));
    }
    if (extras['searchHistory'] is List) {
      searchHistory
        ..clear()
        ..addAll((extras['searchHistory'] as List).whereType<String>());
      await _saveSearchHistory();
    }
    if (extras['customEqPresets'] is Map<String, dynamic>) {
      customEqPresets.clear();
      (extras['customEqPresets'] as Map<String, dynamic>).forEach((key, value) {
        if (value is List) {
          customEqPresets[key] = value
              .whereType<num>()
              .map((v) => v.toDouble())
              .toList();
        }
      });
      await prefs.setString(_keyCustomEqPresets, jsonEncode(customEqPresets));
    }
    final homeLayout = extras['homeLayout'];
    if (homeLayout is Map<String, dynamic>) {
      final hidden = homeLayout['hidden'];
      if (hidden is List) {
        hiddenHomeSections
          ..clear()
          ..addAll(hidden.whereType<String>());
        await prefs.setString(
          _keyHiddenHome,
          jsonEncode(hiddenHomeSections.toList()),
        );
      }
      final order = homeLayout['order'];
      if (order is List) {
        await setHomeSectionOrder(order.whereType<String>().toList());
      }
    }
    if (extras['queuePresets'] is List) {
      queuePresets
        ..clear()
        ..addAll(
          (extras['queuePresets'] as List)
              .whereType<Map<String, dynamic>>()
              .map(QueuePreset.fromJson),
        );
      await prefs.setString(
        _keyQueuePresets,
        jsonEncode(queuePresets.map((preset) => preset.toJson()).toList()),
      );
    }
    if (extras['favoriteStations'] is List) {
      favoriteStations
        ..clear()
        ..addAll(
          (extras['favoriteStations'] as List)
              .whereType<Map<String, dynamic>>()
              .map(Track.fromJson),
        );
      await prefs.setString(
        _keyFavoriteStations,
        jsonEncode(favoriteStations.map((track) => track.toJson()).toList()),
      );
    }
    final restoredSettings = extras['settings'];
    if (restoredSettings is Map<String, dynamic>) {
      if (restoredSettings['gapless'] is bool) {
        await setGaplessEnabled(restoredSettings['gapless'] as bool);
      }
      if (restoredSettings['cacheOnlineAudio'] is bool) {
        await setCacheOnlineAudio(restoredSettings['cacheOnlineAudio'] as bool);
      }
      if (restoredSettings['shuffle'] is bool) {
        await setShuffleMode(restoredSettings['shuffle'] as bool);
      }
      if (restoredSettings['skipIntroSeconds'] is num) {
        await setSkipIntro(
          (restoredSettings['skipIntroSeconds'] as num).toInt(),
        );
      }
      if (restoredSettings['skipOutroSeconds'] is num) {
        await setSkipOutro(
          (restoredSettings['skipOutroSeconds'] as num).toInt(),
        );
      }
      if (restoredSettings['highContrast'] is bool) {
        await setHighContrast(restoredSettings['highContrast'] as bool);
      }
    }
    notifyListeners();
  }

  Future<int> importBackup(List<Track> tracks, List<Playlist> imported) async {
    var added = 0;
    final ids = library.map((t) => t.id).toSet();
    for (final track in tracks) {
      if (ids.contains(track.id)) continue;
      library.add(track);
      ids.add(track.id);
      added++;
    }
    final playlistIds = playlists.map((p) => p.id).toSet();
    for (final playlist in imported) {
      if (playlistIds.contains(playlist.id)) continue;
      playlists.add(playlist);
      playlistIds.add(playlist.id);
    }
    _rebuildIndexes();
    await _saveLibrary();
    await _savePlaylists();
    notifyListeners();
    return added;
  }

  Future<int>? _storageBytesFuture;
  Future<int>? _downloadBytesFuture;
  final Map<int, Future<String?>> _albumArtFutures = <int, Future<String?>>{};
  Future<AndroidEqualizerParameters>? _eqParamsFuture;

  /// Cached storage size. FutureBuilder must not create a new platform call
  /// on every rebuild.
  Future<int> storageBytesCached() => _storageBytesFuture ??= storageBytes();

  Future<int> totalDownloadBytesCached() =>
      _downloadBytesFuture ??= totalDownloadBytes();

  Future<String?> albumArtPathCached(int albumId) {
    final existing = _albumArtFutures[albumId];
    if (existing != null) {
      return existing;
    }
    final future = albumArtPath(albumId).then((path) {
      // Retry next time when the permission was not ready yet.
      if (path == null) {
        _albumArtFutures.remove(albumId);
      }
      return path;
    });
    _albumArtFutures[albumId] = future;
    return future;
  }

  Future<AndroidEqualizerParameters> equalizerParameters() {
    return _eqParamsFuture ??= equalizer.parameters.catchError((Object e) {
      // Do not cache a failure caused by the platform not being ready yet.
      _eqParamsFuture = null;
      throw e;
    });
  }

  void _invalidateStorage() {
    _storageBytesFuture = null;
    _downloadBytesFuture = null;
  }

  // ---- Download queue -------------------------------------------------

  /// Id of the track being downloaded right now, if any.
  String? downloadingId;

  /// Title shown next to the progress bar.
  String? downloadingTitle;

  /// Bytes received and expected for the active download.
  int downloadReceived = 0;
  int downloadTotal = 0;

  bool get isDownloading => downloadingId != null;

  final List<String> _downloadQueue = <String>[];
  DateTime _lastDownloadNotify = DateTime.fromMillisecondsSinceEpoch(0);

  /// Adds tracks to the download queue and starts the worker. Radio streams,
  /// already downloaded tracks, and duplicates are ignored.
  Future<void> enqueueDownloads(List<Track> tracks) async {
    var queued = false;
    for (final track in tracks) {
      final videoId = track.videoId;
      if (track.isDownloaded ||
          videoId == null ||
          videoId.startsWith('radio:')) {
        continue;
      }
      if (downloadingId == track.id || _downloadQueue.contains(track.id)) {
        continue;
      }
      _downloadQueue.add(track.id);
      queued = true;
    }
    if (!queued && _downloadWorkerFuture == null) {
      return;
    }
    // Awaits the whole queue, so callers do not report success early.
    await _runDownloadQueue();
  }

  Future<void>? _downloadWorkerFuture;

  Future<void> _runDownloadQueue() {
    final running = _downloadWorkerFuture;
    if (running != null) {
      return running;
    }
    final future = _downloadLoop().whenComplete(() {
      _downloadWorkerFuture = null;
      downloadingId = null;
      downloadingTitle = null;
      downloadReceived = 0;
      downloadTotal = 0;
      notifyListeners();
    });
    _downloadWorkerFuture = future;
    return future;
  }

  Future<void> _downloadLoop() async {
    while (_downloadQueue.isNotEmpty) {
      final id = _downloadQueue.removeAt(0);
      final index = library.indexWhere((track) => track.id == id);
      if (index < 0) {
        continue;
      }
      await _downloadTrack(library[index]);
    }
  }

  void _notifyDownloadProgress(int received, int total) {
    downloadReceived = received;
    downloadTotal = total;
    final now = DateTime.now();
    if (now.difference(_lastDownloadNotify).inMilliseconds < 400 &&
        (total <= 0 || received < total)) {
      return;
    }
    _lastDownloadNotify = now;
    notifyListeners();
  }

  /// Downloads one library track. Returns true on success.
  Future<bool> _downloadTrack(Track track) async {
    final videoId = track.videoId;
    if (videoId == null) {
      return false;
    }
    downloadingId = track.id;
    downloadingTitle = track.title;
    downloadReceived = 0;
    downloadTotal = 0;
    notifyListeners();
    try {
      final url = await streamService.resolveAudioUrl(videoId);
      final path = await downloadService.downloadTo(
        url,
        videoId,
        onProgress: _notifyDownloadProgress,
      );
      final li = library.indexWhere((t) => t.id == track.id);
      if (li >= 0) {
        library[li] = library[li].copyWithDownload(path);
      }
      for (var i = 0; i < queue.length; i++) {
        if (queue[i].id == track.id) {
          queue[i] = queue[i].copyWithDownload(path);
        }
      }
      _invalidateStorage();
      await _saveLibrary();
      await _enforceStorageCap();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('download failed for ${track.id}: $e');
      return false;
    } finally {
      downloadingId = null;
      downloadingTitle = null;
    }
  }

  // ---- Storage cap -----------------------------------------------------

  /// Maximum download size in MB. Zero means unlimited.
  int storageCapMb = 0;

  Future<void> setStorageCap(int mb) async {
    storageCapMb = mb < 0 ? 0 : mb;
    final prefs = await _getPrefs();
    await prefs.setInt(_keyStorageCap, storageCapMb);
    await _enforceStorageCap();
    notifyListeners();
  }

  /// Deletes the least recently played downloads until the cap is met.
  /// The track that is playing right now is never deleted.
  Future<int> _enforceStorageCap() async {
    if (storageCapMb <= 0) {
      return 0;
    }
    var total = await totalDownloadBytes();
    final cap = storageCapMb * 1024 * 1024;
    if (total <= cap) {
      return 0;
    }
    final playingId = current?.id;
    final candidates =
        downloadedTracks().where((track) => track.id != playingId).toList()
          ..sort(
            (a, b) =>
                (lastPlayedAt[a.id] ?? 0).compareTo(lastPlayedAt[b.id] ?? 0),
          );
    var removed = 0;
    for (final track in candidates) {
      if (total <= cap) {
        break;
      }
      final size = await downloadService.sizeOf(track.downloadPath);
      await deleteDownload(track);
      total -= size;
      removed++;
    }
    return removed;
  }

  /// just_audio stores streamed audio here when online caching is on.
  static const String _streamCacheFolder = 'just_audio_cache';

  Future<Directory?> _streamCacheDir() async {
    try {
      final temp = await getTemporaryDirectory();
      return Directory('${temp.path}/$_streamCacheFolder');
    } catch (_) {
      return null;
    }
  }

  Future<int> _streamCacheBytes() async {
    final dir = await _streamCacheDir();
    if (dir == null || !await dir.exists()) {
      return 0;
    }
    var total = 0;
    try {
      await for (final entity in dir.list(recursive: true)) {
        if (entity is File) {
          total += await entity.length();
        }
      }
    } catch (_) {
      // Cache not readable.
    }
    return total;
  }

  /// Keeps the stream cache under [maxBytes] by deleting the oldest files.
  /// Runs at startup, when nothing is playing, so no open file is removed.
  Future<void> _pruneStreamCache({int maxBytes = 512 * 1024 * 1024}) async {
    final dir = await _streamCacheDir();
    if (dir == null || !await dir.exists()) {
      return;
    }
    final files = <({File file, int size, DateTime modified})>[];
    var total = 0;
    try {
      await for (final entity in dir.list(recursive: true)) {
        if (entity is! File) {
          continue;
        }
        final stat = await entity.stat();
        files.add((file: entity, size: stat.size, modified: stat.modified));
        total += stat.size;
      }
    } catch (_) {
      return;
    }
    if (total <= maxBytes) {
      return;
    }
    files.sort((a, b) => a.modified.compareTo(b.modified));
    for (final entry in files) {
      if (total <= maxBytes) {
        break;
      }
      try {
        await entry.file.delete();
        total -= entry.size;
      } catch (_) {
        // File in use, skip it.
      }
    }
  }

  /// Total bytes used by downloaded audio, cached waveforms, and the
  /// streamed audio cache.
  Future<int> storageBytes() async {
    var total = 0;
    for (final track in library) {
      if (track.isDownloaded) {
        total += await downloadService.sizeOf(track.downloadPath);
      }
    }
    try {
      final temp = await getTemporaryDirectory();
      final dir = Directory(temp.path);
      await for (final entity in dir.list()) {
        if (entity is File && entity.path.endsWith('.wave')) {
          total += await entity.length();
        }
      }
    } catch (_) {
      // Temporary directory not readable.
    }
    total += await _streamCacheBytes();
    return total;
  }

  Future<void> clearWaveformCache() async {
    try {
      final temp = await getTemporaryDirectory();
      final dir = Directory(temp.path);
      await for (final entity in dir.list()) {
        if (entity is File && entity.path.endsWith('.wave')) {
          await entity.delete();
        }
      }
    } catch (_) {
      // Nothing to clear.
    }
    try {
      final streamDir = await _streamCacheDir();
      if (streamDir != null && await streamDir.exists()) {
        await streamDir.delete(recursive: true);
      }
    } catch (_) {
      // Files in use stay until the next prune.
    }
    _invalidateStorage();
    notifyListeners();
  }

  /// Inserts a track right after the current one.
  Future<void> playNext(Track track) async {
    var insertAt = queueIndex + 1;
    if (insertAt <= 0 || insertAt > queue.length) {
      insertAt = queue.isEmpty ? 0 : queue.length;
    }
    queue.insert(insertAt, track);
    if (!library.any((t) => t.id == track.id)) {
      library.add(track);
      _libraryIndex[track.id] = library.length - 1;
      _lowerTitles[track.id] = track.title.toLowerCase();
    }
    queueVersion++;
    unawaited(_saveLibrary());
    unawaited(_invalidateGapless());
    await _saveQueue();
    notifyListeners();
  }

  /// Adds several tracks to Favorites in one write.
  Future<void> addManyToFavorites(List<Track> tracks) async {
    var favorite = favoritesPlaylist;
    if (favorite == null) {
      favorite = Playlist(id: 'favorites', name: 'Favorites');
      playlists.insert(0, favorite);
    }
    for (final track in tracks) {
      favorite.add(track);
    }
    await _savePlaylists();
    notifyListeners();
  }

  /// Adds several tracks to any playlist in one write.
  Future<void> addTracksToPlaylist(
    Playlist playlist,
    List<Track> tracks,
  ) async {
    for (final track in tracks) {
      playlist.add(track);
    }
    await _savePlaylists();
    notifyListeners();
  }

  /// Saves the current queue as a new playlist.
  Future<void> saveQueueAsPlaylist(String name) async {
    final playlist = await createPlaylist(name);
    for (final track in queue) {
      playlist.add(track);
    }
    await _savePlaylists();
    notifyListeners();
  }

  /// Stops playback and empties the queue.
  Future<void> clearQueue() async {
    await player.stop();
    _sourceLoaded = false;
    _gaplessActive = false;
    _gaplessSignature = const <String>[];
    queue = <Track>[];
    queueVersion++;
    queueIndex = -1;
    _cachedItems.clear();
    _lastSyncKey = '';
    unawaited(_saveQueue());
    notifyListeners();
  }

  void addToQueue(VideoResult video) {
    final track = Track.remote(
      videoId: video.videoId,
      title: video.title,
      author: video.author,
      thumbnailUrl: video.thumbnailUrl,
      durationSeconds: video.durationSeconds,
    );
    if (queue.any((t) => t.id == track.id)) {
      return;
    }
    if (!library.any((t) => t.id == track.id)) {
      library.add(track);
      _libraryIndex[track.id] = library.length - 1;
      _lowerTitles[track.id] = track.title.toLowerCase();
      unawaited(_saveLibrary());
    }
    queue.add(track);
    queueVersion++;
    notifyListeners();
  }

  List<Track> downloadedTracks() {
    return library.where((t) => t.isDownloaded).toList();
  }

  Future<void> downloadVideo(
    VideoResult video, {
    void Function(int received, int total)? onProgress,
  }) async {
    final videoId = video.videoId;
    final url = await streamService.resolveAudioUrl(videoId);
    final path = await downloadService.downloadTo(
      url,
      videoId,
      onProgress: onProgress,
    );
    await _commitDownload(video, path);
  }

  /// Downloads several tracks one at a time. One failure does not cancel the
  /// rest. Returns the number of tracks saved.
  Future<int> downloadVideos(
    List<VideoResult> videos, {
    void Function(int done, int total, String title)? onProgress,
  }) async {
    var saved = 0;
    for (var i = 0; i < videos.length; i++) {
      final video = videos[i];
      try {
        await downloadVideo(video);
        saved++;
      } catch (e) {
        debugPrint('download failed for ${video.videoId}: $e');
      }
      onProgress?.call(i + 1, videos.length, video.title);
    }
    return saved;
  }

  Future<void> _commitDownload(VideoResult video, String path) async {
    final videoId = video.videoId;
    final existing = library.indexWhere((t) => t.id == 'yt:$videoId');
    if (existing >= 0) {
      library[existing] = library[existing].copyWithDownload(path);
      final q = queue.indexWhere((t) => t.id == 'yt:$videoId');
      if (q >= 0) {
        queue[q] = queue[q].copyWithDownload(path);
      }
    } else {
      final track = Track.remote(
        videoId: videoId,
        title: video.title,
        author: video.author,
        thumbnailUrl: video.thumbnailUrl,
        durationSeconds: video.durationSeconds,
      ).copyWithDownload(path);
      library.add(track);
      _libraryIndex[track.id] = library.length - 1;
      _lowerTitles[track.id] = track.title.toLowerCase();
    }
    _invalidateStorage();
    await _saveLibrary();
    notifyListeners();
  }

  /// Downloads the current online track to disk. Radio streams are skipped.
  Future<void> downloadCurrent() async {
    final track = current;
    if (track == null) {
      return;
    }
    await enqueueDownloads(<Track>[track]);
  }

  /// Shares every downloaded file, or copies them into [directory] when it is
  /// given. Returns how many files were handled.
  Future<int> exportDownloads({String? directory}) async {
    final paths = downloadedTracks()
        .map((track) => track.downloadPath)
        .whereType<String>()
        .where((path) => File(path).existsSync())
        .toList();
    if (paths.isEmpty) {
      return 0;
    }
    if (directory == null || directory.isEmpty) {
      try {
        await SharePlus.instance.share(
          ShareParams(
            files: paths.map(XFile.new).toList(),
            subject: 'Niusic downloads',
          ),
        );
      } catch (_) {
        // Share sheet not available.
      }
      return paths.length;
    }
    var copied = 0;
    for (final path in paths) {
      try {
        final name = path.split(RegExp(r'[\\/]')).last;
        await File(path).copy('$directory${Platform.pathSeparator}$name');
        copied++;
      } catch (_) {
        // Skip files that cannot be copied.
      }
    }
    return copied;
  }

  Future<void> deleteDownload(Track track) async {
    await downloadService.deleteFile(track.downloadPath);
    // copyWith treats null as "keep", so clearing needs an explicit flag.
    var cleared = track.copyWith(clearDownload: true);
    final li = library.indexWhere((t) => t.id == track.id);
    if (li >= 0) {
      cleared = library[li].copyWith(clearDownload: true);
      library[li] = cleared;
    }
    final q = queue.indexWhere((t) => t.id == track.id);
    if (q >= 0) {
      queue[q] = cleared;
    }
    _invalidateStorage();
    await _saveLibrary();
    notifyListeners();
  }

  Future<void> setAudioQuality(String value) async {
    streamService.audioQuality = value;
    final prefs = await _getPrefs();
    await prefs.setString(_keyQuality, value);
    notifyListeners();
  }

  void moveQueueItem(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= queue.length || newIndex < 0) {
      return;
    }
    var target = newIndex;
    if (oldIndex < newIndex) {
      target = newIndex - 1;
    }
    final item = queue.removeAt(oldIndex);
    queue.insert(target, item);
    if (queueIndex == oldIndex) {
      queueIndex = target;
    } else if (oldIndex < queueIndex && target >= queueIndex) {
      queueIndex--;
    } else if (oldIndex > queueIndex && target <= queueIndex) {
      queueIndex++;
    }
    queueVersion++;
    unawaited(_invalidateGapless());
    unawaited(_saveQueue());
    notifyListeners();
  }

  final List<({int index, Track track})> _queueUndo =
      <({int index, Track track})>[];

  bool get canUndoQueueRemove => _queueUndo.isNotEmpty;

  /// Puts the last removed queue item back at its old position.
  Future<void> undoQueueRemove() async {
    if (_queueUndo.isEmpty) {
      return;
    }
    final entry = _queueUndo.removeLast();
    final index = entry.index.clamp(0, queue.length);
    queue.insert(index, entry.track);
    if (queueIndex < 0) {
      queueIndex = 0;
    } else if (index <= queueIndex) {
      queueIndex++;
    }
    queueVersion++;
    unawaited(_invalidateGapless());
    await _saveQueue();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    historyIds.clear();
    await _saveHistory();
    notifyListeners();
  }

  Future<void> _saveSearchHistory() async {
    final prefs = await _getPrefs();
    await prefs.setString(_keySearchHistory, jsonEncode(searchHistory));
  }

  /// Remembers a query for the Stream tab, newest first, at most 12.
  Future<void> addSearchQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return;
    }
    searchHistory.removeWhere(
      (item) => item.toLowerCase() == trimmed.toLowerCase(),
    );
    searchHistory.insert(0, trimmed);
    if (searchHistory.length > 12) {
      searchHistory.length = 12;
    }
    await _saveSearchHistory();
    notifyListeners();
  }

  Future<void> removeSearchQuery(String query) async {
    searchHistory.remove(query);
    await _saveSearchHistory();
    notifyListeners();
  }

  Future<void> clearSearchHistory() async {
    searchHistory.clear();
    await _saveSearchHistory();
    notifyListeners();
  }

  void removeQueueItem(int index) {
    if (index < 0 || index >= queue.length) {
      return;
    }
    final wasCurrent = index == queueIndex;
    final removed = queue[index];
    queue.removeAt(index);
    if (queue.isEmpty) {
      queueIndex = -1;
      _gaplessActive = false;
      _gaplessSignature = const <String>[];
      _sourceLoaded = false;
      queueVersion++;
      unawaited(player.stop());
      unawaited(_saveQueue());
      notifyListeners();
      return;
    }
    if (wasCurrent) {
      // The removed track was playing. Point at its successor and actually
      // switch playback so the UI, audio, and stats all agree.
      queueIndex = index >= queue.length ? queue.length - 1 : index;
      queueVersion++;
      unawaited(_saveQueue());
      unawaited(playAt(queueIndex));
      return;
    }
    _queueUndo.add((index: index, track: removed));
    if (_queueUndo.length > 20) {
      _queueUndo.removeAt(0);
    }
    if (index < queueIndex) {
      queueIndex--;
    }
    queueVersion++;
    unawaited(_invalidateGapless());
    unawaited(_saveQueue());
    notifyListeners();
  }

  void setSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    _fadeTimer?.cancel();
    sleepMinutes = minutes;
    if (minutes != null && minutes > 0) {
      sleepDeadline = DateTime.now().add(Duration(minutes: minutes));
      _armSleepTimers();
      unawaited(_saveSleepDeadline());
    } else {
      sleepDeadline = null;
      unawaited(_saveSleepDeadline());
      unawaited(player.setVolume(volume));
    }
    notifyListeners();
  }

  /// (Re)arms the timers from [sleepDeadline]. Called when the user sets a
  /// timer and when a saved deadline is restored after a restart.
  void _armSleepTimers() {
    final deadline = sleepDeadline;
    if (deadline == null) {
      return;
    }
    final now = DateTime.now();
    final remaining = deadline.difference(now);
    if (remaining <= Duration.zero) {
      _finishSleepTimer();
      return;
    }
    sleepMinutes = remainingSleepMinutes(deadline, now);
    if (sleepFade && remaining > const Duration(seconds: 10)) {
      _fadeTimer = Timer(
        remaining - const Duration(seconds: 10),
        _startSleepFade,
      );
    } else if (sleepFade && shouldStartFade(deadline, now)) {
      _startSleepFade();
    }
    _sleepTimer = Timer(remaining, _finishSleepTimer);
  }

  void _finishSleepTimer() {
    if (isPlaying) {
      unawaited(player.pause());
    }
    sleepMinutes = null;
    sleepDeadline = null;
    // Restore the user's volume after the fade out.
    unawaited(player.setVolume(volume));
    unawaited(_saveSleepDeadline());
    notifyListeners();
  }

  Future<void> _saveSleepDeadline() async {
    final prefs = await _getPrefs();
    final deadline = sleepDeadline;
    if (deadline == null) {
      await prefs.remove(_keySleepDeadline);
    } else {
      await prefs.setInt(_keySleepDeadline, deadline.millisecondsSinceEpoch);
    }
  }

  void _startSleepFade() {
    var tick = 0;
    _fadeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      tick++;
      unawaited(player.setVolume((volume * (1 - tick / 10)).clamp(0.0, 1.0)));
      if (tick >= 10) {
        timer.cancel();
      }
    });
  }

  Future<void> setSleepFade(bool value) async {
    sleepFade = value;
    final prefs = await _getPrefs();
    await prefs.setBool(_keySleepFade, value);
    notifyListeners();
  }

  Future<void> playRadioFor(Track track) async {
    final videoId = track.videoId;
    List<VideoResult> candidates = <VideoResult>[];
    if (videoId != null) {
      try {
        candidates = await streamService.related(videoId);
      } catch (_) {
        candidates = <VideoResult>[];
      }
    }
    if (candidates.isEmpty) {
      try {
        candidates = await streamService.search(
          '${track.title} ${track.author ?? ''}'.trim(),
        );
      } catch (_) {
        // Offline or every provider failed. The caller keeps the queue.
        candidates = <VideoResult>[];
      }
    }
    final seen = <String>{track.id};
    var added = 0;
    for (final v in candidates) {
      if (added >= 5) {
        break;
      }
      final id = 'yt:${v.videoId}';
      if (seen.contains(id)) {
        continue;
      }
      seen.add(id);
      addToQueue(v);
      added++;
    }
  }

  Future<void> setSkipSilence(bool value) async {
    skipSilence = value;
    try {
      await player.setSkipSilenceEnabled(value);
    } catch (_) {
      // Not supported on this platform.
    }
    final prefs = await _getPrefs();
    await prefs.setBool(_keySkipSilence, value);
    notifyListeners();
  }

  Future<void> setPitch(double value) async {
    pitch = value.clamp(0.5, 2.0).toDouble();
    try {
      await player.setPitch(pitch);
    } catch (_) {
      // Not supported on this platform.
    }
    final prefs = await _getPrefs();
    await prefs.setDouble(_keyPitch, pitch);
    notifyListeners();
  }

  Future<void> setCacheOnlineAudio(bool value) async {
    cacheOnlineAudio = value;
    final prefs = await _getPrefs();
    await prefs.setBool(_keyCacheOnline, value);
    notifyListeners();
  }

  Future<void> setImmersivePlayer(bool value) async {
    immersivePlayer = value;
    final prefs = await _getPrefs();
    await prefs.setBool(_keyImmersive, value);
    notifyListeners();
  }

  Future<void> setLibraryGrid(bool value) async {
    libraryGrid = value;
    final prefs = await _getPrefs();
    await prefs.setBool(_keyLibraryGrid, value);
    notifyListeners();
  }

  Future<void> setPlaylistCover(Playlist playlist, String trackId) async {
    playlist.coverTrackId = trackId;
    await _savePlaylists();
    notifyListeners();
  }

  Future<void> setThemeFromArt(bool value) async {
    themeFromArt = value;
    final prefs = await _getPrefs();
    await prefs.setBool(_keyThemeFromArt, value);
    notifyListeners();
  }

  Future<void> setSleepUntilEnd(bool value) async {
    sleepUntilEnd = value;
    final prefs = await _getPrefs();
    await prefs.setBool(_keySleepUntilEnd, value);
    notifyListeners();
  }

  Future<void> setTextScale(double value) async {
    textScale = value.clamp(0.85, 1.5).toDouble();
    final prefs = await _getPrefs();
    await prefs.setDouble(_keyTextScale, textScale);
    notifyListeners();
  }

  Future<void> setReduceMotion(bool value) async {
    reduceMotion = value;
    final prefs = await _getPrefs();
    await prefs.setBool(_keyReduceMotion, value);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    onboardingDone = true;
    final prefs = await _getPrefs();
    await prefs.setBool(_keyOnboardingDone, true);
    notifyListeners();
  }

  /// A locally generated mix from play counts and listening history.
  List<Track> dailyMix({int limit = 20}) {
    final seen = <String>{};
    final out = <Track>[];
    for (final track in [
      ...topPlayed(limit: limit),
      ...recentTracks(),
      ...library,
    ]) {
      if (seen.add(track.id)) {
        out.add(track);
      }
      if (out.length >= limit) break;
    }
    return out;
  }

  /// Imports songs from an exported streaming library. Each song is matched
  /// to the local library first, then to YouTube, and added to a new playlist.
  /// Returns how many were matched or failed, plus the playlist.
  Future<({int matched, int failed, Playlist? playlist})> importExternalSongs(
    List<ImportedSong> songs, {
    String? playlistName,
    void Function(int done, int total)? onProgress,
  }) async {
    if (songs.isEmpty) {
      return (matched: 0, failed: 0, playlist: null);
    }
    _importCancelled = false;
    final playlist = await createPlaylist(playlistName ?? 'Imported');
    final byKey = <String, Track>{
      for (final track in library)
        '${track.title.toLowerCase()}|${(track.author ?? '').toLowerCase()}':
            track,
    };
    // Results are collected by index so the playlist keeps the source order
    // even when matches finish out of order.
    final matchedTracks = List<Track?>.filled(songs.length, null);
    var failed = 0;
    var done = 0;
    await forEachConcurrent(
      songs,
      (song, index) async {
        try {
          Track? track = byKey[song.key];
          if (track == null) {
            var found = await streamService.search(
              '${song.title} ${song.artist}'.trim(),
              maxResults: 5,
            );
            if (found.isEmpty) {
              // Retry without "(feat ...)", "[Official Video]" and friends.
              final cleaned = cleanSearchTitle(song.title);
              if (cleaned != song.title) {
                found = await streamService.search(
                  '$cleaned ${song.artist}'.trim(),
                  maxResults: 5,
                );
              }
            }
            if (found.isNotEmpty) {
              // Pick the candidate whose title and duration fit best instead
              // of trusting the first result.
              final best = bestMatchIndex(
                song,
                <({String title, String author, int? durationSeconds})>[
                  for (final video in found)
                    (
                      title: video.title,
                      author: video.author,
                      durationSeconds: video.durationSeconds,
                    ),
                ],
              );
              final video = found[best < 0 ? 0 : best];
              final created = Track.remote(
                videoId: video.videoId,
                title: song.title.isEmpty ? video.title : song.title,
                author: song.artist.isEmpty ? video.author : song.artist,
                thumbnailUrl: video.thumbnailUrl,
                durationSeconds: video.durationSeconds,
              );
              if (library.indexWhere((t) => t.id == created.id) < 0) {
                library.add(created);
                _libraryIndex[created.id] = library.length - 1;
                _lowerTitles[created.id] = created.title.toLowerCase();
              }
              track = created;
              byKey[song.key] = created;
            }
          }
          matchedTracks[index] = track;
          if (track == null) failed++;
        } catch (_) {
          failed++;
        }
        done++;
        onProgress?.call(done, songs.length);
      },
      concurrency: 3,
      isCancelled: () => _importCancelled,
    );
    var matched = 0;
    for (final track in matchedTracks) {
      if (track != null) {
        final before = playlist.length;
        playlist.add(track);
        // Count only what actually entered the playlist, so duplicates are
        // not reported as matched twice.
        if (playlist.length > before) matched++;
      }
    }
    if (matched == 0) {
      playlists.remove(playlist);
    } else {
      playlist.coverTrackId ??= playlist.trackIds.first;
    }
    await _saveLibrary();
    await _savePlaylists();
    notifyListeners();
    return (
      matched: matched,
      failed: failed,
      playlist: matched == 0 ? null : playlist,
    );
  }

  /// Plays [track] if it is already queued. Otherwise starts it with
  /// [context] as the new queue, so next and previous keep working.
  Future<void> playOrStart(Track track, {List<Track>? context}) async {
    final index = queueIndexOf(track);
    if (index >= 0) {
      await playAt(index);
      return;
    }
    final source = context ?? <Track>[track];
    final start = source.indexWhere((t) => t.id == track.id);
    await playTracksNow(start >= 0 ? source.sublist(start) : <Track>[track]);
  }

  /// Replaces the queue and starts the first track.
  Future<void> playTracksNow(List<Track> tracks) async {
    if (tracks.isEmpty) return;
    _shufflePlayed.clear();
    queue = List<Track>.of(tracks);
    queueIndex = 0;
    queueVersion++;
    await _saveQueue();
    await playAt(0);
  }

  Future<void> setCarMode(bool value) async {
    carMode = value;
    final prefs = await _getPrefs();
    await prefs.setBool(_keyCarMode, value);
    notifyListeners();
  }

  Future<Uint8List?> albumArt(int albumId) async {
    if (albumArtCache.containsKey(albumId)) {
      return albumArtCache[albumId];
    }
    final bytes = await scannerService.getAlbumArt(albumId);
    // Do not cache a miss. The first query can run before the media
    // permission is granted, and a cached null would hide the art for the
    // rest of the session.
    if (bytes != null && bytes.isNotEmpty) {
      albumArtCache[albumId] = bytes;
    }
    return bytes;
  }

  /// Persists decoded artwork to a temp file so native decoding happens once
  /// per album, even across app restarts. The in-memory map still handles the
  /// common case inside one session.
  Future<String?> albumArtPath(int albumId) async {
    final bytes = await albumArt(albumId);
    if (bytes == null || bytes.isEmpty) {
      return null;
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/niusic_art_$albumId.jpg');
    if (!await file.exists()) {
      await file.writeAsBytes(bytes, flush: true);
    }
    return file.path;
  }

  /// Retries the current track after a playback error.
  Future<void> retryPlayback() async {
    lastError = null;
    final index = queueIndex >= 0 && queueIndex < queue.length
        ? queueIndex
        : (queue.isEmpty ? -1 : 0);
    if (index < 0) {
      notifyListeners();
      return;
    }
    await playAt(index);
  }

  /// Newest tracks by scan date, for the Home shelf.
  List<Track> recentlyAdded({int limit = 10}) {
    final list = library.where((track) => track.dateAdded != null).toList()
      ..sort((a, b) => b.dateAdded!.compareTo(a.dateAdded!));
    return list.take(limit).toList();
  }

  List<MapEntry<String, int>> topArtists({int limit = 5}) {
    final counts = <String, int>{};
    final byId = <String, Track>{for (final track in library) track.id: track};
    for (final entry in playCounts.entries) {
      final track = byId[entry.key];
      if (track == null) continue;
      final artist = track.author ?? 'Unknown';
      counts[artist] = (counts[artist] ?? 0) + entry.value;
    }
    final list = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list.take(limit).toList();
  }

  List<MapEntry<String, int>> topAlbums({int limit = 5}) {
    final counts = <String, int>{};
    final byId = <String, Track>{for (final track in library) track.id: track};
    for (final entry in playCounts.entries) {
      final track = byId[entry.key];
      if (track == null) continue;
      final album = track.album ?? 'Unknown album';
      counts[album] = (counts[album] ?? 0) + entry.value;
    }
    final list = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list.take(limit).toList();
  }

  Future<void> setTrackMood(String id, String mood) async {
    trackMoods[id] = mood;
    final prefs = await _getPrefs();
    await prefs.setString(_keyMoods, jsonEncode(trackMoods));
    notifyListeners();
  }

  Map<String, dynamic>? cachedLyrics(String title, String artist) {
    return lyricsCache['$title|$artist'];
  }

  Future<void> cacheLyrics(
    String title,
    String artist,
    Map<String, dynamic> data,
  ) async {
    lyricsCache['$title|$artist'] = data;
    final prefs = await _getPrefs();
    await prefs.setString(_keyLyricsCache, jsonEncode(lyricsCache));
  }

  /// Stores the user's sync offset for cached lyrics, in seconds.
  Future<void> setLyricsOffset(
    String title,
    String artist,
    double seconds,
  ) async {
    final key = '$title|$artist';
    final data = lyricsCache[key];
    if (data == null) {
      return;
    }
    lyricsCache[key] = <String, dynamic>{...data, 'offset': seconds};
    final prefs = await _getPrefs();
    await prefs.setString(_keyLyricsCache, jsonEncode(lyricsCache));
  }

  /// Fetches and stores lyrics for library tracks that have none cached.
  /// Returns the number of lyrics newly saved. [onProgress] reports the count
  /// processed so far and the total in the batch.
  Future<int> cacheLyricsForLibrary({
    void Function(int done, int total)? onProgress,
    int limit = 50,
  }) async {
    final pending = <Track>[];
    for (final track in library) {
      if (track.videoId?.startsWith('radio:') ?? false) {
        continue;
      }
      final artist = track.author ?? '';
      if (cachedLyrics(track.title, artist) != null) {
        continue;
      }
      pending.add(track);
      if (pending.length >= limit) {
        break;
      }
    }
    var saved = 0;
    for (var i = 0; i < pending.length; i++) {
      final track = pending[i];
      try {
        final result = await lyricsService.fetch(
          track.title,
          track.author ?? '',
        );
        if (result != null) {
          await cacheLyrics(track.title, track.author ?? '', <String, dynamic>{
            'title': result.title,
            'artist': result.artist,
            'plain': result.plainLyrics,
            'synced': result.syncedLyrics,
          });
          saved++;
        }
      } catch (_) {
        // A failed lookup only skips this track, the batch continues.
      }
      onProgress?.call(i + 1, pending.length);
    }
    return saved;
  }

  Future<void> saveQueuePreset(String name) async {
    queuePresets.add(
      QueuePreset(
        name: name.trim().isEmpty ? 'Preset' : name.trim(),
        ids: queue.map((track) => track.id).toList(),
      ),
    );
    final prefs = await _getPrefs();
    await prefs.setString(
      _keyQueuePresets,
      jsonEncode(queuePresets.map((preset) => preset.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> loadQueuePreset(int index) async {
    if (index < 0 || index >= queuePresets.length) return;
    final byId = <String, Track>{for (final track in library) track.id: track};
    final ids = queuePresets[index].ids;
    final restored = ids.map((id) => byId[id]).whereType<Track>().toList();
    if (restored.isEmpty) return;
    queue = restored;
    queueIndex = 0;
    queueVersion++;
    await _saveQueue();
    await playAt(0);
  }

  Future<void> deleteQueuePreset(int index) async {
    if (index < 0 || index >= queuePresets.length) return;
    queuePresets.removeAt(index);
    final prefs = await _getPrefs();
    await prefs.setString(
      _keyQueuePresets,
      jsonEncode(queuePresets.map((preset) => preset.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> setSkipIntro(int seconds) async {
    skipIntroSeconds = seconds.clamp(0, 120);
    final prefs = await _getPrefs();
    await prefs.setInt(_keySkipIntro, skipIntroSeconds);
    notifyListeners();
  }

  Future<void> setSkipOutro(int seconds) async {
    skipOutroSeconds = seconds.clamp(0, 120);
    final prefs = await _getPrefs();
    await prefs.setInt(_keySkipOutro, skipOutroSeconds);
    notifyListeners();
  }

  Future<void> setBufferPreset(int value) async {
    bufferPreset = value.clamp(0, 2);
    final prefs = await _getPrefs();
    await prefs.setInt(_keyBufferPreset, bufferPreset);
    notifyListeners();
  }

  Future<void> setFocusMode(bool value) async {
    focusMode = value;
    final prefs = await _getPrefs();
    await prefs.setBool(_keyFocusMode, value);
    notifyListeners();
  }

  Future<void> setEndAction(String value) async {
    endAction = value;
    final prefs = await _getPrefs();
    await prefs.setString(_keyEndAction, value);
    notifyListeners();
  }

  Future<void> setTrackGain(Track track, double dB) async {
    replayGains[track.id] = dB;
    final prefs = await _getPrefs();
    await prefs.setString(_keyReplayGain, jsonEncode(replayGains));
    _applySessionPrefs();
    notifyListeners();
  }

  double get effectiveGain {
    final cur = current;
    if (cur == null) return 1;
    final db = replayGains[cur.id] ?? 0;
    // Convert dB to linear gain, clamp to avoid clipping.
    return (volume * pow(10, db / 20).toDouble()).clamp(0.0, 1.0);
  }

  void markAbLoopA() {
    final cur = current;
    if (cur == null) return;
    if (abLoopTrackId != cur.id) {
      abLoopA = null;
      abLoopB = null;
    }
    abLoopTrackId = cur.id;
    abLoopA = position.inSeconds;
    if (abLoopB != null && abLoopB! <= abLoopA!) abLoopB = null;
    _saveAbLoop();
    notifyListeners();
  }

  void markAbLoopB() {
    final cur = current;
    if (cur == null || abLoopTrackId != cur.id || abLoopA == null) return;
    abLoopB = position.inSeconds;
    if (abLoopB! <= abLoopA!) abLoopB = null;
    _saveAbLoop();
    notifyListeners();
  }

  void clearAbLoop() {
    abLoopTrackId = null;
    abLoopA = null;
    abLoopB = null;
    _saveAbLoop();
    notifyListeners();
  }

  Future<void> _saveAbLoop() async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _keyAbLoop,
      jsonEncode(<String, dynamic>{
        'id': abLoopTrackId,
        'a': abLoopA,
        'b': abLoopB,
      }),
    );
  }

  bool get abLoopActive =>
      abLoopTrackId != null &&
      abLoopA != null &&
      abLoopB != null &&
      abLoopTrackId == current?.id;

  Future<void> setEqPreset(String preset) async {
    eqPreset = preset;
    final prefs = await _getPrefs();
    await prefs.setString(_keyEqPreset, preset);
    await _applyEqPreset(preset);
    notifyListeners();
  }

  /// Stores the current band gains as a named custom preset.
  Future<void> saveCustomEqPreset(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    customEqPresets[trimmed] = List<double>.of(equalizerGains);
    final prefs = await _getPrefs();
    await prefs.setString(_keyCustomEqPresets, jsonEncode(customEqPresets));
    eqPreset = 'custom:$trimmed';
    await prefs.setString(_keyEqPreset, eqPreset);
    notifyListeners();
  }

  Future<void> deleteCustomEqPreset(String name) async {
    customEqPresets.remove(name);
    final prefs = await _getPrefs();
    await prefs.setString(_keyCustomEqPresets, jsonEncode(customEqPresets));
    if (eqPreset == 'custom:$name') {
      await setEqPreset('flat');
    } else {
      notifyListeners();
    }
  }

  Future<void> _applyEqPreset(String preset) async {
    if (!Platform.isAndroid) return;
    try {
      final params = await equalizer.parameters;
      final count = params.bands.length;
      double at(int i) => count <= 1 ? 0 : i / (count - 1);
      // Absolute curves. The old code added the preset on top of the current
      // gains, so tapping the same preset again kept stacking the boost.
      final presets = <String, List<double>>{
        'flat': List<double>.filled(count, 0),
        'bass': [for (var i = 0; i < count; i++) 6 * (1 - at(i))],
        'vocal': [
          for (var i = 0; i < count; i++) 4 * (1 - (2 * at(i) - 1).abs()) - 1,
        ],
        'rock': [for (var i = 0; i < count; i++) 4 * (2 * at(i) - 1).abs()],
        'jazz': [
          for (var i = 0; i < count; i++) 1 + 2 * (1 - (2 * at(i) - 1).abs()),
        ],
      };
      List<double>? target;
      if (preset.startsWith('custom:')) {
        target = customEqPresets[preset.substring(7)];
      }
      target ??= presets[preset] ?? presets['flat']!;
      final curve = target;
      for (var i = 0; i < params.bands.length; i++) {
        final raw = i < curve.length ? curve[i] : 0.0;
        final gain = raw.clamp(params.minDecibels, params.maxDecibels);
        equalizerGains[i] = gain;
        await params.bands[i].setGain(gain);
      }
      await _saveEqualizerGains();
    } catch (_) {
      // Effects not ready yet.
    }
  }

  bool isFavoriteStation(String uuid) =>
      favoriteStations.any((t) => t.videoId == 'radio:$uuid');

  Future<void> toggleFavoriteStation(RadioStation station) async {
    final id = 'radio:${station.stationUuid}';
    final existing = favoriteStations.where((t) => t.videoId == id).toList();
    if (existing.isNotEmpty) {
      for (final track in existing) {
        favoriteStations.remove(track);
      }
    } else {
      favoriteStations.add(
        Track.remote(
          videoId: id,
          title: station.name,
          author: station.country ?? station.codec,
          thumbnailUrl: station.favicon,
          url: station.streamUrl,
        ),
      );
    }
    final prefs = await _getPrefs();
    await prefs.setString(
      _keyFavoriteStations,
      jsonEncode(favoriteStations.map((t) => t.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> setPlaybackRate(double value) async {
    playbackRate = value.clamp(0.5, 2.0);
    await player.setSpeed(playbackRate);
    final prefs = await _getPrefs();
    await prefs.setDouble(_keyRate, playbackRate);
    notifyListeners();
  }

  Future<void> setAccent(String value) async {
    accent = value;
    final prefs = await _getPrefs();
    await prefs.setString(_keyAccent, value);
    notifyListeners();
  }

  Future<int> totalDownloadBytes() async {
    var total = 0;
    for (final track in library) {
      if (track.isDownloaded) {
        total += await downloadService.sizeOf(track.downloadPath);
      }
    }
    return total;
  }

  Future<void> clearDownloads() async {
    final tracks = downloadedTracks();
    for (final track in tracks) {
      await deleteDownload(track);
    }
  }

  // ---- Spotify account -------------------------------------------------

  /// Client ID from the user's Spotify developer app. Not a secret.
  String spotifyClientId = '';

  /// Access and refresh token. Kept in the platform keystore, never in
  /// SharedPreferences or backups.
  OAuthToken? spotifyToken;

  /// Display name of the connected account, shown in Settings.
  String spotifyAccountName = '';

  bool get spotifyConnected => spotifyToken != null;

  /// Set while the user cancels a long import.
  bool _importCancelled = false;

  void cancelImport() {
    _importCancelled = true;
  }

  Future<void> setSpotifyClientId(String id) async {
    spotifyClientId = id.trim();
    final prefs = await _getPrefs();
    await prefs.setString(_keySpotifyClientId, spotifyClientId);
    notifyListeners();
  }

  Future<void> _loadSpotifyToken() async {
    final raw = await _secureStore.read(_spotifyTokenKey);
    if (raw == null || raw.isEmpty) {
      return;
    }
    try {
      spotifyToken = OAuthToken.fromStoredJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      notifyListeners();
    } catch (_) {
      // Corrupt entry, ignore.
    }
  }

  Future<void> _storeSpotifyToken(OAuthToken token) async {
    spotifyToken = token;
    await _secureStore.write(_spotifyTokenKey, jsonEncode(token.toJson()));
    notifyListeners();
  }

  Future<void> disconnectSpotify() async {
    spotifyToken = null;
    spotifyAccountName = '';
    await _secureStore.delete(_spotifyTokenKey);
    final prefs = await _getPrefs();
    await prefs.remove(_keySpotifyAccountName);
    notifyListeners();
  }

  // Pending OAuth redirect on Android, completed by the intent handler.
  Completer<String>? _oauthRedirect;
  // One login at a time: both providers use the same loopback port and the
  // same Android redirect completer.
  bool _loginInProgress = false;

  /// Runs the Spotify login. Uses a loopback server on desktop and a custom
  /// scheme on Android. Returns false when cancelled, unsupported, or not
  /// configured.
  Future<bool> connectSpotify() async {
    if (spotifyClientId.isEmpty || _loginInProgress) {
      return false;
    }
    OAuthToken? token;
    _loginInProgress = true;
    try {
      if (Platform.isAndroid) {
        token = await _androidSpotifyLogin();
      } else if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
        token = await runLoopbackLogin(
          authorizeEndpoint: SpotifyService.authorizeEndpoint,
          tokenEndpoint: SpotifyService.tokenEndpoint,
          clientId: spotifyClientId,
          redirectUri: SpotifyService.desktopRedirectUri,
          port: SpotifyService.desktopPort,
          scopes: SpotifyService.scopes,
        );
      }
    } catch (_) {
      // Port busy or browser unavailable.
      token = null;
    } finally {
      _loginInProgress = false;
    }
    if (token == null) {
      return false;
    }
    await _storeSpotifyToken(token);
    try {
      final name = await spotifyService.profileName(token.accessToken);
      if (name != null) {
        spotifyAccountName = name;
        final prefs = await _getPrefs();
        await prefs.setString(_keySpotifyAccountName, name);
        notifyListeners();
      }
    } catch (_) {
      // A missing profile name does not break the connection.
    }
    return true;
  }

  /// Opens the Spotify login in the browser and waits for the
  /// `niusic-oauth://callback` intent that MainActivity forwards back.
  Future<OAuthToken?> _androidSpotifyLogin() async {
    const redirect = 'niusic-oauth://callback';
    final pkce = generatePkce();
    final state = generateState();
    final url = buildAuthUrl(
      authorizeEndpoint: SpotifyService.authorizeEndpoint,
      clientId: spotifyClientId,
      redirectUri: redirect,
      state: state,
      challenge: pkce.challenge,
      scopes: SpotifyService.scopes,
    );
    final callback = await _awaitAndroidRedirect(url);
    final parsed = parseRedirect(callback ?? '');
    if (parsed == null || parsed.code == null || parsed.state != state) {
      return null;
    }
    try {
      return await spotifyService.completeLogin(
        code: parsed.code!,
        verifier: pkce.verifier,
        redirectUri: redirect,
        clientId: spotifyClientId,
      );
    } catch (_) {
      return null;
    }
  }

  /// Opens [url] in the Android browser and waits for the redirect intent.
  Future<String?> _awaitAndroidRedirect(String url) async {
    final completer = Completer<String>();
    _oauthRedirect = completer;
    try {
      await _intentChannel.invokeMethod<void>('openUrl', <String, String>{
        'url': url,
      });
      return await completer.future.timeout(
        const Duration(minutes: 5),
        onTimeout: () => '',
      );
    } catch (_) {
      return null;
    } finally {
      if (identical(_oauthRedirect, completer)) {
        _oauthRedirect = null;
      }
    }
  }

  /// Access token, refreshed when it is about to expire.
  Future<String?> validSpotifyToken() async {
    final token = spotifyToken;
    if (token == null) {
      return null;
    }
    if (!token.isExpired) {
      return token.accessToken;
    }
    if (token.refreshToken == null) {
      await disconnectSpotify();
      return null;
    }
    try {
      final refreshed = await spotifyService.refresh(token, spotifyClientId);
      await _storeSpotifyToken(refreshed);
      return refreshed.accessToken;
    } catch (_) {
      // The refresh token is no longer valid. Reflect that in the UI instead
      // of pretending the account is still connected.
      await disconnectSpotify();
      return null;
    }
  }

  /// Fetches the user's Spotify liked songs and imports them as a playlist.
  Future<({int matched, int failed, Playlist? playlist})> importSpotifyLiked({
    void Function(int done, int total)? onProgress,
  }) async {
    final token = await validSpotifyToken();
    if (token == null) {
      return (matched: 0, failed: 0, playlist: null);
    }
    final songs = await spotifyService.likedSongs(token);
    return importExternalSongs(
      songs,
      playlistName: 'Spotify Liked',
      onProgress: onProgress,
    );
  }

  // ---- Google / YouTube account ---------------------------------------

  String googleClientId = '';
  String googleClientSecret = '';
  OAuthToken? googleToken;
  String googleAccountName = '';

  bool get googleConnected => googleToken != null;

  Future<void> setGoogleConfig({
    required String clientId,
    required String clientSecret,
  }) async {
    googleClientId = clientId.trim();
    googleClientSecret = clientSecret.trim();
    final prefs = await _getPrefs();
    await prefs.setString(_keyGoogleClientId, googleClientId);
    // The secret is a credential, so it goes to the keystore.
    await _secureStore.write(_googleSecretKey, googleClientSecret);
    notifyListeners();
  }

  Future<void> _loadGoogleToken() async {
    googleClientSecret = await _secureStore.read(_googleSecretKey) ?? '';
    final raw = await _secureStore.read(_googleTokenKey);
    if (raw == null || raw.isEmpty) {
      return;
    }
    try {
      googleToken = OAuthToken.fromStoredJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      notifyListeners();
    } catch (_) {
      // Corrupt entry, ignore.
    }
  }

  Future<void> _storeGoogleToken(OAuthToken token) async {
    googleToken = token;
    await _secureStore.write(_googleTokenKey, jsonEncode(token.toJson()));
    notifyListeners();
  }

  Future<void> disconnectGoogle() async {
    final token = googleToken;
    if (token != null) {
      // Revoke at Google so the grant is gone, not just forgotten locally.
      await youtubeAccountService.revoke(
        token.refreshToken ?? token.accessToken,
      );
    }
    googleToken = null;
    googleAccountName = '';
    await _secureStore.delete(_googleTokenKey);
    final prefs = await _getPrefs();
    await prefs.remove(_keyGoogleAccountName);
    notifyListeners();
  }

  /// Runs the Google login. Desktop uses a loopback redirect, Android uses
  /// the shared `niusic-oauth://callback` scheme.
  Future<bool> connectGoogle() async {
    if (googleClientId.isEmpty || _loginInProgress) {
      return false;
    }
    OAuthToken? token;
    _loginInProgress = true;
    try {
      if (Platform.isAndroid) {
        token = await _androidGoogleLogin();
      } else if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
        const redirect = 'http://127.0.0.1:8888/callback';
        token = await runLoopbackLogin(
          authorizeEndpoint: YoutubeAccountService.authorizeEndpoint,
          tokenEndpoint: YoutubeAccountService.tokenEndpoint,
          clientId: googleClientId,
          clientSecret: googleClientSecret.isEmpty ? null : googleClientSecret,
          redirectUri: redirect,
          port: 8888,
          scopes: YoutubeAccountService.scopes,
          extraParams: YoutubeAccountService.authParams,
        );
      }
    } catch (_) {
      token = null;
    } finally {
      _loginInProgress = false;
    }
    if (token == null) {
      return false;
    }
    await _storeGoogleToken(token);
    try {
      final name = await youtubeAccountService.channelName(token.accessToken);
      if (name != null) {
        googleAccountName = name;
        final prefs = await _getPrefs();
        await prefs.setString(_keyGoogleAccountName, name);
        notifyListeners();
      }
    } catch (_) {
      // A missing channel name does not break the connection.
    }
    return true;
  }

  Future<OAuthToken?> _androidGoogleLogin() async {
    const redirect = 'niusic-oauth://callback';
    final pkce = generatePkce();
    final state = generateState();
    final url = buildAuthUrl(
      authorizeEndpoint: YoutubeAccountService.authorizeEndpoint,
      clientId: googleClientId,
      redirectUri: redirect,
      state: state,
      challenge: pkce.challenge,
      scopes: YoutubeAccountService.scopes,
      extraParams: YoutubeAccountService.authParams,
    );
    final callback = await _awaitAndroidRedirect(url);
    final parsed = parseRedirect(callback ?? '');
    if (parsed == null || parsed.code == null || parsed.state != state) {
      return null;
    }
    try {
      return await youtubeAccountService.completeLogin(
        code: parsed.code!,
        verifier: pkce.verifier,
        redirectUri: redirect,
        clientId: googleClientId,
        clientSecret: googleClientSecret,
      );
    } catch (_) {
      return null;
    }
  }

  Future<String?> validGoogleToken() async {
    final token = googleToken;
    if (token == null) {
      return null;
    }
    if (!token.isExpired) {
      return token.accessToken;
    }
    if (token.refreshToken == null) {
      await disconnectGoogle();
      return null;
    }
    try {
      final refreshed = await youtubeAccountService.refresh(
        token,
        googleClientId,
        googleClientSecret,
      );
      await _storeGoogleToken(refreshed);
      return refreshed.accessToken;
    } catch (_) {
      await disconnectGoogle();
      return null;
    }
  }

  /// Imports one YouTube playlist as a Niusic playlist.
  Future<({int matched, int failed, Playlist? playlist})> importGooglePlaylist(
    YoutubePlaylist source, {
    void Function(int done, int total)? onProgress,
  }) async {
    final token = await validGoogleToken();
    if (token == null) {
      return (matched: 0, failed: 0, playlist: null);
    }
    final songs = await youtubeAccountService.playlistItems(token, source.id);
    return importExternalSongs(
      songs,
      playlistName: source.name,
      onProgress: onProgress,
    );
  }

  Future<void> toggle() async {
    if (isPlaying) {
      await player.pause();
      return;
    }
    // After a restart the queue is restored but no source is loaded. Load
    // the restored current track instead of playing nothing.
    if (!_sourceLoaded) {
      if (queue.isEmpty) {
        return;
      }
      var target = queueIndex;
      if (target < 0 || target >= queue.length) {
        target = 0;
      }
      await playAt(target);
      return;
    }
    // A track that reached the end keeps the player at completed. Pressing
    // play must restart it instead of doing nothing.
    if (player.processingState == ProcessingState.completed) {
      await player.seek(Duration.zero);
    }
    await player.play();
  }

  Future<void> seek(Duration d) async {
    var target = d < Duration.zero ? Duration.zero : d;
    if (duration > Duration.zero && target > duration) {
      target = duration;
    }
    try {
      await player.seek(target);
    } catch (_) {
      // Live streams are not seekable.
    }
  }

  Future<void> seekRelative(int seconds) async {
    final target = position + Duration(seconds: seconds);
    if (target < Duration.zero) {
      await seek(Duration.zero);
      return;
    }
    await seek(target);
  }

  Future<void> adjustVolume(double delta) async {
    await setVolume(volume + delta);
  }

  Future<void> next({bool auto = false}) async {
    if (queue.isEmpty) {
      return;
    }
    if (auto && endAction == 'pause') {
      await player.pause();
      return;
    }
    if (auto && endAction == 'repeat') {
      await player.seek(Duration.zero);
      await player.play();
      return;
    }
    if (repeat == NiRepeatMode.one && auto) {
      await player.seek(Duration.zero);
      await player.play();
      return;
    }
    int nextIndex;
    if (shuffle) {
      // Remember what was already played in this shuffle cycle so repeat off
      // can actually finish instead of looping random tracks forever.
      if (queueIndex >= 0 && queueIndex < queue.length) {
        _shufflePlayed.add(queue[queueIndex].id);
      }
      var candidates = <int>[
        for (var i = 0; i < queue.length; i++)
          if (!_shufflePlayed.contains(queue[i].id)) i,
      ];
      if (candidates.isEmpty) {
        if (repeat == NiRepeatMode.all || !auto) {
          _shufflePlayed.clear();
          candidates = <int>[
            for (var i = 0; i < queue.length; i++)
              if (i != queueIndex) i,
          ];
          if (candidates.isEmpty) candidates = <int>[queueIndex];
        } else {
          await player.pause();
          return;
        }
      }
      nextIndex = candidates[_random.nextInt(candidates.length)];
    } else {
      final target = sequentialNextIndex(
        current: queueIndex,
        length: queue.length,
        repeatAll: repeat == NiRepeatMode.all,
        auto: auto,
      );
      if (target == null) {
        // End of the queue with repeat off: stop instead of replaying the
        // last track forever.
        await player.pause();
        return;
      }
      nextIndex = target;
    }
    await playAt(nextIndex);
  }

  Future<void> previous() async {
    if (queue.isEmpty) {
      return;
    }
    final prevIndex = previousIndex(
      current: queueIndex,
      length: queue.length,
      position: position,
    );
    if (prevIndex == queueIndex) {
      // Already past the restart threshold: restart this track.
      await player.seek(Duration.zero);
      await player.play();
      return;
    }
    await playAt(prevIndex);
  }

  /// [notify] is false while a slider is dragged. The audio volume updates
  /// immediately, but the whole app does not rebuild on every drag tick.
  Future<void> setVolume(double value, {bool notify = true}) async {
    volume = value.clamp(0, 1).toDouble();
    await player.setVolume(volume);
    _volumeTimer?.cancel();
    _volumeTimer = Timer(const Duration(milliseconds: 300), () async {
      final prefs = await _getPrefs();
      await prefs.setDouble(_keyVolume, volume);
    });
    if (notify) notifyListeners();
  }

  Future<void> setShuffleMode(bool value) async {
    shuffle = value;
    _shufflePlayed.clear();
    final prefs = await _getPrefs();
    await prefs.setBool(_keyShuffle, value);
    notifyListeners();
  }

  void toggleShuffle() {
    shuffle = !shuffle;
    unawaited(setShuffleMode(shuffle));
  }

  void cycleRepeat() {
    repeat =
        NiRepeatMode.values[(repeat.index + 1) % NiRepeatMode.values.length];
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    language = value;
    final prefs = await _getPrefs();
    await prefs.setString(_keyLanguage, value);
    notifyListeners();
  }

  Future<void> setTheme(ThemeChoice value) async {
    theme = value;
    final prefs = await _getPrefs();
    await prefs.setString(_keyTheme, value.name);
    notifyListeners();
  }

  Future<Playlist> createPlaylist(String name) async {
    final playlist = Playlist(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim().isEmpty ? 'Untitled' : name.trim(),
    );
    playlists.add(playlist);
    await _savePlaylists();
    notifyListeners();
    return playlist;
  }

  /// Creates a playlist whose tracks are computed from rules.
  Future<Playlist> createSmartPlaylist(
    String name,
    List<SmartRule> rules,
  ) async {
    final playlist = Playlist(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim().isEmpty ? 'Smart' : name.trim(),
      rules: rules,
    );
    playlists.add(playlist);
    await _savePlaylists();
    notifyListeners();
    return playlist;
  }

  Future<void> renamePlaylist(Playlist playlist, String name) async {
    playlist.name = name.trim();
    await _savePlaylists();
    notifyListeners();
  }

  Future<void> deletePlaylist(Playlist playlist) async {
    playlists.remove(playlist);
    await _savePlaylists();
    notifyListeners();
  }

  /// Reorders playlists. [oldIndex] and [newIndex] are relative to the
  /// reorderable list, which excludes the pinned Favorites playlist.
  void reorderPlaylists(int oldIndex, int newIndex) {
    final favorite = favoritesPlaylist;
    final normal = playlists.where((p) => p.id != 'favorites').toList();
    if (oldIndex < 0 ||
        oldIndex >= normal.length ||
        newIndex < 0 ||
        newIndex > normal.length) {
      return;
    }
    var target = newIndex;
    if (oldIndex < newIndex) {
      target = newIndex - 1;
    }
    final item = normal.removeAt(oldIndex);
    normal.insert(target, item);
    playlists
      ..clear()
      ..addAll([?favorite, ...normal]);
    unawaited(_savePlaylists());
    notifyListeners();
  }

  /// Replaces the queue with the playlist's tracks and starts playback.
  Future<void> playAllFromPlaylist(
    Playlist playlist, {
    bool shuffleAll = false,
  }) async {
    final tracks = tracksOfPlaylist(playlist);
    if (tracks.isEmpty) {
      return;
    }
    _shufflePlayed.clear();
    queue = tracks;
    queueIndex = 0;
    queueVersion++;
    if (shuffleAll) {
      // Persist it, otherwise the UI and the next launch disagree.
      await setShuffleMode(true);
    }
    await _saveQueue();
    await playAt(0);
  }

  Future<void> addToPlaylist(Playlist playlist, Track track) async {
    playlist.add(track);
    await _savePlaylists();
    notifyListeners();
  }

  Future<void> removeFromPlaylist(Playlist playlist, String id) async {
    playlist.removeId(id);
    await _savePlaylists();
    notifyListeners();
  }

  Future<void> clearAll() async {
    try {
      await player.stop();
    } catch (_) {
      // Platform player unavailable. The rest still has to be wiped.
    }
    _sourceLoaded = false;
    // Free downloaded audio files on disk before wiping metadata.
    for (final track in downloadedTracks()) {
      await downloadService.deleteFile(track.downloadPath);
    }
    library.clear();
    _libraryIndex.clear();
    _lowerTitles.clear();
    queue = <Track>[];
    queueVersion++;
    playlists.clear();
    historyIds.clear();
    queueIndex = -1;
    _cachedItems.clear();
    _lastSyncKey = '';
    _widgetTitle = null;
    _widgetArtist = null;
    _widgetPlaying = null;
    _widgetAlbum = null;
    _volumeTimer?.cancel();
    _equalizerTimer?.cancel();
    sleepDeadline = null;
    sleepMinutes = null;
    _sleepTimer?.cancel();
    _fadeTimer?.cancel();
    // The next playback applies the user volume again, so no player call here.
    playCounts.clear();
    // Every other piece of user content: metadata edits, moods, lyrics,
    // resume positions, gains, presets, stations, listening data, search
    // history, custom EQ, and the Home layout.
    metaTitle.clear();
    metaArtist.clear();
    metaAlbum.clear();
    trackMoods.clear();
    lyricsCache.clear();
    resumePositions.clear();
    replayGains.clear();
    queuePresets.clear();
    favoriteStations.clear();
    listenSecondsByDay.clear();
    trackListenSeconds.clear();
    lastPlayedAt.clear();
    searchHistory.clear();
    customEqPresets.clear();
    hiddenHomeSections.clear();
    homeSectionOrder = List<String>.of(homeSections);
    final prefs = await _getPrefs();
    for (final key in <String>[
      _keyPlayCounts,
      _keyMetaOverrides,
      _keyMoods,
      _keyLyricsCache,
      _keyResumePositions,
      _keyReplayGain,
      _keyQueuePresets,
      _keyFavoriteStations,
      _keyStats,
      _keyTrackStats,
      _keyLastPlayed,
      _keySearchHistory,
      _keyCustomEqPresets,
      _keyHiddenHome,
      _keyHomeOrder,
      _keySleepDeadline,
    ]) {
      await prefs.remove(key);
    }
    await _saveLibrary();
    await _savePlaylists();
    await _saveHistory();
    await _saveQueue();
    notifyListeners();
  }

  List<Track> recentTracks() {
    final byId = <String, Track>{for (final t in library) t.id: t};
    final result = <Track>[];
    for (final id in historyIds) {
      final track = byId[id];
      if (track != null) {
        result.add(track);
      }
    }
    return result;
  }

  Future<void> _saveLibrary() {
    return _saves.run('library', () async {
      final prefs = await _getPrefs();
      // Snapshot now: the library may change while an isolate encodes it.
      final snapshot = List<Track>.of(library);
      String payload;
      if (snapshot.length >= 300) {
        // Encoding thousands of tracks on the UI isolate causes jank.
        try {
          payload = await Isolate.run(
            () => jsonEncode(snapshot.map((t) => t.toJson()).toList()),
          );
        } catch (_) {
          // Isolates can be unavailable on constrained devices.
          payload = jsonEncode(snapshot.map((t) => t.toJson()).toList());
        }
      } else {
        payload = jsonEncode(snapshot.map((t) => t.toJson()).toList());
      }
      await prefs.setString(_keyLibraryV2, payload);
    });
  }

  Future<void> _savePlaylists() {
    return _saves.run('playlists', () async {
      final prefs = await _getPrefs();
      await prefs.setString(
        _keyPlaylists,
        jsonEncode(playlists.map((p) => p.toJson()).toList()),
      );
    });
  }

  Future<void> _saveHistory() {
    return _saves.run('history', () async {
      if (historyIds.length > _maxHistory) {
        historyIds.length = _maxHistory;
      }
      final prefs = await _getPrefs();
      await prefs.setString(_keyHistoryV2, jsonEncode(historyIds));
    });
  }

  @override
  void dispose() {
    _volumeTimer?.cancel();
    _equalizerTimer?.cancel();
    _scanDebounce?.cancel();

    unawaited(_scanSub?.cancel());
    unawaited(_playerStateSub?.cancel());
    unawaited(_positionSub?.cancel());
    unawaited(_durationSub?.cancel());
    unawaited(_errorSub?.cancel());
    unawaited(_icySub?.cancel());
    unawaited(_currentIndexSub?.cancel());
    unawaited(_noisySub?.cancel());
    positionNotifier.dispose();
    uiEpoch.dispose();
    unawaited(player.dispose());
    streamService.dispose();
    downloadService.dispose();
    lyricsService.dispose();
    chartService.dispose();
    suggestionsService.dispose();
    spotifyService.dispose();
    youtubeAccountService.dispose();
    radioService.dispose();
    unawaited(scannerService.dispose());
    _sleepTimer?.cancel();
    _fadeTimer?.cancel();
    _statsTimer?.cancel();
    _resumeTimer?.cancel();
    super.dispose();
  }

  void _rebuildIndexes() {
    _libraryIndex.clear();
    _lowerTitles.clear();
    for (var i = 0; i < library.length; i++) {
      _libraryIndex[library[i].id] = i;
      _lowerTitles[library[i].id] = library[i].title.toLowerCase();
    }
  }
}
