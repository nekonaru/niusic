<div align="center">
  <img src="assets/niusic-mark.png" alt="Niusic logo" width="120" />
  <h1>Niusic: Pemutar Musik Lokal dan Online</h1>
  <p><b>Putar musik lokal dan online di Android dan Windows dengan perpustakaan, antrean, playlist,<br/>
  pencarian YouTube, unduhan, lirik, dan radio. Tanpa akun.</b></p>

  <a href="https://github.com/nekonaru/niusic/releases"><img src="https://img.shields.io/github/v/release/nekonaru/niusic?style=flat-square&color=blue" alt="Release" /></a>
  <a href="https://github.com/nekonaru/niusic/actions/workflows/ci.yml"><img src="https://github.com/nekonaru/niusic/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  <img src="https://img.shields.io/badge/Flutter-3.47-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20Windows-000000?style=flat-square" alt="Platform" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square" alt="License" />
  <img src="https://img.shields.io/badge/Status-Active-brightgreen?style=flat-square" alt="Status" />
</div>

<br />

[English](README.md) | **Bahasa Indonesia**

> [!NOTE]
> Niusic memutar file lokal tanpa jaringan dan streaming musik online saat kamu membuka tab Streaming. Di Android 13+ aplikasi meminta izin akses file musik sekali saat pertama dibuka, dan izin notifikasi saat kamu pertama kali memutar lagu agar kontrol pemutaran muncul.

---

## Daftar Isi

