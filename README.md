<div align="center">
  <img src="assets/niusic-mark.png" alt="Niusic logo" width="120" />
  <h1>Niusic: Local and Online Music Player</h1>
  <p><b>Play local and online music on Android and Windows with library, queue, playlists,<br/>
  YouTube search, downloads, lyrics, and radio. No account.</b></p>

  <a href="https://github.com/nekonaru/niusic/releases"><img src="https://img.shields.io/github/v/release/nekonaru/niusic?style=flat-square&color=blue" alt="Release" /></a>
  <a href="https://github.com/nekonaru/niusic/actions/workflows/ci.yml"><img src="https://github.com/nekonaru/niusic/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  <img src="https://img.shields.io/badge/Flutter-3.47-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Platform-Android%20%7C%20Windows-000000?style=flat-square" alt="Platform" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square" alt="License" />
  <img src="https://img.shields.io/badge/Status-Active-brightgreen?style=flat-square" alt="Status" />
</div>

<br />

**English** | [Bahasa Indonesia](README.id.md)

> [!NOTE]
> Niusic plays your local files offline and streams online music when you use the Stream tab. On Android 13+ it asks once for access to music files at first launch, and for notification permission when you first play something so the playback controls can appear.

---

## Table of Contents

- [About](#about)
- [Features](#features)
- [Requirements](#requirements)
- [Installation](#installation)
- [Usage](#usage)
- [Display Language](#display-language)
- [Data Sources](#data-sources)
- [Project Structure](#project-structure)
- [Development](#development)
- [Testing](#testing)
- [Security](#security)
- [Continuous Integration](#continuous-integration)
- [FAQ](#faq)
- [Author](#author)
- [Disclaimer](#disclaimer)
- [License](#license)

---

## About

Niusic is a hybrid music player for Android and Windows: one Flutter codebase that plays your local files offline and streams online music when you want it. It scans your device library, keeps everything on the device, and adds YouTube search, internet radio, synced lyrics, downloads, and a listening dashboard. Local playback never needs a connection, and online features degrade one by one instead of blocking the app. Release builds use minified APKs and a zipped Windows exe.

> _"Your music stays on your device."_

---

## Features

### Playback

| Feature | Description |
|---------|-------------|
| **Play and pause** | Play a track, pause, resume, skip next or previous. |
| **Seek and volume** | Seek within a track and adjust volume. |
| **Shuffle and repeat** | Toggle shuffle and repeat off, all, or one. |
| **Queue** | Play the full library as a queue, in order. |
| **Waveform seek bar** | Android shows a real waveform under the playhead for local files. |
| **Equalizer** | Five bands in decibels, plus a loudness enhancer. Android only. |
| **Advanced playback** | Resume position, intro and outro skip, buffer presets, A-B loop, focus mode, end action. |
| **Speed and pitch** | Playback speed from 0.5x to 2.0x, pitch control, and skip silence. |
| **Gapless option** | Local queues can play without gaps between tracks. Opt-in in Settings. |
| **Media session recovery** | The media notification is re-published after the app resumes. |

### Library

| Feature | Description |
|---------|-------------|
| **Auto scan** | On Android, Niusic scans the device for music files automatically and picks up new files in real time. No manual add needed. |
| **Import audio** | Pick multiple audio files with the system file picker. |
| **Search** | Filter the library by title, artist, album, or genre. |
| **Sort** | Sort by name, artist, duration, or last played. |
| **Multi-select** | Long press to select tracks for queue, Favorites, or playlist actions. |
| **Details** | Track details: source, duration, play count, local path, and actions. |
| **Most played** | See your most played tracks with play counts on Home. Kept on the device. |
| **Favorites** | Heart a track from the Library or Now Playing. Favorites are pinned in Playlists. |
| **History** | Keep the last 100 played tracks on the device. |
| **Artists and albums** | Every artist and album has its own page with artwork, totals, and play, shuffle, or favorite all. |
| **Folder browser** | Group local tracks by their directory in the Library view. |
| **Extended tags** | Edit genre, album artist, year, and track number besides title, artist, and album. |
| **Global search** | Search songs, albums, artists, playlists, and history from one bar. |

### Streaming

| Feature | Description |
|---------|-------------|
| **YouTube search** | Search YouTube videos from Piped instances with titles, channels, and thumbnails. |
| **Online playback** | Stream audio from YouTube, mixed in the same queue as local tracks. |
| **Queue and playlists** | Add online tracks to the queue or to any playlist. |
| **Background playback** | Android media notification: play/pause, skip, and seek while the app is closed. |
| **Android widget** | Home screen widget shows title and artist with play/pause, previous, and next. |
| **Keyboard control** | Play/pause with Space, seek and volume with arrows, skip tracks with Ctrl+arrows. Desktop only. |
| **Offline downloads** | Download audio to the device and play it without internet. |
| **Audio quality** | Pick low or high bitrate in Settings. |
| **Lyrics** | View plain lyrics from LRCLIB. When timed lyrics exist, the current line is highlighted and scrolls with the song. |
| **Daily chart** | See Deezer top tracks on Home and play them on YouTube. |
| **Radio** | Add related tracks for the current song to the queue. |
| **Sleep timer** | Pause after 15, 30, or 60 minutes. |
| **Adaptive UI** | Sidebar and two-pane player on desktop, bottom bar on mobile. |
| **Clean UI** | Rounded Material 3 cards, calm typography, and a clear accent seed across the app. |
| **Channel browse** | Open any channel from search and play its uploads. |
| **Suggestions** | See YouTube search suggestions as chips. |
| **Playback speed** | Set 0.5x to 2.0x in Settings. |
| **Share** | Share the current track from the Now Playing screen. |
| **Accent themes** | Pick indigo, teal, purple, or orange accent. |
| **Online playlists** | Browse YouTube playlists, play them, or save them locally. |
| **Live internet radio** | Browse community stations from radio-browser.info and play them live. |
| **Favorites** | Pinned playlist with heart buttons in Library, playlists, and Now Playing. Kept on the device. |
| **Search actions** | Queue, download, or save any search result to a playlist from its menu, with the duration shown. |
| **Stream cache** | Online audio is cached for replay, pruned automatically, and cleared from Settings. |
| **Stream recovery** | An expired stream URL is resolved again and retried once automatically. |
| **Instant next track** | The next track's stream URL is resolved in the background while the current one plays. |

### Online Discovery

| Feature | Description |
|---------|-------------|
| **Artist page** | Open the author of a search result to see local tracks and the online channel. |
| **Related tracks** | See similar tracks from Now Playing with play and queue actions. |
| **Search history** | Recent queries as chips you can reuse, delete one by one, or clear. |
| **Invidious fallback** | If every Piped instance fails, search falls back to Invidious mirrors. |
| **Station details** | Country, codec, bitrate, votes, tags, homepage, and similar stations for any radio station. |

### Lyrics

| Feature | Description |
|---------|-------------|
| **Synced lyrics** | Timed lyrics highlight the current line and scroll with the song. Tap a line to seek. |
| **Karaoke mode** | Full-screen view of the current and next line. |
| **Lyrics offset** | Shift synced lyrics by 0.5 seconds, saved per track. |
| **Lyrics editing** | Edit synced or plain lyrics by hand, cached for next time. |
| **Share lyrics** | Share the lyrics text together with the track title. |
| **Lyrics fallback** | lyrics.ovh is used for plain lyrics when LRCLIB has none. |

### Downloads and Offline

| Feature | Description |
|---------|-------------|
| **Download album or playlist** | Download every track of a collection or playlist in one tap. |
| **Download queue** | Downloads run one at a time with live progress. One failure does not stop the next. |
| **Auto-download favorites** | Optionally download online tracks when they are added to Favorites. |
| **Storage limit** | A configurable cap that evicts the least recently played downloads. |
| **Export downloads** | Share downloaded files, or copy them to a folder on desktop. |

### Organization

| Feature | Description |
|---------|-------------|
| **Playlists** | Create, rename, delete, drag to reorder, and play all or shuffle. |
| **Sleep timer** | Pause after a set time, with optional gentle volume fade out. The timer survives a restart. |
| **Library insights** | Artists and Albums views, filters, smart playlists, duplicate cleanup, backup and restore. |
| **Queue updates** | Save the queue as a playlist and clear it entirely. |
| **Smart playlist builder** | Create playlists from rules on title, artist, album, genre, year, duration, downloaded, or favorite. |
| **M3U import and export** | Import an M3U or M3U8 file as a playlist, and export any playlist for other players. |
| **Streaming library import** | Bring a Spotify or YouTube Music export (CSV or Takeout JSON) into a playlist by matching each song on YouTube, with progress and a matched or failed summary. |
| **Spotify account (desktop)** | Connect with your own Spotify Client ID through a PKCE login, import liked songs, and disconnect. Tokens stay in the platform keystore. |
| **Google / YouTube account** | Connect with your own Google OAuth client, browse your YouTube playlists, and import one. Tokens stay in the platform keystore. |
| **Queue tabs and undo** | Queue and History tabs, undo for removed tracks, and clear history. |
| **Settings** | Switch language, theme, accent, volume, playback speed, equalizer, and clear local data. |

### Appearance and Accessibility

| Feature | Description |
|---------|-------------|
| **Themes** | Light, dark, or follow system, plus four accents or the system wallpaper color on Android. |
| **High contrast** | An accessibility option that builds the color scheme at maximum contrast. |
| **Text size and car mode** | Scale the interface text, or use a larger layout while driving. |
| **Reduce motion** | Shortens animations across the app. |
| **Customizable Home** | Show, hide, and reorder every Home section. |
| **Custom EQ presets** | Save the current band gains as a named preset. |

### System Integration

| Feature | Description |
|---------|-------------|
| Android | Media notification with a Favorite action, home screen widgets with artwork, file open and share intents, Quick Settings tile, Android Auto media declaration. |
| Windows | File open through arguments ("Open with" or dropping a file on the exe), hardware media keys, desktop drag and drop, remembered window size and position, close to tray with a Show, Play/pause, Next, and Quit menu, one instance that receives files from later launches. |
| Both | Keyboard shortcuts, background playback on Android, local-only data. |

---

## Requirements

| Dependency | Minimum Version | Notes |
|------------|-----------------|-------|
| **Android** | 8.0 (API 26) | For the APK build. |
| **Windows** | 10 | For the Windows build. |
| **Flutter** | 3.47.0 | For building from source. |
| **Dart** | 3.13.0 | Included with Flutter. |

> [!TIP]
> Most users only need the ready install files from the latest Release. You do not need a terminal, Flutter, or Android Studio.

### Never used a terminal? Start here

<details><summary><b>Open a terminal on Windows or Android</b></summary>

1. On Windows, open the Start menu, type `powershell`, press Enter.
2. On Android, you do not need a terminal to install the APK.
3. Download the APK, open it, and follow the Android prompts.

</details>

---

## Installation

### Option A: Download the app (easiest)

1. Open the latest Release on GitHub.
2. Download `niusic-android-arm64-v8a-release.apk` for most modern phones, `niusic-android-armeabi-v7a-release.apk` for older 32-bit phones, or `niusic-windows-x64.zip` for Windows.
3. On Android, open the APK and allow installs from your browser if asked.
4. On Windows, extract the zip and open `niusic.exe`.
5. Open Niusic and pick your music files.

> [!IMPORTANT]
> On Android, allow the file picker to read the audio files you choose, and allow the music scan permission when asked. Niusic needs no other permission.

### Option B: Build from source (for development / to read or change the code)

#### 1. Get the code

<details><summary><b>I have Git installed</b></summary>

```bash
git clone https://github.com/nekonaru/niusic.git
cd niusic
```

</details>

<details><summary><b>I don't have Git</b></summary>

1. Open `https://github.com/nekonaru/niusic`.
2. Click Code, then Download ZIP.
3. Extract the zip, then open the extracted folder in a terminal.

</details>

#### 2. Install dependencies and verify

```bash
flutter pub get
```

> [!IMPORTANT]
> The command above must finish with no errors.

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

## Usage

### First launch

1. Open Niusic.
2. Allow access to music files when Android asks. Your songs appear as Niusic scans. No import step is needed.
3. Or tap Add music on the Home tab to pick specific files.
4. Tap a track in the Library to play it.
5. Allow notifications when the first track starts, so the playback controls appear.

> [!NOTE]
> Niusic stores file paths, playlists, history, and settings on this device only. It does not copy or upload your audio files.

### Everyday use

- **Home:** See the current track, daily mix, continue listening, recently added, the daily chart, and downloads. Show, hide, and reorder these sections in Settings.
- **Library:** Search and play the full library. Switch between songs, artists, albums, and folders. New files appear automatically. Sort by name, artist, duration, or last played.
- **Stream:** Search online, tap to play, or add to queue or a playlist. Open the Radio pill to browse community radio.
- **Playlists:** Create a playlist or a smart playlist, then add tracks from the Library menu. Favorites sit at the top.
- **Settings:** Change language, theme, accent, volume, playback speed, equalizer, downloads, or clear local data.
- **Mini player:** Tap the bottom track bar to open the full player.
- **Search everything:** Tap the search icon in the app bar to search tracks, albums, artists, playlists, and history at once.

---

## Display Language

1. Open the Settings tab.
2. Under Language, pick English or Bahasa Indonesia.
3. The UI switches right away and stays after restart.

---

## Data Sources

Niusic only goes online for the features you use. All sources are public and key-free.

| Purpose | Source |
|---------|--------|
| YouTube search, channels, playlists, related tracks | Piped instances, with Invidious mirrors as fallback |
| Online audio | YouTube via Googlevideo |
| Daily chart | Deezer |
| Internet radio directory | radio-browser.info |
| Lyrics | LRCLIB, with lyrics.ovh as fallback |

> [!NOTE]
> These are public services, so they can be slow or unavailable at times. Every online screen shows a Retry button, and local playback keeps working.

---

## Project Structure

```
niusic
├── assets              # Niusic mark
├── lib
│   ├── main.dart       # app shell, navigation, keyboard shortcuts, drop target
│   ├── l10n            # English and Indonesian UI strings
│   ├── models          # Track, Playlist, SmartRule, Lyrics, RadioStation, VideoResult
│   ├── screens         # screens split into part files (library, home, stream, player, ...)
│   ├── services        # playback, library, downloads, scanner, online services, persistence
│   └── ui              # theme, design tokens, responsive helpers, keyboard shortcuts
├── android             # Android shell: scanner, widgets, tile, intents
├── windows             # Windows runner
├── test                # unit and widget tests
├── .github/workflows   # CI and release pipelines
├── CHANGELOG.md        # English changelog
├── CHANGELOG.id.md     # Indonesian changelog
├── README.md           # documentation (English)
└── README.id.md        # documentation (Bahasa Indonesia)
```

---

## Development

### Adding a new user-facing string

1. Add the English text and the Indonesian text in `lib/l10n/app_strings.dart`.
2. Use the new getter in the screen that shows it.
3. Run `flutter analyze` and `flutter test`.

> [!WARNING]
> Do not edit files under `build/` or generated platform files by hand. Change Dart code and rerun Flutter commands.

---

## Testing

Run these commands before every push:

```bash
flutter analyze
flutter test
flutter build windows --release
```

| Check | Requirement |
|-------|-------------|
| **Analyze** | Zero issues. |
| **Tests** | All tests pass. |
| **Windows build** | Release build succeeds. |
| **Smoke test** | `flutter run -d windows` opens the app. |

Lint config lives in `analysis_options.yaml` with `prefer_single_quotes` and `sort_child_properties_last`.

---

## Security

Niusic stores only local data on the device: file paths, playlist entries, history, language, theme, and volume. It has no backend, no account, and no analytics. Online features talk only to the public services listed above over HTTPS. No API keys or tokens are stored, and the app ships no secrets.

> [!NOTE]
> Report a vulnerability through GitHub Issues. See [`SECURITY.md`](SECURITY.md). Do not include secrets or personal data.

---

## Continuous Integration

| Workflow | Purpose |
|----------|---------|
| `.github/workflows/ci.yml` | Analyze, test, and build Windows and Android. |
| `.github/workflows/release.yml` | Build artifacts and publish a draft release on `v*` tags. |

CI runs on push to `main` and on `v*` tags. A release is created only after CI is green.

---

## FAQ

<details><summary><b>Does Niusic need internet?</b></summary>

Local playback works offline. Online search, streaming, radio, and lyrics need internet. Both live side by side, so one failing does not block the other.

</details>

<details><summary><b>Where is my data stored?</b></summary>

On your device. Settings and metadata in shared preferences, downloads and imported files in the app documents folder. There is no sync and no account.

</details>

<details><summary><b>Can I stream music?</b></summary>

Yes. Open the Stream tab, search, and tap a result to play it online. You can also queue it or save it to a playlist.

</details>

<details><summary><b>Which files are supported?</b></summary>

Formats your device playback engine supports, such as MP3, M4A, WAV, and OGG. Use the system file picker filter for audio.

</details>

---

## Author

<div align="center">

| [![Nicolas Dwi Dharma](https://github.com/nekonaru.png?size=100)](https://github.com/nekonaru) |
|:---:|
| **Nicolas Dwi Dharma** |
| [github.com/nekonaru](https://github.com/nekonaru) |

</div>

---

## Disclaimer

Niusic plays files you already own or have on your device. You are responsible for the music files you add and play. Niusic does not provide, host, or redistribute music. It is not affiliated with YouTube, Deezer, radio-browser.info, LRCLIB, or lyrics.ovh.

---

## License

Distributed under the **MIT License**. See [`LICENSE`](LICENSE) for more information.
