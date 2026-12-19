# Rondo desktop: plan

Status: **approved 2026-12-13.** Milestones 1–10 done; mobile 1.2.4 merged in (2026-12-16).

Branch `desktop/app`, cut from `fork/1-android-hygiene` (`24a8e0e`, Rondo 1.1.1 build 294).

## 0. Decisions

| # | Topic | Decision (2026-12-13) |
|---|---|---|
| Q1 | Link (paid cloud service, removed earlier) | Left out. |
| Q2 | Analytics and crash report opt-out | Row left out. No telemetry. |
| Q3 | Update check | Once a day, `api.github.com/repos/arbeck03/Rondo/releases/latest`; notice and download page. Flatpak builds hide it. |
| Q4 | Support section | "Send the app log" and "Create a GitHub issue" only. |
| Q5 | "Share what Rondo found?" DLNA upload | Left out. |
| Q6 | Discord | **Skipped**: no Rich Presence, no covers, no Discord section. |
| Q7 | macOS and Windows builds through GitHub Actions | Approved: `desktop/app` is pushed to `arbeck03/Rondo`; `.github/workflows/desktop-build.yaml` builds all three. |
| Q8 | Signing | Unsigned (macOS ad-hoc). |
| Q9 | Missing "Smart playlist editor" board | Not needed for now; left out of Milestone 6. |

## 1. Design sources

Saved outside the repo in `/tmp/rondo-design/<slug>/` (desktop 37 boards, mobile now 29, mobile full 170).
Desktop artifact version `1797148934-b54d`. All desktop boards were rendered at their canvas size with the
bundled Manrope into `/tmp/rondo-design/shots/`; these are the references for the screenshot comparisons.
`/tmp` does not survive a reboot, so Milestone 1 copies the desktop boards into `design/desktop/`.

Where the desktop boards differ from the mobile app, the boards win, except for the decisions above:

- Default font is **Manrope** (the mobile default setting is Onest).
- The cover editor offers **Montserrat** again (removed from mobile earlier). It is OFL and will be bundled.
- Lyrics alignment defaults to **Left** (mobile: centre). Animated covers default to **On unmetered networks**
  as drawn (mobile: Never). That adds calls to `artwork.m8tec.top` by default, so I keep **Never** unless you
  say otherwise.
- fanart.tv: the board says "Using Link with your personal key". Only your own key is used.
- Stats: the "SAMPLE DATA" badge is mock-up only.

## 2. What the repo has

- **Flutter** (3.47.9), Riverpod, go_router. About 86k lines of hand-written Dart: `presentation` 40k,
  `domain` 18k, `data` 13k, `core` 12k.
- **Server client:** `MediaServerClient`, implemented by `data/backend/subsonic/`. Jellyfin and Emby code is
  still there and is not touched by this work.
- **Player:** `domain/playback/` with a `PlaybackTarget` interface and local, UPnP/DLNA and Chromecast targets.
  ReplayGain is applied by the app (`core/audio/normalization_gain.dart`).
- **Storage:** sqflite databases, shared_preferences, flutter_secure_storage (a Linux keyring adapter exists).
  Downloads use `background_downloader`, which supports desktop.
- **Settings:** `AppSetting` + `appSettingsProvider`. **Theme:** `AppPalette` with the nine palettes,
  `RondoText`, shared components in `presentation/design/`.
- **Platform code is small:** about a dozen `Platform.isAndroid` branches.
- **A desktop version existed.** Upstream JellyBox shipped macOS, Windows and Linux; commit `a615c7d` removed
  it. Its parent commit still has the runners, the mpv audio backend (with a gapless "Play next" fix), MPRIS,
  SMTC, Discord Rich Presence, window chrome, window placement and close handling, and AppImage, deb, rpm,
  Flatpak and dmg packaging. It is AGPL-3.0 like the rest, so I restore the platform plumbing from there.
  The old desktop **UI** is not restored; the screens are new, from your boards. Nothing comes from Feishin.

## 3. Stack

**Flutter desktop, in the same package.** `core`, `data`, `domain`, `providers`, l10n and the palettes are
shared. Desktop gets its own UI under `lib/src/presentation/desktop/` and its own router; `main.dart` picks it
by platform. Mobile pages are laid out for a phone and are not reused.

Where a mobile page holds logic in its widget state (for example `artist_page.dart` loading "Appears on"), the
logic moves into a provider used by both. Each such move keeps the mobile tests passing.

