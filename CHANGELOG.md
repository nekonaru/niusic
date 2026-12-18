# Changelog

## v63.0.0

Modern loading and transitions.

### Improvements

- **Shimmer skeletons.** Online search shows placeholder rows with a sliding highlight while loading instead of an empty spinner, and stays static with Reduce motion.
- **Consistent page transitions.** Every pushed page uses the Material 3 fade forwards transition on Android and desktop.

## v62.0.0

One download path.

### Bug fixes

- **No overlapping downloads.** Downloading a search result used a separate path from the download queue, so two downloads could run at once and overwrite each other's progress. Every download now goes through the single queue worker.

## v61.0.0

Refresh and radio consistency.

### Bug fixes

- **Pull to refresh on an empty Home.** The Home list is always scrollable now, so the gesture also works when there is little content.
- **Radio results stay consistent.** A slow response for an older country or search can no longer overwrite the newest selection.

## v60.0.0

Complete data wipe.

### Bug fixes

- **Clear all data really clears it.** The action used to keep moods, lyrics cache, resume positions, gains, presets, favorite stations, listening stats, search history, custom EQ presets, and the Home layout. All of it is removed now, while settings and connected accounts stay.
- **Clear all data cannot fail on the player.** A missing platform player no longer aborts the wipe.

## v59.0.0

Scan safety.

### Bug fixes

- **A scan no longer undoes your changes.** Merging scanned files used to replace the whole library and queue, discarding edits, deletions, or queue changes made while the scan ran. Only the added and removed tracks are applied now.

## v58.0.0

Queue focus.

### Improvements

- **The queue opens at the current track.** A long queue no longer starts at the top; the list is scrolled to the song that is playing.

## v57.0.0

Native back behavior.

### Improvements

- **Back returns Home first.** On Android, pressing back from any tab returns to Home, and only leaves the app from Home, like native apps.

## v56.0.0

Import keeps the queue.

### Bug fixes

- **Importing files no longer replaces the queue.** Importing audio while something is playing used to reset the queue to the whole library, which could leave the UI pointing at a different track than the audio. The queue is only seeded when it is empty.

## v55.0.0

Player centerpiece.

### Improvements

- **Gradient play button.** The main control is now a large circular gradient button with a soft shadow, animated icon, and a buffering spinner inside it.
- **Tab fade.** Switching tabs fades the new page in while keeping every tab's state alive.

## v54.0.0

Living interface.

### Improvements

- **Waveform progress.** The played part of the waveform is highlighted and the rest is muted, so the position reads at a glance.
- **Onboarding backdrop.** A slow ambient gradient and the brand mark on the first page make the first launch feel like the app.
- **Pull to refresh.** Pulling down on Home reloads the daily chart.

## v53.0.0

Modern player look.

### Improvements

- **Ambient player background.** The Now Playing screen blurs the current artwork behind the content with a soft gradient veil.
- **Animated playing indicator.** The current track shows three animated bars in the queue and search results, static when motion is reduced.
- **Floating navigation.** The bottom bar is a rounded floating pill instead of an edge-to-edge strip.
- **Player transition.** Opening Now Playing uses a short rise and fade instead of a full page push.
- **Rounded sheets.** Bottom sheets have rounded top corners and a drag handle through the theme.

## v52.0.0

A-Z fast scroll.

### New features

- **A-Z index.** The Library list, when sorted by name and long enough, shows a letter strip. Tap or drag it to jump to that letter, with a haptic tick.
- **Desktop scrollbar.** The list shows a scrollbar on desktop.

### Improvements

- **Haptic feedback** when switching tabs.

## v51.0.0

Branded launch and empty states.

### Improvements

- **Branded launch screen.** The Android splash is now the dark brand background with the Niusic mark instead of a white flash.
- **Actionable empty library.** The empty Library offers an Add music button.
- **Consistent queue empty state.** The queue and its history tab use the shared empty state component.

## v50.0.0

Complete backups and design polish.

### Improvements

- **Nothing is lost on restore.** Backups now include the Home layout (hidden sections and order), custom EQ presets, and search history, on top of moods, lyrics, positions, gains, presets, stations, plays, stats, and settings.
- **Richer track details.** The details sheet shows album, album artist, genre, year, and track number.
- **Animated player.** The mini player and Now Playing animate track changes, the play/pause icon, and a subtle artwork scale, all through the shared motion tokens so Reduce motion still works.
- **Animated selection.** Library rows animate between artwork and the selected check.
- **Consistent empty states.** Library, Stream, history, and playlists share one empty state component with an icon, title, and message.
- **Consistent snackbars.** Every snackbar is floating and rounded through the theme.

## v48.0.0

Account edge cases.

### Bug fixes

- **One login at a time.** Starting a second login while one is waiting on the browser is ignored instead of fighting over the same port and redirect.
- **Login failures are reported.** A busy port or browser error shows the login message instead of an unhandled error.
- **Expired sessions disconnect.** When a token can no longer be refreshed, the card switches to not connected instead of pretending it is still signed in.
- **Honest import summary.** An import that matched nothing because the session was gone shows an action failed message, not 0 matched 0 failed.

### Improvements

- **Imported playlists get a cover** from their first matched track, and the matched count only counts unique additions.

## v47.0.0

Faster imports and safer disconnect.

### Improvements

- **Faster imports.** Songs are matched to YouTube three at a time, and the playlist keeps the original order.
- **Better match fallback.** If a search finds nothing, it retries with the title cleaned of "(feat ...)", "[Official Video]", and similar noise.
- **Google disconnect revokes access.** Disconnecting a Google account revokes the token at Google instead of only forgetting it locally.

## v46.0.0

Account polish.

