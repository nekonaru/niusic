# Changelog

## v63.0.0

Pemuatan dan transisi modern.

### Peningkatan

- **Skeleton shimmer.** Pencarian online menampilkan baris placeholder dengan kilau bergerak saat memuat, bukan spinner kosong, dan diam saat Kurangi animasi aktif.
- **Transisi halaman konsisten.** Setiap halaman yang dibuka memakai transisi fade forwards Material 3 di Android dan desktop.

## v62.0.0

Satu jalur unduhan.

### Perbaikan bug

- **Tidak ada unduhan bertumpuk.** Mengunduh hasil pencarian memakai jalur terpisah dari antrean unduhan, jadi dua unduhan bisa berjalan bersamaan dan saling menimpa progres. Semua unduhan kini lewat satu worker antrean.

## v61.0.0

Refresh dan konsistensi radio.

### Perbaikan bug

- **Tarik untuk muat ulang di Home kosong.** Daftar Home kini selalu bisa digulir, jadi gesturnya juga bekerja saat kontennya sedikit.
- **Hasil radio tetap konsisten.** Respons lambat untuk negara atau pencarian lama tidak lagi menimpa pilihan terbaru.

## v60.0.0

Hapus data menyeluruh.

### Perbaikan bug

- **Hapus semua data benar benar menghapus.** Aksi ini dulu menyisakan mood, cache lirik, posisi lanjut, gain, preset, stasiun favorit, statistik dengar, riwayat pencarian, preset EQ kustom, dan tata letak Home. Semuanya kini dihapus, sementara pengaturan dan akun terhubung tetap.
- **Hapus semua data tidak bisa gagal karena player.** Player platform yang tidak tersedia tidak lagi membatalkan proses.

## v59.0.0

Keamanan scan.

### Perbaikan bug

- **Scan tidak lagi membatalkan perubahanmu.** Menggabungkan hasil scan dulu menimpa seluruh perpustakaan dan antrean, menghapus edit, penghapusan, atau perubahan antrean yang terjadi selama scan. Kini hanya lagu yang ditambah dan dihapus yang diterapkan.

## v58.0.0

Fokus antrean.

### Peningkatan

- **Antrean terbuka di lagu aktif.** Antrean panjang tidak lagi mulai dari atas; daftar digulir ke lagu yang sedang diputar.

## v57.0.0

Perilaku back yang native.

### Peningkatan

- **Back kembali ke Beranda dulu.** Di Android, menekan back dari tab mana pun kembali ke Beranda, dan hanya keluar aplikasi dari Beranda, seperti aplikasi native.

## v56.0.0

Impor menjaga antrean.

### Perbaikan bug

- **Impor file tidak lagi menimpa antrean.** Mengimpor audio saat lagu berjalan dulu mengembalikan antrean ke seluruh perpustakaan, sehingga UI bisa menunjuk lagu berbeda dari audio. Antrean kini hanya diisi saat kosong.

## v55.0.0

Pusat visual pemutar.

### Peningkatan

- **Tombol putar bergradien.** Kontrol utama kini tombol bulat besar dengan gradien, bayangan lembut, ikon beranimasi, dan spinner buffering di dalamnya.
- **Fade antar tab.** Berpindah tab memudarkan halaman baru masuk sambil menjaga state setiap tab tetap hidup.

## v54.0.0

Antarmuka yang hidup.

### Peningkatan

- **Progres waveform.** Bagian lagu yang sudah diputar disorot dan sisanya diredupkan, jadi posisi terbaca sekilas.
- **Latar onboarding.** Gradien ambient yang bergerak pelan dan mark brand di halaman pertama membuat peluncuran pertama terasa seperti aplikasinya.
- **Tarik untuk muat ulang.** Menarik ke bawah di Home memuat ulang chart harian.

## v53.0.0

Tampilan pemutar yang modern.

### Peningkatan

- **Latar pemutar ambient.** Layar Now Playing memblur sampul aktif di belakang konten dengan tabir gradien lembut.
- **Indikator lagu aktif beranimasi.** Lagu aktif menampilkan tiga bar beranimasi di antrean dan hasil pencarian, statis saat animasi dikurangi.
- **Navigasi mengambang.** Bottom bar kini pil membulat yang mengambang, bukan strip penuh tepi.
- **Transisi pemutar.** Membuka Now Playing memakai naik dan fade singkat, bukan dorongan halaman penuh.
- **Sheet membulat.** Bottom sheet punya sudut atas membulat dan drag handle lewat tema.

## v52.0.0

Gulir cepat A-Z.

### Fitur baru

- **Indeks A-Z.** Daftar Perpustakaan, saat diurutkan berdasarkan nama dan cukup panjang, menampilkan strip huruf. Ketuk atau seret untuk melompat ke huruf itu, dengan getaran halus.
- **Scrollbar desktop.** Daftar menampilkan scrollbar di desktop.

### Peningkatan

- **Getaran halus** saat berpindah tab.

## v51.0.0

Peluncuran ber-brand dan empty state.

### Peningkatan

- **Layar peluncuran ber-brand.** Splash Android kini latar brand gelap dengan mark Niusic, bukan kilatan putih.
- **Perpustakaan kosong bisa ditindak.** Empty state Perpustakaan menawarkan tombol Tambah musik.
- **Empty state antrean konsisten.** Antrean dan tab riwayatnya memakai komponen empty state bersama.

## v50.0.0

Cadangan lengkap dan polesan desain.

### Peningkatan

- **Tidak ada yang hilang saat restore.** Cadangan kini memuat tata letak Home (bagian tersembunyi dan urutannya), preset EQ kustom, dan riwayat pencarian, di samping suasana, lirik, posisi, gain, preset, stasiun, putaran, statistik, dan pengaturan.
- **Detail lagu lebih lengkap.** Lembar detail menampilkan album, artis album, genre, tahun, dan nomor track.
- **Pemutar beranimasi.** Mini player dan Now Playing menganimasikan pergantian lagu, ikon putar/jeda, dan skala sampul halus, semuanya lewat token gerak bersama sehingga Kurangi animasi tetap berlaku.
- **Seleksi beranimasi.** Baris Perpustakaan beranimasi antara sampul dan tanda centang saat dipilih.
- **Empty state konsisten.** Perpustakaan, Streaming, riwayat, dan playlist memakai satu komponen empty state dengan ikon, judul, dan pesan.
- **Snackbar konsisten.** Semua snackbar melayang dan membulat lewat tema.

## v48.0.0

Kasus tepi akun.

### Perbaikan bug

- **Satu login sekaligus.** Memulai login kedua saat satu masih menunggu browser diabaikan, tidak lagi berebut port dan redirect yang sama.
- **Kegagalan login dilaporkan.** Port terpakai atau error browser menampilkan pesan login, bukan error tak tertangani.
- **Sesi kedaluwarsa memutus koneksi.** Saat token tidak bisa di-refresh lagi, kartu berubah ke belum terhubung, tidak berpura pura masih masuk.
- **Ringkasan impor jujur.** Impor yang tidak mencocokkan apa pun karena sesi hilang menampilkan pesan aksi gagal, bukan 0 cocok 0 gagal.

### Peningkatan

- **Playlist hasil impor mendapat sampul** dari lagu pertama yang cocok, dan jumlah cocok hanya menghitung tambahan unik.

## v47.0.0

Impor lebih cepat dan disconnect lebih aman.

### Peningkatan

- **Impor lebih cepat.** Lagu dicocokkan ke YouTube tiga sekaligus, dan playlist tetap mengikuti urutan asli.
- **Fallback pencocokan lebih baik.** Jika pencarian kosong, dicoba lagi dengan judul yang dibersihkan dari "(feat ...)", "[Official Video]", dan sejenisnya.
- **Disconnect Google mencabut akses.** Memutuskan akun Google mencabut token di Google, bukan hanya melupakannya secara lokal.

## v46.0.0