| Concern | Choice | Trade-off or limit |
|---|---|---|
| Audio | `just_audio` + vendored `just_audio_media_kit` (libmpv) on **all three** systems | One behaviour everywhere, FLAC and Opus, gapless. Upstream used AVPlayer on macOS; mpv there adds about 30 MB. |
| Gapless | mpv `prefetch-playlist` and `gapless-audio` | Checked by ear and in the mpv log with two continuous tracks. |
| ReplayGain | Existing app-side gain | With gapless, a gain set from the app can land late at a track change. If so, the vendored player passes the gain per playlist entry to mpv. |
| Output device | Extend the vendored player to expose mpv `audio-device-list` and `audio-device` | New code, about small. Used by Play on and Settings › Player. |
| Chromecast | **New work.** The Google SDK plugin is Android and iOS only. Dart Cast v2 sender (TLS, port 8009) with mDNS discovery (`multicast_dns`), behind the existing `CastPlaybackTarget` | The largest new piece. Same default receiver and same local network traffic as mobile. Cast speaker *groups* made in Google Home appear as devices; grouping from Rondo is DLNA only, as on mobile. |
| DLNA | Existing `core/upnp` (pure Dart) | None expected. |
| System media controls | Linux: `audio_service_mpris`. Windows: `smtc_windows`. macOS: `audio_service` Now Playing | `smtc_windows` needs a Rust toolchain on the Windows build machine. |
| Global media keys | Through the three controls above | No key logger, no accessibility permission. The old `mediakeys_proxy` for macOS comes back only if Apple Music still takes the keys. |
| Tray / menu bar | `tray_manager` | Linux needs AppIndicator; stock GNOME needs an extension. Without a tray, "close" quits. The macOS menu with cover and transport buttons needs a small Swift menu view. |
| Windows taskbar buttons | `windows_taskbar` | Windows only. |
| Title bar | `window_manager`, custom bar; Linux can use the system bar | Windows **Snap layouts** on the maximise button needs a hit-test change in the C++ runner. |
| Mini player | The main window shrinks into it, optionally always on top | Flutter has one window. The mini player and the full window cannot be open together. |
| Start at login, notifications, single instance | `launch_at_startup`, `local_notifier`, `windows_single_instance` (or a lock file) | |
| Packaging | Linux: AppImage and Flatpak. Windows: exe installer (Inno Setup). macOS: universal dmg | Based on the upstream scripts and workflows, renamed to `org.arbeck03.rondo`. |
| Auto-update | Notice and download link (Q3) | Sparkle and WinSparkle need signing keys and an update feed; not worth it while unsigned. |

Every new package is desktop-only. After each milestone I also check that the Android APK still builds, since
both share `pubspec.yaml`.

## 4. Design system

Built first (Milestone 1), in `presentation/desktop/design/`, reusing `presentation/design/` where the size and
behaviour match:

- **Tokens:** `AppPalette` gains `dim`, `selection` and `chip`. Black & Ice takes your values (`#3A4047`,
  `#14303D`, `#212529`); the other eight are derived and contrast-tested, because only Black & Ice is drawn.
  A style test fails on any hard-coded colour in desktop code.
- **Sizes:** title bar 44; sidebar 248; player bar 84, radius 20, 12 from the edges; Now panel 372 including
  margins; 112 bottom padding under the player bar; search field 520; page title 32/800 at -0.02em; section
  title 20/800; body 13–15; radii as in your brief. Anything else is measured from the board's inline styles.
- **Components:** chip, pill button, icon button, cover, card, song row and table, menu (with submenus and
  right-click), dialog, popover, settings group and row, switch, segmented control, dropdown, slider, key cap,
  toast, notice, empty state, focus ring, Orbit mark (SVG).
- **Window sizes:** the boards are 1440×900 only. Minimum window 1120×700; grids reflow, and below 1280 the
  Now panel floats over the content instead of narrowing it.
- **Keyboard:** every component is focusable with a visible ring, icon buttons require a label in their
  constructor, menus and tables work with the arrow keys. The shortcuts of Settings › Desktop, with Ctrl for ⌘
  on Windows and Linux. "Customise" rebinds them.
- **Strings** go through `intl_en.arb`.

## 5. Screens

`M` is the milestone that builds it. Mobile boards are `ice-*`; code paths are under `lib/src/presentation/`.