- [Tentang](#tentang)
- [Fitur](#fitur)
- [Kebutuhan](#kebutuhan)
- [Instalasi](#instalasi)
- [Penggunaan](#penggunaan)
- [Bahasa Tampilan](#bahasa-tampilan)
- [Sumber Data](#sumber-data)
- [Struktur Project](#struktur-project)
- [Pengembangan](#pengembangan)
- [Pengujian](#pengujian)
- [Keamanan](#keamanan)
- [Continuous Integration](#continuous-integration)
- [FAQ](#faq)
- [Penulis](#penulis)
- [Penafian](#penafian)
- [Lisensi](#lisensi)

---

## Tentang

Niusic adalah pemutar musik hybrid untuk Android dan Windows: satu basis kode Flutter yang memutar file lokal tanpa jaringan dan streaming musik online saat diinginkan. Aplikasi memindai perpustakaan perangkat, menyimpan semuanya di perangkat, dan menambah pencarian YouTube, radio internet, lirik sinkron, unduhan, serta dasbor kebiasaan mendengarkan. Pemutaran lokal tidak butuh koneksi, dan fitur online gagal satu per satu tanpa memblokir aplikasi. Build rilis memakai APK terminifikasi dan exe Windows dalam zip.

> _"Musikmu tetap di perangkatmu."_

---

## Fitur

### Pemutaran

| Fitur | Deskripsi |
|---------|-------------|
| **Putar dan jeda** | Putar lagu, jeda, lanjutkan, lewati ke berikutnya atau sebelumnya. |
| **Seek dan volume** | Geser posisi dalam lagu dan atur volume. |
| **Acak dan ulang** | Aktifkan acak dan ulang mati, semua, atau satu. |
| **Antrean** | Putar seluruh perpustakaan sebagai antrean, berurutan. |
| **Seek bar waveform** | Android menampilkan waveform asli di bawah playhead untuk file lokal. |
| **Equalizer** | Lima band dalam desibel, plus loudness enhancer. Hanya Android. |
| **Pemutaran lanjutan** | Posisi lanjut, lewati intro dan outro, preset buffer, loop A-B, mode fokus, aksi akhir. |
| **Kecepatan dan nada** | Kecepatan 0.5x sampai 2.0x, kontrol nada, dan lewati bagian hening. |
| **Opsi tanpa jeda** | Antrean lokal bisa diputar tanpa jeda antar lagu. Opsional di Pengaturan. |
| **Pemulihan sesi media** | Notifikasi media diterbitkan ulang setelah aplikasi dibuka kembali. |

### Perpustakaan

| Fitur | Deskripsi |
|---------|-------------|
| **Scan otomatis** | Di Android, Niusic memindai perangkat otomatis dan menangkap file baru secara real time. Tidak perlu tambah manual. |
| **Impor audio** | Pilih beberapa file audio lewat file picker sistem. |
| **Pencarian** | Filter perpustakaan berdasarkan judul, artis, album, atau genre. |
| **Urutan** | Urutkan berdasarkan nama, artis, durasi, atau terakhir diputar. |
| **Multi-pilih** | Tekan lama untuk memilih banyak lagu lalu antrekan, favoritkan, atau masukkan ke playlist. |
| **Detail** | Detail lagu: sumber, durasi, jumlah putar, path lokal, dan aksi. |
| **Paling sering** | Lihat lagu paling sering diputar beserta jumlahnya di Beranda. Disimpan di perangkat. |
| **Favorit** | Tandai hati dari Perpustakaan atau Sedang diputar. Favorit dipin di Playlist. |
| **Riwayat** | Menyimpan 100 lagu terakhir yang diputar di perangkat. |
| **Artis dan album** | Tiap artis dan album punya halaman sendiri dengan sampul, total, dan aksi putar, acak, atau favoritkan semua. |
| **Penjelajah folder** | Kelompokkan lagu lokal per direktori di tampilan Perpustakaan. |
| **Tag diperluas** | Edit genre, artis album, tahun, dan nomor track selain judul, artis, dan album. |
| **Pencarian global** | Cari lagu, album, artis, playlist, dan riwayat dari satu bar. |

### Streaming

| Fitur | Deskripsi |
|---------|-------------|
| **Pencarian YouTube** | Cari video YouTube lewat instance Piped dengan judul, channel, dan thumbnail. |
| **Pemutaran online** | Stream audio dari YouTube, bercampur di antrean yang sama dengan lagu lokal. |
| **Antrean dan playlist** | Tambahkan lagu online ke antrean atau playlist mana pun. |
| **Pemutaran latar** | Notifikasi media Android: putar/jeda, lewati, dan seek saat aplikasi ditutup. |
| **Widget Android** | Widget beranda menampilkan judul dan artis dengan tombol putar/jeda, sebelumnya, dan berikutnya. |
| **Kontrol keyboard** | Putar/jeda dengan Space, seek dan volume dengan panah, pindah lagu dengan Ctrl+panah. Khusus desktop. |
| **Unduhan offline** | Unduh audio ke perangkat dan putar tanpa internet. |
| **Kualitas audio** | Pilih bitrate rendah atau tinggi di Pengaturan. |
| **Lirik** | Lihat lirik biasa dari LRCLIB. Jika ada lirik bertanda waktu, baris aktif ditandai dan ikut bergulir. |
| **Chart harian** | Lihat lagu teratas Deezer di Beranda dan putar lewat YouTube. |
| **Radio** | Tambahkan lagu terkait untuk lagu aktif ke antrean. |
| **Timer tidur** | Jeda setelah 15, 30, atau 60 menit. |
| **UI adaptif** | Sidebar dan pemutar dua panel di desktop, bottom bar di mobile. |
| **UI bersih** | Kartu Material 3 membulat, tipografi tenang, dan warna aksen yang konsisten. |
| **Jelajah channel** | Buka channel mana pun dari pencarian dan putar unggahannya. |
| **Saran** | Lihat saran pencarian YouTube sebagai chip. |
| **Kecepatan putar** | Atur 0.5x sampai 2.0x di Pengaturan. |
| **Bagikan** | Bagikan lagu aktif dari layar Sedang diputar. |
| **Tema aksen** | Pilih aksen indigo, teal, ungu, atau oranye. |
| **Playlist online** | Jelajahi playlist YouTube, putar, atau simpan lokal. |
| **Radio internet langsung** | Jelajahi stasiun komunitas dari radio-browser.info dan putar langsung. |
| **Favorit** | Playlist yang dipin dengan tombol hati di Perpustakaan, playlist, dan Sedang diputar. Disimpan di perangkat. |
| **Aksi hasil pencarian** | Antrekan, unduh, atau simpan hasil pencarian ke playlist dari menunya, dengan durasi ditampilkan. |
| **Cache streaming** | Audio online di-cache untuk diputar ulang, dipangkas otomatis, dan dibersihkan dari Pengaturan. |
| **Pemulihan stream** | URL stream kedaluwarsa di-resolve ulang dan dicoba sekali lagi otomatis. |
| **Lagu berikutnya instan** | URL stream lagu berikutnya di-resolve di latar belakang saat lagu aktif diputar. |

### Penemuan Online

| Fitur | Deskripsi |
|---------|-------------|
| **Halaman artis** | Buka penulis hasil pencarian untuk melihat lagu lokal dan channel online. |
| **Lagu serupa** | Lihat lagu serupa dari Sedang diputar dengan aksi putar dan antrekan. |
| **Riwayat pencarian** | Query terakhir sebagai chip yang bisa dipakai ulang, dihapus satu per satu, atau semua. |
| **Fallback Invidious** | Jika semua instance Piped gagal, pencarian beralih ke mirror Invidious. |
| **Detail stasiun** | Negara, codec, bitrate, suara, tag, homepage, dan stasiun serupa untuk tiap stasiun radio. |

### Lirik

| Fitur | Deskripsi |
|---------|-------------|
| **Lirik sinkron** | Lirik bertanda waktu menandai baris aktif dan ikut bergulir. Ketuk baris untuk melompat. |
| **Mode karaoke** | Tampilan layar penuh untuk baris aktif dan berikutnya. |
| **Offset lirik** | Geser lirik sinkron 0,5 detik, disimpan per lagu. |
| **Edit lirik** | Edit lirik sinkron atau biasa secara manual, di-cache untuk berikutnya. |
| **Bagikan lirik** | Bagikan teks lirik bersama judul lagu. |
| **Fallback lirik** | lyrics.ovh dipakai untuk lirik biasa saat LRCLIB tidak punya. |

### Unduhan dan Offline

| Fitur | Deskripsi |
|---------|-------------|
| **Unduh album atau playlist** | Unduh semua lagu dalam koleksi atau playlist dengan satu tombol. |
| **Antrean unduhan** | Unduhan berjalan satu per satu dengan progres langsung. Satu kegagalan tidak menghentikan berikutnya. |
| **Unduh favorit otomatis** | Opsional, mengunduh lagu online saat ditambahkan ke Favorit. |
| **Batas penyimpanan** | Batas yang bisa diatur, menghapus unduhan paling jarang diputar. |
| **Ekspor unduhan** | Bagikan file unduhan, atau salin ke folder di desktop. |

### Organisasi

| Fitur | Deskripsi |
|---------|-------------|
| **Playlist** | Buat, ganti nama, hapus, seret untuk mengurutkan, dan putar semua atau acak. |
| **Timer tidur** | Jeda setelah waktu tertentu, dengan fade out volume yang lembut. Timer bertahan setelah restart. |
| **Wawasan perpustakaan** | Tampilan artis dan album, filter, smart playlist, pembersihan duplikat, backup dan restore. |
| **Pembaruan antrean** | Simpan antrean sebagai playlist dan bersihkan seluruhnya. |
| **Pembuat smart playlist** | Buat playlist dari aturan pada judul, artis, album, genre, tahun, durasi, terunduh, atau favorit. |
| **Impor dan ekspor M3U** | Impor file M3U atau M3U8 sebagai playlist, dan ekspor playlist mana pun untuk pemutar lain. |
| **Impor library streaming** | Bawa ekspor Spotify atau YouTube Music (CSV atau JSON Takeout) ke playlist dengan mencocokkan tiap lagu di YouTube, lengkap dengan progres dan ringkasan cocok atau gagal. |
| **Akun Spotify (desktop)** | Hubungkan dengan Spotify Client ID milikmu lewat login PKCE, impor lagu yang disukai, dan putuskan. Token tersimpan di keystore platform. |
| **Akun Google / YouTube** | Hubungkan dengan Google OAuth client milikmu, jelajahi playlist YouTube, dan impor salah satunya. Token tersimpan di keystore platform. |
| **Tab antrean dan undo** | Tab Antrian dan Riwayat, undo untuk lagu yang dilepas, dan hapus riwayat. |
| **Pengaturan** | Ganti bahasa, tema, aksen, volume, kecepatan putar, equalizer, dan hapus data lokal. |

### Tampilan dan Aksesibilitas

| Fitur | Deskripsi |
|---------|-------------|
| **Tema** | Terang, gelap, atau ikut sistem, plus empat aksen atau warna wallpaper sistem di Android. |
| **Kontras tinggi** | Opsi aksesibilitas yang membangun skema warna pada kontras maksimum. |
| **Ukuran teks dan mode mobil** | Skalakan teks antarmuka, atau pakai tata letak lebih besar saat berkendara. |
| **Kurangi animasi** | Memperpendek animasi di seluruh aplikasi. |
| **Beranda bisa diatur** | Tampilkan, sembunyikan, dan urutkan tiap bagian Beranda. |
| **Preset EQ kustom** | Simpan gain band saat ini sebagai preset bernama. |

### Integrasi Sistem

| Fitur | Deskripsi |
|---------|-------------|
| Android | Notifikasi media dengan aksi Favorit, widget beranda dengan sampul, intent buka dan share file, tile Quick Settings, deklarasi media Android Auto. |
| Windows | Buka file lewat argumen ("Open with" atau menjatuhkan file ke exe), tombol media hardware, drag and drop desktop, ukuran dan posisi jendela diingat, tutup ke tray dengan menu Show, Play/pause, Next, dan Quit, satu instance yang menerima file dari peluncuran berikutnya. |
| Keduanya | Shortcut keyboard, pemutaran latar di Android, data lokal saja. |

---

## Kebutuhan

| Dependensi | Versi Minimum | Catatan |
|------------|-----------------|-------|
| **Android** | 8.0 (API 26) | Untuk build APK. |
| **Windows** | 10 | Untuk build Windows. |
| **Flutter** | 3.47.0 | Untuk build dari source. |
| **Dart** | 3.13.0 | Termasuk di Flutter. |

> [!TIP]
> Sebagian besar pengguna hanya butuh file instalasi dari Release terbaru. Kamu tidak perlu terminal, Flutter, atau Android Studio.

### Belum pernah pakai terminal? Mulai di sini

<details><summary><b>Membuka terminal di Windows atau Android</b></summary>

1. Di Windows, buka Start, ketik `powershell`, tekan Enter.
2. Di Android, kamu tidak perlu terminal untuk memasang APK.
3. Unduh APK, buka, lalu ikuti prompt Android.

</details>

---

## Instalasi

### Opsi A: Unduh aplikasinya (paling mudah)

1. Buka Release terbaru di GitHub.
2. Unduh `niusic-android-arm64-v8a-release.apk` untuk kebanyakan HP modern, `niusic-android-armeabi-v7a-release.apk` untuk HP 32-bit lama, atau `niusic-windows-x64.zip` untuk Windows.
3. Di Android, buka APK dan izinkan instalasi dari browser jika diminta.
4. Di Windows, ekstrak zip dan buka `niusic.exe`.
5. Buka Niusic dan pilih file musikmu.

> [!IMPORTANT]
> Di Android, izinkan file picker membaca file audio yang kamu pilih, dan izinkan pemindaian musik saat diminta. Niusic tidak butuh izin lain.

### Opsi B: Build dari source (untuk pengembangan / membaca atau mengubah kode)

#### 1. Ambil kodenya

<details><summary><b>Aku sudah punya Git</b></summary>

```bash
git clone https://github.com/nekonaru/niusic.git
cd niusic
```

</details>

<details><summary><b>Aku belum punya Git</b></summary>

1. Buka `https://github.com/nekonaru/niusic`.
2. Klik Code, lalu Download ZIP.
3. Ekstrak zip, lalu buka folder hasil ekstrak di terminal.

</details>

#### 2. Pasang dependency dan verifikasi

```bash
flutter pub get
```

> [!IMPORTANT]
> Perintah di atas harus selesai tanpa error.

```bash
flutter analyze
flutter test
```

#### 3. Build

```bash
flutter build windows --release
flutter build apk --release --split-per-abi
```

---

## Penggunaan

### Pertama kali

1. Buka Niusic.
2. Izinkan akses file musik saat Android meminta. Lagu muncul saat Niusic memindai. Tidak perlu impor.
3. Atau ketuk Tambah musik di tab Beranda untuk memilih file tertentu.
4. Ketuk lagu di Perpustakaan untuk memutar.
5. Izinkan notifikasi saat lagu pertama diputar, agar kontrol pemutaran muncul.

> [!NOTE]
> Niusic menyimpan path file, playlist, riwayat, dan pengaturan hanya di perangkat ini. Aplikasi tidak menyalin atau mengunggah file audiomu.

### Pemakaian sehari-hari

- **Beranda:** Lihat lagu aktif, campuran harian, lanjut dengar, baru ditambahkan, chart harian, dan unduhan. Tampilkan, sembunyikan, dan urutkan bagian ini di Pengaturan.
- **Perpustakaan:** Cari dan putar seluruh perpustakaan. Berpindah antara lagu, artis, album, dan folder. File baru muncul otomatis. Urutkan berdasarkan nama, artis, durasi, atau terakhir diputar.
- **Streaming:** Cari online, ketuk untuk memutar, atau antrekan atau simpan ke playlist. Buka pil Radio untuk menjelajah radio komunitas.
- **Playlist:** Buat playlist atau smart playlist, lalu tambahkan lagu dari menu Perpustakaan. Favorit ada di atas.
- **Pengaturan:** Ganti bahasa, tema, aksen, volume, kecepatan putar, equalizer, unduhan, atau hapus data lokal.
- **Mini player:** Ketuk bar lagu di bawah untuk membuka pemutar penuh.
- **Cari semua:** Ketuk ikon pencarian di app bar untuk mencari lagu, album, artis, playlist, dan riwayat sekaligus.

---

## Bahasa Tampilan

1. Buka tab Pengaturan.
2. Di bagian Bahasa, pilih English atau Bahasa Indonesia.
3. Antarmuka langsung berganti dan tetap sama setelah aplikasi ditutup.

---

## Sumber Data

Niusic hanya membuka jaringan untuk fitur yang kamu pakai. Semua sumber publik dan tanpa kunci.

| Kegunaan | Sumber |
|---------|--------|
| Pencarian YouTube, channel, playlist, lagu serupa | Instance Piped, dengan mirror Invidious sebagai cadangan |
| Audio online | YouTube lewat Googlevideo |
| Chart harian | Deezer |
| Direktori radio internet | radio-browser.info |
| Lirik | LRCLIB, dengan lyrics.ovh sebagai cadangan |

> [!NOTE]
> Ini layanan publik, jadi kadang lambat atau tidak tersedia. Setiap layar online punya tombol Coba lagi, dan pemutaran lokal tetap berjalan.

---

## Struktur Project

```
niusic
├── assets              # Mark Niusic
├── lib
│   ├── main.dart       # shell aplikasi, navigasi, shortcut keyboard, drop target
│   ├── l10n            # string UI English dan Indonesian
│   ├── models          # Track, Playlist, SmartRule, Lyrics, RadioStation, VideoResult
│   ├── screens         # layar dipecah ke part file (perpustakaan, beranda, streaming, pemutar, ...)
│   ├── services        # pemutaran, perpustakaan, unduhan, scanner, layanan online, persistensi
│   └── ui              # tema, token desain, helper responsif, shortcut keyboard
├── android             # shell Android: scanner, widget, tile, intent
├── windows             # runner Windows
├── test                # unit dan widget test
├── .github/workflows   # pipeline CI dan release
├── CHANGELOG.md        # changelog English
├── CHANGELOG.id.md     # changelog Indonesian
├── README.md           # dokumentasi (English)
└── README.id.md        # dokumentasi (Bahasa Indonesia)
```

---

## Pengembangan

### Menambah string baru untuk pengguna

1. Tambahkan teks English dan teks Indonesian di `lib/l10n/app_strings.dart`.
2. Pakai getter barunya di layar yang menampilkannya.
3. Jalankan `flutter analyze` dan `flutter test`.

> [!WARNING]
> Jangan edit file di `build/` atau file platform hasil generate secara manual. Ubah kode Dart lalu jalankan perintah Flutter lagi.

---

## Pengujian

Jalankan perintah ini sebelum setiap push:

```bash
flutter analyze
flutter test
flutter build windows --release
```

| Cek | Syarat |
|-------|-------------|
| **Analyze** | Nol issue. |
| **Test** | Semua test lulus. |
| **Build Windows** | Build rilis berhasil. |
| **Smoke test** | `flutter run -d windows` membuka aplikasi. |

Konfigurasi lint ada di `analysis_options.yaml` dengan `prefer_single_quotes` dan `sort_child_properties_last`.

---

## Keamanan

Niusic hanya menyimpan data lokal di perangkat: path file, entri playlist, riwayat, bahasa, tema, dan volume. Tidak ada backend, akun, atau analitik. Fitur online hanya menghubungi layanan publik di atas lewat HTTPS. Tidak ada API key atau token yang disimpan, dan aplikasi tidak membawa rahasia apa pun.

> [!NOTE]
> Laporkan kerentanan lewat GitHub Issues. Lihat [`SECURITY.md`](SECURITY.md). Jangan sertakan rahasia atau data pribadi.

---

## Continuous Integration

| Workflow | Tujuan |
|----------|---------|
| `.github/workflows/ci.yml` | Analyze, test, dan build Windows serta Android. |
| `.github/workflows/release.yml` | Build artefak dan publikasikan draft release pada tag `v*`. |

CI berjalan pada push ke `main` dan tag `v*`. Release hanya dibuat setelah CI hijau.

---

## FAQ

<details><summary><b>Apakah Niusic butuh internet?</b></summary>

Pemutaran lokal jalan offline. Pencarian online, streaming, radio, dan lirik butuh internet. Keduanya berdampingan, jadi satu yang gagal tidak memblokir yang lain.

</details>

<details><summary><b>Di mana dataku disimpan?</b></summary>

Di perangkatmu. Pengaturan dan metadata di shared preferences, unduhan dan file yang diimpor di folder dokumen aplikasi. Tidak ada sinkronisasi dan tidak ada akun.

</details>

<details><summary><b>Bisa streaming musik?</b></summary>

Bisa. Buka tab Streaming, cari, lalu ketuk hasil untuk memutar online. Kamu juga bisa antrekan atau simpan ke playlist.

</details>

<details><summary><b>File apa yang didukung?</b></summary>

Format yang didukung engine pemutaran perangkat, seperti MP3, M4A, WAV, dan OGG. Gunakan filter file picker sistem untuk audio.

</details>

---

## Penulis

<div align="center">

| [![Nicolas Dwi Dharma](https://github.com/nekonaru.png?size=100)](https://github.com/nekonaru) |
|:---:|
| **Nicolas Dwi Dharma** |
| [github.com/nekonaru](https://github.com/nekonaru) |

</div>

---

## Penafian

Niusic memutar file yang sudah kamu miliki atau ada di perangkatmu. Kamu bertanggung jawab atas file musik yang kamu tambahkan dan putar. Niusic tidak menyediakan, menghosting, atau mendistribusikan musik. Aplikasi tidak berafiliasi dengan YouTube, Deezer, radio-browser.info, LRCLIB, atau lyrics.ovh.

---

## Lisensi

Didistribusikan di bawah **MIT License**. Lihat [`LICENSE`](LICENSE) untuk informasi lebih lanjut.