Polesan akun.

### Peningkatan

- **Batalkan impor.** Impor library yang panjang bisa dihentikan dari dialog progres. Lagu yang sudah cocok tetap disimpan.
- **Nama akun.** Pengaturan menampilkan akun Spotify atau YouTube mana yang terhubung, dan menghapusnya saat diputuskan.

## v45.0.0

Akun Google untuk YouTube.

### Fitur baru

- **Akun Google / YouTube.** Hubungkan dengan Google OAuth client milikmu di desktop (loopback) atau Android (skema `niusic-oauth`), jelajahi playlist YouTube, dan impor salah satunya sebagai playlist Niusic.
- **Inti OAuth bersama.** Alur PKCE yang sama kini mendukung provider yang butuh client secret dan parameter otorisasi tambahan seperti offline access.

### Catatan

- Butuh Google Cloud OAuth client milikmu. API Google membatasi akses ke library YouTube Music privat.

## v44.0.0

Pencocokan library lebih pintar.

### Peningkatan

- **Pencocokan YouTube lebih baik.** Lagu hasil impor kini memilih hasil pencarian yang judul, artis, dan durasinya paling cocok, bukan selalu yang pertama. Durasi dibaca dari ekspor Spotify dan Takeout.

## v43.1.0

Spotify di Android dan impor playlist.

### Fitur baru

- **Login Spotify di Android.** Login terbuka di browser dan kembali lewat tautan `niusic-oauth://callback`.
- **Impor playlist Spotify.** Pilih playlist tersimpan mana pun dan impor sebagai playlist Niusic.

## v43.0.0

Fondasi akun Spotify.

### Fitur baru

- **Hubungkan Spotify di desktop.** Isi Spotify Client ID milikmu di Pengaturan, hubungkan lewat login loopback PKCE, dan putuskan kapan saja.
- **Impor lagu yang disukai.** Setelah terhubung, lagu yang kamu sukai di Spotify dicocokkan ke YouTube dan disimpan sebagai playlist.
- **Penyimpanan token aman.** Access dan refresh token disimpan di keystore platform, tidak pernah di SharedPreferences atau cadangan.

### Catatan

- Login Spotify butuh Client ID milikmu dan redirect URI `http://127.0.0.1:8888/callback`. Login di Android belum tersambung.

## v42.0.0

Jembatan library streaming.

### Fitur baru

- **Impor dari Spotify dan YouTube Music.** Pilih ekspor CSV atau JSON Takeout, lalu Niusic mencocokkan tiap lagu di YouTube ke playlist baru, dengan dialog progres dan ringkasan cocok atau gagal.
- **Cocokkan ke library dulu.** Lagu yang sudah ada di perpustakaan dipakai ulang tanpa dicari lagi, dan duplikat dibuang.

### Peningkatan

- **Pindah lagu lebih cepat.** URL stream lagu berikutnya di-resolve di latar belakang saat lagu aktif diputar.

## v41.0.0

Layar online.

### Peningkatan

- **Play all channel.** Layar channel mengantrekan semua unggahan sekaligus, dan pemuatan yang gagal punya aksi coba lagi.
- **Aksi playlist online.** Putar semua mengantrekan seluruh playlist, menyimpan menampilkan spinner dan konfirmasi, tiap video bisa diantrekan, dan kegagalan bisa dicoba lagi.

## v40.0.0

Identitas artis.

### Peningkatan

- **Lagu lokal menampilkan artisnya.** Subtitle dulu selalu nama file untuk lagu lokal, dan itu bocor ke notifikasi, mini player, serta daftar. Kini dipakai artis dari tag, dengan nama file hanya sebagai cadangan.
- **Pencarian lirik memakai artis asli.** Pencarian lirik dan cache lirik massal memakai tag artis, bukan nama file, jadi lagu lokal jauh lebih sering menemukan liriknya.

## v39.0.0

Polesan pencarian.

### Peningkatan

- **Saran pencarian.** Chip di bawah kolom pencarian menyarankan query saat mengetik, memakai service yang sebelumnya tidak terpakai. Ketuk untuk mencari.
- **Tidak ada hasil basi.** Token pencarian membuang respons lama, jadi permintaan lambat tidak bisa menimpa hasil terbaru.
- **Penanda lagu aktif.** Lagu yang sedang diputar ditandai di hasil Stream.

### Perbaikan bug

- **Parsing saran.** Respons saran yang tidak valid mengembalikan daftar kosong, bukan melempar error.

## v38.0.0

Polesan online dan streaming.

### Peningkatan

- **Manajemen cache streaming.** Audio online yang di-cache ikut dihitung di penyimpanan, dibersihkan lewat aksi cache, dan dipangkas ke 512 MB saat start.
- **Aksi hasil pencarian.** Tiap hasil punya menu untuk antrekan, unduh, atau simpan ke playlist, dan durasinya ditampilkan.
- **Pemulihan stream.** URL stream kedaluwarsa di-resolve ulang dan dicoba sekali lagi otomatis sebelum error ditampilkan.

## v37.0.0

Perbaikan kecil dan akses baterai Android.

### Peningkatan

- **Pintasan optimasi baterai.** Pengaturan Android membuka layar optimasi baterai sistem untuk Niusic, penyebab umum pemutaran latar dihentikan.
- **Pencocokan path M3U.** Entri playlist hasil impor mencocokkan file perpustakaan meski ejaan path berbeda.
- **Umpan balik unduhan.** Aksi unduh melaporkan selesai hanya setelah seluruh antrean unduhan tuntas.

### Perbaikan bug

- **Chart kosong.** Home menampilkan kartu coba lagi hanya saat permintaan chart benar benar gagal.

## v36.0.0

Satu instance.

### Peningkatan

- **Satu Niusic saja.** Membuka exe lagi, termasuk saat tersembunyi di tray, memfokuskan jendela yang berjalan, bukan menjalankan salinan kedua.
- **File sampai ke instance yang berjalan.** File yang dikirim ke peluncuran kedua diteruskan ke aplikasi yang berjalan, lalu ditambahkan dan diputar.

## v35.0.0

Tutup ke tray.

### Fitur baru

- **Tutup ke tray di Windows.** Menutup jendela membuat Niusic tetap berjalan di area notifikasi. Double-click ikon tray untuk menampilkannya lagi, atau pakai menu Show, Play/pause, Next track, dan Quit.

## v34.0.0

Tombol media Windows yang sungguhan.

### Perbaikan bug

- **Tombol media di Windows.** Windows mengirim tombol media hardware sebagai WM_APPCOMMAND, bukan key event, jadi shortcut Flutter tidak pernah menyala. Runner kini meneruskan perintah ke aplikasi dan play/pause, next, previous, serta stop berfungsi.

## v33.0.0

Identitas path.

### Perbaikan bug

- **File lokal ganda.** File yang sama dibuka dengan ejaan path berbeda (huruf besar kecil atau pemisah) tidak lagi masuk ke perpustakaan dua kali. Ditemukan lewat uji runtime membuka file dari argumen Windows.

## v32.0.0

Polesan ikon.

### Peningkatan

- **Adaptive launcher icon.** Android 8 ke atas kini memakai adaptive icon dengan latar brand, bukan gambar transparan polos.
- **Ikon bertema.** Android 13 ke atas mendapat layer monokrom, jadi ikon mengikuti tema wallpaper.
- **Pelat ikon terlihat.** Ikon launcher legacy duduk di latar brand, dan ikon bulat benar benar bulat.
- **Ikon Windows tajam.** `app_icon.ico` kini berisi tujuh ukuran dari 16 sampai 256 px untuk taskbar, Explorer, dan alt-tab.

## v31.0.0

Ingatan jendela.

### Fitur baru

- **Jendela diingat.** Di Windows aplikasi terbuka lagi dengan ukuran dan posisi terakhir. Posisi tersimpan yang jatuh di luar layar setelah monitor berubah diabaikan, dan jendela yang dimaksimalkan tetap menyimpan ukuran normalnya.