| Desktop board | Mobile boards | Mobile code it replaces | Reused behind it | M |
|---|---|---|---|---|
| Title bars per platform | – | – | old `core/window`, window placement store | 1 |
| Shell (sidebar, player bar; seen on every board) | tab bar, mini player, H-Pins | `pages/main_page`, `widgets/bottom_player`, `pinned_items_button` | pins, now-playing and queue providers | 1 |
| Sign in | S-SignIn, S-Filled, S-Error, S-Splash | `pages/login_page`, `initial_page` | auth, server probe, account store | 2 |
| Select library | S-Library, S-LibraryOffline | `pages/library_page` | libraries providers | 2 |
| Server and library switcher | H-Switcher | `widgets/library_selector_button`, `server_accounts` | accounts provider | 2 |
| Home · full scroll | H-Full, H-Mix, H-Notices | `pages/home_page` | home sections, resume points, today's playlists, On Repeat | 2 |
| Browse · Albums, sort and A–Z | B-Albums, B-AlbumRows, B-Sort | `pages/browse_page`, `sort_menu_button`, `letter_ruler` | item list, filter and letter-index providers | 3 |
| Browse · Artists | B-Artists | same | artist scope | 3 |
| Browse · Genres | B-Genres, B-Genre, A-GenreMenu | same, `pages/genre_albums_page` | genre albums, `genre_art` | 3 |
| Browse · Songs, multi-select and menu | B-Songs, A-SongMenu | `song_row_view`, `context_menu` | playback, downloads, favourites | 3 |
| Browse · Playlists and New menu | B-Playlists, B-NewMenu, A-NewPlaylist | `pages/browse_page`, `create_playlist_form` | user and smart playlist providers | 3 |
| Album · with album menu | A-Album, A-AlbumMenu, A-AlbumOffline, D-Album | `pages/album/*`, `album_view` | downloads, similar albums, resume | 3 |
| Artist · full scroll | A-Artist, A-ArtistMenu | `pages/artist_page` | fanart, top songs, biography, instant mix | 3 |
| Favourites | H-Favourites, H-FavSongs, H-FavEmpty | `pages/favourites_page`, `favourite_songs_page` | favourites provider | 3 |
| Now panel · Queue | N-Queue, N-QueueMenu, P-SaveAs | `now_playing_queue_view` | queue, infinite play | 4 |
| Now panel · Lyrics | N-Lyrics, N-LyricsNone | `lyrics_overlay` | lyrics provider, LRCLIB | 4 |
| Sleep timer and Info panel | N-Sleep, N-Menu | `sleep_timer` | sleep timer provider, song metadata | 4 |
| Stage view | N-Playing, N-Landscape, N-LandLyrics | `landscape_player`, `player_controls`, `now_playing_glow` | artwork accent, lyrics | 4 |
| Search · history and quick filters | B-SearchField | `widgets/search/*` | search history and filters | 5 |
| Search · results with filters | B-Results, B-Category, B-NoResults, B-SearchFiltered | `pages/search_results_page` | search, catalogue, sound mix | 5 |
| Catalogue artist and album | C-Artist, C-Album, C-Status, C-Add, C-Confirm, C-Looking, C-NotConnected, C-SearchAgain | `pages/catalog/*`, `lidarr_add_sheet` | catalogue, previews, Lidarr | 5 |
| Playlist | P-Playlist, P-Sort, P-SongMenu, P-SearchIn | `pages/playlist_page`, `playlist_controls` | playlist source, order and filter | 6 |
| Smart playlist editor (Q9) | P-Smart, P-SmartStale, P-Editor, P-EditorErrors, P-FieldPicker, P-RefPicker | `widgets/smart_playlist/*` | `core/smart_playlists`, rules, preview | 6 |
| Playlist cover editor | P-Cover | `playlist_cover_editor` | `core/playlist_cover` | 6 |
| Add to playlist | A-AddToPlaylist | `playlist_picker_sheet` | playlist providers | 6 |
| Downloads | D-List, D-Progress, D-Empty | `pages/downloads_page` | download service and activity | 7 |
| Offline mode | H-Offline, H-ManualOffline, B-Offline | `offline_banner`, `manual_offline_banner` | connectivity, manual offline | 7 |
| Stats | X-Stats | `pages/stats_page` | ListenBrainz stats | 8 |
| Settings · Servers | T-Servers, T-HomeAddress, T-RemoteAddress | `pages/settings/servers_settings` | accounts, addresses | 8 |
| Settings · Connection | T-Connection, T-Quality, T-CacheLimit | `connection_settings` | quality, cache, download settings | 8 |
| Settings · Home | T-Home | `home_settings` | app settings | 8 |
| Settings · Interface | T-Interface, T-Pickers | `interface_settings` | palettes | 8 |
| Settings · Player and lyrics | T-Player, T-PlayerPickers | `player_settings` | app settings | 8 |
| Settings · Integrations | T-Integrations, T-ListenBrainz, T-Lastfm, T-Lidarr, T-Fanart | `integrations_settings`, `*_connect_form` | ListenBrainz, Last.fm, Lidarr, fanart | 8 |
| Settings · Support and About | T-About, T-Support, H-Changelog, T-QueueCache | `about_settings`, `pages/queue_cache_page` | device log | 8 |
| Settings · Desktop | – | – | new settings | 8 (the OS parts in 9) |
| Play on · devices and speaker group | N-PlayOn, N-Group, N-Casting, N-PlayOnStates | `playback_target_picker`, `volume_control` | output controller, speaker groups | 9 |
| Mini player and system integration | (Android notification) | `core/media_notification` | media item and artwork | 9 |
| Dialogs, notices and empty states | S-Certificate, B-DeletePlaylist, D-Delete, T-LogoutServer and others | `presentation/design/dialogs`, `states` | – | with each screen |

## 6. Mobile features with no desktop board

| Feature | Desktop pattern |
|---|---|
| Instant mix (song, album, artist, genre) | Playlist page layout: header, Play, Shuffle, Save as playlist, song table. |
| On Repeat, genre mixes (daily playlists) | Same page; the Home cards open it. |
| Genre page | Albums grid with the genre as title, toolbar as on Albums, genre menu in the header. |
| Favourite songs ("Show all") | Songs table with the Date liked sort. |
| "See all" targets | The matching Browse grid or table, pre-sorted. |
| Taste profile | Settings card list, reached the same way as on mobile. |
| "Smarter recommendations" switch | A row in Settings › Player, Playback group. |
| Album artists / all artists scope | Dropdown beside "All genres" on Artists. |
| Delete playlist, smart playlist, download; empty cache; clear images; log out | Row 8 confirm dialog. |
| Device name, addresses, service sign-ins | The same dialog with text fields. |
| Certificate errors | Row 8 "Untrusted certificate". |
| Monitor-artist notice, Lidarr states | Dialog and the dashed card from Search results. |
| Swipe artwork to skip, pull to refresh, volume keys | Previous and next buttons, the refresh button, volume slider and shortcuts. |
| Home-screen widgets | Mini player, tray menu and system media controls. |
| Palette settings (debug), queue cache | Settings sub-pages. |
| Changelog | Row 8 dialog with the list bundled in the app. |
| Landscape player | Stage view. |

## 7. Drawn on desktop but not in the mobile app

These need new logic, not only new screens:

