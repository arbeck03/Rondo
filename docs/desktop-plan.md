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

## Redesign (2026-12-24)

Status: **approved 2026-12-24.** Phase 1 done 2026-12-24, waiting for review.

Branch `desktop/redesign`, cut from `desktop/app` (`a512255`). `main` is not merged in. Boards: `design/desktop-v2/`
(49 boards and `canvas.json`, artifact version `1798125593-3af2`). They replace `design/desktop/` as the reference; the
old folder stays for history. `StageWords` ("Not chosen") is ignored. Covers on the boards are not in the copies (they
live in the artifact), and names, numbers and `[bracketed]` text are samples.

This is a restyle. Providers, player, casting, downloads, routing and shortcut logic stay. Paths below are under
`lib/src/presentation/desktop/` unless they start with `lib/`.

### Decisions taken over from the brief

- Full-window player: `Stage.dc.html` only, no setting. Solid dark tone from the cover; right side is the existing
  Queue / Lyrics / About panel, still resizable.
- "Where you left off" returns to Home. This reverses the removal of Jump back in (2026-12-17).
- Favourites returns to the sidebar: Ctrl/⌘ 1–5 are Home, Library, Favourites, On this computer, Journal. This reverses
  the change of 2026-12-19. Liked songs stays the first card of Playlists.
- Browse → Library, Downloads → On this computer, Stats → Journal and Your year. Only labels and layout change: the
  routes `/browse`, `/downloads` and `/stats` keep their paths, so saved start pages and history keep working.
- The Drift ring is drawn in phase 2 as play/pause for the current song, or shuffle of the library when nothing plays.
  Chips, Tune and reasons stay hidden until 6a.
- 6a reuses the Drift engine of the Rondo v2 copy (`86b1bcb`); its sound server stays optional.
- No new network calls: no Lidarr history ("Arrived this month"), no `artwork.m8tec.top` ("Let covers move").
- Onest is the default font. `deskFontProvider` already falls back only when no font was chosen, so a chosen font stays.
- Below 1280 px the side panel floats. At 1120×700 the sidebar is a 72 px icon rail.

### Tokens

| Token | Now | New (measured on the boards) |
|---|---|---|
| Title bar / sidebar / rail | 44 / 248 / – | 60 / 232 / 72, one black surface, no dividers |
| Player bar | 84, radius 20 | 84, radius 28, 12 from the edges, content no longer runs under it |
| Side panel | 372 with margins | 372, radius 28, margin 12 right and below |
| Search field | 520 | 420×40, radius 20 (580 on Results) |
| Content padding | 28 / 32 / 112 | 14 top, 32 right, 48 bottom, 24 left (20 beside the rail), 44 px fade at the bottom |
| Page title | 32/800 | 36/600, −0.04em (album 44–46, artist 68) |
| Section title | 20/800 | 19–20/600 |
| Body / second line | 14 / 12 | 15/600 and 13 |
| Buttons | radius 10 | pills: 36, 40 and 44 high, 14–15/600 |
| Cards, dialogs, popovers | 16 / 22 / 14 | 28, with a 1 px line and one deep shadow |
| Rows / covers | 10 / 12, 6 | 16 / 16–20 large, 7–10 small |
| Switch | – | 44×26, 18 px thumb |

Colours, as a **desktop override of Black & Ice** (`deskPalette(AppPalette)`, installed by `desktop_app.dart`;
`app_palette.dart` and the phone are untouched):

| Role | Phone value | Desktop value |
|---|---|---|
| `surface` (bars, panels, menus, dialogs, cards) | `#101214` | `#14171A` |
| `raised` (fields, quiet buttons) | `#212529` | `#22272C` |
| `muted` (second lines) | `#9AA3AB` | `#A9B2BA` |
| line, off-switch and slider track | `#212529` / `#3A4047` | `#2B3136`, `#343B41` |
| `selection`, `accent`, `onAccent`, `error` | – | unchanged |

- The main button is `text` on `background` (white on black, dark on the light schemes), a new role in the tokens.
- All **15** schemes stay. The board draws nine; the six true-black ones (Amber, Lilac, Jade, Rose, Volt, Bone) are kept.
  A new test checks contrast of every new pair in all 15: 4.5:1 for text, 3:1 for focus ring, icons and switches.
  A scheme that fails gets a desktop value, not a change in the shared palette.