## v30.0.0

Polesan akhir.

### Peningkatan

- **Pencarian lebih luas.** Pencarian perpustakaan kini mencocokkan artis, album, dan genre, bukan hanya judul.
- **Timer tidur bertahan setelah restart.** Timer yang berjalan dipulihkan dengan sisa waktu, termasuk jendela fade.

### Perbaikan bug

- **Penamaan playlist.** Tambah ke playlist tidak lagi membuat playlist kedua bernama Favorites saat belum ada playlist.

## v29.0.0

Kontrol tata letak Home.

### Fitur baru

- **Urut ulang bagian Home.** Dialog tata letak Home kini bisa menyeret bagian ke urutan mana pun. Urutannya disimpan dan bagian baru otomatis ditambahkan di akhir setelah pembaruan.

## v28.0.0

Pengalaman dan aksesibilitas.

### Fitur baru

- **Home bisa diatur.** Tampilkan atau sembunyikan tiap bagian Home (campuran harian, lanjut dengar, baru ditambahkan, chart, paling sering, baru diputar, unduhan) dari Pengaturan.
- **Tema kontras tinggi.** Sakelar aksesibilitas yang membangun skema warna pada kontras maksimum.
- **Onboarding lebih pintar.** Halaman terakhir onboarding menawarkan permintaan akses musik Android langsung.
- **Label kontrol lebih baik.** Ikon tombol yang tersisa kini punya tooltip untuk pembaca layar.

## v27.0.0

Integrasi sistem lebih dalam.

### Fitur baru

- **Drag and drop di desktop.** Jatuhkan file audio ke jendela untuk menambah dan memutarnya, dengan petunjuk visual saat menyeret.
- **Terima share audio.** Aplikasi menerima audio yang dibagikan dari aplikasi lain lewat ACTION_SEND, bukan hanya file dari file manager.
- **Tile Quick Settings.** Tile Niusic di Quick Settings Android membuka aplikasi.
- **Sampul di widget.** Widget beranda menampilkan sampul album lagu aktif, bukan ikon launcher.

### Catatan

- **Ingat ukuran jendela dan mode tray** ditunda. Keduanya butuh plugin jendela desktop yang tidak bisa diverifikasi di mesin ini.

## v26.0.0

Unduhan dan offline.

### Fitur baru

- **Unduh album atau playlist.** Unduh semua lagu dalam koleksi atau playlist dengan satu tombol dari layarnya.
- **Antrean unduhan.** Unduhan berjalan satu per satu dengan progres langsung di Home dan Pengaturan. Satu kegagalan tidak menghentikan lagu berikutnya.
- **Unduh favorit otomatis.** Pengaturan opsional yang mengunduh lagu online saat ditambahkan ke Favorit.
- **Batas penyimpanan.** Batas yang bisa diatur, menghapus unduhan paling jarang diputar saat terlampaui.
- **Ekspor unduhan.** Bagikan file unduhan, atau salin ke folder di desktop.

### Perbaikan bug

- **Hapus unduhan.** Unduhan yang dihapus tetap berstatus terunduh karena model tidak bisa mengosongkan nilai. Kini benar benar dihapus dari perpustakaan dan antrean.

## v25.0.0

Penemuan online.

### Fitur baru

- **Halaman artis.** Penulis hasil pencarian membuka halaman berisi lagu lokal artis itu dan tautan ke channel online.
- **Sheet lagu serupa.** Tombol radio di Now Playing menampilkan lagu serupa dengan aksi putar dan antrekan sebelum ada yang ditambahkan.
- **Riwayat pencarian.** Query terakhir tampil sebagai chip di tab Stream. Pakai ulang, hapus satu, atau hapus semua.
- **Fallback Invidious.** Saat semua instance Piped gagal, pencarian beralih ke mirror Invidious.
- **Detail stasiun.** Layar stasiun menampilkan negara, codec, bitrate, suara, tag, homepage, dan stasiun serupa.
- **Fallback lirik.** Saat LRCLIB tidak punya lirik, lyrics.ovh dicoba untuk lirik biasa.

## v24.0.0

Sapuan bug dari audit menyeluruh.

### Perbaikan bug

- **Tap di Library.** Mengetuk lagu yang tidak ada di antrean kini memutarnya, bukan diam saja, di daftar lagu, tampilan grup, dan layar playlist.
- **Hapus lagu aktif.** Menghapus lagu yang sedang diputar menghentikan atau memindahkan audionya, tidak lagi dibiarkan berbunyi.
- **Pemulihan antrean.** Lagu aktif dipulihkan berdasarkan id, jadi indeks usang tidak menunjuk lagu yang salah setelah restart.
- **Impor cadangan.** File yang salah atau rusak menampilkan pesan, bukan gagal diam diam.
- **Impor M3U.** Menambah playlist tidak lagi menimpa antrean saat ini.
- **Tambah ke playlist.** Menu di Library sekarang benar benar berfungsi.
- **Callback jaringan.** Tap chart dan saran radio tidak lagi melempar error saat offline.
- **Cek radio.** Pemeriksaan stream hanya saran, jadi stasiun yang menolak HEAD tetap diputar.
- **Waveform.** Nama file cache disanitasi, lagu terunduh mendapat waveform, dan pindah lagu cepat tidak menampilkan waveform lama.
- **Sampul album.** Pencarian yang gagal dicoba lagi, tidak dikunci selamanya.
- **Slider volume.** Ikut berubah saat volume diubah dari tempat lain.
- **Urut playlist.** Menjatuhkan playlist di posisi paling akhir bekerja.
- **Hapus dari playlist.** Daftar diperbarui di tempat, layar tidak tertutup.
- **Izin.** Jawaban izin media langsung dikirim lewat callback native, bukan menunggu jeda tetap.
- **Akhir shuffle.** Repeat mati menyelesaikan antrean acak, tidak berputar selamanya.
- **Persistensi shuffle.** Shuffle dari playlist disimpan.
- **File pembuka.** Argumen file ganda diabaikan.

## v23.0.0

Penguatan pemutar dan antrean.

### Fitur baru

- **Tab antrean dan undo.** Layar antrean punya tab Antrean dan Riwayat. Lagu yang dilepas bisa diurungkan dari snackbar, dan riwayat bisa dihapus.
- **Offset lirik.** Geser lirik sinkron 0,5 detik ke dua arah. Offset disimpan per lagu.
- **Edit lirik.** Edit lirik sinkron dan biasa secara manual, hasilnya di-cache untuk berikutnya.
- **Bagikan lirik.** Bagikan teks lirik bersama judul lagu.
- **Preset equalizer kustom.** Simpan gain band saat ini sebagai preset bernama dan hapus lagi nanti.

### Perbaikan bug

- **Preset EQ menumpuk.** Memilih preset bawaan dulu menambahkan boost di atas gain saat ini, jadi menekan preset yang sama terus menguat. Preset kini berupa kurva absolut.

### Ditunda

- **Crossfade.** Butuh player kedua dan serah terima volume di inti antrean. Tetap di roadmap sampai jalur gapless diverifikasi di perangkat.

## v22.0.0

Alat penguatan perpustakaan.

### Fitur baru

- **Pencarian global.** Satu bar di app bar mencari lagu, album, artis, playlist, dan riwayat sekaligus.
- **Penjelajah folder.** Chip tampilan Library kini berputar ke Folder, mengelompokkan lagu lokal per direktori.
- **Impor dan ekspor M3U.** Impor file M3U atau M3U8 sebagai playlist, dan bagikan playlist mana pun sebagai M3U untuk pemutar lain.
- **Editor tag diperluas.** Genre, artis album, tahun, dan nomor track bisa diedit selain judul, artis, dan album.
- **Pembuat smart playlist.** Buat playlist dari aturan (field, operator, nilai) yang dievaluasi langsung terhadap perpustakaan, termasuk genre, tahun, durasi, terunduh, dan favorit.
- **Rak baru ditambahkan.** Home menampilkan lagu hasil scan terbaru.