- multi-select in the Songs table with its action bar, and right-click menus everywhere;
- drag to reorder a playlist (a new Subsonic playlist write on the same server);
- a Songs-table Genre column, Rate submenu and "Song info" for any song;
- Info panel: file path and size (the server sends both; the song model must keep them);
- choosing the download folder, and pausing all downloads;
- output device choice, mini player, tray, notifications, start at login, rebinding shortcuts;
- update check (Q3).

## 8. Milestones

Each one runs with `flutter run -d linux`, ends with analyze (no new warnings), all tests, an Android build
check, screenshots at 1440×900 beside the boards (taller boards are compared by scrolling), the visible
differences fixed, and commits on `desktop/app`. Then I report and you can run it. Nothing goes to `main`.

| # | Milestone | You can |
|---|---|---|
| 1 | **App shell.** Build tools on this VM (`libgtk-3-dev`, `libmpv-dev`, `clang`, `cmake`, `ninja`, AppIndicator, libsecret, `xvfb`), runners restored and renamed, tokens, components, title bars, sidebar, player bar, routing, shortcuts. | Move around an empty app in all nine palettes. |
| 2 | **Sign-in and library.** Also Home and the switcher. | Sign in to your server and see Home. |
| 3 | **Browse and detail pages.** Albums, Artists, Genres, Songs, Playlists, album, artist, favourites; basic playback. | Browse and play. |
| 4 | **Player, queue, lyrics.** Gapless, ReplayGain, Now panel, Stage view, sleep timer. | Use it as a player. |
| 5 | **Search** and catalogue pages. | Search, preview, add to Lidarr. |
| 6 | **Playlists and editors.** | Edit playlists, covers and smart rules. |
| 7 | **Downloads and offline mode**, storage folder. | Listen offline. |
| 8 | **Settings and integrations**, Stats. | Change everything, scrobble. |
| 9 | **Casting and OS integration.** Chromecast, DLNA, groups, output device, media controls, tray, mini player, notifications. | Cast and control from the system. |
| 10 | **Packaging.** AppImage, Flatpak, exe, dmg, update notice. | Install it. |

Playback through the system media controls is wired in Milestone 3 on Linux, so the player is usable early.

## 9. Testing limits and risks

- **Linux only here.** No display (screenshots come from a virtual one) and no sound card, so I check audio
  through mpv's state and logs; listening tests are yours. macOS and Windows depend on Q7, and even with CI I
  can check that they build and run tests, not how they look or behave.
- **Cast devices and DLNA speakers** are not reachable from this VM. Protocol code gets tests against fakes;
  real-device checks are yours.
- **Real data only.** Screenshots use your test server, so covers and names differ from the boards. Where the
  test library cannot show a state, a widget test with fixtures does.
- **Writes on the server:** playlist tests create and delete their own playlists on the test server, never on
  your own.
- **Size.** 37 boards plus casting and three platforms. Milestones 3, 8 and 9 are the big ones.
- **Old packages.** `smtc_windows` and `media_kit_native_event_loop` come from the pre-removal lock file and
  may need updating for Flutter 3.47.9.

## 10. Progress

### Milestone 1: app shell (2026-12-13)

Run it with `flutter run -d linux`; `--dart-define=RONDO_START=/gallery` opens the component page.

- Code: `lib/src/presentation/desktop/`; boards copied to `design/desktop/`.
- The shell has its own routes without a nested navigator, which trapped the keyboard focus in the content.
- The background listeners and queue restore that `app.dart` starts on mobile moved forward to Milestone 2.
- Deferred to Milestone 10: the Linux packaging scripts and the Windows installer (restore from `a615c7d^`).
- CI: Linux builds. The first macOS run failed in `flutter build macos` and the Windows run failed inside
  flutter-action (exit 127). Job logs need a token, so the workflow now repeats build errors as annotations,
  which the public API serves, and Windows installs Flutter with `git clone`.
- Play on, Sleep timer and Stage view are disabled in the player bar until their milestones. Stage view and
  mini player shortcuts do nothing yet.

### Milestone 2: sign-in, library and Home (2026-12-13)

- The router has an auth gate like the phone's: a splash while the session restores, then Sign in, then
  Select library, then Home. Add server is a route of its own.
- Sign in uses the phone's providers: server discovery, the probe, the certificate prompt and its errors.
  Enter submits from any field. "Remember this server" off logs out of that server when Rondo quits.
- Select library opens the only library of a server without asking, as on the phone.
- The sidebar card opens the server and library switcher from the board (Sign in again, Open, Add server,
  Manage servers). Log out asks first and names the downloads it deletes.
- Home: Jump back in, the day's mixes and On Repeat as tiles, Recently added, Recent releases, Recently and
  Frequently played, Favourites and Playlists, with the phone's row settings (Edit rows) and refresh timer.
  Empty rows are left out, as on the phone.
- Not shown, for lack of data: song counts on playlist cards (items carry none) and "See all" on Recent
  releases (no browse view sorts by release date yet; Milestone 3).
- Menus opened with the mouse don't ring their first row; from the keyboard they do.
- Screenshots ran against the test server. Its fresh account has no listening history, so the top row
  (Jump back in, mixes, On Repeat) was empty there; widget tests cover it.

### Milestone 3: browse and detail pages (2026-12-13)

- Browse: Albums, Artists, Genres, Playlists and Songs with the board's toolbar. It has sort and order (the
  phone's sorts; the board's "Release year" has no server sort), All genres (opens the genre picked),
  Downloaded, Cards or Rows, and Shuffle. Playlists has "New" instead of Shuffle.