### Improvements

- **Cancel imports.** A long library import can be stopped from the progress dialog. Songs matched so far are kept.
- **Account names.** Settings shows which Spotify or YouTube account is connected, and clears it when you disconnect.

## v45.0.0

Google account for YouTube.

### New features

- **Google / YouTube account.** Connect with your own Google OAuth client on desktop (loopback) or Android (`niusic-oauth` scheme), browse your YouTube playlists, and import one as a Niusic playlist.
- **Shared OAuth core.** The same PKCE flow now supports providers that need a client secret and extra authorization parameters such as offline access.

### Notes

- Needs your own Google Cloud OAuth client. Google's API limits access to the private YouTube Music library.

## v44.0.0

Smarter library matching.

### Improvements

- **Better YouTube matching.** Imported songs now prefer the search result whose title, artist, and duration fit best instead of always taking the first one. Durations are read from the Spotify and Takeout exports.

## v43.1.0

Spotify on Android and playlist import.

### New features

- **Spotify login on Android.** The login opens in the browser and returns through the `niusic-oauth://callback` link.
- **Import a Spotify playlist.** Pick any saved playlist and import it as a Niusic playlist.

## v43.0.0

Spotify account foundation.

### New features

- **Spotify connect on desktop.** Enter your own Spotify Client ID in Settings, connect through a PKCE loopback login, and disconnect at any time.
- **Import liked songs.** Once connected, your Spotify liked songs are matched to YouTube and saved as a playlist.
- **Secure token storage.** Access and refresh tokens live in the platform keystore, never in SharedPreferences or backups.

### Notes

- Spotify login needs your own Client ID and the redirect URI `http://127.0.0.1:8888/callback`. Android login is not wired yet.

## v42.0.0

Streaming library bridge.

### New features

- **Import from Spotify and YouTube Music.** Pick a CSV or Takeout JSON export and Niusic matches each song on YouTube into a new playlist, with a progress dialog and a matched or failed summary.
- **Library-first matching.** Songs already in the library are reused instead of searched again, and duplicates are dropped.

### Improvements

- **Faster track changes.** The next track's stream URL is resolved in the background while the current one plays.

## v41.0.0

Online screens.

### Improvements

- **Channel play all.** The channel screen queues every upload at once, and a failed load has a retry action.
- **Online playlist actions.** Play all queues the whole playlist, saving shows a spinner and a confirmation, each video can be queued, and failures can be retried.

## v40.0.0

Artist identity.

### Improvements

- **Local tracks show their artist.** The subtitle used to be the file name for every local track, which leaked into the notification, mini player, and lists. It now uses the tagged artist and only falls back to the file name.
- **Lyrics search uses real artists.** Lyrics lookup and the batch lyrics cache query with the artist tag instead of the file name, so local songs find their lyrics far more often.

## v39.0.0

Search polish.

### Improvements

- **Search suggestions.** Chips under the search field suggest queries as you type, using the service that was previously unused. Tap one to search it.
- **No stale results.** A search token drops older responses, so a slow request cannot overwrite newer results.
- **Now playing marker.** The current track is highlighted in the Stream results.

### Bug fixes

- **Suggestion parsing.** Malformed suggestion responses return an empty list instead of throwing.

## v38.0.0

Online and streaming polish.

### Improvements

- **Stream cache management.** Cached online audio is counted in storage, cleared with the cache action, and pruned to 512 MB at startup.
- **Search result actions.** Every result has a menu to queue it, download it, or save it to a playlist, and shows its duration.
- **Stream recovery.** An expired stream URL is resolved again and retried once automatically before an error is shown.

## v37.0.0

Small fixes and Android battery access.

### Improvements

- **Battery optimization shortcut.** Android Settings opens the system battery optimization screen for Niusic, a common reason background playback gets stopped.
- **M3U path matching.** Imported playlist entries match library files even when the path is spelled differently.
- **Download feedback.** A download action reports completion only after the whole download queue finishes.

### Bug fixes

- **Empty chart.** Home shows the retry card only when the chart request actually failed.

## v36.0.0

Single instance.

### Improvements

- **One Niusic at a time.** Opening the exe again, including while it is hidden in the tray, focuses the running window instead of starting a second copy.
- **Files reach the running instance.** A file passed to the second launch is forwarded to the running app, which adds and plays it.

## v35.0.0

Close to tray.

### New features

- **Close to tray on Windows.** Closing the window keeps Niusic running in the notification area. Double-click the tray icon to show it again, or use the menu for Show, Play/pause, Next track, and Quit.

## v34.0.0

Real Windows media keys.

### Bug fixes

- **Media keys on Windows.** Windows delivers hardware media keys as WM_APPCOMMAND, not key events, so the Flutter shortcut never fired. The runner now forwards the command to the app and play/pause, next, previous, and stop work.

## v33.0.0

Path identity.

### Bug fixes

- **Duplicate local files.** The same file opened with a different spelling (letter case or separators) is no longer added to the library twice. Found by a runtime test of opening a file through Windows arguments.

## v32.0.0

Icon polish.

### Improvements

- **Adaptive launcher icon.** Android 8 plus now uses an adaptive icon with the brand background instead of a bare transparent image.
- **Themed icons.** Android 13 plus gets a monochrome layer, so the icon follows the wallpaper theme.
- **Visible icon plate.** Legacy launcher icons sit on the brand background, and the round icon is actually round.
- **Crisp Windows icon.** `app_icon.ico` now contains seven sizes from 16 to 256 px for the taskbar, Explorer, and alt-tab.

## v31.0.0

Window memory.

### New features

- **Remembered window.** On Windows the app reopens with the last size and position. A saved rectangle that would land off-screen after a monitor change is ignored, and a maximized window still saves its normal size.