## v21.0.0

Polesan native dan performa.

### Perbaikan bug

- **Akhir antrean.** Auto-lanjut berhenti di lagu terakhir saat repeat mati, tidak lagi memutar ulang selamanya.
- **Tombol sebelumnya.** Memulai ulang lagu aktif setelah tiga detik, seperti pemutar musik native.
- **Loop A-B.** Seek dijalankan bergantian sehingga loop tidak menumpuk seek yang tumpang tindih.
- **Seek.** Seek dibatasi ke durasi lagu dan diabaikan pada stream live yang tidak bisa di-seek.

### Peningkatan

- **Sesi audio.** Aplikasi mendeklarasikan dirinya sebagai aplikasi musik dan pause saat headphone dicabut.
- **Notifikasi media.** Ikon notifikasi monokrom, aksi Favorit, dan sampul MediaStore untuk lagu lokal.
- **Sampul lokal di pemutar.** Now Playing dan Home menampilkan sampul album lagu lokal, bukan placeholder.
- **UI lebih ringan.** Gambar didekode sesuai ukuran tampil, JSON perpustakaan besar di-encode di isolate latar, dan drag slider volume tidak lagi me-rebuild seluruh aplikasi.

## v20.0.0

Platform dan aksesibilitas.

### Peningkatan

- **Buka file dari Windows.** File audio yang dikirim sebagai argumen, dari "Open with" atau dijatuhkan ke exe, diimpor dan diputar saat peluncuran.
- **Tombol media.** Tombol play/pause, berikutnya, sebelumnya, dan volume di keyboard desktop berfungsi.
- **Android Auto.** Aplikasi mendeklarasikan dukungan media untuk Android Auto, sehingga layanan media browser yang ada bisa muncul di mobil.
- **Aksesibilitas waveform.** Bar pencarian waveform punya label slider dan nilai progres untuk pembaca layar.

## v19.0.0

Lapisan data dan struktur.

### Peningkatan

- **Simpan terkoalesensi.** Penulisan perpustakaan, antrean, playlist, riwayat, jumlah putar, dan statistik dengar diserialkan dan digabung. Data lama tidak bisa lagi menimpa data baru, dan banyak perubahan cukup satu penulisan.
- **Scan di luar UI isolate.** Penggabungan file hasil scan dan pemangkasan file hilang berjalan di isolate latar, jadi perpustakaan besar tidak membekukan antarmuka.
- **Lagu aktif hilang.** Jika file yang sedang diputar lenyap dari perangkat, pemutaran pindah ke lagu berikutnya, bukan membiarkan audio lama berbunyi.
- **File layar lebih kecil.** File layar 5000 baris dipecah menjadi part file fokus untuk perpustakaan, beranda, antrean, pengaturan, stream, lirik, now playing, radio, waveform, statistik, dan shell.

## v18.0.0

Perombakan keandalan.

### Perbaikan bug

- **Salah lagu setelah tap cepat.** Permintaan pemutaran kini membawa token, dan permintaan lama yang lambat tidak bisa lagi menimpa lagu yang terakhir kamu pilih.
- **Lompat banyak lagu di akhir.** Auto-lanjut dari jendela outro dan dari status selesai dijaga, jadi hanya maju sekali.
- **Hapus lagu yang sedang diputar.** Menghapus item antrean aktif kini berpindah ke lagu berikutnya, bukan meninggalkan audio lama tetap berbunyi.
- **Putar setelah lagu habis.** Menekan play pada lagu yang sudah selesai memulai ulang dari awal, bukan diam saja.
- **Audio dibuka saat aplikasi berjalan.** Membuka file audio tidak lagi bergantung pada cold start. File diproses lewat onNewIntent dan dikirim ke aplikasi. Membuka file yang sama tidak menduplikasi salinan.

### Peningkatan

- **Pemutaran latar.** Izin WAKE_LOCK ditambahkan sesuai kebutuhan layanan media, dan foreground service tetap hidup saat pause.
- **Izin notifikasi.** Android 13 ke atas kini meminta izin notifikasi media saat pemutaran pertama, bukan hanya dari Pengaturan.
- **Tanpa macet di UI thread.** Pemindaian MediaStore, pembacaan sampul album, dan penyalinan file masuk berjalan di executor latar.
- **Startup lebih cepat.** Tab baru dibangun saat pertama dibuka, jadi layar tersembunyi tidak lagi memanggil jaringan saat peluncuran.
- **Future stabil.** Ukuran penyimpanan, ukuran unduhan, sampul album, dan parameter equalizer di-cache, tidak diminta ulang tiap rebuild.

## v17.0.0

UI pemutaran lebih halus dan aksesibilitas.

### Peningkatan

- **Rebuild posisi terpisah.** Posisi pemutaran kini mengalir lewat notifier khusus. Hanya mini player, kontrol Now Playing, slider waveform, dan lirik sinkron yang diperbarui tiap detik. Home, Perpustakaan, Stream, Playlist, dan Pengaturan tidak ikut rebuild.
- **Kurangi animasi.** Gulir lirik dan transisi halaman onboarding mengikuti pengaturan Kurangi animasi lewat token gerak bersama.
- **Notifikasi tetap sinkron.** Notifikasi media tetap menerima pembaruan posisi meski UI lain tidak rebuild untuk perubahan tersebut.

## v16.1.0

Pendalaman fitur yang sudah ada.

### Peningkatan

- **Pemeriksaan stream radio.** Mengetuk stasiun memeriksa alamat stream lebih dulu dan menawarkan stasiun berikutnya jika tidak merespons.
- **Cache lirik massal.** Pengaturan bisa mengambil dan menyimpan lirik lagu di perpustakaan sekaligus lalu melaporkan jumlah yang tersimpan.
- **Progres unduhan.** Tombol unduh di Now Playing menampilkan progres dan selesai atau gagal tanpa memblokir proses lain. Unduhan kini mengalir ke disk, tidak memuat seluruh file ke memori.
- **Statistik lebih dalam.** Statistik menambah daftar lagu teratas dengan jumlah putar, waktu dengar, dan tanggal terakhir diputar, serta perbandingan minggu ini dan minggu lalu.
- **Ringkasan koleksi.** Layar artis dan album menampilkan sampul, jumlah lagu, total durasi, dan total putaran.

## v16.0.0

Kontinuitas pemutaran.

### Peningkatan

- **Putaran tanpa jeda.** Antrean lokal bisa diputar sebagai satu sumber native yang tersambung. Fungsi murni menolak lagu online, radio, dan file hilang. Fitur ini opsional sampai diverifikasi di perangkat.
- **Pemulihan sesi media.** Notifikasi media diterbitkan ulang saat aplikasi dibuka kembali sehingga judul, posisi, dan status putar kembali cocok setelah layanan dibuat ulang.
- **Cache sampul persisten.** Album art yang sudah didekode disimpan ke file sementara dan dipakai ulang setelah aplikasi dibuka, tanpa memanggil kanal native tiap render.
- **Pemulihan lebih lengkap.** Cadangan kini menerapkan kembali pengaturan gapless, cache online, acak, dan lewati intro atau outro.

## v15.1.0

Peningkatan keandalan hybrid.

### Peningkatan

- **Ulangi URL stream.** Resolusi audio online mencoba sekali lagi dan menghapus URL cache yang usang sebelum gagal.
- **Rincian penyimpanan.** Pengaturan memisahkan ukuran unduhan dari ukuran cache.

## v15.0.0

Konektivitas hybrid.

### Peningkatan