- The views load a page at a time as they scroll. The letter ruler shows when sorting by name and the
  server can index letters. Downloaded lists what is on this computer, sorted here; offline it is always
  on.
- Songs is a table with multi-select (Ctrl or ⌘ to add a song, Shift for a range). The selection bar has
  Play next, Add to queue, Add to playlist, Download and Favourite.
- Right-click and "more" open the phone's item menu everywhere. Smart-rule editing, Save as playlist and
  the cover editor are left out until Milestone 6.
- Album: a header tinted from the cover (the phone's "tint from artwork" setting), with Play, Shuffle,
  Resume, Favourite, Download and More. Songs are grouped by disc, with plays. About and "More from" sit on
  the right, and "You may also like" below.
- Artist: a banner from the server's backdrop, or fanart.tv when that setting is on (as on the phone).
  Then Popular (See more), Newest release, About, the records by release type, and Appears on. Similar
  artists and "Not in your library" come from the catalogue integrations: Milestone 8.
- Playlist: its header, the smart-playlist refresh row, the phone's sort and search, and the songs.
  Dragging to reorder and "Remove from playlist" come with the editors in Milestone 6.
- Genre (no board): the detail header in the genre's own art and colours, Play, Start genre mix, and its
  albums.
- Favourites: Albums, Playlists, Artists and Songs, Shuffle favourites, and "Show all" for the full liked
  songs list.
- Not shown, for lack of data: album counts on artist cards and song counts on smart playlist cards.
- Linux media controls: `audio_service_mpris` registers Rondo as an MPRIS player ("Rondo"), so the
  system's media keys and widgets show the song and control playback. Tested over D-Bus with a null
  PulseAudio sink: the status, title and PlayPause all work. Windows and macOS controls come in
  Milestone 9.
- Found for Milestone 4: the player bar's heart keeps its old state when the song is liked or unliked
  elsewhere.
- Screenshots ran against the test server. To show Favourites, an album and a song were liked, then
  unliked again.

### Milestone 4: player, queue and lyrics (2026-12-13)

- Now panel, Queue: what played, Now playing, "Next from" the album or playlist with Clear, the infinite
  playback switch, and the songs it added.
  - Rows play on click and reorder by dragging the grip. From the keyboard, Move up and Move down in
    the row's menu do the same.
  - Save as playlist creates a playlist from the queue. Shuffle queue is the shuffle toggle.
- Lyrics: the phone's lyrics engine (synced lines, word timing, the blur setting) with the board's
  sizes and fades. A "Synced · From your server / From LRCLIB / Saved with the download" line, and
  alignment, A− and A+, which change the phone's lyrics settings.
- Info: format and bit depth, bitrate, sample rate, ReplayGain, plays, last played, added, and the
  file path. Also the rating stars (when the server has ratings), the MusicBrainz link and Go to
  album.
  - Not shown, for lack of data: file size, which the server's song data doesn't carry.
- Sleep timer: the board's popover over the moon (Time, Tracks, Clock, presets, Or stop after / at).
  It uses the phone's timer, which now remembers timers up to 180 minutes. The phone's slider still
  ends at 60.
- Stage view: from the expand button or ⌘/Ctrl+Shift+F, and Escape leaves it.
  - The cover glows in its own colour. Lyrics or the queue sit beside it (⌘/Ctrl+L and J switch
    them), with the full transport and volume below.
  - Mini player and Play on stay disabled until Milestone 9.
- Gapless: mpv prefetches the next song (set in Milestone 1), and its default gapless mode joins
  songs of the same format. ReplayGain is the phone's volume normalization setting, applied by the
  shared playback code.
- Fixed: the player bar's heart now follows likes made elsewhere (album pages, the selection bar).
- Screenshots ran against the test server with a PulseAudio null sink, so playback runs for real.

## Milestone 5: search and catalogue (2026-12-13)

- Search drop-down under the field (⌘/Ctrl+K): the quick filters (Downloaded, Lossless, Favourites,
  Genre), recent searches and recently opened items, with arrow keys, Enter and Escape.
- Results page: type counts on the left, the Show only switches, genre and release-date chips, and
  Reset filters. Under them come albums beside artists, then songs (numbered by place, with the
  codec badge), playlists, and the "Mix" card built from the phone's sound search.
- "Artists you don't track" and the catalogue artist and album pages, with previews and the Add to
  Lidarr dialog. They use the phone's catalogue and Lidarr providers, so the app makes no new kinds
  of network call.
- The search field's clear button replaces the key hint while there is text.

## Milestone 6: playlists and editors (2026-12-13)

- Add to playlist (`D-AddToPlaylist`): find a playlist, create one on the spot (it comes back ticked), and
  tick several at once. Rows show their song count, or "Already has this song" when one song is being
  added. Both come from the call that opens a playlist, made only for rows in view. Smart playlists are
  greyed out, and other people's read-only playlists are left out, as on the phone. Menus, Stage view and
  the selection bar all use it. The phone keeps its own picker.
- Playlist cover (`D-CoverEditor`), from the pencil on a playlist or its menu. It has the phone's
  options: all 10 shapes (the board shows 4, and "Solid" has no painter, so it isn't offered), the 16
  palettes plus one from the artwork, title, position, size, font, icon and shuffle. Use original
  appears once a custom cover exists.
  - Montserrat is back for cover titles: Bold only, which is the weight the painter uses (OFL, restored
    from git history). Covers have their own font list, so the app font setting is unchanged. Covers
    saved with an app font read back as before.
  - The swatches keep a half in the shape colour. Several palettes share near-black backgrounds, which
    plain circles would make impossible to tell apart.
- Playlist page: drag grips in playlist order (unfiltered, fully loaded). From the keyboard, Move up and
  Move down in the row menu do the same. Each move saves the whole order with the call the phone uses to
  save a smart playlist. "Remove from playlist" uses the phone's call.
- Rename and description editing aren't offered: neither the phone nor the server client supports them.
- Checked on the test server with a playlist named "Desktoptest", which is still there.

## Milestone 7: downloads and offline (2026-12-13)

- Downloads page (`D-Downloads`): playlists, albums and songs on this computer, with size, a check
  mark and a trash button that asks first. Shuffle downloads plays every downloaded song.
- The active download card shows the first album or playlist downloading, with an overall bar and the
  songs around the one in progress. Other jobs waiting are counted. Pause all now also stops songs
  mid-file; a song paused long enough for the server to drop it starts again once. Cancel stops
  everything.
- "On this computer": total size, the folder, Open folder, and Change. Change only moves the folder
  Rondo owns: an empty folder is used as it is, otherwise a "Rondo" folder inside it, which must be
  empty. A folder inside the current one, or the other way round, is refused. It is refused while
  something is downloading. The choice is saved and read at start-up.
- On the desktop, songs download with the app's own HTTP client, straight into the download folder.
  The system downloader wrote under the documents folder, so finished songs never showed up. The phone
  is unchanged.
- Offline mode (`D-Offline`): the banner with Go online, "Showing what is on this computer" on Home,
  downloaded playlists and albums there, and the sidebar row lit while it's on. When the app is offline
  without the switch (no network), Home keeps its old notice.
- Checked on screen afterwards: delete, Pause all (bars hold still), Resume, Cancel, the offline Home
  against `D-Offline`, and Go online. Following the board, Home in offline mode shows only downloads, and
  Edit rows and refresh are hidden there.
- Partly downloaded albums (a cancelled album download keeps its finished songs) are listed once, as an
  album, with the cover their songs carry. This also fixes the blank cover on the phone.

## Milestone 8: settings, integrations and Stats (2026-12-13)

- **Settings** (`D-SetServers` … `D-SetAbout`): one page with a 200 px
  section menu and nine sections. Each section uses the board's group
  cards, rows, drop-downs, switches and segmented controls.
  - Servers: accounts, Add server, home and remote addresses, and log out
    of one server or all of them.
  - Connection: offline switch, streaming quality, cache, download location
    and quality, content update interval.
  - Home: hide rows and pins. Interface: start page, browse tab, A–Z,
    the nine colour schemes (each tile drawn in its own scheme), app
    font, colour matching, ratings, tint.
  - Player: infinite playback, learning, normalization, the Stage view
    screen lock, and lyrics alignment, size and LRCLIB.
  - Integrations: ListenBrainz, Last.fm, fanart.tv, Lidarr and Discover,
    using the phone's connect forms in a desktop dialog.
  - Desktop: the shortcut list, read from the real key bindings (Ctrl on
    Windows and Linux, ⌘ on the Mac), and the update check.
  - Support: open the log folder or save a copy of the log, and create a
    GitHub issue. About: version, licence, source, changelog and queue
    cache.
- **Default start page and browse tab** now pick the desktop's first page
  and the Browse link.
- **Update check (Q3)**: once a day, if automatic checks are on, GitHub's
  latest-release API for arbeck03/Rondo is asked for the newest version. A
  toast says when a newer version is out. Flatpak builds don't check.
  "No release yet" (404) counts as up to date.
- **Stats** (`D-Stats`): the phone's ListenBrainz data in cards:
  - the four totals, listening activity, and an hour-by-weekday heatmap;
  - top artists, albums and songs (See all, Play all), and countries;
  - a link to ListenBrainz.
  Library matches open the library page; others open the MusicBrainz
  catalogue when Discover is on.
- **Left out on purpose**: Link (Q1), Discord (Q6), email and donations
  (Q4), privacy (nothing is collected), and animation speed, lyrics blur,
  halo and animated covers (not used on desktop). The output-device row
  and the system rows (close to tray, launch at login and so on) come with
  Milestone 9.
- **Not checked on screen**: Stats with real data. The test server has no
  ListenBrainz account, so a widget test with sample data checks the
  layout instead. "SAMPLE DATA" on the board is a design marker and isn't
  drawn. "38 new" under Artists isn't in ListenBrainz's data, so the card
  shows the number of countries instead, as the phone does.

## Milestone 9: casting and OS integration (2026-12-14)

- **Play on** (`D-PlayOn`): a popover from the player bar.
  - This computer, with its audio output picker (media_kit's device list,
    remembered by name) and volume.
  - "On your network": Chromecast receivers, DLNA renderers and speaker
    groups, with each group's volume and its members' sliders. The bar
    reads "Playing on …" while sound is away.
- **Chromecast on desktop**: Google's sender SDK exists only for Android
  and iOS, so Rondo speaks the Cast v2 protocol itself
  (`lib/src/core/cast/desktop`).
  - It finds receivers with mDNS (`_googlecast._tcp`).
  - It opens TLS to port 8009 and starts the Default Media Receiver
    (`CC1AD845`), the same receiver the phone uses.
  - It sends the media namespace's queue commands.
  - These plug into the vendored flutter_chrome_cast as its discovery,
    session and media-client implementations. The phone's
    `CastPlaybackTarget` therefore runs unchanged: queue, gapless
    hand-off, seek, volume and errors.
  - No new kind of network call: the phone already finds and talks to the
    same receivers.
  - A fake receiver checks it in tests. It hasn't been tried against a
    real Chromecast: the test VM has none.
- **Tray / menu bar**: play and pause, previous and next, show the
  window, mini player, Play on, sleep timer, offline mode and quit. On
  Linux it needs a StatusNotifier host (most desktops have one; GNOME
  needs the AppIndicator extension).
- **Window**: closing hides to the tray or quits (Settings › Desktop),
  launch at login (Linux autostart file, Windows Run key, macOS
  LaunchAgent), start minimised, and Rondo or system title bar on Linux.
- **Mini player** (`D-SystemExtras`, Ctrl/⌘ ⇧ M or the tray): a small window,
  compact under 220 px tall, optionally always on top.
- **System media controls**: MPRIS on Linux, SMTC on Windows and Now
  Playing on the Mac, through audio_service. Media keys go through these,
  so one switch turns both on or off (applies after a restart). Song
  change notifications are optional.
- **Update notice** (`D-States`): Home shows a banner while a newer
  version is out. Dismissing it hides that version until the next one.
- **Left out**: the board's "Share what Rondo found?" DLNA prompt, which
  would send device data somewhere new (Q5).

## Milestone 10: packaging (2026-12-14)

Every push to a `desktop/**` branch builds these as workflow artifacts
(`.github/workflows/desktop-build.yaml`):

| System | Files | Notes |
|---|---|---|
| Linux | `Rondo-x86_64.AppImage`, `rondo-linux-x64.tar.gz` | Libraries bundled by `linux/packaging/bundle-libs.sh`; built on Ubuntu 24.04, so it needs glibc 2.39 or newer. |
| Linux | `Rondo.flatpak` | freedesktop 25.08 runtime; covers older distributions. No update check (Flatpak updates itself). |
| Windows | `Rondo-Setup-x64.exe`, portable zip | Inno Setup (`windows/installer/rondo.iss`): per-user install, no UAC prompt, removes the launch-at-login value when uninstalled. |
| macOS | `Rondo-macOS.dmg` | Ad-hoc signature (Q8): the first start needs right-click › Open. |

**Releasing a version**

1. Set `version:` in pubspec.yaml.
2. Push a tag named `desktop-v<version>`, e.g. `git tag desktop-v1.2.0 && git push rondo desktop-v1.2.0`.
3. CI builds everything and creates a **draft** GitHub release with the
   five files.
4. Publish the draft. Only then do installed apps see the new version
   (Settings › Desktop and the Home banner).

**Install notes**

- AppImage: `chmod +x Rondo-x86_64.AppImage` and run it.
- Flatpak: `flatpak install --user Rondo.flatpak` (needs the freedesktop
  25.08 runtime from Flathub).
- Windows: SmartScreen warns about the unsigned installer: More info ›
  Run anyway.
- macOS: drag Rondo to Applications, then right-click › Open the first
  time.

Not done: an AppImage built on this VM (the build tool is downloaded and
run in CI only), Flathub submission, and Windows/Apple code signing (Q8).

## Mobile 1.2.0–1.2.3 on desktop (2026-12-16)

`fork/1-android-hygiene` up to 1.2.3 build 303 (`07b221f`) is merged in. What the phone gained since 1.1.1, on
desktop:

- **Octo** (1.2.0): Settings › Servers gets an Octo group, shown only for Subsonic accounts. The switch turns it on
  or off; "Change" edits the HTTPS endpoint (with the server password when Octo refused the stored login) and
  checks it. When Octo refuses the login later, the password form opens by itself. Octo's messages appear as
  notices; the ones about a track that could not play offer **Retry**.
- With Octo ready, **catalogue albums play in full**, both on the catalogue album page and in the catalogue
  artist page's album panel: tracks the library lacks carry "Not in library", tracks start and fill in the rest
  of the album as on the phone, and each track has a ⋯ / right-click menu (the library's menu for an owned
  track; add to library, playlists, queue, download, like, go to artist or album for the rest). The album page
  gets **Play** and a ⋯ menu (play, play next, add to queue, add to library, add to playlists, download).
  Catalogue album covers in search and on artist pages show "Not in library"; search's catalogue albums get
  the same right-click menu. Without Octo everything stays as it was (previews).
- "Not in library" also marks an Octo track in the player bar, mini player, stage view, queue and Info tab;
  the Info tab drops the rating stars for one (the server can't rate it).
- **Download the rest** (1.2.1): a downloaded album or playlist that gained songs shows a second download
  button with the count; it fetches only those.
- **Liked songs** (1.2.1) loads every song in the background (a spinner at the foot while it runs) and has a
  sort menu, remembered between visits like the phone's. Playlist sorts are remembered per playlist.
- **Show full album** (1.2.2/1.2.3) in the album's ⋯ menu: the album as MusicBrainz or Deezer lists it, the
  songs the library lacks looking like the rest. They play through Octo when it is ready, else as a preview.
  "Show only my songs" goes back.
- Lyrics from Octo, album names in Octo listens and colour catalogue covers come with the shared code.

**Search ranking** (1.2.4, merged the same day): each result list is ordered by word match times liking, and
opening or playing a result counts as a pick, through the shared providers. The All view orders its blocks by the
ranker; albums and artists keep sharing one row, placed where the better of the two ranks. The sound-alike mix
leads only when nothing is named like the words.

Not merged: the phone's server file buttons, still uncommitted on `fork/1-android-hygiene`.

## Polish and mobile 1.2.5 on desktop (2026-12-17)

User asked for Apple-style motion (not overdone), a resizable Now panel, no "Jump back in", smooth lyrics
without the flash of the previous line on tap, a sharper top-right logo, then everything new on the phone.

- **Merge** `rondo/main` up to d3e42fa (1.2.5 + covers + OLED schemes): fad79fb. Server file buttons reach the
  desktop menus through `ContextMenuHost.confirm`/`notify`; "Download missing songs to server" on the album
  page via `utils/download_missing_to_server.dart` (shared with the phone album page).
- **Lyrics** (`widgets/lyrics_overlay.dart`, phone too): one layout size per line, the sung line scales up
  (`LyricsLook.layoutSize`/`restScale`), spring scroll (`_follow`), tap = seek to `start − offset + 40 ms` with
  stale/early positions ignored for up to 1.5 s (`_onPosition`). Test: "a tapped line shows at once…".
- **Now panel**: `nowPanelWidthProvider` (prefs `desktop.nowPanelWidth`, 320–760, content keeps 440),
  `NowPanelResizeHandle` on the left edge, double-click resets.
- **Motion**: `DeskMotion` (one curve `Cubic(0.32, 0.72, 0, 1)`, 160/300 ms), `design/motion.dart`
  (`DeskEntrance`, dialog zoom). Pages, panel, tabs, dialogs, popovers, Stage view, player bar song.
- **Home**: Jump back in removed (provider kept for the phone).
- **Tray icons**: re-rendered by `test/tool/render_tray_icons_test.dart` (`RONDO_RENDER_ICONS=1`); the old
  ones were 44/64 px rasters. ImageMagick's own SVG renderer drops the logo's arc and strokes, don't use it.
- **Artist page** (3d9a54e): Deezer popular (`artistPopularProvider`, Octo playback), Deezer newest release
  with its day, Deezer-only releases in the sections with Deezer's mark, `artistReleaseCoversProvider`.
- Known: `artist_mobile_390.png` golden depends on today's date (fixture date is relative), fails a day later.

## Fixes from the user's test run (2026-12-19)

- **Shortcuts** did nothing: when the focused control went away, Flutter put the focus on the route's
  `FocusScope`, which sits above `DeskShortcuts`, so no key reached it. `DeskShortcuts` now owns its node and
  takes the focus back whenever it lands on one of its ancestors (test "keys still work after…").
- **Player bar**: a click outside its buttons and sliders opens Stage view (click cursor over the song).
- **Stage view** has the window's side panel (Queue / Lyrics / Info, `DeskNowPanel` with
  `stagePanelProvider`, opens on Lyrics); the big lyrics beside the cover are gone. Narrow stages drop the
  volume slider. ⌘L/⌘J act on the Stage panel while Stage is open.
- **Favourites**: no longer a sidebar section (⌘1–4 now). Liked songs is the first card of Browse ›
  Playlists (`BrowseSource.withLead`) and opens `/favourites/songs` (`itemPath`), shown under Playlists.
  The liked albums/artists page stays at `/favourites` for Home's Favourites row "See all".
- **Search dropdown** vanished on click: the field's tap-outside took its focus. The dropdown is wrapped in
  `TextFieldTapRegion`; a menu opened from it (Genre) keeps it open (`keepOpenWhile`).

## Second round from the user's test run (2026-12-19, evening)

- **Dashed boxes** ("Artists you don't track", section errors) looked broken: `DeskDashedBox` is now
  `DeskSoftBox`, a faint fill with a hairline.
- **Covers** (shared with the phone, bfb0a9d / 37054fa on mobile): Navidrome answers `getCoverArt` for an
  album without a cover with its logo (1024×1024 WebP with alpha, at any size; 73 of 1772 albums have no
  `coverArt` at all, 2 more return the logo), and gives coverless albums one picture per artist (same
  `al-<id>_<picture>` suffix; Rammstein 32). `ServerCoverImage` (`data/services/server_cover_image.dart`)
  checks the bytes: on the logo, or a picture `ImageService` has seen on another album, the Deezer album
  with the same artist and title gives the cover (`deezerCoverFor`, two searches at a time); else the image
  fails and the widget's grey disc shows. `assets/images/album.png` is the grey disc now.
- **Lyrics taps**: a tap waits up to 8 s for the player to reach the line, passing over only the old
  spot (a third spot is a seek of its own); before, a seek slower than 1.5 s sent the view back to the old
  line and forward again. On a jump only the old and new lines ease; the rest snap (every line is a blur
  layer). Xvfb renders ~10 fps, so smoothness itself was not measurable here.
- **Stage panel**: own width (`stagePanelWidthProvider`, prefs `desktop.stagePanelWidth`, standard 420,
  up to 60 % of the window, max 1100) with the resize handle; on shades of the stage's artwork colour
  (`stagePanelTheme` swaps the palette's surfaces).
- **Info tab** was centred: the panel's `AnimatedSwitcher` now stacks tabs with `StackFit.expand`.
- Local checks: PulseAudio with a null sink (`module-null-sink`) lets mpv play on this VM.