- Ink & Volt and Cloud & Grape have own colours for shuffle, favourite and downloaded. They keep them.
- `style_rules_test` (no hard-coded colours) stays as it is. The Drift ring's rainbow and the cover-maker swatches go
  into tokens or come from the shared cover palettes.

### Boards

| Board | Existing file | What changes | Phase |
|---|---|---|---|
| Tokens and components (all boards) | `design/*` | Values above. New: main pill, icon pill, chip row, hover play button on cards, mosaic cover, progress ring, bottom fade. Focus rings, labels and reduced motion stay in `DeskPressable` and `DeskMotion`. | 1 |
| TitleBars | `shell/title_bar.dart`, `window/desktop_window.dart` | 60 px. Logo moves in from the sidebar; on macOS the traffic lights take its place. Linux follows the desktop's button order (read from GTK's `decoration-layout`) or uses the system bar. Windows buttons fill the bar's height. | 1 |
| Main, sidebar and player bar | `shell/sidebar.dart`, `shell/player_bar.dart`, `shell/desktop_shell.dart`, `navigation/desk_routes.dart`, `navigation/shortcuts.dart` | Five sections, no sub-rows. Pins become clickable links with a "Pin something" button. Server button and settings icon at the foot. Bar: song, heart, transport, seek, tools in one row. | 1 |
| Narrow | `shell/desktop_shell.dart`, `shell/sidebar.dart` | Icon rail with tooltips and labels at small widths; floating panel stays as built. Volume slider gives way first. | 1 |
| Switcher | `shell/server_switcher.dart` | Opens upward from the foot. Library chips and the Offline switch move in. | 1 |
| Main, HomeFull | `pages/home_page.dart`, `pages/continue_card.dart` | Drift header (play/pause only until 6a), Where you left off from `jumpBackInProvider`, the "Continue from another device" card kept, six-column rows, four-column Recent releases, Arrange Home button. | 2 |
| Library, Artists, Playlists, Songs, Genres | `pages/browse/*` | Tabs become chips, sort and genre become quiet buttons, count line, letter ruler restyled. Playlists gets "Keep themselves up to date". Songs gets the floating selection bar. | 2 |
| Album | `pages/detail/album_page.dart`, `detail_hero.dart`, `detail_parts.dart`, `design/song_table.dart` | New header and song table, play button in accent only while this album plays, About and More from on the right. | 2 |
| Artist | `pages/detail/artist_page.dart` | 330 px banner fading to the page, two-column top part, Albums with missing ones, Appears on. | 2 |
| Playlist | `pages/detail/playlist_page.dart` | New header, search and order on one row, same table. | 2 |
| Smart | **new** `pages/playlist/rules_editor_dialog.dart` | Desktop editor on the phone's rules, evaluator and live preview (`lib/src/core/smart_playlists`). Reverses Q9. | 2 |
| CoverEdit | `pages/playlist/cover_editor_dialog.dart` | New dialog; all shapes, palettes, icon and size options stay. | 2 |
| Favourites | `pages/favourites_page.dart`, `pages/favourite_songs_page.dart` | Section page with Play and Shuffle; albums, songs beside artists, playlists kept. | 2 |
| PanelQueue, PanelLyrics, PanelFile | `shell/now_panel.dart`, `shell/now/*` | Chips and close button, new rows. Info becomes About, with a "You hear the original" line only when true. | 3 |
| Stage | `shell/stage_view.dart` | Rebuilt on the solid cover tone, 600 px cover, panel on the right, transport below. | 3 |
| PlayOn | `shell/play_on_popover.dart` | New popover, Group and Edit as pills. | 3 |
| Sleep | `shell/sleep_timer_popover.dart` | Slider and presets; "When this song ends" and "When the album ends". | 3 |
| AddTo | `pages/playlist/add_to_playlist_dialog.dart` | New dialog, "has 1 of these", skip switch, one button for several playlists. | 3 |
| Search | `pages/search/search_dropdown.dart` | Results while typing join filters and history. | 4 |
| Results | `pages/search/search_page.dart` | Type chips on top, best match card, filters on the right. | 4 |
| GetAlbum | `pages/catalog/catalog_album_page.dart`, `catalog_artist_page.dart`, `lidarr_dialog.dart` | New header and dialog on the existing Lidarr calls. | 4 |
| OnTheWay | **new** `pages/catalog/on_the_way_page.dart` | List from the Lidarr client's `queue()`, which already exists. | 4 |
| OnComputer | `pages/downloads/downloads_page.dart` | Two cards, chips, table with size and "kept by". | 4 |
| Offline | `pages/offline_banner.dart`, `pages/home_page.dart` | New banner with the number of waiting changes (`pendingChangesProvider`). | 4 |
| Settings, SetSound, SetQuality, SetLook, SetHome, SetConnections, SetDesktop, SetAbout | `pages/settings/*` | New shell with a search field and ten sections. See the mapping below. | 5 |
| SetPrivacy, SetHealth | **new** sections | Left out of the menu until they exist. | 6d |
| Connect, SignIn, PickLib | `pages/sign_in_page.dart`, `pages/library_page.dart`, `pages/welcome_layout.dart` | Address first, then login, then libraries. "Found on your network" shows only servers that answer the existing discovery; see below. | 5 |
| Mini | `shell/mini_player.dart`, `system/system_host.dart` | New compact and tall layouts, tray order. | 5 |
| States | `design/dialog.dart`, `design/notices.dart`, `design/content.dart` | Dialogs, toasts with Undo where an action can be undone, empty pages. The base styles come in phase 1. | 5 |
| DriftTune | **new** | Tune panel, chips, reasons. | 6a |
| Journal, Year | `pages/stats/stats_page.dart` | Day, Week, Month, Year. Countries and top songs lower on Your year. | 6b |
| Pack | **new** dialog | – | 6c |