- **Mode offline dihapus.** Sakelar jaringan global dan semua pengaman fitur dihapus. Pemutaran lokal dan streaming online berjalan berdampingan.
- **Ulangi per fitur.** Chart, pencarian, radio, dan lirik menampilkan tombol Ulangi saat request gagal, bukan dinonaktifkan.
- **Cache online default.** Cache audio streaming aktif secara default sehingga lagu online yang pernah diputar bisa diputar ulang tanpa koneksi.
- **Cadangan lengkap.** JSON cadangan kini memuat suasana, cache lirik, posisi lanjut, gain, preset antrean, stasiun favorit, jumlah putar, statistik, dan pengaturan. Pemulihan menerapkan data tersebut.
- **Bagian Jaringan.** Pengaturan menjelaskan perilaku hybrid dan opsi cache, bukan sakelar offline.

## v14.0.0

Pendalaman fitur yang sudah ada.

### Peningkatan

- **Sampul album.** Album art lokal dari MediaStore kini didekode native dan tampil di Album serta baris Perpustakaan.
- **Layar koleksi.** Artis dan Album membuka layar khusus dengan putar semua, acak, dan tambah semua ke favorit.
- **Ulangi pemutaran.** Now Playing menampilkan tombol Coba lagi saat pemutaran gagal.
- **Wawasan dengar.** Statistik menambah Artis teratas dan Album teratas dari jumlah putaran.
- **Lompat lirik.** Ketuk baris lirik sinkron untuk melompat ke waktu tersebut.
- **Stasiun favorit.** Ketuk stasiun favorit di Playlist langsung memutar stream meski belum ada di antrean.
- **Acak tersimpan.** Mode acak kini bertahan setelah aplikasi dibuka ulang.

## v13.0.0

Penyempurnaan platform.

### Fitur baru

- **Mode mobil.** Skala teks global naik agar kontrol mudah dilihat saat menyetir.
- **Peta dengar.** Layar statistik menampilkan grid aktivitas 28 hari.

### Catatan

- Drag and drop Windows dan golden image tests ditunda karena memerlukan kerja platform dan fixture tambahan.

## v12.1.0

Perluasan fitur.

### Fitur baru

- **Campuran harian.** Racikan lokal dari lagu paling sering, terakhir diputar, dan perpustakaan.
- **Tag suasana.** Tandai lagu sebagai Tenang, Fokus, atau Berenergi dari detail lagu.
- **Aksi cepat.** Panel Now Playing untuk preset tidur, kecepatan, dan hapus loop.
- **Preset tidur.** Menambah 45 menit ke dialog timer tidur.
- **Cache lirik.** Lirik yang diambil disimpan di perangkat dan bisa dibuka offline.
- **Bagikan pilihan.** Bagikan banyak lagu terpilih dari bilah seleksi Perpustakaan.

## v12.0.0

Fondasi desain.

### Fitur baru

- **Token desain.** Warna brand, ruang, radius, dan konstanta gerak tersimpan dalam satu berkas.
- **Tema gelap utama.** Gelap jadi visual default untuk instalasi baru, Material You tetap tersedia lewat aksen Sistem.
- **Onboarding.** Alur tiga kartu saat pertama buka menjelaskan auto scan, pemutaran, dan notifikasi.
- **Lanjutkan mendengar.** Beranda menampilkan lagu dengan posisi tersimpan dan progress bar kecil.
- **Transisi Hero artwork.** Sampul mini player bertransisi ke sampul Now Playing.
- **Kurangi animasi.** Pengaturan aksesibilitas mengganti animasi panjang dengan fade singkat.

## v11.0.0

Pemolesan cerdas.

### Fitur baru

- **Warna dari sampul.** Now Playing bisa mengambil warna dari sampul lagu online.
- **Mode karaoke.** Layar lirik menampilkan baris aktif dan berikutnya secara besar.
- **Preset antrian.** Simpan antrian sekarang, muat lagi, dan hapus preset.
- **Sampul playlist.** Pilih sampul playlist dari salah satu lagunya.
- **Jeda di akhir lagu.** Opsi timer tidur yang berhenti setelah lagu selesai.
- **Ukuran teks.** Slider skala teks global.

## v10.1.0

Integrasi sistem.

### Fitur baru

- **Widget kedua.** Widget 4x2 menampilkan empat playlist pertama dan membuka aplikasi saat diketuk.
- **Buka audio dari aplikasi lain.** Bagikan file audio ke Niusic lewat intent VIEW Android; file disalin ke aplikasi dan masuk perpustakaan.
- **Sampul lokal di notifikasi.** Album art dari MediaStore tampil di notifikasi dan layar kunci.

## v10.0.0

Kontrol pemutaran lanjutan.

### Fitur baru

- **Lanjutkan posisi.** Tiap lagu mengingat posisi terakhir diputar.
- **Lewati intro dan akhir.** Detik bisa diatur, ada tombol Lewati intro di Now Playing.
- **Gain per lagu.** Penyesuaian dB untuk rekaman yang pelan.
- **Preset buffer.** Hemat, Normal, Besar, diterapkan saat pemutar dibuat.
- **Ulang A-B.** Tandai awal dan akhir, ulang rentang itu saja.
- **Preset EQ.** Rata, Bass, Vokal, Rock, Jazz.
- **Mode fokus.** Sembunyikan kontrol sampai diketuk.
- **Aksi akhir lagu.** Pilih Lanjut, Jeda, atau Ulang.

## v9.0.0

Rasa native dan integrasi sistem.

### Fitur baru

- **Material You.** Opsi aksen Sistem memakai palet wallpaper perangkat di Android 12 ke atas.
- **Pemutar imersif.** Mode layar penuh Now Playing opsional dengan gestur geser lagu pada sampul.
- **Tampilan grid.** Toggle grid/list perpustakaan di ponsel.
- **Haptic.** Getaran halus pada aksi pemutaran dan bagikan.
- **Mode offline.** Satu toggle mematikan permintaan jaringan chart, pencarian, radio, dan lirik.

## v8.1.0

Kontrol audio dan tambahan radio.

### Fitur baru

- **Lewati hening dan nada dasar.** Kontrol Android untuk audio lokal, tersimpan di Pengaturan.
- **Preset kecepatan.** Chip 0,75x, 1x, 1,25x, 1,5x, dan 2x di Now Playing.
- **Filter negara radio.** Stasiun teratas Indonesia, Amerika Serikat, Inggris, Jerman, dan Prancis.
- **Stasiun favorit.** Tandai stasiun di tab Radio; daftarnya tampil di Playlist.
- **Metadata ICY.** Judul lagu langsung dari stream tampil di Now Playing bila tersedia.
- **Cache audio online.** Opsi menyimpan audio streaming untuk putar ulang offline.

## v8.0.0

Perpustakaan pintar dan portabilitas data.

### Fitur baru

- **Artis dan Album.** Perpustakaan punya tampilan Lagu, Artis, dan Album dari metadata MediaStore.
- **Filter perpustakaan.** Chip Semua, Lokal, Terunduh, Online, dan Radio.
- **Playlist pintar.** Baru ditambahkan dan Belum pernah diputar di tab Playlist.
- **Urutan baru ditambahkan.** Opsi sortir baru di menu Perpustakaan.
- **Bersihkan duplikat.** Deteksi lagu dengan judul, artis, dan durasi sama, hapus salinan sekaligus.
- **Ubah info lagu.** Judul, artis, dan album bisa diubah sebagai overlay lokal tanpa menyentuh file audio.
- **Cadangan dan pemulihan.** Ekspor perpustakaan, playlist, dan suntingan ke JSON, lalu pulihkan tanpa duplikat.
- **Manajer penyimpanan.** Ukuran cache dan tombol hapus cache waveform di Pengaturan.
- **Statistik dengar.** Detik mendengar harian, grafik mingguan, dan ekspor CSV.

## v7.0.0

Pengelolaan playlist dan pemolesan timer tidur.

### Fitur baru

