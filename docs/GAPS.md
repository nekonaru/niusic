# Feature Gap Analysis

Date: 2026-12-13. Comparison: Niusic v54.0.0 against Auralys (Android Kotlin/Metrolist fork and Windows JavaFX).

## Implemented

- **Background media notification.** Android shows play/pause, skip, seek, and stop in the media notification. Windows runs without it.
- **Android home screen widget.** Shows title, artist, and previous/play/next buttons. Tapping artwork opens the app.
- **Local library.** Import local audio files, search, play. Android auto-scans the device media database and picks up new files in real time via a content observer.
- **Online search and playback.** YouTube search via Piped, audio via Googlevideo manifest, with stream URL retry and cache.
- **Queue, playlists, history.** Queue persists across restarts. Drag reorder, save playlist, save and load queue presets, play next, favorite all.
- **Downloads.** Save YouTube audio to disk, play offline, delete, clear all. Storage screen separates downloads from cache.
- **Lyrics.** LRCLIB lyrics, plain and timed, cached on device. Timed lyrics highlight the active line, seek on tap, and support karaoke mode.
- **Radio.** Community radio from radio-browser.info. Search, country filter, favorites, ICY metadata, live playback.
- **Chart and discovery.** Deezer daily chart, daily mix, search suggestions.
- **Advanced playback.** Resume position, intro/outro skip, track gain, buffer presets, A-B loop, EQ presets, focus mode, end action, sleep timer with fade, gapless opt-in for local queues.
- **System integration.** 4x2 playlist widget, VIEW intent for audio files, MediaStore artwork in the media notification, media session recovery on app resume.
- **Smart library.** Artists and albums with dedicated collection screens, filters, sorting, multi-select, duplicate cleanup, local metadata edit, mood tags, JSON backup and restore, storage manager, listening stats with CSV export.
- **Design.** Brand tokens, dark-first theme, onboarding, continue listening, Hero artwork transition, reduce motion, car mode, text scale, artwork-based player theme, adaptive rail and bottom bar.
- **Feature hardening.** Radio stream check with failover, batch lyrics cache, streamed downloads with progress, deeper stats with per-track detail, collection summary headers.
- **Smooth UI.** Position updates isolated to the mini player, Now Playing controls, waveform, and lyrics. Reduced motion applied to lyric scrolling and onboarding.
- **Platform polish.** RTL safe layout, accessibility semantics on key controls, responsive two-pane now playing.
- **Platform entry points.** Windows "Open with" and exe-drop file arguments, desktop media keys, Android Auto media declaration, waveform slider semantics.
- **Native polish.** Audio session as a music app with unplug pause, favorite notification action, monochrome notification icon, local MediaStore artwork in the notification and player, queue-end stop, native previous behavior.
- **Experience and accessibility.** Customizable Home sections, high contrast theme, onboarding permission step, control labels.\n- **Deeper system integration.** Desktop drag and drop, audio share receive, Quick Settings tile, widget artwork.\n- **Downloads and offline.** Download album or playlist, sequential download queue with progress, auto-download favorites, storage cap with eviction, export downloads.\n- **Online discovery.** Artist page, related tracks sheet, search history, Invidious fallback, station details, lyrics fallback.\n- **Player and queue mastery.** Queue tabs with undo, lyrics offset, lyrics editing, lyrics sharing, custom EQ presets, absolute EQ curves.\n- **Library power tools.** Global search, folder browser, M3U import and export, extended tag editor with genre, album artist, year and track number, rule based smart playlists, recently added shelf.

## Deferred, needs device or platform work

- **Gapless playback default on.** The native concatenated source is implemented but opt-in. Auto-advance and end-action semantics need on-device verification before it becomes the default.
- **Crossfade.** Requires a second player and volume transition. Deferred because it touches the stable queue core.
- **Android Auto browse tree and second home widget.** Need separate platform work and device testing. Deferred.
- **Custom media notification actions and artwork-derived notification themes.** The audio_service custom action API and dynamic palette extraction need more verification. Deferred.
- **Windows file association via MSIX.** Opening files through arguments works. Automatic association needs MSIX packaging that changes the release artifact shape and cannot be verified here.
- **Golden image tests.** Need baseline images captured on target devices. Deferred until CI can render them deterministically.

## Open, needs account access

- **Discord presence and Listen Together.** Needs a Discord app registration and OAuth. The owner gives ideas only, so no account walkthrough is allowed. Recorded as Open: needs account access. Code is safe without it: no tokens are stored.
- **Live Spotify and YouTube Music sync.** Importing an exported library (CSV or Takeout JSON) is implemented. With the user's own OAuth clients, Spotify imports liked songs and playlists, and Google imports YouTube playlists. Continuous sync, subscriptions, and the private YouTube Music library still need account access and are limited by Google's API. Recorded as Open: needs account access.

## Not implemented

- **Song recognition.** Needs a recognition API key or a microphone plus model. No public key-free endpoint was verified.

## Roadmap

1. Verify gapless on a real device, then make it the default for local queues.
2. Crossfade with a second player after the gapless path is proven.
3. Android Auto browse tree and a second home widget.
4. Windows MSIX packaging for file association and drag and drop.
5. Recognition provider behind an optional API key store.
6. Discord presence behind an optional app registration.