## v30.0.0

Final polish.

### Improvements

- **Search covers more.** Library search now matches artist, album, and genre, not only titles.
- **Sleep timer survives restarts.** A running timer is restored with the remaining time, including the fade window.

### Bug fixes

- **Playlist naming.** Add to playlist no longer creates a second playlist named Favorites when none exist.

## v29.0.0

Home layout control.

### New features

- **Reorder Home sections.** The Home layout dialog now lets you drag sections into any order. The order is saved and new sections are appended automatically after an update.

## v28.0.0

Experience and accessibility.

### New features

- **Customizable Home.** Show or hide each Home section (daily mix, continue listening, recently added, chart, most played, recently played, downloads) from Settings.
- **High contrast theme.** An accessibility switch that builds the color scheme at maximum contrast.
- **Smarter onboarding.** The last onboarding page offers the Android music access prompt right away.
- **Better control labels.** Remaining icon buttons now have tooltips for screen readers.

## v27.0.0

Deeper system integration.

### New features

- **Drag and drop on desktop.** Drop audio files onto the window to add and play them, with a visual hint while dragging.
- **Receive shared audio.** The app accepts audio shared from other apps through ACTION_SEND, not only files opened from a file manager.
- **Quick Settings tile.** A Niusic tile in Android Quick Settings opens the app.
- **Widget artwork.** The home screen widget shows the album art of the current track instead of the launcher icon.

### Notes

- **Window size memory and tray mode** are deferred. They need desktop window plugin work that cannot be verified on this machine.

## v26.0.0

Downloads and offline.

### New features

- **Download album or playlist.** Download every track of a collection or playlist in one tap from their screens.
- **Download queue.** Downloads run one at a time with live progress on Home and in Settings. One failure does not stop the next track.
- **Auto-download favorites.** An optional setting that downloads online tracks when they are added to Favorites.
- **Storage limit.** A configurable cap that evicts the least recently played downloads when it is exceeded.
- **Export downloads.** Share downloaded files, or copy them to a folder on desktop.

### Bug fixes

- **Deleting a download.** A deleted download kept its downloaded state because the model could not clear a value. It is now removed from the library and the queue correctly.

## v25.0.0

Online discovery.

### New features

- **Artist page.** The author of a search result opens a page with the local tracks by that artist and a link to the online channel.
- **Related tracks sheet.** The radio button in Now Playing shows similar tracks with play and queue actions before anything is added.
- **Search history.** Recent queries appear as chips on the Stream tab. Reuse them, delete one, or clear all.
- **Invidious fallback.** When every Piped instance fails, search falls back to Invidious mirrors.
- **Station details.** A station screen shows country, codec, bitrate, votes, tags, homepage, and similar stations.
- **Lyrics fallback.** When LRCLIB has no lyrics, lyrics.ovh is tried for plain lyrics.

## v24.0.0

Bug sweep from a full audit.

### Bug fixes

- **Library taps.** Tapping a song that is not in the queue now starts it instead of doing nothing, in the library list, grouped views, and playlist screens.
- **Deleting the playing track.** Removing the current track stops or switches its audio instead of leaving it running.
- **Queue restore.** The current track is restored by id, so a stale index cannot point at the wrong song after a restart.
- **Backup import.** A wrong or corrupt file shows a message instead of failing silently.
- **M3U import.** Adding a playlist no longer replaces the current queue.
- **Add to playlist.** The library menu item now works.
- **Network callbacks.** Chart taps and radio suggestions no longer throw when offline.
- **Radio check.** The stream probe is advisory, so stations that reject HEAD requests still play.
- **Waveform.** The cache file name is sanitized, downloaded tracks get a waveform, and a fast track switch cannot show the previous waveform.
- **Album art.** A failed lookup is retried instead of being cached forever.
- **Volume slider.** It follows volume changes made elsewhere.
- **Playlist reorder.** Dropping a playlist at the very end works.
- **Playlist removal.** Removing a track refreshes the list instead of closing the screen.
- **Permissions.** The media permission answer is delivered immediately through a native callback instead of a fixed retry delay.
- **Shuffle end.** Repeat off finishes the shuffled queue instead of looping random tracks.
- **Shuffle persistence.** Shuffle from a playlist is saved.
- **Launch files.** Duplicate file arguments are ignored.

## v23.0.0

Player and queue mastery.

### New features

- **Queue tabs and undo.** The queue screen has Queue and History tabs. A removed track can be undone from the snackbar, and history can be cleared.
- **Lyrics offset.** Shift synced lyrics by 0.5 seconds in either direction. The offset is saved per track.
- **Lyrics editing.** Edit synced and plain lyrics by hand, and the result is cached for next time.
- **Share lyrics.** Share the lyrics text together with the track title.
- **Custom EQ presets.** Save the current band gains as a named preset and delete them later.

### Bug fixes

- **EQ preset stacking.** Selecting a built-in preset used to add its boost on top of the current gains, so tapping the same preset kept making it louder. Presets are now absolute curves.

### Deferred

- **Crossfade.** It needs a second player and a volume handoff in the core queue. It stays in the roadmap until the gapless path is verified on a device.

## v22.0.0

Library power tools.

### New features

- **Global search.** One bar in the app bar searches songs, albums, artists, playlists, and history at once.
- **Folder browser.** The Library view chip now cycles to Folders, grouping local tracks by their directory.
- **M3U import and export.** Import an M3U or M3U8 file as a playlist, and share any playlist as M3U for other players.
- **Extended tag editor.** Genre, album artist, year, and track number can be edited next to title, artist, and album.
- **Smart playlist builder.** Create playlists from rules (field, operator, value) that are evaluated live against the library, including genre, year, duration, downloaded, and favorite.
- **Recently added shelf.** Home shows the newest scanned tracks.