- **Aksi playlist.** Ganti nama dan hapus playlist lewat dialog, seret untuk mengurutkan, dan lihat jumlah lagu plus total durasi pada tiap baris.
- **Putar semua / Acak semua.** Buka playlist mana pun dan langsung putar dari app bar, dengan opsi acak.
- **Pelanan saat tidur.** Saat timer tidur aktif, volume turun perlahan 10 detik sebelum pemutaran berhenti. Bisa dimatikan di Pengaturan.

### Perbaikan bug

- **load() idempoten.** Memanggil `load()` dua kali tidak lagi menggandakan perpustakaan, playlist, atau riwayat di memori.

## v6.0.0

Pengelolaan perpustakaan dan antrian.

### Fitur baru

- **Pilih banyak di Perpustakaan.** Tahan lama lagu apa pun untuk masuk mode pilih. Tambahkan lagu terpilih ke antrian, Favorit, atau playlist dalam satu aksi.
- **Layar riwayat penuh.** Ketuk Lihat semua di samping Baru diputar di Beranda untuk membuka seluruh riwayat dengar.
- **Detail lagu.** Menu titik tiga di Perpustakaan, Now Playing, dan Riwayat menampilkan detail lagu: sumber, durasi, jumlah putar, dan path lokal, dengan aksi Putar berikutnya, Favorit, dan Bagikan.

## v5.0.0

Bar seek hingga menggunakan waveform di Now Playing (Android).

### Fitur baru

- **Bar seek waveform.** Now Playing di Android menggambar bar waveform nyata via plugin resmi ryanheise.com just_waveform. Ketuk atau seret untuk melompat ke posisi. Jatuh ke slider saat waveform tidak tersedia (Windows, stream remote, kesalahan ekstraksi).

## v4.2.0

Perehatan dan pengoptimalan jalan kerja.

### Peningkatan

- **Biaya notifikasi media.** `_syncNotification` sekarang membandingkan versi antrian sebagai ganti membangun ulang daftar item notifikasi pada setiap detikan tick per detik saat pemutaran berjalan.
- **Lookup baris perpustakaan.** Baris perpustakaan memakai peta indeks antrian yang telah dipreset (O(1)) sebagai ganti pencarian linier per baris per render.
- **Pembersihan.** Izin yang tidak dipakai lagi, WAKE_LOCK dan ACCESS_NETWORK_STATE, dihapus (sisa v4.1.0).
- **Home build.** Most-played dibangun sekali per render, bukan per-notify.

### Perbaikan bug

- **Kerjaan di tes.** Tes baru: queueVersion naik pada playAt, moveQueueItem, removeQueueItem, dan clearQueue; moveQueueItem menjaga lagu saat ini konsisten.

## v4.1.0

Optimalisasi dan pembersihan.

### Peningkatan

- **Pembersihan izin.** Izin yang tidak digunakan lagi, WAKE_LOCK dan ACCESS_NETWORK_STATE, dihapus. Pemutaran, FGS media, notifikasi, dan radio tetap berfungsi.
- **Home build.** Most-played dibangun sekali per render, bukan per-notify.

### Perbaikan bug

- **Kerjaan di tes.** Tes unit baru untuk favorit (toggle, pin, persistensi setelah restart) dan menyimpan antrian sebagai playlist.

## v4.0.0

Radio internet, favorit, dan perbaikan antrian.

### Fitur baru

- **Radio internet.** Direktori komunitas dari radio-browser.info. Cari stasiun atau lihat beranda, ketuk untuk mainkan. Stream bisa berjalan langsung dengan mesin yang sama, lanjutkan setelah restart, dan menampilkan chip LIVE di Now Playing. Codec tidak bisa diputar (ogg) difilter keluar.
- **Favorit.** Playlist Favorit terlampir di atas tombol pada tab Playlist. Heart button pada tab Perpustakaan, playlist, dan Now Playing memasukkan/keluar lagu dari daftar tersebut. Disimpan di perangkat.
- **Pembaruan antrian.** Simpan antrian sebagai playlist, atau bersihkan antrian seluruhnya. Baris antrian menyoroti lagu saat ini dan baris ganda tidak lagi menimbulkan key error.

### Peningkatan

- **Menu urutkan perpustakaan.** Urutkan bisa diakses dari toolbar di mana pun di tab Perpustakaan.
- **Layar playlist.** Playlist Favorit dipin di atas dengan ikon hati, sehingga satu tap mengambil favorit Anda.
- **Instansi radio.** Direktori radio memakai tiga instansi regional dengan failover transparan saat error.
- **Now Playing.** Untuk lagu radio langsung, seek bar dan jam posisi diganti dengan chip LIVE yang bersih dan nama radio saat ini.
- **Pemeliharaan.** Versi 4.0.0; uji layanan mencakup parsing direktori radio dan respons endpoint stasiun.

## v3.0.0

Ganti mesin pemutaran plus fitur baru: equalizer, paling sering diputar, urutkan perpustakaan, dan bagikan.

### Fitur baru

- **Equalizer.** Lima band dalam desibel, ditambah penguat volume. Hanya Android, tanpa izin tambahan. Pengaturan menerapkan equalizer langsung saat musik diputar.
- **Paling sering diputar.** Beranda menampilkan lagu yang paling sering kamu putar dengan jumlah pemutarannya. Disimpan di perangkat, tidak diunggah.
- **Urutkan perpustakaan.** Urutkan berdasarkan nama, artis, durasi, atau terakhir diputar dari toolbar di tab Perpustakaan.
- **Bagikan.** Bagikan lagu yang sedang diputar dari layar Now Playing. Lagu online dibagikan sebagai tautan YouTube.

### Peningkatan

- **Mesin pemutar baru.** Berpindah dari audioplayers ke just_audio. Penanganan state lebih andal, indikator buffering nyata (spinner saat memuat), deteksi selesai akurat, dan lompat posisi lebih presisi. Fokus audio dan interupsi telepon ditangani mesin.
- **Hitung mundur timer tidur.** Now Playing menampilkan hitung mundur langsung dengan tombol batalkan saat timer aktif.
- **Lanjutkan saat restart.** Menekan putar setelah aplikasi dibuka lagi memuat lagu yang tersimpan di antrian, bukan diam.
- **Pemutaran Windows native.** Windows memakai backend WinRT MediaPlayer.
- **Acak jujur.** Acak memilih lagu berikutnya secara acak tanpa mengulang lagu yang sedang diputar.

### Perbaikan bug

- **Layar peluncuran berhenti.** Future parameter equalizer baru ada setelah pemutaran dimulai. Aplikasi tidak lagi menunggunya saat dibuka, jadi startup dingin langsung menampilkan UI.
- **Crash setSpeed saat startup.** Volume dan kecepatan diterapkan setelah sumber audio diatur, saat mesin siap menerimanya.

## v2.4.1

Patch: baris perpustakaan muat di layar.

### Perbaikan bug

- **Baris perpustakaan.** Di ponsel, daftar perpustakaan kini memakai baris dengan tinggi alami, bukan grid aspek tetap, sehingga avatar dan subjudul tidak lagi terpotong tepi kartu.

## v2.4.0

Pindai otomatis musik perangkat, desain ulang layar Pengaturan, dan pesan error pemutaran yang lebih jelas.

### Fitur baru

- **Pindai otomatis.** Android memindai file musik perangkat saat aplikasi dibuka dan menambahkannya ke perpustakaan secara otomatis. Aplikasi memantau database media dan langsung mendeteksi lagu baru begitu muncul. Tidak perlu impor manual.
- **Kontrol pindai di Pengaturan.** Lihat hasil pindai terakhir, minta izin akses file musik, dan picu pindai ulang. Aplikasi meminta izin satu kali saat pertama buka.

### Peningkatan

- **Desain ulang Pengaturan.** Bagian-bagian dalam kartu dengan ikon, tipografi lebih jelas, pilihan warna aksen membulat, header dengan mark aplikasi dan versi, dan tata letak lebih tenang.
- **Pesan error pemutaran lebih jelas.** File hilang dan kegagalan streaming tampil sebagai snackbar dan di layar Now Playing, bukan gagal diam-diam.
- **Baris perpustakaan.** Entri perpustakaan memakai tata letak baris lebih tenang dengan teks yang dipotong rapi.