Settings mapping: Servers → Servers. Player → Sound. Connection → Quality and storage. Interface → Look.
Home → Home. Integrations → Connections. Desktop → Desktop. Support and About → About.

### Working features that are not drawn

All are kept and restyled:

- **Player and panel:** Rate stars; history of played songs above the queue; Save queue as playlist; Shuffle queue;
  Move up / Move down for the keyboard; "Not in library" marks; bit depth, sample rate, last played; mini player and
  Play on from the full-window player; Repeat one; −5/+5 steps in the sleep timer; "Playing on …" in the bar.
- **Menus:** the phone's full item menu (instant mix, resume, pin, MusicBrainz and other links, add to Lidarr, preview,
  add to library, show full album, download missing songs to server, delete from server, delete playlist, edit cover).
- **Library:** Downloaded filter (drawn as "On this computer"), ascending and descending, Album artists / All artists,
  letter ruler, rows view, genre page with its genre mix, multi-select with Ctrl and Shift.
- **Home:** Recently played with mixes, On Repeat, refresh, update banner, "Continue on another device" offer.
- **Artist and album:** newest release, singles, EPs, live and compilations, Deezer-only releases, disc groups, Resume,
  download the rest, "You may also like", "Put back" for replaced songs.
- **Playlists:** drag to reorder, search inside, smart refresh row, Save as playlist, public switch.
- **Search:** recently opened, sound-alike mix, catalogue artists and albums, reset filters.
- **On this computer:** pause and cancel all, change folder, download the rest, followed playlists.
- **Settings:** streaming, cache and download quality; content update interval; offline switch visibility; pins and how
  long they last; hide ratings; match button colours; default library tab; letter index; own fanart.tv keys; all
  Lidarr options; Octo; queue sync; keep likes; clear caches; save the log; changelog; queue cache.
- **Stats:** all-time and other ranges, listens per day, countries, top songs, Play all, link to ListenBrainz.

### Fixes that must survive

From "Fixes from the user's test run" and the rounds after it. Their tests stay:

1. `DeskShortcuts` takes the focus back; keys work after any page change and inside the full-window player.
2. A click on the player bar outside its controls opens the full-window player.
3. ⌘/Ctrl L and J act on the full-window player's panel while it is open; Escape leaves it.
4. The search drop-down stays open on click (`TextFieldTapRegion`, `keepOpenWhile`).
5. Both panels are resizable, each with its own remembered width; double-click resets. Tabs are top-aligned.
6. Covers: `ServerCoverImage` with the Deezer fallback and the grey disc; empty playlists show no server logo.
7. Lyrics: tap does not flash the old line; one layout size per line; lines snap on a jump.
8. Song titles in the bar fade through without overlap; the player background keeps its last colour between songs.
9. Skips wait for a song still being found; media keys use the same path; downloads start without a silent server.
10. No dashed boxes; toasts have a `Material` parent; Linux runs without Impeller.