## v21.0.0

Native polish and performance.

### Bug fixes

- **Queue end.** Auto-advance stops at the last track when repeat is off instead of replaying it forever.
- **Previous button.** Restarts the current track after three seconds, like native music players.
- **A-B loop.** Seeks are serialized so the loop cannot stack overlapping seeks.
- **Seeking.** Seek is clamped to the track and ignored on live streams that cannot seek.

### Improvements

- **Audio session.** The app declares itself as a music app and pauses when headphones are unplugged.
- **Media notification.** Monochrome notification icon, a Favorite action, and MediaStore artwork for local tracks.
- **Local artwork in the player.** Now Playing and Home show album art for local tracks instead of a placeholder.
- **Lighter UI.** Images decode at display size, large library JSON is encoded on a background isolate, and dragging the volume slider no longer rebuilds the whole app.

## v20.0.0

Platform and accessibility.

### Improvements

- **Open files from Windows.** Audio files passed as arguments, from "Open with" or dropped onto the exe, are imported and played at launch.
- **Media keys.** Play/pause, next, previous, and volume hardware keys work on desktop keyboards.
- **Android Auto.** The app declares media support for Android Auto, so the existing media browser service can appear in cars.
- **Waveform accessibility.** The waveform seek bar exposes a slider semantics label and progress value for screen readers.

## v19.0.0

Data layer and structure.

### Improvements

- **Coalesced saves.** Library, queue, playlists, history, play counts, and listening stats writes are serialized and collapsed. An older payload can no longer overwrite newer data, and a burst of changes causes one write instead of many.
- **Scan off the UI isolate.** Merging scanned files and pruning missing ones runs in a background isolate, so large libraries no longer freeze the interface.
- **Playing track pruned.** If the file that is playing disappears from the device, playback moves to the next track instead of leaving stale audio running.
- **Smaller screen files.** The 5000 line screens file is split into focused part files for library, home, queue, settings, stream, lyrics, now playing, radio, waveform, stats, and shell bits.

## v18.0.0

Reliability overhaul.

### Bug fixes

- **Wrong track after fast taps.** Playback requests now carry a token, and an older, slower request can no longer override the track you picked last.
- **Multi-skip at track end.** Auto-advance from the outro window and from completion is guarded, so it advances exactly once.
- **Removing the playing track.** Removing the current queue item now switches playback to its successor instead of leaving the old audio running.
- **Play after the end.** Pressing play on a finished track restarts it instead of doing nothing.
- **Audio opened while running.** Opening an audio file no longer depends on a cold start. The file is processed through onNewIntent and pushed to the app. Reopening the same file reuses one copy instead of duplicating it.

### Improvements

- **Background playback.** Added the WAKE_LOCK permission required by the media service and kept the foreground service alive while paused.
- **Notification permission.** Android 13 plus now asks for the media notification permission on first playback, not only from Settings.
- **No UI thread stalls.** MediaStore scanning, album artwork reads, and incoming file copies run on a background executor.
- **Faster startup.** Tabs mount only when first opened, so hidden screens no longer fire network calls at launch.
- **Stable futures.** Storage size, download size, album art, and equalizer parameters are cached instead of being re-requested on every rebuild.

## v17.0.0

Smoother playback UI and accessibility.

### Improvements

- **Isolated position rebuilds.** Playback position now streams through a dedicated notifier. Only the mini player, Now Playing controls, waveform slider, and synced lyrics update every second. Home, Library, Stream, Playlists, and Settings stay still.
- **Reduced motion.** Lyrics scrolling and onboarding page transitions respect the Reduce motion setting through the shared motion tokens.
- **Notification parity.** The media notification keeps receiving position updates while the rest of the UI no longer rebuilds for them.

## v16.1.0

Existing feature hardening.

### Improvements

- **Radio stream check.** Tapping a station checks the stream URL first and offers the next station when it does not respond.
- **Batch lyrics cache.** Settings can fetch and store lyrics for library tracks in one pass and reports how many were saved.
- **Download progress.** The Now Playing download button shows progress and completes or fails without blocking other work. Downloads now stream to disk instead of loading the whole file into memory.
- **Deeper stats.** Stats adds a top tracks list with play count, listening time, and last played date, plus a current week versus last week comparison.
- **Collection summary.** Artist and album screens show artwork, song count, total duration, and total plays.

## v16.0.0

Playback continuity.

### Improvements

- **Gapless playback.** Local queues can play as one native concatenated source. A pure helper guards it against remote tracks, radio, and missing files. It is opt-in until device verification.
- **Media session recovery.** The media notification is re-published when the app resumes, so title, position, and play state match the player again after the service is recreated.
- **Persistent artwork cache.** Decoded album art is written to a temporary file and reused across restarts instead of decoding from the native channel on every render.
- **Fuller restore.** Backup restore reapplies gapless, online cache, shuffle, and intro/outro skip settings.

## v15.1.0

Hybrid reliability pass.

### Improvements

- **Stream URL retry.** Online audio resolution retries once and invalidates stale cached URLs before failing.
- **Storage breakdown.** Settings now separates downloaded audio size from cache size.

## v15.0.0

Hybrid connectivity.

### Improvements

- **Offline mode removed.** The global network kill switch and all feature guards are gone. Local playback and online streaming work side by side.
- **Per-feature retry.** Chart, search, radio, and lyrics now show a Retry button when a request fails instead of being disabled.
- **Online cache default.** Caching streamed audio is enabled by default, so played online tracks can be replayed without a connection.
- **Fuller backup.** Backup JSON now includes moods, lyrics cache, resume positions, replay gains, queue presets, favorite stations, play counts, listening stats, and settings. Restore reapplies user data.
- **Network section.** Settings explains the hybrid behavior and cache option instead of offering an offline switch.