### Perbaikan bug

- **Path file lokal usang.** Pemutaran kini memeriksa keberadaan file sebelum memutar, dan entri lokal dengan file yang hilang dihapus dari perpustakaan lewat pindai real-time.

## v2.3.0

Stream tab restyle with bigger list items and a cleaner layout.

### Improvements

- **Stream layout.** Search results render as a simple list with square thumbnails, clearer titles, a prominent play button, and icon-only Videos / Channels / Playlists filter pills. No more horizontal chip rows.
- **Cleaner search field.** The field uses the filled style for a calmer look.

## v2.2.0

Audit rilis: memperbaiki bug library terduplikasi dan meningkatkan aksesibilitas pemutar mini.

### Perbaikan bug

- **Duplikat antrean.** Menambahkan lagu online yang sama ke antrean tidak lagi menggandakannya di perpustakaan.

### Peningkatan

- **Pemutar mini aksesibel.** Kontrol putar/jeda pemutar mini kini punya label yang benar untuk screen reader.
- **Warna error.** Pesan error "Sedang diputar" memakai warna error tema, bukan merah hard-coded.

## v2.1.0

Memperdalam pengalaman pertama dibuka dan memperbarui panduan state kosong.

### Peningkatan

- **Kartu state kosong.** Pengguna baru melihat penjelasan jelas tentang impor lokal vs tab Streaming, dengan tombol Tambah musik langsung.
- **Audit rilis.** Build debug APK dan jalan di emulator Android; Home, chart, state kosong, dan navigasi terkonfirmasi.

## v2.0.0

Memperbaiki blokir startup yang membuat aplikasi terlihat rusak, dan menulis ulang impor lokal agar andal di Android.

### Perbaikan bug

- **Blokir startup.** Niusic tidak lagi meminta izin notifikasi saat pertama buka. Izin hanya diminta dari Pengaturan. Android tidak lagi menahan UI di balik dialog izin.
- **Impor lokal.** File yang dipilih disalin ke direktori dokumen app, sehingga pemutaran berjalan setelah restart pada scoped storage Android 13+.

### Peningkatan

- **Reliabilitas Piped.** Pencarian kini memakai lima instance Piped publik dengan fallback.
- **Tombol Pengaturan.** Bagian Notifikasi langsung untuk pengguna yang ingin kontrol media di notifikasi.

## v1.8.0

Audit rilis: perbaikan stabilitas, urutan antrean persisten, dan penggunaan ulang penyimpanan.

### Peningkatan

- **Persistensi antrean.** Mengurutkan atau menghapus item antrean kini menyimpan urutan antrean ke disk.
- **Metadata media.** Item media di notifikasi tidak lagi memakai durasi lagu yang sedang diputar untuk item lain.
- **Ikon tab Streaming.** Memakai ikon cari alih-alih ikon yang tidak relevan.

## v1.7.0

Audit rilis: memperbaiki kebocoran penyimpanan dan memperkuat startup aplikasi serta alur pembersihan.

### Peningkatan

- **Bersihkan penyimpanan.** "Hapus semua data" kini juga menghapus file audio unduhan di disk, bukan hanya mengubah metadata.
- **State startup.** Cache widget dan notifikasi diatur ulang dengan benar setelah data dihapus, sehingga UI langsung menampilkan perpustakaan kosong.

## v1.6.0

Mengurangi alokasi berlebih pada notifikasi pemutaran dan pembaruan widget, serta mengaudit jalur panas untuk stabilitas Android.

### Peningkatan

- **Sinkron notifikasi.** Item media disimpan dalam cache per antrean, dan panggilan sinkron ganda ditekan saat tidak ada yang berubah di lagu saat ini.
- **Stabilitas Android.** Startup kini memuat secara tangguh dan layar Beranda selalu terbuka.

## v1.5.0

Mendesain ulang UI aplikasi agar lebih rapi dan konsisten di Android dan Windows.

### Fitur baru

- **Tema baru.** Tema Material 3 dengan kartu membulat, navigasi lebih tenang, dan warna aksen yang lebih jelas.

### Peningkatan

- **Layar Beranda.** Kartu hero sedang diputar, header bagian dengan ikon, baris chart horizontal, dan daftar terakhir/terunduh dalam kartu.
- **Sedang diputar.** Artwork besar dengan bayangan, latar gradien, tipografi tenang, dan kontrol mengikuti aksen.
- **Pengaturan.** Label bagian jelas, tata letak sama seperti sisa aplikasi.
- **Pemutar mini.** Pemutar mini membulat mengambang dengan nuansa progres.

## v1.4.0

Menambahkan perbaikan runtime Android dan memperkuat startup aplikasi.

### Fitur baru

- **Permintaan izin notifikasi.** MainActivity kini meminta POST_NOTIFICATIONS di Android 13+, agar notifikasi media muncul.
- **Audio service activity.** MainActivity kini turunan AudioServiceActivity, base yang direkomendasikan audio_service.

### Peningkatan

- **Ketahanan startup.** Jika memuat data lokal melempar error, Niusic tetap terbuka dan menampilkan error di layar Beranda alih-alih berhenti di spinner. Tab tetap bisa dipakai.

## v1.3.0

Menambahkan kontrol keyboard desktop dan penyesuaian memori decode gambar.

### Fitur baru

- **Kontrol keyboard desktop.** Space putar/jeda, panah lompat dan ubah volume, Ctrl+panah lewati lagu.

### Peningkatan

- **Cache gambar.** Gambar jaringan memakai parameter cacheWidth sehingga thumbnail dan banner memakai memori lebih sedikit.
- **Optimalkan.** Import tidak terpakai dihapus. Analisis dan tes bersih.

## v1.2.1

Layar lirik kini mengikuti lagu saat lirik bertanda waktu tersedia.

### Fitur baru

- **Lirik sinkron.** Jika LRCLIB memiliki lirik bertanda waktu, layar menyorot baris aktif dan menggulir otomatis ke baris itu. Lirik polos tetap tampil seperti biasa.

## v1.2.0

Menambahkan widget home screen Android untuk sedang diputar.

### Fitur baru

- **Widget home screen.** Menampilkan judul dan artis saat ini dengan tombol sebelumnya, putar/jeda, dan berikutnya. Ketuk cover art atau judul untuk membuka Niusic.
- **Pembaruan widget.** Niusic menulis status widget ke SharedPreferences pada setiap perubahan pemutaran dan memberi tahu widget untuk mengikat ulang.

### Peningkatan

- **Manifest Android.** Mendaftarkan receiver widget dan mempertahankan media service dari v1.1.0.

## v1.1.0

Menambahkan kontrol notifikasi media OS di Android sehingga Niusic bisa terus memutar di latar belakang.

### Fitur baru

- **Notifikasi media.** Android menampilkan judul, artis, putar/jeda, lewati berikutnya, lewati sebelumnya, berhenti, dan lompat di notifikasi saat musik diputar.

### Peningkatan

- **Status notifikasi.** Aplikasi mengirim antrean, status putar, posisi, dan item media ke notifikasi OS pada setiap perubahan status.
- **Windows tidak terganggu.** Di Windows, handler notifikasi tidak didaftarkan; aplikasi berjalan seperti sebelumnya.
- **Manifest Android.** Foreground service dan media button receiver dideklarasikan dengan foreground type mediaPlayback.

## v1.0.0

Rilis stabil pertama. Pemutaran lokal dan online, unduhan, lirik, radio, chart, dan UI adaptif desktop dan mobile.

### Peningkatan