### Where data is missing

Rule: hidden, never invented. In phases 2 to 5:

- **Home:** the reasons under Made for you show only where the mix has one today.
- **Artist:** "Listening since 2021" needs play history that far back; shown only when it exists.
- **On the way:** time left, percent and state come from Lidarr's queue. "Arrived this month" needs Lidarr's history,
  a call Rondo does not make yet, on the user's own Lidarr address. Left out.
- **On this computer:** "Kept by" is You or Recent listening; free disk space needs a small platform call. "Rules" needs
  "Save new matches", which smart playlists don't have; both the tab and that switch stay out until then.
- **Search:** lyrics hits and plain-word search are phase 6d; the field's hint says "Songs, albums, artists" until then.
- **Server rows:** "answers in 8 ms" is measured on calls Rondo already makes, not with extra pings.
- **Between songs:** no Crossfade row until 6e is settled.
- **First run:** the existing discovery listens for servers that announce themselves, which Navidrome doesn't do.
  The "Found on your network" card shows only when one answers; scanning the network for Navidrome is not planned.
- **Let covers move** (SetLook): the desktop doesn't show animated covers today, and turning them on would make it call
  `artwork.m8tec.top`, a new address for this app. Left out.

Phase 6, first look. Each item gets its own report before work starts:

| Item | Exists | Missing |
|---|---|---|
| 6a Drift | Recommender with taste, similarity and session feedback; infinite playback; Octo songs. | A reason per song (the scores are not kept), a session of its own, Calm and Loud (only ReplayGain and genre to go on). |
| 6b Journal, Year | `SongPlays`: song, time, source. Song snapshots with album and length. ListenBrainz listens and stats. | How long a song really played, which speaker or phone, plays from before the table existed. Years before that need ListenBrainz. |
| 6c Pack | Download service, resume points, play counts, sizes. | Trip records, "remove when I'm home", free disk space, picking to a time budget. |
| 6d Privacy | About 12 known services, most behind a setting already. | A log of last contact per address, off switches for MusicBrainz and update hosts. |
| 6d Check-up | Song metadata from the server for most checks. | A scan of the library; some gaps can't be told apart from bonus tracks. |
| 6d Rows, size, words, lyrics search | Row height is one token. Lyrics are stored for downloads only. | Scaling, a parser, and lyrics of everything else: Subsonic has no lyrics search, so only saved lyrics can be searched. |
| 6e Crossfade | mpv with prefetch and gapless on one playlist. | One mpv instance can't overlap two playlist entries, so it likely needs a second player. Expected outcome: left out. |

### Checks per phase

Baseline on `a512255`: `flutter analyze` 720 issues (43 warnings, 677 info); neither may grow. Tests: 2867 pass, 25 skipped,
1 fails (`mobile_artist_page_test`, the phone artist page golden).
Every phase: analyzer, all tests, debug APK, screenshots at 1440×900 and 1120×700 beside the rendered boards, one
commit, then stop. Nothing is pushed or tagged without asking.

- The uncommitted change in `lib/src/data/storages/linux_keyring_storage.dart` (no keyring on this VM) was there before.
  It is only for screenshot runs and is never committed.
- macOS and Windows title bars can only be checked by CI builds and by the user.

### Phase 1, done 2026-12-24