## v14.0.0

Deep pass on existing features.

### Improvements

- **Album artwork.** Local artwork from MediaStore is now decoded natively and shown in Albums and Library rows.
- **Collection screens.** Artists and Albums open dedicated screens with play all, shuffle, and favorite all actions.
- **Playback retry.** Now Playing shows a Retry button when playback fails.
- **Listening insights.** Stats adds Top artists and Top albums from play counts.
- **Lyrics seeking.** Tapping a synced lyric line seeks to that timestamp.
- **Radio favorites.** Tapping a favorite station in Playlists starts the live stream even when it is not queued.
- **Shuffle persistence.** Shuffle mode is now saved across restarts.

## v13.0.0

Platform polish.

### New features

- **Car mode.** A global text scale increase for glanceable controls while driving.
- **Listening heatmap.** The stats screen shows a 28-day activity grid.

### Notes

- Windows drag and drop and golden image tests are deferred because both need extra platform and fixture work.

## v12.1.0

Feature expansion.

### New features

- **Daily mix.** A local mix from most played, recent, and library tracks.
- **Mood tags.** Mark tracks as Calm, Focus, or Energy from track details.
- **Quick actions.** A Now Playing panel for sleep presets, speed, and loop clear.
- **Sleep presets.** Adds 45 minutes to the sleep timer dialog.
- **Lyrics cache.** Fetched lyrics are stored on device and work offline.
- **Share selected.** Share multiple selected tracks from the Library selection bar.

## v12.0.0

Design foundation.

### New features

- **Design tokens.** Brand colors, spacing, radii, and motion constants live in one file.
- **Dark-first theme.** Dark is the default visual for new installs, with Material You still available through the System accent.
- **Onboarding.** A three-card first launch flow explains auto scan, playback, and notifications.
- **Continue listening.** Home shows tracks with saved positions and a small progress bar.
- **Hero artwork transition.** The mini player artwork transitions into the Now Playing artwork.
- **Reduce motion.** An accessibility setting replaces longer animations with short fades.

## v11.0.0

Smart polish.

### New features

- **Theme from artwork.** Now Playing can adopt colors from online track artwork.
- **Karaoke mode.** Lyrics screen shows the current and next line in a large overlay.
- **Queue presets.** Save the current queue, load it later, and delete presets.
- **Playlist covers.** Set a playlist cover from one of its tracks.
- **Pause at track end.** Sleep option that pauses after the current track.
- **Text size.** Global text scale slider.

## v10.1.0

System integration.

### New features

- **Second home widget.** A 4x2 widget shows the first four playlists and opens the app on tap.
- **Open audio from another app.** Share an audio file to Niusic via Android VIEW intent; it is copied into the app and added to the library.
- **Local artwork in the media notification.** Album art from MediaStore appears in the notification and lock screen.

## v10.0.0

Advanced playback controls.

### New features

- **Resume position.** Each track remembers its last playback position.
- **Skip intro and outro.** Configurable seconds, with a Skip intro button in Now Playing.
- **Track gain.** Per-track dB gain for quiet recordings.
- **Buffer presets.** Light, Normal and Large, applied at player creation.
- **A-B loop.** Mark start and end points and loop the range.
- **EQ presets.** Flat, Bass, Vocal, Rock and Jazz.
- **Focus mode.** Hide controls until tapped.
- **End action.** Choose Next, Pause or Repeat when a track ends.

## v9.0.0

Native feel and system integration.

### New features

- **Material You.** New System accent option uses the device wallpaper palette on Android 12 and newer.
- **Immersive player.** Optional full-screen Now Playing mode with gesture skip left and right on the artwork.
- **Grid view.** Library grid/list toggle on phones.
- **Haptic feedback.** Light feedback on playback and share actions.
- **Offline mode.** Single toggle disables chart, search, radio and lyrics network requests.

## v8.1.0

Audio controls and radio extras.

### New features

- **Skip silence and pitch.** Android-only controls for local audio, persisted in Settings.
- **Speed presets.** Chips for 0.75x, 1x, 1.25x, 1.5x and 2x in Now Playing.
- **Radio country filters.** Top stations for Indonesia, United States, United Kingdom, Germany and France.
- **Favorite stations.** Heart a station in the Radio tab; the list is pinned in Playlists.
- **ICY metadata.** Live song title from the stream shown in Now Playing when available.
- **Online audio cache.** Optional caching of streamed audio for offline replay.

## v8.0.0

Smart library and data portability.

### New features

- **Artists and Albums.** The Library has Songs, Artists and Albums views, grouped from MediaStore metadata.
- **Library filters.** Chips for All, Local, Downloaded, Online and Radio.
- **Smart playlists.** Recently added and Never played appear in the Playlists tab.
- **Recently added sort.** New sort order in the Library menu.
- **Duplicate cleanup.** Detect tracks with the same title, artist and duration and remove copies in one action.
- **Edit track info.** Change title, artist and album as a local overlay without touching the audio file.
- **Backup and restore.** Export the library, playlists and edits as JSON, and import them back without duplicates.
- **Storage manager.** Cache size and clear waveform cache in Settings.
- **Listening stats.** Daily seconds listened with a weekly bar chart and CSV export.

## v7.0.0

Playlist management and sleep timer polish.

### New features

