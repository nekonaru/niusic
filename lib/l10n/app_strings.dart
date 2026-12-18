class AppStrings {
  const AppStrings(this.lang);

  final String lang;

  bool get isId => lang == 'id';

  String get appName => 'Niusic';
  String get library => isId ? 'Perpustakaan' : 'Library';
  String get playlists => isId ? 'Playlist' : 'Playlists';
  String get settings => isId ? 'Pengaturan' : 'Settings';
  String get home => isId ? 'Beranda' : 'Home';
  String get stream => isId ? 'Streaming' : 'Stream';
  String get searchOnlineHint =>
      isId ? 'Cari lagu online (YouTube)' : 'Search online (YouTube)';
  String get searching => isId ? 'Mencari...' : 'Searching...';
  String get noResults => isId ? 'Tidak ada hasil.' : 'No results.';
  String get searchError => isId
      ? 'Pencarian gagal. Periksa koneksi dan coba lagi.'
      : 'Search failed. Check your connection and try again.';
  String get playNow => isId ? 'Putar sekarang' : 'Play now';
  String get enqueue => isId ? 'Tambah ke antrian' : 'Add to queue';
  String get needsInternet =>
      isId ? 'Streaming butuh internet.' : 'Streaming needs internet.';
  String get downloads => isId ? 'Unduhan' : 'Downloads';
  String get download => isId ? 'Unduh untuk offline' : 'Download for offline';
  String get downloading => isId ? 'Mengunduh...' : 'Downloading...';
  String get downloadDone => isId ? 'Unduhan selesai.' : 'Download complete.';
  String get downloaded => isId ? 'Terunduh' : 'Downloaded';
  String get dropToAdd => isId
      ? 'Lepaskan file audio untuk menambahkannya'
      : 'Drop audio files to add them';
  String get deleteDownload => isId ? 'Hapus unduhan' : 'Delete download';
  String get noDownloads => isId
      ? 'Belum ada unduhan. Unduh lagu dari tab Streaming.'
      : 'No downloads yet. Download songs from the Stream tab.';
  String get audioQuality => isId ? 'Kualitas audio' : 'Audio quality';
  String get qualityHigh => isId ? 'Tinggi' : 'High';
  String get qualityLow => isId ? 'Rendah' : 'Low';
  String get lyrics => isId ? 'Lirik' : 'Lyrics';
  String get videos => isId ? 'Video' : 'Videos';
  String get channels => isId ? 'Kanal' : 'Channels';
  String get noLyrics => isId
      ? 'Lirik tidak ditemukan untuk lagu ini.'
      : 'No lyrics found for this track.';
  String get lyricsError => isId
      ? 'Lirik gagal dimuat. Periksa koneksi.'
      : 'Failed to load lyrics. Check your connection.';
  String get dailyChart => isId ? 'Chart harian' : 'Daily Chart';
  String get topToday => isId ? 'Top hari ini' : 'Top today';
  String get radio => isId ? 'Radio' : 'Radio';
  String get playRadio => isId ? 'Putar radio' : 'Play radio';
  String get sleepTimer => isId ? 'Timer tidur' : 'Sleep timer';
  String get sleepOff => isId ? 'Mati' : 'Off';
  String get minutes15 => '15 min';
  String get minutes30 => '30 min';
  String get minutes60 => '60 min';
  String get lyricsTitle => isId ? 'Lirik' : 'Lyrics';
  String get channel => isId ? 'Kanal' : 'Channel';
  String get subscribers => isId ? 'pelanggan' : 'subscribers';
  String get uploads => isId ? 'Unggahan' : 'Uploads';
  String get playbackSpeed => isId ? 'Kecepatan putar' : 'Playback speed';
  String get accent => isId ? 'Warna aksen' : 'Accent color';
  String get suggestions => isId ? 'Saran pencarian' : 'Search suggestions';
  String get storage => isId ? 'Penyimpanan' : 'Storage';
  String get downloadsSize => isId ? 'Ukuran unduhan' : 'Download size';
  String get clearDownloads =>
      isId ? 'Hapus semua unduhan' : 'Clear all downloads';
  String get nowPlaying => isId ? 'Sedang diputar' : 'Now Playing';
  String get addMusic => isId ? 'Tambah musik' : 'Add music';
  String get emptyLibrary => isId
      ? 'Belum ada musik. Tambahkan file audio dari perangkat ini.'
      : 'No music yet. Add audio files from this device.';
  String get emptyLibraryHint => isId
      ? 'Import file lokal di sini, atau gunakan tab Streaming untuk mencari lagu online dari YouTube.'
      : 'Import local files here, or open the Stream tab to search YouTube for tracks online.';
  String get searchHint => isId ? 'Cari di perpustakaan' : 'Search library';
  String get queue => isId ? 'Antrian' : 'Queue';
  String get recent => isId ? 'Baru diputar' : 'Recently played';
  String get newPlaylist => isId ? 'Playlist baru' : 'New playlist';
  String get playlistName => isId ? 'Nama playlist' : 'Playlist name';
  String get create => isId ? 'Buat' : 'Create';
  String get cancel => isId ? 'Batal' : 'Cancel';
  String get delete => isId ? 'Hapus' : 'Delete';
  String get rename => isId ? 'Ganti nama' : 'Rename';
  String get addToPlaylist => isId ? 'Tambah ke playlist' : 'Add to playlist';
  String get removeFromPlaylist =>
      isId ? 'Hapus dari playlist' : 'Remove from playlist';
  String get emptyPlaylist =>
      isId ? 'Playlist ini kosong.' : 'This playlist is empty.';
  String get language => isId ? 'Bahasa' : 'Language';
  String get english => 'English';
  String get indonesian => 'Bahasa Indonesia';
  String get theme => isId ? 'Tema' : 'Theme';
  String get themeSystem => isId ? 'Sistem' : 'System';
  String get themeLight => isId ? 'Terang' : 'Light';
  String get themeDark => isId ? 'Gelap' : 'Dark';
  String get volume => isId ? 'Volume' : 'Volume';
  String get clearData => isId ? 'Hapus semua data' : 'Clear all data';
  String get clearDataConfirm => isId
      ? 'Hapus perpustakaan, playlist, riwayat, dan data dengar? Akun yang terhubung tidak diputus.'
      : 'Clear library, playlists, history, and listening data? Connected accounts stay signed in.';
  String get shuffle => isId ? 'Acak' : 'Shuffle';
  String get repeat => isId ? 'Ulangi' : 'Repeat';
  String get repeatOff => isId ? 'Mati' : 'Off';
  String get repeatAll => isId ? 'Semua' : 'All';
  String get repeatOne => isId ? 'Satu' : 'One';
  String get previous => isId ? 'Sebelumnya' : 'Previous';
  String get next => isId ? 'Berikutnya' : 'Next';
  String get play => isId ? 'Putar' : 'Play';
  String get pause => isId ? 'Jeda' : 'Pause';
  String get noTrack =>
      isId ? 'Pilih lagu untuk mulai.' : 'Pick a track to start.';
  String get tracksCount => isId ? 'lagu' : 'tracks';
  String get added => isId ? 'Ditambahkan.' : 'Added.';
  String get removed => isId ? 'Dihapus.' : 'Removed.';
  String get save => isId ? 'Simpan' : 'Save';
  String get openNowPlaying => isId ? 'Buka pemutar' : 'Open now playing';
  String get notifications => isId ? 'Notifikasi' : 'Notifications';
  String get enableNotifications =>
      isId ? 'Izinkan notifikasi media' : 'Allow media notifications';
  String get batteryOptimization =>
      isId ? 'Optimasi baterai' : 'Battery optimization';
  String get batteryOptimizationDesc => isId
      ? 'Izinkan Niusic tetap berjalan di latar belakang agar musik tidak dihentikan sistem.'
      : 'Let Niusic keep running in the background so the system does not stop playback.';
  String get enableNotificationsDesc => isId
      ? 'Tampilkan notifikasi media dengan kontrol putar.'
      : 'Show a media notification with playback controls.';
  String get allow => isId ? 'Izinkan' : 'Allow';

  String get appearance => isId ? 'Tampilan' : 'Appearance';
  String get playback => isId ? 'Pemutaran' : 'Playback';
  String get about => isId ? 'Tentang' : 'About';
  String get version => isId ? 'Versi' : 'Version';

  String get scanDeviceMusic =>
      isId ? 'Pindai musik perangkat' : 'Scan device music';
  String get scanDeviceMusicDesc => isId
      ? 'Mencari file audio di perangkat secara otomatis. Lagu baru muncul dengan sendirinya.'
      : 'Finds audio files on this device automatically. New songs appear on their own.';
  String get scanNow => isId ? 'Pindai sekarang' : 'Scan now';
  String get scanning => isId ? 'Memindai...' : 'Scanning...';
  String get scanPermissionNeeded =>
      isId ? 'Izinkan akses ke file musik' : 'Allow access to music files';
  String get scanUnavailable => isId
      ? 'Pindai otomatis hanya tersedia di Android.'
      : 'Auto scan is available on Android only.';
  String get noMusicFound => isId
      ? 'Belum ada file musik di perangkat ini.'
      : 'No music files found on this device yet.';
  String get lastScanPrefix => isId ? 'Terakhir dipindai' : 'Last scan';
  String scanResult(int added, int total) {
    final newSongs = added == 0
        ? (isId ? 'tidak ada lagu baru' : 'no new songs')
        : '+$added ${isId ? "lagu baru" : "new"}';
    return isId
        ? 'Ditemukan $total lagu, $newSongs.'
        : 'Found $total tracks, $newSongs.';
  }

  String get errorMissingPath => isId
      ? 'Lagu ini tidak punya lokasi file.'
      : 'This track has no file path.';
  String get errorFileNotFound => isId
      ? 'File tidak ditemukan di perangkat.'
      : 'File not found on this device.';
  String get errorMissingVideoId => isId
      ? 'Lagu online ini hilang pengenal.'
      : 'This online track is missing its id.';
  String get errorStreamFailed => isId
      ? 'Streaming gagal. Periksa koneksi lalu coba lagi.'
      : 'Stream failed. Check your connection and try again.';
  String get errorPlaybackFailed =>
      isId ? 'Gagal memutar audio.' : 'Could not play audio.';
  String errorText(String? code) {
    switch (code) {
      case 'missing_path':
        return errorMissingPath;
      case 'file_not_found':
        return errorFileNotFound;
      case 'missing_video_id':
        return errorMissingVideoId;
      case 'stream_failed':
        return errorStreamFailed;
      case 'playback_failed':
        return errorPlaybackFailed;
      default:
        return code ?? '';
    }
  }

  String get equalizer => 'Equalizer';
  String get equalizerDesc => isId
      ? 'Ubah karakter suara. Hanya di Android.'
      : 'Tune the sound. Android only.';
  String get loudnessEnhancer => isId ? 'Penguat volume' : 'Loudness enhancer';
  String get reset => isId ? 'Atur ulang' : 'Reset';
  String get mostPlayed => isId ? 'Paling sering diputar' : 'Most played';
  String get sortBy => isId ? 'Urutkan' : 'Sort by';
  String get sortByName => isId ? 'Nama' : 'Name';
  String get sortByArtist => isId ? 'Artis' : 'Artist';
  String get sortByDuration => isId ? 'Durasi' : 'Duration';
  String get sortByRecent => isId ? 'Terakhir diputar' : 'Recently played';
  String get share => isId ? 'Bagikan' : 'Share';
  String get playsCountSuffix => isId ? 'kali diputar' : 'plays';
  String get cancelSleep =>
      isId ? 'Batalkan timer tidur' : 'Cancel sleep timer';

  String get favorites => isId ? 'Favorit' : 'Favorites';
  String get addToFavorites => isId ? 'Tambah ke favorit' : 'Add to favorites';
  String get removeFromFavorites =>
      isId ? 'Hapus dari favorit' : 'Remove from favorites';
  String get radioSearchHint =>
      isId ? 'Cari stasiun radio...' : 'Search radio stations...';
  String get noStations =>
      isId ? 'Tidak ada stasiun ditemukan.' : 'No stations found.';
  String get clearQueue => isId ? 'Bersihkan antrian' : 'Clear queue';
  String get clearQueueConfirm =>
      isId ? 'Bersihkan seluruh antrian?' : 'Clear the entire queue?';
  String get saveAsPlaylist =>
      isId ? 'Simpan sebagai playlist' : 'Save as playlist';
  String get live => 'LIVE';
  String get seeAll => isId ? 'Lihat semua' : 'See all';
  String get selectedCount => isId ? 'dipilih' : 'selected';
  String get clearSelection => isId ? 'Batal pilih' : 'Cancel selection';
  String get trackDetails => isId ? 'Detail lagu' : 'Track details';
  String get sourceKind => isId ? 'Sumber' : 'Source';
  String get sourceLocal => isId ? 'File lokal' : 'Local file';
  String get sourceDownloaded => isId ? 'Unduhan' : 'Downloaded';
  String get sourceOnline => isId ? 'Online' : 'Online';
  String get sourceRadio => isId ? 'Radio' : 'Radio';
  String get playNext => isId ? 'Putar berikutnya' : 'Play next';
  String get emptyHistory =>
      isId ? 'Belum ada riwayat putar.' : 'No playback history yet.';
  String get renamePlaylist => isId ? 'Ganti nama playlist' : 'Rename playlist';
  String get deletePlaylist => isId ? 'Hapus playlist' : 'Delete playlist';
  String get deletePlaylistConfirm => isId
      ? 'Hapus playlist ini? Lagu tetap ada di perpustakaan.'
      : 'Delete this playlist? Tracks stay in the library.';
  String get playAll => isId ? 'Putar semua' : 'Play all';
  String get shuffleAll => isId ? 'Acak semua' : 'Shuffle all';
  String get fadeOutSleep =>
      isId ? 'Pelankan sebelum tidur' : 'Fade out before sleep';
  String get fadeOutSleepDesc => isId
      ? 'Volume turun perlahan 10 detik sebelum timer berhenti.'
      : 'Volume drops slowly in the last 10 seconds of the timer.';

  String get artists => isId ? 'Artis' : 'Artists';
  String get albums => isId ? 'Album' : 'Albums';
  String get songs => isId ? 'Lagu' : 'Songs';
  String get sortByRecentAdded => isId ? 'Baru ditambahkan' : 'Recently added';
  String get smartPlaylists => isId ? 'Playlist pintar' : 'Smart playlists';
  String get folders => isId ? 'Folder' : 'Folders';
  String get moreActions => isId ? 'Aksi lain' : 'More actions';
  String get clear => isId ? 'Hapus' : 'Clear';
  String get undo => isId ? 'Urungkan' : 'Undo';
  String get history => isId ? 'Riwayat' : 'History';
  String get importM3u => isId ? 'Impor M3U' : 'Import M3U';
  String get exportM3u => isId ? 'Ekspor M3U' : 'Export M3U';
  String get importFailed =>
      isId ? 'Gagal membaca playlist.' : 'Could not read the playlist.';
  String get importedPlaylist =>
      isId ? 'Playlist diimpor.' : 'Playlist imported.';
  String get playlistSaved => isId ? 'Playlist disimpan.' : 'Playlist saved.';
  String get importLibrary =>
      isId ? 'Impor dari Spotify / YT Music' : 'Import from Spotify / YT Music';
  String get importLibraryDesc => isId
      ? 'File CSV atau JSON hasil ekspor playlist dan riwayat.'
      : 'Exported playlist or history CSV and JSON files.';
  String get importingLibrary =>
      isId ? 'Mengimpor perpustakaan' : 'Importing library';
  String importResult(int matched, int failed) => isId
      ? '$matched lagu cocok, $failed gagal.'
      : '$matched songs matched, $failed failed.';
  String get exportFailed =>
      isId ? 'Gagal membagikan file.' : 'Could not share the file.';
  String get backupImportFailed =>
      isId ? 'File cadangan tidak valid.' : 'That is not a valid backup file.';
  String get actionFailed =>
      isId ? 'Aksi gagal. Coba lagi.' : 'Action failed. Try again.';
  String get globalSearch => isId ? 'Cari semua' : 'Search everything';
  String get openChannel => isId ? 'Buka channel' : 'Open channel';
  String get artist => isId ? 'Artis' : 'Artist';
  String get relatedTracks => isId ? 'Lagu serupa' : 'Related tracks';
  String get addAllToQueue =>
      isId ? 'Tambah semua ke antrean' : 'Add all to queue';
  String get stationDetails => isId ? 'Detail stasiun' : 'Station details';
  String get nearbyStations => isId ? 'Stasiun serupa' : 'Similar stations';
  String get votes => isId ? 'Suara' : 'Votes';
  String get homepage => isId ? 'Situs web' : 'Homepage';
  String get tags => isId ? 'Tag' : 'Tags';
  String get copied => isId ? 'Disalin.' : 'Copied.';
  String get exportDownloads => isId ? 'Ekspor unduhan' : 'Export downloads';
  String exportedCount(int count) =>
      isId ? '$count file diekspor.' : '$count files exported.';
  String get storageLimit => isId ? 'Batas penyimpanan' : 'Storage limit';
  String get storageLimitDesc => isId
      ? 'Unduhan terlama dihapus saat batas terlampaui. 0 berarti tanpa batas.'
      : 'Least recently played downloads are removed above the limit. 0 means unlimited.';
  String get unlimited => isId ? 'Tanpa batas' : 'Unlimited';
  String get autoDownloadFavorites =>
      isId ? 'Unduh favorit otomatis' : 'Auto-download favorites';
  String get autoDownloadFavoritesDesc => isId
      ? 'Unduh lagu online saat ditambahkan ke favorit.'
      : 'Download online tracks when they are added to Favorites.';
  String get downloadAlbum =>
      isId ? 'Unduh semua lagu ini' : 'Download all these tracks';
  String get downloadQueueEmpty =>
      isId ? 'Tidak ada unduhan aktif.' : 'No active downloads.';
  String get searchAllHint => isId
      ? 'Lagu, album, artis, playlist, riwayat'
      : 'Songs, albums, artists, playlists, history';
  String get genre => isId ? 'Genre' : 'Genre';
  String get albumArtist => isId ? 'Artis album' : 'Album artist';
  String get year => isId ? 'Tahun' : 'Year';
  String get trackNumber => isId ? 'Nomor track' : 'Track number';
  String get createSmartPlaylist =>
      isId ? 'Buat smart playlist' : 'Create smart playlist';
  String get addRule => isId ? 'Tambah aturan' : 'Add rule';
  String get removeRule => isId ? 'Hapus aturan' : 'Remove rule';
  String get ruleField => isId ? 'Field' : 'Field';
  String get ruleOperator => isId ? 'Operator' : 'Operator';
  String get ruleValue => isId ? 'Nilai' : 'Value';
  String get smartPlaylistEmpty =>
      isId ? 'Tambahkan minimal satu aturan.' : 'Add at least one rule.';
  String get fieldTitle => isId ? 'Judul' : 'Title';
  String get fieldArtist => isId ? 'Artis' : 'Artist';
  String get fieldAlbum => isId ? 'Album' : 'Album';
  String get fieldGenre => isId ? 'Genre' : 'Genre';
  String get fieldYear => isId ? 'Tahun' : 'Year';
  String get fieldDuration => isId ? 'Durasi (detik)' : 'Duration (seconds)';
  String get fieldDownloaded => isId ? 'Terunduh' : 'Downloaded';
  String get fieldFavorite => isId ? 'Favorit' : 'Favorite';
  String get opContains => isId ? 'Mengandung' : 'Contains';
  String get opEquals => isId ? 'Sama dengan' : 'Equals';
  String get opAtLeast => isId ? 'Minimal' : 'At least';
  String get opAtMost => isId ? 'Maksimal' : 'At most';
  String get recentlyAddedSection =>
      isId ? 'Baru ditambahkan' : 'Recently added';
  String get recentlyAdded => isId ? 'Baru ditambahkan' : 'Recently added';
  String get neverPlayed => isId ? 'Belum diputar' : 'Never played';
  String get duplicates => isId ? 'Lagu duplikat' : 'Duplicate tracks';
  String get noDuplicates =>
      isId ? 'Tidak ada duplikat.' : 'No duplicate tracks found.';
  String get mergeDuplicates => isId ? 'Hapus duplikat' : 'Remove duplicates';
  String get editMetadata => isId ? 'Ubah info lagu' : 'Edit track info';
  String get backupRestore =>
      isId ? 'Cadangkan / Pulihkan' : 'Backup / Restore';
  String get exportBackup => isId ? 'Ekspor cadangan' : 'Export backup';
  String get importBackup => isId ? 'Pulihkan cadangan' : 'Restore backup';
  String get backupDone => isId ? 'Cadangan dibagikan.' : 'Backup shared.';
  String restoreDone(int added) =>
      isId ? '$added lagu dipulihkan.' : '$added tracks restored.';
  String get cacheSize => isId ? 'Ukuran cache' : 'Cache size';
  String get clearCache => isId ? 'Hapus cache' : 'Clear cache';
  String get statsTitle => isId ? 'Statistik dengar' : 'Listening stats';
  String get totalListening => isId ? 'Total mendengar' : 'Total listening';
  String get thisWeek => isId ? 'Minggu ini' : 'This week';
  String get exportCsv => isId ? 'Ekspor CSV' : 'Export CSV';
  String get lastWeek => isId ? 'Minggu lalu' : 'Last week';
  String get topTracks => isId ? 'Lagu teratas' : 'Top tracks';
  String get lastPlayedLabel => isId ? 'Terakhir diputar' : 'Last played';
  String get cacheLyricsBatch =>
      isId ? 'Simpan lirik massal' : 'Cache lyrics in batch';
  String get cacheLyricsBatchDesc => isId
      ? 'Ambil dan simpan lirik untuk lagu di perpustakaan.'
      : 'Fetch and store lyrics for tracks in the library.';
  String get lyricsCaching => isId ? 'Menyimpan lirik' : 'Caching lyrics';
  String lyricsCachedCount(int count) =>
      isId ? '$count lirik tersimpan' : '$count lyrics cached';
  String get stationInvalid =>
      isId ? 'Stasiun tidak merespons.' : 'Station did not respond.';
  String get tryAnother => isId ? 'Coba stasiun lain' : 'Try another station';
  String get validating =>
      isId ? 'Memeriksa alamat stream' : 'Checking stream address';
  String get offlineMode => isId ? 'Mode offline' : 'Offline mode';
  String get offlineModeDesc => isId
      ? 'Matikan semua permintaan jaringan.'
      : 'Disable all network requests.';
  String get all => isId ? 'Semua' : 'All';
  String get editInfoSaved => isId ? 'Info disimpan.' : 'Info saved.';

  String get skipSilence => isId ? 'Lewati hening' : 'Skip silence';
  String get skipSilenceDesc => isId
      ? 'Potong bagian senyap pada audio lokal.'
      : 'Cut silent parts in local audio.';
  String get pitch => isId ? 'Nada dasar' : 'Pitch';
  String get cacheOnline => isId ? 'Cache audio online' : 'Cache online audio';
  String get cacheOnlineDesc => isId
      ? 'Simpan audio streaming saat diputar untuk putar ulang offline.'
      : 'Cache streaming audio while playing for offline replay.';
  String get seek => isId ? 'Geser posisi lagu' : 'Seek track position';
  String get offsetEarlier => isId ? 'Lirik lebih awal' : 'Lyrics earlier';
  String get offsetLater => isId ? 'Lirik lebih lambat' : 'Lyrics later';
  String get editLyrics => isId ? 'Edit lirik' : 'Edit lyrics';
  String get shareLyrics => isId ? 'Bagikan lirik' : 'Share lyrics';
  String get synced => isId ? 'Lirik sinkron' : 'Synced lyrics';
  String get plain => isId ? 'Lirik biasa' : 'Plain lyrics';
  String get equalizerUnavailable => isId
      ? 'Equalizer tidak tersedia di perangkat ini.'
      : 'Equalizer is not available on this device.';
  String get gaplessPlayback =>
      isId ? 'Putaran tanpa jeda' : 'Gapless playback';
  String get gaplessPlaybackDesc => isId
      ? 'Sambung lagu lokal berurutan tanpa jeda. Nonaktifkan jika ada masalah.'
      : 'Join sequential local tracks without a gap. Turn off if you notice issues.';
  String get topStations => isId ? 'Terpopuler' : 'Top stations';
  String get stationFavorites => isId ? 'Stasiun favorit' : 'Favorite stations';
  String get nowOnRadio => isId ? 'Sedang diputar' : 'Now playing';
  String get immersivePlayer =>
      isId ? 'Pemutar layar penuh' : 'Immersive player';
  String get gridView => isId ? 'Tampilan grid' : 'Grid view';
  String get offlineActive => isId
      ? 'Mode offline aktif. Fitur online dimatikan.'
      : 'Offline mode is on. Online features are disabled.';

  String get advancedPlayback =>
      isId ? 'Pemutaran lanjutan' : 'Advanced playback';
  String get resumePosition =>
      isId ? 'Lanjutkan posisi lagu' : 'Resume track position';
  String get skipIntro => isId ? 'Lewati intro' : 'Skip intro';
  String get skipOutro => isId ? 'Lewati akhir' : 'Skip outro';
  String get seconds => isId ? 'detik' : 'seconds';
  String get bufferPreset => isId ? 'Ukuran buffer' : 'Buffer size';
  String get bufferLight => isId ? 'Hemat' : 'Light';
  String get bufferNormal => isId ? 'Normal' : 'Normal';
  String get bufferLarge => isId ? 'Besar' : 'Large';
  String get endAction => isId ? 'Saat lagu usai' : 'When a track ends';
  String get endNext => isId ? 'Lanjut' : 'Next';
  String get endPause => isId ? 'Jeda' : 'Pause';
  String get endRepeat => isId ? 'Ulang' : 'Repeat';
  String get focusMode => isId ? 'Mode fokus' : 'Focus mode';
  String get focusHint =>
      isId ? 'Ketuk untuk menampilkan kontrol' : 'Tap to show controls';
  String get abLoop => isId ? 'Ulang A-B' : 'A-B loop';
  String get markA => 'A';
  String get markB => 'B';
  String get clearLoop => isId ? 'Hapus loop' : 'Clear loop';
  String get replayGain => isId ? 'Gain lagu' : 'Track gain';
  String get eqFlat => isId ? 'Rata' : 'Flat';
  String get eqBass => isId ? 'Bass' : 'Bass';
  String get eqVocal => isId ? 'Vokal' : 'Vocal';
  String get eqRock => isId ? 'Rock' : 'Rock';
  String get eqJazz => isId ? 'Jazz' : 'Jazz';

  String get themeFromArt => isId ? 'Warna dari sampul' : 'Theme from artwork';
  String get themeFromArtDesc => isId
      ? 'Warna pemutar mengikuti sampul lagu online.'
      : 'Player colors follow online track artwork.';
  String get textSize => isId ? 'Ukuran teks' : 'Text size';
  String get sleepUntilEnd =>
      isId ? 'Jeda di akhir lagu' : 'Pause at track end';
  String get queuePresets => isId ? 'Preset antrian' : 'Queue presets';
  String get savePreset => isId ? 'Simpan preset' : 'Save preset';
  String get loadPreset => isId ? 'Muat preset' : 'Load preset';
  String get playlistCover => isId ? 'Atur sampul' : 'Set cover';
  String get karaokeMode => isId ? 'Mode karaoke' : 'Karaoke mode';

  String get onboardingTitle1 =>
      isId ? 'Musikmu, otomatis' : 'Your music, automatically';
  String get onboardingDesc1 => isId
      ? 'Niusic memindai lagu di perangkat dan menambahkannya tanpa impor manual.'
      : 'Niusic scans songs on your device and adds them without manual import.';
  String get onboardingTitle2 =>
      isId ? 'Putar dengan nyaman' : 'Play in comfort';
  String get onboardingDesc2 => isId
      ? 'Kontrol media, equalizer, dan lirik tersedia di satu pemutar.'
      : 'Media controls, equalizer, and lyrics live in one player.';
  String get onboardingTitle3 => isId ? 'Siap mendengar' : 'Ready to listen';
  String get onboardingDesc3 => isId
      ? 'Izinkan notifikasi media dari Pengaturan kapan saja.'
      : 'Allow media notifications from Settings at any time.';
  String get getStarted => isId ? 'Mulai' : 'Get started';
  String get onboardingNext => isId ? 'Lanjut' : 'Next';
  String get skip => isId ? 'Lewati' : 'Skip';
  String get continueListening =>
      isId ? 'Lanjutkan mendengar' : 'Continue listening';
  String get reduceMotion => isId ? 'Kurangi animasi' : 'Reduce motion';
  String get highContrast => isId ? 'Kontras tinggi' : 'High contrast';
  String get highContrastDesc => isId
      ? 'Warna lebih tegas untuk keterbacaan.'
      : 'Stronger colors for readability.';
  String get homeLayout => isId ? 'Atur beranda' : 'Customize Home';
  String get homeLayoutDesc =>
      isId ? 'Tampilkan atau sembunyikan bagian.' : 'Show or hide sections.';
  String get close => isId ? 'Tutup' : 'Close';
  String get copy => isId ? 'Salin' : 'Copy';
  String get onboardingAccess =>
      isId ? 'Izinkan akses musik' : 'Allow music access';

  String get dailyMix => isId ? 'Campuran harian' : 'Daily mix';
  String get mood => isId ? 'Suasana' : 'Mood';
  String get moodCalm => isId ? 'Tenang' : 'Calm';
  String get moodFocus => isId ? 'Fokus' : 'Focus';
  String get moodEnergy => isId ? 'Berenergi' : 'Energy';
  String get quickActions => isId ? 'Aksi cepat' : 'Quick actions';
  String get shareSelected => isId ? 'Bagikan pilihan' : 'Share selected';
  String get minutes45 => '45 min';

  String get carMode => isId ? 'Mode mobil' : 'Car mode';
  String get heatmap => isId ? 'Peta dengar' : 'Listening heatmap';

  String get retry => isId ? 'Coba lagi' : 'Retry';
  String get topArtists => isId ? 'Artis teratas' : 'Top artists';
  String get topAlbums => isId ? 'Album teratas' : 'Top albums';
  String get playsShort => isId ? 'putaran' : 'plays';

  String get accountSection => isId ? 'Akun' : 'Account';
  String get spotify => 'Spotify';
  String get spotifyClientId =>
      isId ? 'Spotify Client ID' : 'Spotify Client ID';
  String get spotifyClientIdHint => isId
      ? 'Dari dashboard developer Spotify'
      : 'From the Spotify developer dashboard';
  String get spotifyNotConfigured => isId
      ? 'Isi Client ID untuk menghubungkan akun Spotify.'
      : 'Add a Client ID to connect your Spotify account.';
  String get spotifyRedirectHint => isId
      ? 'Tambahkan redirect URI http://127.0.0.1:8888/callback di aplikasi Spotify kamu.'
      : 'Add the redirect URI http://127.0.0.1:8888/callback to your Spotify app.';
  String get spotifyConnect => isId ? 'Hubungkan' : 'Connect';
  String get spotifyRedirectHintAndroid => isId
      ? 'Tambahkan redirect URI niusic-oauth://callback di aplikasi Spotify kamu.'
      : 'Add the redirect URI niusic-oauth://callback to your Spotify app.';
  String get spotifyImportPlaylist =>
      isId ? 'Impor playlist Spotify' : 'Import a Spotify playlist';
  String get google => 'Google / YouTube';
  String get googleConfig => isId ? 'Konfigurasi Google' : 'Google setup';
  String get googleClientId => 'Google Client ID';
  String get googleClientSecret => 'Google Client Secret';
  String get googleNotConfigured => isId
      ? 'Isi Client ID dan Secret dari Google Cloud Console.'
      : 'Add the Client ID and Secret from Google Cloud Console.';
  String get googleRedirectHint => isId
      ? 'Redirect URI: http://127.0.0.1:8888/callback (desktop) atau niusic-oauth://callback (Android).'
      : 'Redirect URI: http://127.0.0.1:8888/callback (desktop) or niusic-oauth://callback (Android).';
  String get googleImportPlaylist =>
      isId ? 'Impor playlist YouTube' : 'Import a YouTube playlist';
  String get spotifyDisconnect => isId ? 'Putuskan' : 'Disconnect';
  String get spotifyConnected => isId ? 'Terhubung' : 'Connected';
  String get spotifyNotConnected => isId ? 'Belum terhubung' : 'Not connected';
  String connectedAs(String name) =>
      isId ? 'Terhubung sebagai $name' : 'Connected as $name';
  String get spotifyImportLiked =>
      isId ? 'Impor lagu yang disukai' : 'Import liked songs';
  String get spotifyLoginFailed =>
      isId ? 'Login dibatalkan atau gagal.' : 'Login was cancelled or failed.';
  String get spotifyWaiting => isId
      ? 'Menunggu login di browser...'
      : 'Waiting for the login in your browser...';
  String get networkSection => isId ? 'Jaringan' : 'Network';
  String get networkInfo => isId
      ? 'Lagu lokal diputar tanpa jaringan. Streaming dan lirik online dipakai saat koneksi tersedia.'
      : 'Local tracks play without a connection. Streaming and online lyrics work when connected.';
}