Built: `deskPalette` and `deskThemeProvider` (the phone's palette is untouched), Onest as default, the type scale, icons
from the boards, pills, chips, switches, sliders, menus, dialogs, toasts, focus ring, 60 px title bar, sidebar with five
sections, icon rail below 1200 px, clickable pins, server switcher, search field, player bar, bottom fade.

Choices the boards don't settle:

- **Library tabs** came forward from phase 2: without the sidebar's sub-rows the views would be out of reach.
- **Pin something** opens a dialog (`shell/pins.dart`): recently opened items and playlists, or a search of the library.
  Right-click on a pin takes it off. A pinned song opens its album.
- **Rail:** the server button stays, as an icon above Settings; the board leaves it out.
- **Volume at small widths:** the board shows only Mute. The slider unfolds under the pointer, the keyboard focus or a
  drag, and takes its room from the seek bar.
- **Codec badge** stays in the bar in wide windows; the board leaves it out.
- **Switcher:** Manage servers is kept as a last row. Other servers' libraries are no longer listed there: a click on the
  server switches to it, then its libraries show.
- **Liked songs** lights Favourites in the sidebar, as its path is `/favourites/songs`.
- **Linux button order** comes from GNOME's setting, or from GTK's `settings.ini` elsewhere, read once at start.

Differences that remain:

- The search hint leaves out "words in lyrics" until 6d. Servers don't show an answer time.
- Pages inside the frame still have their old layout (phases 2 to 5), so some labels there are upper case.
- Windows: hovering Maximise does not open the Snap menu. Rondo has no hit-test code for it, and the plan was wrong to
  say so; it needs native code that can't be built or tested here. macOS: the traffic lights sit where the system puts
  them, which is higher than the middle of the 60 px bar. Neither title bar has been seen on a real machine yet.

Checks: analyzer 719 notes, 43 of them warnings (baseline 720 and 43). All tests pass except the date-dependent phone golden
`artist_mobile_390.png`, which failed before too. Linux and Android debug builds work. Split test runs by file, not with
`--total-shards`: that splits inside files, and two phone goldens then miss the fonts an earlier test loads.

### Phase 2, done 2026-12-24

Built: Home (Drift ring, "Where you left off", rows, On Repeat), Library with six views and its filter, sort and size
controls, album, artist and playlist pages on one header, the rules editor, the cover maker, Favourites and Liked songs.

Choices the boards don't settle:

- **The Drift ring** plays or pauses the current song, or shuffles the library when nothing is loaded. Tune, the chips and
  the reasons wait for 6a.
- **Resume** on an album stays as a pill; no board draws it.
- **Rules:** creating a rules playlist opens the editor at once. "Save new matches" from the board is left out: rules
  playlists already change with the library.
- **Delete** asks in a desktop dialog. The shared menu got optional hooks for this; the phone passes none.

Differences that remain:

- A view shows its count only when the server gives a total. Genre tiles hide counts that only cover one page.
- Favourites shows the album where the board shows "Loved": servers don't send that date.
- "Plays" is blank for songs that were never played.

Checks (run together with phase 3): analyzer 671 notes and 43 warnings, none new; every test passes except the picture
test `artist_mobile_390.png`, which failed before the redesign because it depends on today's date.

### Phase 3, done 2026-12-24

Built: side panel (Queue, Lyrics, About), full-window player, Play on, Sleep, Add to playlists, menu wording ("Save on
this computer", "Pin").

Choices the boards don't settle:

- **Full window ground:** `StageTones` takes the cover's hue and darkens it until the soft text has a contrast of 6.5:1.
  `stage_tones_test.dart` checks eight covers, white and yellow among them, in all fifteen schemes. With "tint from the
  cover" off, the ground is plain dark grey.
- **Full window without a side:** clicking the lit Queue or Lyrics button hides the right side; the song then stands under
  the cover. Mini player sits beside the way out. Add to playlist stays beside the heart.
- **Queue:** songs already played stay above, dimmed. Save as playlist and Shuffle stay in a bar at the bottom. The grip and
  the menu take the place of the time while a row is hovered or focused.
- **Sleep:** one slider replaces the plus and minus buttons, and works with the arrow keys. "When the album ends" shows
  only when more songs of that album follow.
- **Play on:** Edit shows a group's members, their volumes and the way to take one out.
- **Add to playlists:** "Skip songs already there" is on, as drawn, and is remembered. It reads the playlist first; a
  playlist that can't be read takes every song. Only the desktop does this.

Differences that remain:

- "Fades out over the last minute" is left out: Rondo's timer pauses at once, on the phone too.
- About hides rows the server gives no data for, and has "Last played" as an extra row.
- Lyrics keep the chosen alignment, so they can be centred where the board shows them on the left.

Checks: as phase 2; Linux and Android debug builds work.

### Phase 4, done 2026-12-24

Built: the live search panel, results, the catalogue pages and Get an album, On the way, On this computer, offline.

Choices the boards don't settle:

- **Search panel:** while typing it asks the user's own server only, after a pause of 220 ms; the catalogue waits for
  the results page. With an empty field it shows what was opened before. A right click on an earlier search edits or
  removes it. The field is as wide as the panel while it is in use.
- **Results:** the likeliest result of the kind that ranks first is the large card. The sound mix card, the note about
  hidden results, playlists and artists keep their place, though no board draws them.
- **Get an album:** the quality picked there is the one in Settings, so it holds next time. The dialog keeps the step
  that explains following an artist, and the states for albums Lidarr already has.
- **On the way** opens from On this computer and from the notice after sending an album. Rows update every 15 seconds
  while they show. The only calls are to the user's own Lidarr: its queue, album details and covers.
- **On this computer:** an album is kept by "You" when it was saved itself, or by "A playlist". The songs being saved, each
  with its progress, open under the card. Artist pages of the catalogue follow the other headers.
- **Offline** shows the same page whether offline mode is on or the server is away; only the first has Go online.

Differences that remain:

- "In the lyrics", "Lyrics" and the plain-words hint come with 6d, Pack for a trip with 6c.
- "Of 12 GB", "Recent listening", "Last played", the download speed and Rules on On this computer need data Rondo doesn't
  keep, so the bar divides what is saved, not the disk.
- "Remember it" on Get an album is left out: there is no list of remembered albums.
- "Arrived this month" on On the way is left out (see above). The page was tested with made-up queue entries only; the test
  server has no Lidarr.

Checks: analyzer 704 notes / 42 warnings / 0 errors; 2,906 tests pass, only
the date-dependent golden `artist_mobile_390.png` fails, as before the
redesign; Linux and Android debug builds OK. *On the way* and the Lidarr
dialog are covered by tests but not seen live: the test server has no Lidarr.

### Phase 5, done 2026-12-24

- **Settings** has the pages of the boards: Servers, Sound, Quality and
  storage, Look, Home, Connections, Desktop, About (Privacy and Library
  check-up come with 6d), and a search field over all of them
  (`settings_index.dart`: add new settings there). Rows no longer have lines
  between them.
- **First start** is two steps (`sign_in_page.dart`): the address, then name
  and password. Servers found on the network are offered as a card instead of
  being typed into the field. An address nothing answers at brings the first
  step back; certificates, the last server and forgetting a login work as
  before. *Which music?* shows the newest covers of each library.
- **Mini player** as drawn, compact and tall. The tray menu starts with Show
  Rondo, Mini player, Play on, Sleep and Offline; playback follows.
- **Dialogs, notices, empty pages**: the calm button says what happens (*Keep
  it*, *Stay*), empty pages are a left-aligned card, some with a next step.

Not on the boards, kept: removing the second address, logging out of single
servers and of all, match button colours, hide ratings, letter index, default
library view, offline switch, all sync settings, how far ahead songs are
fetched, image and queue cache, pins, every Lidarr option (under Manage), own
fanart.tv keys, saving a copy of the log.

On the boards, left out because there is nothing behind it:

- *At home* / *Away from home* quality: a computer can't tell a metered
  network, so there is one streaming quality, as before.
- *Never use more than* for saved music and the free space of the disk: no
  limit exists, and Flutter can't read free space without a new plugin.
- *Change shortcuts*: shortcuts are fixed.
- *Let covers move*: would need a new network address.
- *See how to start one* on the first start: a new address.
- Several libraries at once and the number of albums in *Which music?*: the
  app opens one library, and Subsonic doesn't tell the number.
- *Why* on a skipped song: the player has no such notice.
- Drawn menus in the tray and in system notifications: both belong to the
  system.

Checks: analyzer 745 notes / 42 warnings / 0 errors, 2911 tests passed; the
one failure is the phone's artist page screenshot (`artist_mobile_390.png`),
which depends on the date and fails without these changes too. Android debug
APK and Linux build fine.

### Phase 6a, Drift, done 2026-12-24

Data that exists: the library index, own plays and skips, the listening graph
and taste profile, similar artists (ListenBrainz, already asked before).
Missing:

- The *sound* of songs, needed for Calm and Loud. Drift reads it from
  `/rondo-sound/v1/` on the user's own music server when that is there (same
  address, no new one). Without it Calm, Loud and the loudness slider are
  hidden.
- *Bring songs in from outside* (songs you don't own): the engine only mixes
  the library. Left out.
- *Remember this for today*: tuning always goes back the next morning at 5,
  so the dialog says so instead of having a switch.

The engine is the one of the Rondo v2 copy (`core/drift`, `data/sound`,
`drift_provider`, `sound_provider`), so both apps drift alike. New here:
`pages/home/home_top.dart` (ring, reason, chips), `tune_drift_dialog.dart`,
`drift_text.dart`, *Drift from this song / artist* in the menus. Shared code
that changed: queues know the kind `rondo:drift`, Infinite Play keeps count
when others queue songs, skips are kept for Drift. The phone app has no way to
start Drift and looks and works as before.

Checks: analyzer 662 notes / 42 warnings / 0 errors; 2975 tests, failing only
the date-dependent phone screenshot and two shell tests where Drift's chips
ran out of room beside *Where you left off* (fixed with 6b). Android debug
APK and Linux build fine.

### Phase 6b, Journal and Your year, done 2026-12-24

Data that exists: every song played on this computer with its time (the local
`SongPlays` table), and all listens of the ListenBrainz account when one is
connected (downloaded once per run, as for the listening time before).
Missing:

- On which speaker or device something played: *Kitchen speaker* and *On your
  phone* aren't stored. What only ListenBrainz knows says *From ListenBrainz*.
- Plays from before the app kept its own history: without ListenBrainz the
  year says *Counted since …*.
- Colours of albums that aren't in the library: they are grey.

A listen both sides know counts once (`mergePlayed`, within five minutes).
*Week* and *Month* aren't drawn; they use the year's ring with a part per day
and the lists of the year. *Share as a picture* saves a PNG: the desktop has
no share sheet.

The old Stats page is now the part *From ListenBrainz* below the year
(`pages/stats/listenbrainz_section.dart`), with everything it had: the four
periods, totals, activity, when you listen, top artists, albums and songs,
countries, the link to the site. Top songs are also in the year itself, from
both sources. Hidden without an account, apart from the way to connect one.

Shared code: `core/history` and `listening_history_provider` (from the v2
copy, extended), `albumName` of a listen, `coverColorProvider`.

Checks: analyzer 666 notes / 42 warnings / 0 errors; 2986 tests, failing only
the date-dependent phone screenshot and, once, a resume point test that
depends on timing under load (five green runs alone). Android debug APK and
Linux build fine.

### Phase 6c, Pack for a trip, done 2026-12-24

Data that exists: resume points (albums in the middle), the listening history
(what is due back, by the rules of the v2 copy, `core/history/comes_back`),
play counts (never played), the download service, bit rates. New, without a
plugin or network address: free disk space from the system's own `df`, on
Windows PowerShell; when neither answers the line leaves it out. Missing:
exact file sizes, so the size is worked out from length and bit rate.

- `trip_provider.dart`: saves one album after the other, goes on after a
  restart, remembers which songs it brought and deletes only those. Something
  already here, or saved by hand meanwhile, stays.
- *Home* is the server at its own address again after being away as long as
  such a trip takes (a flight: 9 hours). A computer that is switched off during
  the trip can't notice being away: the card on *On this computer* ends the
  trip by hand, *Keep it all* or *Remove it all*.
- 500 MB of the disk always stay free.
- Windows and macOS free space are written from the systems' documentation
  and could not be tried here.

Checks: analyzer 678 notes / 43 warnings / 0 errors; 3013 tests, failing only
the date-dependent phone screenshot. Linux build fine; the Android build was
cut short by a cleanup of mine and is repeated with 6d.

### Phase 6d, Privacy, check-up, rows, size, search, done 2026-12-24

**Privacy.** Data that exists: every request passes one place
(`TrustedCertificateHttpOverrides`), so the time per address is real and a
switch refuses the request there. Missing: times before this version, so an
address says *Never* until its next use.

- Lyrics, catalogue, fanart, Octo and the update check use the setting they
  already have; ListenBrainz, Last.fm, Lidarr, MusicBrainz and Cover Art
  Archive get a new one. Nothing is kept to be sent later while a play counter
  is off.
- Accounts that aren't connected are not listed. More rows than drawn:
  `dzcdn.net` and `coverartarchive.org`, which the app also uses.
- *Keep a journal* off stops the local play and skip list. *Forget* deletes
  plays, skips and resume points of this server from this computer.

**Library check-up.** Data that exists: bit rate, format, numbers, year and
genre of every song. A missing cover is only known by asking the server for
each picture once; that runs while the count grows (about half a second per
album) and is remembered. *Pick one from MusicBrainz* keeps the cover on this
computer only.

**Rows and size.** Rows go from 50 to 38 px, in an album from 48 to 36, with
title and artist on one line. *Size of everything* is 80 to 150%, also with
Ctrl +, Ctrl − and Ctrl 0; it never leaves a page less room than the smallest
window has, and the setting says so when it is held back. The mini player
keeps its size.

**Search.** Plain words ("jazz from the 70s I never played") are read on this
computer as playlist rules; every word must be understood, otherwise it stays
a normal search. No board shows it: it uses the results page with chips that
can be taken off. Lyrics: the server can't be searched for them, so only songs
saved on this computer are; a hit plays from its line. Left out: *loud* and
*quiet*, for which the rules have no field here.

### Phase 6e, Crossfade: checked, left out, 2026-12-24

What exists: `packages/just_audio_media_kit` drives **one** mpv player with
**one** playlist (`mediakit_player.dart`), and the app itself has one
`AudioPlayer`. mpv joins the playlist's songs without a gap
(`prefetch-playlist`) in one audio output, so one song has ended before the
next one is heard. mpv has no crossfade option; its filter that mixes two
files (`acrossfade`) needs both opened as one entry, which breaks the
playlist, seeking and the prefetch behind gapless.

What is missing: a second player that starts the next song early, both
volumes moved against each other, and everything that reads "the" player
taught about two of them: queue, seek, repeat, sleep timer, casting, system
controls, scrobbling, next songs kept ready. That risks gapless, the one thing
it may not break. So Settings › Sound has no *Crossfade*, and *Between songs*
stays as it is.

Found while taking the last screenshots: the logo that phase 5 added to the
sign-in title bar also showed in the full-window player, under *Close* and
*Mini player*. Fixed, with a test.

Checks for 6d: analyzer 698 notes / 44 warnings / 0 errors; 3047 tests,
failing only the date-dependent phone screenshot. Android debug APK and Linux
build fine. Two of the warnings were new and are fixed.

### Whole app walked through again, 2026-12-25

Every page, menu, dialog and shortcut was used in the running Linux app with a
real library (about 18,000 songs). Found and fixed:

**Did not work**
- Plays were never recorded on the desktop, so the Journal, *On Repeat*, the
  taste behind Drift, ListenBrainz and Last.fm got nothing.
- A server that went away was not noticed: pages showed errors and the sidebar
  still said connected. The phone asks when its network changes or it returns
  to the front; a computer does neither. Now an unanswered request is the sign
  to ask, and an absent server is asked every 20 s (`system/server_watch.dart`).
  *Offline mode* asks nothing.
- A saved song's menu offered *Save on this computer*, which deleted it.
- *Offline mode* still listed and searched the whole library.
- Without NetworkManager, errors nobody caught; closing a page during a slow
  action (undo, like, order, move folder) broke that action.
- Sign-in took addresses that can't be one.
- A space typed quickly after Ctrl+K paused the music.

**Felt unfinished**
- The shared connection forms looked like the phone's; *Licences* covered the
  window without a way back by Escape; *Queue cache* was the phone's page.
- The keyboard's place got lost on opening a page; a mouse click left a ring.
- Undo after removing a song from a playlist; Songs and Playlists start A to Z
  with a letter ruler; menus open with the letter typed; the selection's menu
  acts on the whole selection; Escape clears it.
- *Your year* as a picture had its buttons on it.
- Black & Bone: on and off looked alike, so what is on has a dot.
- Navidrome's own logo no longer stands in for a cover.
- Pins: a cover the server doesn't have is filled in as everywhere else, and the
  dialog names an album's artist.
- *Same album twice* no longer counts a single named like its album.
- 105 texts of the old desktop pages removed.

**Seen and left**, because the code is shared with the phone: a playlist
download cut off by closing the app doesn't go on after a restart; the top
search result doesn't weigh punctuation; the phone's Last.fm form still says
JellyBox.