- **Playlist actions.** Rename and delete playlists with dialogs, drag to reorder them, and see track count plus total duration on each row.
- **Play all / Shuffle all.** Open any playlist and start it directly from the app bar, with shuffle as an option.
- **Sleep fade out.** When the sleep timer is enabled, the volume drops gently over the last 10 seconds before playback pauses. Toggle it in Settings.

### Bug fixes

- **Idempotent load.** Calling `load()` twice no longer duplicates the library, playlists, or history in memory.

## v6.0.0

Library and queue management.

### New features

- **Multi-select in Library.** Long press any song to enter selection mode. Add selected songs to the queue, Favorites, or a playlist in one action.
- **Full history screen.** Tap See all next to Recently played on Home to open the full listening history.
- **Track details.** The three-dot menu in Library, Now Playing and History opens track details: source, duration, play count and local path, with Play next, Favorite and Share actions.

## v5.0.0

Waveform seek bar in Now Playing (Android).

### New features

- **Waveform seek bar.** Now Playing on Android draws a real waveform bar under the track via the official ryanheise.com just_waveform plugin. Tap or drag the bar to seek. Falls back to a slider when waveform is unavailable (Windows, remote streams, extraction errors).

## v4.2.0

Smoothness and performance pass.

### Improvements

- **Media notification cost.** `_syncNotification` now compares queue versions instead of rebuilding the notification item list on every per-second tick while playback runs.
- **Library row lookups.** Library rows use a precomputed queue index map (O(1)) instead of a linear scan per row per render.
- **Cleanup.** Removed unused WAKE_LOCK and ACCESS_NETWORK_STATE permissions (carried over from v4.1.0).
- **Home build.** Most-played is built once per render instead of on every notify.

### Bug fixes

- **Test coverage.** New unit tests: queueVersion increments on playAt, moveQueueItem, removeQueueItem and clearQueue; moveQueueItem keeps the current track consistent. Favorites tests cover toggle, pin, and persistence across restart.

## v4.1.0

Optimizations and cleanup.

### Improvements

- **Permission cleanup.** Removed unused WAKE_LOCK and ACCESS_NETWORK_STATE permissions. Playback, FGS media, notifications, and radio still work as before.
- **Home build.** Most-played is built once per render instead of on every notify.

### Bug fixes

- **Test coverage.** New unit tests for favorites (toggle, pin, persistence across restart) and queue playlist saving.

## v4.0.0

Internet radio, Favorites, and queue improvements.

### New features

- **Internet radio.** Community radio directory from radio-browser.info. Search stations or browse top voted ones, tap to play. Streams play live with the same engine, continue after a restart, and show a LIVE chip in Now Playing. Unplayable codecs (ogg) are filtered out.
- **Favorites.** A pinned Favorites playlist appears in the Playlists tab. Heart buttons in the Library, playlists, and Now Playing toggle tracks in and out of it. Kept on the device.
- **Queue updates.** Save the current queue as a playlist, or clear the queue entirely. Queue rows highlight the current track and list duplicate tracks no longer cause key errors.

### Improvements

- **Library sorting menu.** Sorting is reachable from the toolbar anywhere in the Library tab.
- **Playlists screen.** The Favorites playlist is pinned at the top with a heart icon, so you reach your favorites from anywhere.
- **Radio instances.** The radio directory uses three regional instances with transparent failover on error.
- **Now Playing.** For live radio tracks, the seek bar and position clock are replaced by a clean LIVE chip and the current radio name.
- **Maintenance.** Version 4.0.0; service tests cover the radio directory parsing and the PLAY stations endpoint responses.

## v3.0.0

Playback engine swap plus new features: equalizer, most played, library sorting, and share.

### New features

- **Equalizer.** Five bands tuned in decibels, plus a loudness enhancer. Android only, no extra permissions. Settings applies the equalizer live while music plays.
- **Most played.** Home shows your most played tracks with play counts. Kept on the device, never uploaded.
- **Library sorting.** Sort by name, artist, duration, or last played from the toolbar in the Library tab.
- **Share.** Share the current track from the Now Playing screen. Online tracks share a YouTube link.

### Improvements

- **New playback engine.** Switched from audioplayers to just_audio. More reliable state handling, real buffering indication (spinner while loading), accurate completion handling, and gapless-quality seek behavior. Audio focus and call interruption are handled by the engine.
- **Sleep timer countdown.** Now Playing shows a live countdown with a cancel button when the timer is on.
- **Restart resume.** Tapping play after an app restart loads the restored track from your queue instead of doing nothing.
- **Native Windows playback.** Windows uses the WinRT MediaPlayer backend.
- **True shuffle.** Shuffle picks a random next track without repeating the current one.

### Bug fixes

- **Startup freeze.** The equalizer parameters future only resolves after playback starts. The app no longer waits for it at launch, so a cold start opens straight into the UI.
- **Startup speed and setSpeed crash.** Volume and speed are applied after the audio source is set, when the engine can accept them.

## v2.4.1

Patch: library rows fit the screen.

### Bug fixes

- **Library rows.** On phones the library list now uses natural-height rows instead of a fixed-aspect grid, so the avatar and subtitle are no longer clipped by the card edge.

## v2.4.0

Device music auto-scan, a redesigned Settings screen, and clearer playback errors.

### New features

- **Device auto-scan.** Android scans the device for music files on launch and adds them to the library automatically. The app watches the media database and picks up new songs the moment they appear. No manual import needed.
- **Scan controls in Settings.** See the last scan result, request access to music files, and trigger a rescan. The app asks once at first launch.

### Improvements

- **Settings redesign.** Sections on cards with icons, clearer typography, color accent swatches, a brand header with the app mark and version, and a calmer layout overall.
- **Clearer playback errors.** Missing files and stream failures show as snackbar messages and on the Now Playing screen instead of failing silently.
- **Library rows.** Library entries use a calmer row layout with clamped text.