- **Persistensi antrean.** Urutan antrean dan posisi putar bertahan setelah restart.
- **Manajemen penyimpanan.** Pengaturan menampilkan ukuran unduhan dan menghapus semua unduhan.
- **Artefak rilis.** CI memverifikasi aset APK dan zip ada sebelum terbit.
- **Keamanan.** Pemutaran online meng-resolve URL audio baru per lagu dan fallback saat satu sumber gagal.

## v0.8.0

Menambahkan playlist online, persistensi antrean, dan manajemen penyimpanan.

### Fitur baru

- **Playlist online.** Pencarian kini menampilkan playlist online. Buka satu, putar, atau simpan sebagai playlist lokal.
- **Persistensi antrean.** Urutan antrean dan posisi putar tetap ada setelah aplikasi restart.
- **Ringkasan penyimpanan.** Ukuran unduhan tersedia lewat `totalDownloadBytes` dan `clearDownloads`.

## v0.7.0

Menambahkan browse kanal, saran pencarian, kecepatan putar, dan tema aksen. Juga memperbaiki radio terkait dan mendokumentasikan kesenjangan yang tersisa.

### Fitur baru

- **Browse kanal.** Buka kanal mana pun dari pencarian dan lihat banner, avatar, pelanggan, dan unggahan.
- **Saran pencarian.** Ketuk chip saran untuk mencari lagi secara instan.
- **Kecepatan putar.** Atur 0,5x hingga 2,0x di Pengaturan. Kecepatan tersimpan.
- **Tema aksen.** Pilih aksen indigo, teal, ungu, atau oranye di Pengaturan.
- **Radio asli.** Radio kini mengutamakan stream terkait untuk video saat ini, lalu fallback ke pencarian.

### Peningkatan

- **Analisis kesenjangan.** `docs/GAPS.md` mencantumkan fitur Auralys mana yang sudah dibuat dan mana yang butuh akun atau kode native.

## v0.6.0

Membuat UI native untuk setiap perangkat: sidebar dan sekarang diputar dua pane di desktop, dan bar bawah di mobile. Juga memperbaiki bug pencarian antrean dan memperketat fokus audio.

### Fitur baru

- **Sidebar desktop.** Pada lebar tablet dan desktop, aplikasi menampilkan NavigationRail dengan label, bukan bar bawah.
- **Sedang diputar dua pane.** Di desktop, artwork ada di samping kontrol. Di mobile, mereka ditumpuk vertikal.
- **Grid adaptif.** Perpustakaan, hasil pencarian, dan chart Beranda beralih dari 1 kolom di mobile ke 2 atau 3 kolom di layar lebar.

### Peningkatan

- **Perbaikan bug antrean.** Ketuk item perpustakaan kini memutar lagu pada posisi antreannya, bahkan setelah antrean diurut ulang.
- **Fokus audio.** Android meminta fokus audio musik sebelum pemutaran.
- **Tes responsif.** Tes widget ditambah untuk tata letak bar bawah sempit dan rail lebar.

## v0.5.0

Menambahkan lirik, chart harian, radio, dan timer tidur.

### Fitur baru

- **Lirik.** Tombol lirik di Sedang diputar memuat lirik polos dari LRCLIB untuk lagu saat ini.
- **Chart harian.** Beranda menampilkan lagu teratas Deezer. Ketuk tile untuk memutarnya di YouTube.
- **Radio.** Tombol radio menambahkan lagu YouTube terkait untuk lagu saat ini ke antrian.
- **Timer tidur.** Jeda pemutaran setelah 15, 30, atau 60 menit, atau matikan.

## v0.4.0

Menambahkan unduhan offline, pilihan kualitas audio, dan layar antrean yang bisa diatur ulang dan dipangkas.

### Fitur baru

- **Unduhan offline.** Unduh audio YouTube ke perangkat dan putar tanpa internet. Kelola unduhan dari Beranda.
- **Daftar terunduh dan hapus.** Beranda menampilkan lagu terunduh. Ketuk untuk putar atau pakai ikon hapus untuk bebas ruang.
- **Kualitas audio.** Pilih bitrate rendah atau tinggi di Pengaturan. Pilihan tersimpan di perangkat.
- **Layar antrean.** Tombol antrean di Sedang diputar membuka daftar yang bisa digeser untuk diurutkan ulang dan diketuk untuk dihapus.

### Peningkatan

- **Prioritas offline.** Lagu terunduh diputar dari disk, bukan dari jaringan.

## v0.3.0

Menambahkan pencarian dan pemutaran online, sehingga Niusic kini memutar musik YouTube seperti Auralys selain file lokal.

### Fitur baru

- **Pencarian online.** Cari video YouTube dari tab Streaming dan lihat judul, kanal, dan thumbnail.
- **Pemutaran online.** Ketuk hasil untuk memutar audio streaming. Lagu remote masuk antrian, riwayat, dan playlist seperti lagu lokal.
- **Tampilan thumbnail.** Layar Sedang diputar menampilkan thumbnail video bila tersedia.

### Peningkatan

- **Pencarian tangguh.** Pencarian mencoba dua instance Piped publik berurutan, sehingga satu gangguan tidak merusak tab.
- **URL audio ter-cache.** URL Googlevideo yang di-resolve disimpan di memori selama 1 jam.
- **Error lebih baik.** Kegagalan pencarian dan pemutaran menampilkan pesan ramah dan menjaga pemutaran yang ada tetap utuh.

## v0.2.1

Menambahkan icon aplikasi Niusic Bars di Android dan Windows dan menampilkannya di header README.

### Fitur baru

- **Icon aplikasi.** Icon launcher Android dan `app_icon.ico` Windows kini memakai mark Bars baru.
- **Logo README.** Header README menampilkan mark baru dalam kedua bahasa.

### Peningkatan

- **Aset brand.** Master SVG ada di `assets/niusic-mark.svg` dengan gambar PNG header di `assets/niusic-mark.png`.

## v0.2.0

Menambahkan paket exe Windows ke rilis dan memangkas kerja rebuild, ukuran APK, dan penulisan disk saat pemutaran.

### Fitur baru

- **Paket exe Windows.** Rilis kini menyertakan `niusic-windows-x64.zip` berisi `niusic.exe` dan DLL, bersama APK Android.
- **Dua APK Android.** Rilis kini menyertakan build arm64-v8a dan armeabi-v7a.

### Peningkatan

- **UI pemutaran lebih cepat.** Pembaruan posisi memberi tahu UI satu kali per detik, bukan beberapa kali per detik.
- **Perpustakaan lebih cepat.** Pencarian perpustakaan dan pencarian antrian memakai indeks yang dihitung di awal, bukan pemindaian linear berulang.
- **APK lebih kecil.** Build rilis mengaktifkan minifikasi dan penyusutan sumber daya.
- **Penulisan disk lebih sedikit.** Pengaturan disimpan di cache dan perubahan volume diberi debounce 300 ms.
- **Tab stabil.** Tab memakai IndexedStack sehingga berpindah tab tidak membangun ulang progres.

## v0.1.0

Rilis local-first dengan satu codebase Flutter untuk Android dan Windows. Memutar file musik di perangkat kamu dengan perpustakaan, antrian, playlist, dan riwayat.

### Fitur baru

- **Perpustakaan lokal.** Impor file audio dengan pemilih file sistem dan cari berdasarkan judul.
- **Kontrol pemutaran.** Putar, jeda, lewati, lompat, volume, acak, dan ulangi.
- **Playlist.** Buat, hapus, tambah, dan hapus lagu di perangkat.
- **Beranda dan pemutar mini.** Lihat lagu baru diputar dan buka pemutar penuh dari bar bawah.
- **UI dwibahasa.** Beralih antara English dan Bahasa Indonesia di Pengaturan.
- **Tema.** Pakai tema sistem, terang, atau gelap.

### Peningkatan

- **Satu codebase.** Satu proyek Flutter membangun APK Android dan exe Windows.
- **Penyimpanan di perangkat.** Path perpustakaan, playlist, riwayat, dan pengaturan tetap di perangkat.