### Bug fixes

- **Stale local paths.** Playback now checks the file exists before playing, and local entries whose files are gone are pruned from the library in the real-time scan.

## v2.3.0

Stream tab restyle for a bigger, calmer search experience.

### Improvements

- **Stream layout.** Search results render as a simple list with square thumbnails, clearer titles, a prominent play button, and icon-only Videos / Channels / Playlists filter pills. No more horizontal chip rows.
- **Cleaner search field.** The field uses the filled style for a calmer look.

## v2.2.0

Release audit: fixes a duplicated-library bug and improves mini player accessibility.

### Bug fixes

- **Queue duplicates.** Adding the same online track to the queue no longer duplicates it in the library.

### Improvements

- **Mini player accessible.** Mini player play/pause controls now carry proper labels for screen readers.
- **Error color.** The Now Playing error message uses the theme error color instead of hard-coded red.

## v2.1.0

Deepens the first-launch experience and refreshes empty-state guidance.

### Improvements

- **Empty state card.** New users see a clear explanation of local import vs the Stream tab, with a direct Add music button.
- **Verification pass.** Debug APK builds and runs on Android emulator; Home, chart, empty state, and navigation confirmed.

## v2.0.0

Fixes the startup blockade that made the app look broken, and reworks local import to be reliable on Android.

### Bug fixes

- **Startup blockade.** Niusic no longer asks for notification permission on first open. It requests it only from Settings. Android no longer blocks the UI behind the permission dialog.
- **Local import.** Picked files are copied into the app's documents directory, so playback works after a restart on Android 13+ scoped storage.

### Improvements

- **Piped reliability.** Search now uses five public Piped instances with fallback.
- **Settings tile.** Live Notifications section for users who want media-control notifications.

## v1.8.0

Release audit: more fixes for stability, persistent queue order, and storage reuse.

### Improvements

- **Queue persistence.** Reordering or removing queue items now saves the queue order to disk.
- **Media metadata.** Individual media items in the notification no longer reuse the currently playing track's duration.
- **Stream tab icon.** Uses the search icon instead of an unrelated icon.

## v1.7.0

Release audit: fixes storage leak and hardens app startup and cleanup flows.

### Improvements

- **Storage cleanup.** "Clear all data" now also deletes downloaded audio files on disk instead of leaving orphans behind.
- **Startup state.** Widget and notification caches reset correctly after clearing data, so the UI reflects an empty library immediately.

## v1.6.0

Cuts allocation overhead in playback notifications and widget updates, and audits the hot paths for Android stability.

### Improvements

- **Notification sync.** Media items are cached per queue, and duplicate sync calls are suppressed when nothing about the current track changed.
- **Android stability.** Startup now loads resiliently and the home screen always opens.

## v1.5.0

Redesigns the app UI for a cleaner, more consistent feel on Android and Windows.

### New features

- **Refreshed theme.** Material 3 theme with rounded cards, calmer navigation, and a clearer accent seed.

### Improvements

- **Home screen.** Added a now playing hero card, section headers with icons, horizontal chart row, and grouped recent/downloads in cards.
- **Now Playing.** Large artwork with drop shadow, centered gradient backdrop, calmer typography, accent-aware controls.
- **Settings.** Clear section labels, same grouped layout as the rest of the app.
- **Mini player.** Rounded floating mini player with tinted progress affordance feel.

## v1.4.0

Implements the Android runtime fixes and hardens app startup.

### New features

- **Notification permission request.** MainActivity now asks for POST_NOTIFICATIONS on Android 13+, so media notifications show up.
- **Audio service activity.** MainActivity now extends AudioServiceActivity, the base audio_service recommends.

### Improvements

- **Startup resilience.** If loading local data throws, Niusic opens anyway and shows the error on the home screen instead of hanging on the progress spinner. The home tabs are always usable.

## v1.3.0

Adds desktop keyboard control and image decode memory tuning.

### New features

- **Desktop keyboard control.** Space toggles play/pause, arrows seek and change volume, Ctrl+arrows skip tracks.

### Improvements

- **Image cache.** Network images use decode cacheWidth so thumbnails and banners use less memory.
- **Optimization pass.** Analyzed and removed an unused import. Tests and analyze are clean.

## v1.2.1

Lyrics screen now follows the song when timed lyrics are available.

### New features

- **Synced lyrics.** When LRCLIB has timed lyrics, the screen highlights the current line and scrolls to it automatically. Plain lyrics still show as before.

## v1.2.0

Adds an Android home screen widget for now playing.

### New features

- **Home screen widget.** Shows the current title and artist with previous, play/pause, and next buttons. Tapping the cover art or title opens Niusic.
- **Widget updates.** Niusic writes the widget state to SharedPreferences on every playback change and notifies the widget to rebind.

### Improvements

- **Android manifest.** Registers the widget receiver and keeps the media service and button receiver from v1.1.0.

## v1.1.0

Adds OS media notification controls on Android so Niusic can keep playing in the background.

### New features

- **Media notification.** Android shows title, artist, play/pause, skip next, skip previous, stop, and seek in the notification while music plays.

### Improvements

- **Notification state.** App pushes queue, play state, position, and media item to the OS notification on every state change.
- **Windows unaffected.** On Windows the notification handler is not registered; the app runs as before.
- **Android manifest.** Foreground service and media button receiver are declared with the mediaPlayback foreground type.

## v1.0.0

Stable first release. Local and online playback, downloads, lyrics, radio, chart, and adaptive desktop and mobile UI.

### Improvements

- **Queue persistence.** The queue order and play position survive restarts.
- **Storage management.** Settings shows download size and clears all downloads.
- **Release artifacts.** CI verifies APK and zip assets exist before publishing.
- **Safety.** Remote playback resolves a fresh audio URL per track and falls back when one source fails.

## v0.8.0

Adds online playlists, queue persistence, and storage management.

### New features

- **Online playlists.** Search now shows online playlists. Open one, play it, or save it as a local playlist.
- **Queue persistence.** The queue order and play position survive app restarts.
- **Storage overview.** Download sizes are available through `totalDownloadBytes` and `clearDownloads`.

## v0.7.0

Adds channel browse, search suggestions, playback speed, and accent themes. Also fixes related radio and documents remaining gaps.

### New features

- **Channel browse.** Open any channel from search and see banner, avatar, subscribers, and uploads.
- **Search suggestions.** Tap a suggestion chip to search again instantly.
- **Playback speed.** Adjust 0.5x to 2.0x in Settings. The rate is saved.
- **Accent themes.** Pick indigo, teal, purple, or orange accent in Settings.
- **True radio.** Radio now prefers related streams for the current video, then falls back to search.

### Improvements

- **Gap analysis.** `docs/GAPS.md` lists which Auralys features are implemented and which need accounts or native code.

## v0.6.0

Makes the UI native to each device: a sidebar and two-pane now playing on desktop, and a bottom bar on mobile. Also fixes a queue lookup bug and tightens audio focus.

### New features

- **Desktop sidebar.** On tablet and desktop widths the app shows a NavigationRail with labels instead of a bottom bar.
- **Two-pane now playing.** On desktop, artwork sits beside the controls. On mobile they stack vertically.
- **Adaptive grids.** Library, search results, and Home chart switch from 1 column on mobile to 2 or 3 columns on wide screens.

### Improvements

- **Queue bug fix.** Tapping a library item now plays the track at its queue position, even after the queue is reordered.
- **Audio focus.** Android requests music audio focus before playback.
- **Responsive tests.** Added widget tests for narrow bottom-bar and wide rail layouts.

## v0.5.0

Adds lyrics, daily chart, radio, and a sleep timer.

### New features

- **Lyrics.** A lyrics button in Now Playing loads plain lyrics from LRCLIB for the current track.
- **Daily chart.** Home shows the Deezer top tracks. Tap a tile to play it on YouTube.
- **Radio.** A radio button adds related YouTube tracks for the current song to the queue.
- **Sleep timer.** Pause playback after 15, 30, or 60 minutes, or turn it off.

## v0.4.0

Adds offline downloads, an audio quality choice, and a queue screen you can reorder and trim.

### New features

- **Offline downloads.** Download YouTube audio to the device and play it without internet. Manage downloads from Home.
- **Downloaded list and delete.** Home shows downloaded tracks. Tap to play or use the delete icon to free space.
- **Audio quality.** Choose low or high bitrate in Settings. The choice is saved on the device.
- **Queue screen.** A queue button in Now Playing opens a list you can drag to reorder and tap to remove.

### Improvements

- **Offline playback priority.** Downloaded tracks play from disk instead of the network.

## v0.3.0

Adds online search and playback, so Niusic now streams YouTube music like Auralys in addition to local files.

### New features

- **Online search.** Search YouTube videos from the Stream tab and see title, channel, and thumbnail.
- **Online playback.** Tap a result to stream its audio. Remote tracks join the queue, history, and playlists like local tracks.
- **Thumbnail display.** The Now Playing screen shows the video thumbnail when available.

### Improvements

- **Resilient search.** Search tries two public Piped instances in order, so one outage does not break the tab.
- **Cached audio URLs.** Resolved Googlevideo URLs are cached in memory for 1 hour.
- **Better errors.** Search and playback failures show a friendly message and keep existing playback intact.

## v0.2.1

Adds the Niusic Bars app icon on Android and Windows and shows it in the README header.

### New features

- **App icon.** Android launcher icons and Windows `app_icon.ico` now use the new Bars mark.
- **README logo.** The README header shows the new mark in both languages.

### Improvements

- **Brand asset.** The SVG master lives in `assets/niusic-mark.svg` with a PNG header image in `assets/niusic-mark.png`.

## v0.2.0

Adds a Windows exe package to the release and trims rebuild work, APK size, and disk writes during playback.

### New features

- **Windows exe package.** The release now ships `niusic-windows-x64.zip` with `niusic.exe` plus DLLs, alongside the Android APKs.
- **Two Android APKs.** The release now includes arm64-v8a and armeabi-v7a builds.

### Improvements

- **Faster playback UI.** Position updates notify the UI once per second instead of several times per second.
- **Faster library.** Library search and queue lookup use precomputed indexes instead of repeated linear scans.
- **Smaller APK.** Release builds enable minification and resource shrinking.
- **Fewer disk writes.** Settings are cached and volume changes are debounced for 300 ms.
- **Stable tabs.** Tabs use IndexedStack so switching tabs does not rebuild progress.

## v0.1.0

Local-first release with one Flutter codebase for Android and Windows. Plays music files on your device with library, queue, playlists, and history.

### New features

- **Local library.** Import audio files with the system file picker and search by title.
- **Playback controls.** Play, pause, skip, seek, volume, shuffle, and repeat.
- **Playlists.** Create, delete, add, and remove tracks on the device.
- **Home and mini player.** See recent tracks and open the full player from the bottom bar.
- **Bilingual UI.** Switch between English and Bahasa Indonesia in Settings.
- **Themes.** Use system, light, or dark theme.

### Improvements

- **Single codebase.** One Flutter project builds Android APK and Windows exe.
- **On-device storage.** Library paths, playlists, history, and settings stay on the device.
