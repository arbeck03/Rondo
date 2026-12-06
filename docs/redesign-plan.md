# Rondo mobile redesign: plan

Status: **approved 2026-12-06**, with these answers to §10:

| Q | Decision |
|---|---|
| 1 Blur | First "blur is ok"; then (later the same day) **"remove all the blur, except in lyrics"**. Done: blur remains only in the lyrics overlay (backdrop and the blur of other lines). A test enforces it. |
| 2 Lyrics blur setting | Superseded by the blur answer: lyrics keep their blur, so the "Blur of other lines" setting stays as is. |
| 3 Removed features | Stay removed; their screens are skipped. |
| 4–8 (as one answer) | Changelog, update notice, genre mixes, catalogue and Lidarr **stay hidden**. |
| 10 Old theme names | **Map to the nearest palette** (§3.2). |
| 11 Version | **No reset**; stays 2.13.3. |
| Not answered: error colours, font picker, Play on label | Proposed defaults: derived error colours, Manrope/Inter/Onest, "This phone's output". |

## 0. Design source

- **Artifact:** "Rondo — mobile design", `https://claude.ai/artifact/XTxuEnNXfNkNEsifGFiFwP`
  (slug `f6b5f2a4-3b36-43f9-ade4-0a39af984bf2`).
- **Version read: `1796527951-6b13`** (2026-12-06). I'll check it again at the start of every phase and
  report changes.
- **Pages:** only page `ice` ("Black & Ice"): 115 screens in 10 groups, plus the brand board
  `ice-brand` (group "0 · Brand"). The pages "Palettes", "Names & logos" and "More names" aren't used.
- **Saved to the repo:**
  - `design/screens/ice-*.dc.html` (115 files)
  - `design/brand/ice-brand.dc.html`
  - `design/canvas.json`
  - `design/INDEX.md`, which maps board titles to files and groups.
- **Changes since the copy of 2026-12-05,** which the theme work below was built from: 14 screens
  changed, in wording and brand only:
  - "the app" became "Rondo";
  - the placeholder logo became the Rondo mark;
  - the device-name example now reads "Rondo on …".

  No layout or token changed.

## 1. Baseline

Toolchain: Flutter 3.47.9 / Dart 3.13 at `/opt/flutter-3.47.9`, Android SDK 36 (build-tools 35.0.0). The
release APK builds (arm64, signed).

| Point | `flutter analyze` | `flutter test` |
|---|---|---|
| Upstream `b03877e` | 560 issues (2 errors in `mediakeys_proxy/example`, outside the app) | 2354 passed, 17 skipped |
| End of fork Phase 1 (`9fda6a5`) | 537 issues, 0 errors | all passed |
| **Now (`0dcf8d0`), the baseline for this redesign** | **536 issues, 0 errors** | **2273 passed, 19 skipped, 0 failed** |

The test count fell because Phase 1 removed desktop, TV and iOS code together with their tests. The 19
skipped tests are opt-in live tests (real server, Discord). From here, analyze must stay at or below 536
with no new errors or warnings, and every test must pass.

## 2. Where this starts from

The repo is the Rondo fork on branch `worktree-fork-plan`. Before this brief I did fork Phase 1 and
Phase 3 of `docs/fork-plan.md`, with your approval at the time:

- **Fork Phase 1:** Android phone only (desktop, TV, web, iOS, CarPlay and Android Auto removed). Removed
  outbound services: Sentry, Plausible, Updatify, the release check, in-app review, Link/Cloud UI, the
  device-list upload and the Support page. Rondo identity `org.arbeck03.rondo` and the launcher icon.
- **Fork Phase 3, built from this same artifact** (commits `fca8c4f`, `d2ecbef`):
  - the nine palettes as `ColorTheme` + `AppPalette`;
  - Manrope bundled with its OFL licence;
  - shared components in `lib/src/presentation/design/`, with widget tests, guideline checks and goldens.

Your phases 1 and 2 are therefore largely done. Section 3 lists what still differs from this brief.

**Where this brief disagrees with earlier decisions** (please confirm, see Q1–Q3):

- **Blur.** On 2026-12-05 you allowed blur. This brief forbids it. I'll follow the brief: remove blur from
  the 9 widgets that use it (§7) and drop or replace the "Blur of other lines" lyrics setting (Q2).
- **Removed features.** This brief says not to remove features. The ones removed in fork Phase 1 were
  removed on your instruction then. I won't touch anything further without asking.
- **Jellyfin and Emby** are still in the code. Removing them was fork Phase 2; per this brief it is a
  separate task, and I won't do it as part of the redesign.

## 3. Theme plan

### 3.1 Tokens: changes still needed in `AppPalette`

The table in your brief differs from what I built from the palette boards:

| Palette | On-accent now → brief | Divider (new token) | Extra |
|---|---|---|---|
| A Graphite & Amber | `#1F1608` → **`#1A1206`** | = raised | |
| B Paper & Cobalt | `#FFFFFF` (same) | **`#E2E0D9`** | |
| C Deep Sea & Coral | `#21110E` → **`#240C07`** | = raised | |
| D Ink & Lilac | `#181621` → **`#17112F`** | = raised | |
| E Black & Ice | same | = raised | |
| F Mist & Plum | same | **`#DCDBE2`** | |
| G Olive & Chartreuse | `#1C1E0C` → **`#1B1D05`** | = raised | |
| H Ink & Volt | `#1A2100` → **`#03080A`** | = raised | shuffle fill `#8E1AFE` + icon `#FBFBFD` (icon is new) |
| I Cloud & Grape | same | **`#E3E5EA`** | shuffle fill **`#C8FF00`** + icon `#03080A`. I'd used the accent for shuffle here, because volt as *text* on white is 1.1:1; as a *fill* with a dark icon it's fine, so I'll follow the brief. |

- **Plan:**
  - Add `divider`, plus `shuffleFill`/`onShuffle`.
  - Take on-accent from the table.
  - `palettes.json` and its test will check the brief's table instead of the boards.
- **Error colour:** the brief gives it only for Black & Ice. The others keep my derived values: `#FF8A80`
  on dark palettes, `#B3261E` on light ones (≥ 4.5:1, tested). See Q4.

### 3.2 Existing themes → nine palettes, and saved choices

`ColorTheme` already *is* the nine palettes (A–I, setting key `color_theme`, default `blackIce`).
Today, any stored name that isn't one of the nine falls back to Black & Ice. I propose mapping the eleven
upstream names to their nearest palette instead:

| Old | → | Old | → |
|---|---|---|---|
| original, inkAndIce | Black & Ice | leica, classicBlue | Paper & Cobalt |
| oxblood, copperNoir | Deep Sea & Coral | hermes, plumVelvet | Mist & Plum / Ink & Lilac |
| midnightBrass, champagne | Graphite & Amber | racingGreen | Olive & Chartreuse |

In practice only test installs of this fork have an old value stored, because the new application id
can't upgrade over upstream. Yesterday's APK stored `oxblood`, for example. This is a tiny change.

### 3.3 Fonts

- **Manrope 400–800 is the bundled default**, OFL in `assets/fonts/Manrope/OFL.txt`; there is no runtime
  download.
- **I propose keeping the picker** with Manrope, Inter and Onest. All three are OFL, and their licence
  files are bundled (Inter's was added in `fca8c4f`, Onest already had one). Gilroy, a commercial font,
  plus Montserrat and Archivo are already removed.
- **The playlist cover editor** offers the same three fonts.
- **Onest has no 800 weight;** Flutter falls back to 700. See Q5.

### 3.4 Flat surfaces, no Material or Android defaults that clash

- `surfaceTint` is transparent and elevation is 0 on app bars, sheets, dialogs and menus. Shadows are
  removed from shared widgets.
- The overscroll stretch stays (Android 12+ default, no colour). The glow on older Android takes the
  accent via `ColorScheme`.
- The splash and ink ripple use `InkSparkle`/`InkRipple` in muted at low alpha, per palette.
- No `BackdropFilter`/`ImageFilter.blur` anywhere (§7 lists the 9 files). A lint test in `test/` will fail
  if one comes back.

### 3.5 Material in place of Cupertino; back and insets

- **17 routes use `CupertinoPage`** (`screen_factory.dart`), which brings iOS swipe transitions and no
  predictive back. They become `MaterialPage` with `PredictiveBackPageTransitionsBuilder`.
- **The other Cupertino widgets get Material replacements:**
  - `CupertinoNavigationBar` ×2, `CupertinoNavigationBarBackButton` ×2, `CupertinoTabBar` ×1 and
    `CupertinoDialogAction` ×2 (`adaptive_dialog_action.dart`).
  - The 8 `CupertinoIcons` uses get Material/Phosphor icons.
  - `cupertinoOverrideTheme` stays only until the last Cupertino widget is gone.
- **Manifest:** add `android:enableOnBackInvokedCallback="true"`. Sheets and dialogs pop through
  `Navigator`, so system back and predictive back close them.
- **Edge to edge:** draw edge to edge on every Android version (`SystemUiMode.edgeToEdge`, transparent bars,
  icon brightness from the palette). Pad with `MediaQuery` insets and `SafeArea`, never fixed 44/16 px.
  The landscape player keeps its immersive mode and handles display cutouts.

### 3.6 Brand (checked against `ice-brand`)

- **Already matching:** the mark's geometry is identical in the launcher foreground, the monochrome
  layer, `assets/images/rondo_logo.svg`, the widget logo and the notification icon.
- **To change** (your phase 8, or earlier if you prefer):
  - **Launcher:** the mark in `#03202E` on `#7FD6FF`, about 62% of the tile, inside the adaptive safe
    zone. Today it's `#F3F6F8` on black (logo "10c"); the monochrome layer stays.
  - **Splash:** black, with the mark in the accent (`ice-S-Splash`).
  - **In-app mark** (sign-in, About): a `RondoMark` widget painted in the current accent, replacing the
    fixed white SVG.
  - **Wordmark:** "Rondo", Manrope Bold, −0.01em.
- **About keeps** "A fork of JellyBox Player · AGPL-3.0" and the source link. All licence and copyright
  notices stay.

## 4. Components

**Already built** (`lib/src/presentation/design/`, with widget tests):

- `ScreenTitle`, `SectionHeader`, `GroupLabel`
- `ListRow` + `MoreButton`, `SettingsTile`, `SettingsSwitch` / `RondoSwitch`
- `CoverArt`, `CoverTile`, `RondoChip`, `SegmentedTabs`
- `ActionSheet`, `PickerSheet`, `SheetTitle`, `ConfirmDialog`
- `PrimaryButton`, `SecondaryButton`, `RondoTextField`
- `StateMessage` (empty/offline/error), `NoticeBanner`, `ProgressLine`
- `LetterRuler` restyled as the A–Z index.

Their goldens cover Black & Ice and Paper & Cobalt at 360 px, text scale 1.0 and 1.3, and every palette
is checked against the Android tap-target, label and contrast guidelines.

**Still to add:**

| Component | For |
|---|---|
| `RondoTabBar`: 4 tabs, 3 px accent bar on the active one, 56 px, bottom inset | shell |
| `MiniPlayer`: 2 px `ProgressLine`, cover, two lines, Play on / pause / next | shell |
| `SearchField` (raised, 46 px, clear button) | search, in-playlist search, pickers |
| `Badge` (count on Pinned), `StatusDot`, small icon badges (downloaded, explicit) | home, rows |
| `RondoSlider` (seek and volume, accent on raised) | player, speaker group |
| `SegmentedControl` (2–3 equal parts) | where the design uses one (sleep timer, lyrics) |
| `Toast` (`SnackBar` theme, already themed) | "refreshed", errors |
| `RondoMark`, `Wordmark` | brand |
| `LoadingState`: skeleton rows and tiles, no shimmer | every list |
| Debug **component gallery**: route `settings/gallery`, debug builds only, next to the palette page | review |

Goldens will add the **390 px** width. New screens get goldens at 360 and 390 px, which I'll compare with
the mockups and report the differences.

## 5. Screen map

**Reuse** = existing widget, restyled, same logic. **Rewrite** = layout rebuilt from the components over the
same providers. **New** = no widget yet. **Skip** = not built (reason given). All need loading, empty, error
and offline states, even where the design shows only some.

### 0 · Brand
| Screen | Status | Where |
|---|---|---|
| Brand board | Rewrite | launcher icons, splash, notification icon, `RondoMark` (§3.6) |

### 1 · Start and sign-in
| Screen | File | Status | Where |
|---|---|---|---|
| Splash | S-Splash | Rewrite | `InitialPage` + Android splash |
| Sign in / server found / error | S-SignIn, S-Filled, S-Error | Rewrite | `/login`, `/add-server` `LoginPage` (Subsonic form; Jellyfin choices stay until that task) |
| Untrusted certificate | S-Certificate | Reuse | `CertificateTrustDialog` |
| Select library / offline | S-Library, S-LibraryOffline | Rewrite | `/library` `LibraryPage` (Subsonic music folders) |

### 2 · Home
| Screen | File | Status | Where |
|---|---|---|---|
| Home · full scroll | H-Full | Rewrite | `/home` `HomePage` |
| Library and server switcher | H-Switcher | Rewrite | `LibrarySelectorButton` → `ActionSheet` |
| Pinned / empty | H-Pins, H-PinsEmpty | Rewrite | `PinnedItemsButton` sheet |
| Server unreachable / manual offline | H-Offline, H-ManualOffline | Reuse | offline banners → `NoticeBanner` |
| Notices and messages | H-Notices | Reuse, partly | "Playing on…", section error + Retry, refreshed toast. **Skip "new version available"** (no update check, Q6) |
| Changelog | H-Changelog | **Skip?** | no changelog source since Updatify went (Q6) |
| Made for you · genre mix | H-Mix | Rewrite | `generated-playlist` `GeneratedPlaylistPage`; the section shows only when mixes exist (the stub generator returns none, Q7) |
| Instant mix / On Repeat | H-InstantMix, H-OnRepeat | Rewrite | `instant-mix`, `on-repeat` |
| Favourites / songs / empty | H-Favourites, H-FavSongs, H-FavEmpty | Rewrite | `favourites`, `favourite-songs` |

### 3 · Browse and search
| Screen | File | Status | Where |
|---|---|---|---|
| Albums cards + A–Z / rows | B-Albums, B-AlbumRows | Rewrite | `/browse` `BrowsePage`, `LetterRuler` |
| Sort albums | B-Sort | Reuse | `SortMenuButton` → `PickerSheet` |
| Artists / Genres / Genre albums | B-Artists, B-Genres, B-Genre | Rewrite | `BrowsePage`, `genre` `GenreAlbumsPage` |
| Playlists / New menu / Delete | B-Playlists, B-NewMenu, B-DeletePlaylist | Rewrite | playlists tab, `ActionSheet`, `ConfirmDialog` |
| Songs | B-Songs | Rewrite | songs tab |
| Search typing / all / category / none | B-SearchField, B-Results, B-Category, B-NoResults | Rewrite | `search-results` `SearchResultsPage` |
| Browse · offline | B-Offline | Rewrite | `StateMessage` |

### 4 · Album and artist
| Screen | File | Status | Where |
|---|---|---|---|
| Album · full scroll / offline | A-Album, A-AlbumOffline | Rewrite | `album` `AlbumPage` |
| Album menu / Song menu | A-AlbumMenu, A-SongMenu | Rewrite | `ContextMenu` → `ActionSheet` |
| Add to playlist / New playlist | A-AddToPlaylist, A-NewPlaylist | Reuse | `PlaylistPickerSheet`, `CreatePlaylistForm` |
| Artist · full scroll | A-Artist | Rewrite | `artist` `ArtistPage`; "Not in your library" and similar artists stay hidden (catalogue is inert, §6) |
| Artist / Genre menu | A-ArtistMenu, A-GenreMenu | Rewrite | `ActionSheet` |

### 5 · Not in your library and Lidarr
| Screens | Status | Why |
|---|---|---|
| C-Artist, C-Album, C-Status, C-Add, C-Confirm, C-Looking, C-SearchAgain (7) | **Done 2026-12-06** | Brought back by `docs/catalog-lidarr-plan.md` (Deezer source, real Lidarr client). Phone layouts of C-Album and C-Artist rebuilt to the design; goldens in `catalog_pages_test`. |
| C-NotConnected | **Replaced** | User decision 2026-12-06: users without their own Lidarr can't add, so there's no Add button and no "connect first" sheet; a one-line hint shows instead. |

### 6 · Playlists and smart playlists
| Screen | File | Status | Where |
|---|---|---|---|
| Playlist / sort / song menu / search | P-Playlist, P-Sort, P-SongMenu, P-SearchIn | Rewrite | `playlist` `PlaylistPage`, `PlaylistControls` |
| Cover editor | P-Cover | Reuse | `PlaylistCoverEditor` (3 fonts) |
| Smart playlist / download note | P-Smart, P-SmartStale | Rewrite | `PlaylistPage` + `smart_playlist/*` |
| Editor / errors / Rule field / Choose values | P-Editor, P-EditorErrors, P-FieldPicker, P-RefPicker | Rewrite | `widgets/smart_playlist/*` |
| Save as / Delete smart | P-SaveAs, P-DeleteSmart | Rewrite | `ActionSheet`, `ConfirmDialog` |

### 7 · Player
| Screen | File | Status | Where |
|---|---|---|---|
| Now playing | N-Playing | Rewrite | `MobileCoverScaffold`, `SwipeableArtwork` (blur removed) |
| On another device | N-Casting | Reuse | `PlayingElsewhereStrip` |
| Lyrics synced / states | N-Lyrics, N-LyricsNone | Rewrite | `LyricsOverlay` (blur removed) |
| Queue / song menu | N-Queue, N-QueueMenu | Rewrite | `NowPlayingQueueView` |
| Now playing menu | N-Menu | Rewrite | `ActionSheet` |
| Play on | N-PlayOn | Rewrite | `PlaybackTargetPicker`: This device, Chromecast, DLNA/UPnP, system output. **Link devices hidden** (cloud inert) |
| Speaker group | N-Group | **Rewrite** (the earlier plan postponed it) | `speaker_groups_provider` exists: UPnP topology and volumes. I can't verify it without devices. |
| Play on · states | N-PlayOnStates | Reuse, partly | "Connecting…", "Nothing found / Scan again". The continuity states are hidden (cloud inert) |
| Share device list | N-ShareDevices | **Skip** | the upload was removed in fork Phase 1 |
| Sleep timer | N-Sleep | Reuse | `SleepTimer` |
| Landscape / lyrics / queue | N-Landscape, N-LandLyrics, N-LandQueue | Rewrite | `LandscapePlayer` |

### 8 · Downloads
| Screen | File | Status | Where |
|---|---|---|---|
| Downloads / in progress / empty | D-List, D-Progress, D-Empty | Rewrite | `/downloads` `DownloadsPage` |
| Downloaded album / Delete | D-Album, D-Delete | Rewrite | `DownloadedAlbumView`, `ConfirmDialog` |

### 9 · Settings: servers and connection
| Screen | File | Status | Where |
|---|---|---|---|
| Settings | T-List | Rewrite | `/settings` `SettingsPage`; the **Support row stays out** (dropped 2026-12-05); "Link" removed from the Connection subtitle |
| Servers / Home / Remote address / Log out | T-Servers, T-HomeAddress, T-RemoteAddress, T-LogoutServer | Rewrite | `servers_settings`, `ServerAddressSettings`, `ConfirmDialog` |
| Connection · full scroll | T-Connection | Rewrite, partly | `connection_settings`; the Link block is hidden |
| Quality / Cache limit / Empty cache / Clear images | T-Quality, T-CacheLimit, T-EmptyCache, T-ClearImages | Rewrite | `PickerSheet`, `ConfirmDialog` |
| Cloud sign in / connected, What Link sees, Device name | T-CloudForm, T-CloudConnected, T-Privacy, T-DeviceName | **Skip** | Link/Cloud removed in fork Phase 1 (inert code remains, §7) |
| Link a TV | T-LinkTv | **Skip** | TV only |

### 10 · Settings: look, player, integrations, about
| Screen | File | Status | Where |
|---|---|---|---|
| Home settings | T-Home | Rewrite | `home_settings` |
| Interface / pickers | T-Interface, T-Pickers | Rewrite | `interface_settings` (9 palettes, 3 fonts) |
| Player settings / pickers | T-Player, T-PlayerPickers | Rewrite | `player_settings`; "Blur of other lines" per Q2 |
| Integrations | T-Integrations | Rewrite, partly | `integrations_settings`: ListenBrainz, Last.fm, fanart.tv, Lidarr and Discover (back 2026-12-06), **Discord hidden** (desktop-only feature) |
| ListenBrainz / Last.fm / fanart.tv | T-ListenBrainz, T-Lastfm, T-Fanart | Reuse | existing forms (fanart.tv: own key only) |
| Connect Lidarr | T-Lidarr | **Done 2026-12-06** | design's address + API key, plus "Sign in with your Lidarr login" (default; not in the design) |
| Support | T-Support | **Skip** | dropped 2026-12-05; "Send the app log" is in About |
| About | T-About | Rewrite | `about_settings`: mark, version, fork notice, source link, licences, send log |
| Palette settings | T-Palette | Rewrite, debug only | `settings/palette` (decided 2026-12-05) |
| Queue cache | T-QueueCache | Rewrite | `queue-cache` |

**Count:** 115 screens plus the brand board.

- **Skip, 19:**
  - Changelog;
  - 8 catalogue/Lidarr screens and Connect Lidarr;
  - Share device list;
  - 4 cloud/Link screens and Link a TV;
  - Support.
- **Debug only, 1:** Palette.
- **Built, 95:** most of them partly reuse existing widgets.

## 6. Features vs design

**Design shown, feature missing or inert** (hidden by default, please confirm, Q6–Q8):

- "New version available" notice and the Changelog (no update source).
- Genre mixes: the stub generator returns none. Our own generator was fork Phase 8.
- Catalogue ("Not in your library", previews, similar artists).
- Lidarr (stub client unavailable).
- Link devices and the continuity states in Play on.
- Cloud and Link settings, Link a TV, Support.
- Share device list.

**Feature exists, no screen in the design:**

| Feature | Proposal |
|---|---|
| Discord rich presence setting | desktop-only and can't work on phones → hide (code kept) |
| Song ratings (stars) | shown on Now playing as designed, with the "Hide song ratings" toggle |
| Volume HUD for hardware buttons while casting | keep (system-level, restyled colours only) |
| Swipe artwork to skip | keep (gesture, no visuals) |
| Vinyl pull-to-refresh | standard `RefreshIndicator` in the accent (the design shows none) |
| `settings/dev-queues` | debug builds only, unstyled |
| Animated covers (off by default) | setting stays in Interface, where the design has a row for it |
| Home-screen widget, media notification and lock screen | no redesign, kept working (they share only the `ic_auto_*` drawables, which stay) |

## 7. Code for other platforms, and other leftovers (listed, left as is)

No iOS, TV, CarPlay or Android Auto project code remains. What does remain:

- **Dead platform branches** (never taken on Android):
  - `Platform.isIOS` / desktop checks in `server_auth_headers.dart`, `cast_runtime.dart`,
    `now_playing_widget_sync.dart` and `custom_scrollbar.dart` (desktop scrollbar);
  - `volume_hud.dart` (iOS side), `playback_target_picker.dart` (iPhone icon), `stream_target_profile.dart`
    and `local_playback_target.dart` (Darwin and desktop volume curves), `keychain_access.dart` (iOS),
    `secure_storage_provider.dart` (Linux keyring), `control_point_host_provider.dart`,
    `network_type_provider.dart`, `player_provider.dart`.

  The theme and widgets don't depend on any of these.
- **Inert cloud/Link code:** `data/cloud/cloud_host_adapter.dart`, `cloud_provider`, `link_privacy_sheet.dart`,
  and the `jellybox_cloud` stub.
- **Blur, to be removed under this brief:**
  - `frosted_panel.dart`, `aurora_background.dart`, `mobile_cover_scaffold.dart`, `lyrics_overlay.dart`
    (two places), `now_playing_queue_view.dart`;
  - `scrollable_page_scaffold.dart`, `artist_header_app_bar.dart`, `blurred_cover_art.dart`.

  These get flat surfaces or a solid scrim.
- **AirPlay:** on Android, `native_route_picker` opens the system output switcher. There is no AirPlay
  sender on Android, so the "Play on" entry is labelled as the system output, not AirPlay (Q9).
- **README** lists Lidarr as a working integration. It isn't (stub), and I'll correct that.

## 8. Phases

Each phase is a set of small commits on `worktree-fork-plan`, with no pushes. A phase ends with:

- the APK building;
- analyze ≤ 536 and all tests passing;
- goldens or screenshots at 360 and 390 px, compared with the mockups;
- a report, then a stop.

1. **Token fixes:** the §3.1 table, divider and shuffle tokens, the old-theme mapping (§3.2), elevation
   and tint off (§3.4), and a test that no `ImageFilter.blur` is left.
2. **Components:** the missing components from §4, the debug gallery, and 390 px goldens.
3. **Shell:** `StatefulShellRoute` with four tabs, `RondoTabBar`, `MiniPlayer`. Material pages with
   predictive back, the manifest flag, edge to edge and insets. Cupertino widgets replaced.
4. **Player:** Now playing, lyrics, queue, Play on, speaker group, sleep timer, landscape. Blur removed
   from these.
5. **Sign-in, home, browse, search.**
6. **Album, artist, playlists, smart playlists.**
7. **Downloads and settings.**
8. **Brand and polish:** launcher icons (accent tile), splash, `RondoMark`. Remove unused styles and widgets
   (`AppColors` once nothing reads it, old blur widgets), and correct the README.

**Strings:** every string on a screen moves to `intl_en.arb` when that screen is rebuilt; the ARB holds
6 strings today.

**Test data:** your Navidrome test server (credentials only in `/root/.config/rondo/test-server.env`,
never committed), plus the opt-in smoke test.

## 9. Risks

- **No device or emulator here** (no KVM). Insets, cutouts, gesture vs three-button navigation, predictive
  back and TalkBack are checked through widget tests and goldens with simulated insets and semantics,
  not on hardware. You'll need to try the published APKs.
- **Casting, speaker groups and the system output picker** need real devices. I can only cover them with
  unit and widget tests.
- **Large diffs:** moving all strings to l10n and rebuilding pages touches most widget files. There will
  be no more merges from upstream.
- **Goldens are rendered on Linux** with the bundled fonts. They're stable here, but may differ slightly
  on other machines.
- **Design drift:** the artifact may change while I work. I check the version at each phase start.

## 10. Questions

1. **Blur:** follow this brief (no blur anywhere, the 9 widgets made flat), overriding the 2026-12-05
   "blur allowed"?
2. **Lyrics "Blur of other lines":** drop it, or turn it into "Dim other lines" (opacity only, my
   recommendation)?
3. **Removed features:** confirm that the fork Phase 1 removals stay removed (Support, Cloud/Link,
   analytics, updates, device-list upload) and that their screens are skipped.
4. **Error colour** for palettes A–D and F–I: OK to use `#FF8A80` on dark and `#B3261E` on light?
5. **Font picker:** keep Manrope, Inter and Onest (my proposal), or Manrope only?
6. **Changelog and the update notice:** skip them (my default), or show a changelog bundled with the app?
7. **Genre mixes:** hide "Made for you" until we write our own generator (my default), or add the
   generator (old fork Phase 8) as a separate task?
8. **Catalogue and Lidarr:** the code exists but can't work with the stub. Keep it hidden, or should I
   remove it (a separate task)?
9. **"Play on" entry for the system output:** label it "This phone's output" (my proposal), since AirPlay
   doesn't exist on Android?
10. **Old theme names:** map them to the nearest palette as in §3.2, or keep falling back to Black & Ice?
11. **Version number:** reset to 0.1.0 for Rondo, or keep 2.13.3 (still open from 2026-12-05)?

## 11. Phase results

### Phase 1: tokens (2026-12-06)

Artifact version at phase start: `1796527951-6b13` (unchanged).

- **Palette tokens:**
  - `AppPalette` takes on-accent from the brief for A, C, D, G and H.
  - New `divider` token: B `#E2E0D9`, F `#DCDBE2`, I `#E3E5EA`; dark palettes use raised.
  - Shuffle is now a fill plus an icon colour (`shuffle`/`onShuffle`): H `#8E1AFE`/`#FBFBFD`, I `#C8FF00`/`#03080A`.
- **Source file:** `design/palettes.json` carries the brief's values, and `app_palette_test` checks every token
  against it.
- **Dividers and borders:** the theme (divider, outline, menu, sheet and dialog borders) and the shared
  components use `divider`.
- **Old theme names:** the 11 upstream names map to the nearest palette (`ColorTheme.legacyNames`);
  unknown names still fall back to Black & Ice. The stored setting isn't rewritten: it is mapped on read.
- **Flat surfaces:** elevation 0 and no shadow on app bars, sheets, dialogs, popup menus, anchored menus,
  cards, navigation bars and snackbars. A test enforces this.
- **Blur is allowed (Q1),** so there is no blur lint test.
- **Goldens:** the two Paper & Cobalt goldens were regenerated; only the divider and border pixels changed.
  The 390 px goldens come with phase 2.

### Fix after phase 1: readability, blur, now-playing handle (2026-12-06)

You reported unreadable elements (near-black text and icons on near-black backgrounds), asked to remove all
blur except in lyrics, and asked to remove the thick line in the now-playing screen.

- **Cause of the dark-on-dark text:** JellyBox used `colorScheme.onPrimary` as the general foreground colour,
  white in its themes; about 190 places in 65 files. In the Rondo theme, `onPrimary` is the on-accent colour,
  which is dark on most palettes (Black & Ice `#03202E`). All those uses now take `onSurface`, the palette's
  text colour. The sign-in fields used fixed black text and hint constants; they now take the palette's field
  text and muted colours. The A–Z ruler no longer takes the cover-derived scheme for its bubble, which could put
  a dark letter on a dark bubble. The landscape play button matches the portrait one.
- **Blur removed** from the frosted panel (opaque now), the artist header, scrolling page bars (solid once
  content scrolls under), the album/playlist cover bar, the queue drag, the cover header (the cover fades into
  the background without the blurred copy), the vinyl pull-to-refresh shadows and the landscape player's aurora
  background. The lyrics overlay keeps both of its blurs.
- **Now playing:** the 113×10 px handle bar at the top is replaced by the design's "Close player" chevron
  (top left, 44 px target).
- **Guard test** `test/presentation/themes/style_rules_test.dart`: fails on `colorScheme.onPrimary` used outside
  the theme, any blur outside the lyrics overlay, or the fixed black field colours.

### Phase 5 (part 1): Home (2026-12-06)

Artifact version at phase start: `1796527951-6b13` (unchanged).

- **Home rebuilt on `ice-H-Full`:** 20 px gutters; album cards 140 px wide with 14 px gaps; release cards
  250 px; section headers 18/800 with the 44 px "See all"; the library name as a 28/800 title with its
  chevron; 44 px pinned and offline actions, with the pin count as an accent badge.
- **See all** is on Recently added, Favourites and Playlists. Recently added opens Browse with the Albums
  view selected.
- **Jump back in** is a new 96 px card (`JumpBackInStrip`): cover, name, "artist · position", a progress
  line and an accent play button. It replaces the old carousel for resume points.
- **Recent releases** is one row of 250 px cards on a phone (two rows on wider screens), with the cover
  inset and the release date on its own line when the server sends one.
- **Fixtures are deterministic:** `home_page_test` no longer uses unseeded `faker_dart` data, so the new
  360 px and 390 px goldens are reproducible. Golden failure output is gitignored.
- **Checks:** analyze 505 issues, 0 errors (baseline 536); tests 2311 passed, 19 skipped, 0 failed.
- **Still to do on Home:** the notices strip and the offline/manual-offline variants beyond the current
  banner (`H-Notices`, `H-Offline`, `H-ManualOffline`), and the mosaic covers for genre mixes once the
  generator exists. The stub returns no mixes, so the section stays hidden.

### Phase 5 (part 2): Splash, sign-in and library picker (2026-12-06)

Artifact version at phase start: `1796527951-6b13` (unchanged).

- **Splash rebuilt on `ice-S-Splash`:** the accent mark at 104 px, the 34/700 "Rondo" wordmark and a
  13/600 muted "Loading…", centred over black. `RondoMark` now paints the bare splash geometry and fills
  its box; the in-app tile scales it to 62.5%, matching `ice-brand` (the old painter had the tile's
  19 px inset and 0.62 scale baked in, so every mark was about half size).
- **Sign-in rebuilt on `S-SignIn`, `S-Filled` and `S-Error`:** a 250 px header with the accent logo tile,
  a 26/800 "Sign in to Rondo" title and the accepted server types; `RondoTextField` server, login and
  password fields; the accent `PrimaryButton`; the accent "‹server› server found" line; the accent
  check on a discovered server. The server field, its dropdown, the pencil and the quick-connect action
  now use palette tokens and Manrope. New strings live in `lib/l10n/intl_en.arb`; the Jellyfin quick
  connect and the colour picker are kept.
- **Select library rebuilt on `S-Library` and `S-LibraryOffline`:** 30/800 title; 76 px rows with 56 px
  square covers (8 px corners), 15/600 names and a muted chevron; a raised "Switch server" button
  (only when more than one account exists) and an outlined error-coloured "Logout" button. Empty,
  offline and error states use a 420 px `StateMessage` with Retry; loading uses static skeleton rows.
  Auto-selecting a single library and the Enter shortcut are kept.
- **Deterministic fixtures:** `library_page_test` no longer uses unseeded `faker_dart`; the golden harness
  decodes its assets first (`precacheDesignAssets`) and gives the real decoder a moment before capture,
  so the first golden in a file no longer depends on another test warming the image cache.
- **New goldens:** `splash_360/390`, `library_360/390`; the sign-in goldens were refreshed after the
  mark fix.
- **Checks:** analyze 502 issues, 0 errors (baseline 536); tests 2318 passed, 19 skipped, 0 failed.
- **Still to do in this phase:** Browse and Search, then the library/server switcher sheet (`H-Switcher`).
  The certificate screen (`S-Certificate`) keeps `CertificateTrustDialog`.


### Phases 5 to 8 (2026-12-06, second session)

Done in small commits on `fork/1-android-hygiene`, each checked with `flutter analyze` (no new warnings) and the
full test run.

- **Home fixes:** library title 28 to 22 px; "Jump back in" removed (the resume-point provider stays); play
  buttons on cards smaller.
- **Browse and search:** title row with search and add, 52 px chip row (`RondoChip`, the Artists scope chip has its
  own menu chevron), a muted sort-label row with the layout toggle. Search is the 44 px field of `ice-B-SearchField`
  with a cancel button; the old pill `ClipRRect` cut the focus border at its corners. Search sections and the
  "Nothing found" and error states use `SectionHeader` and `StateMessage`.
- **Album:** back/options bar, centred 200 px cover, 24/800 title, accent artist, favourite, download and play row,
  then the existing song list. There is no shuffle button yet (no album shuffle in the playback provider).
- **Settings:** the shared controls were rebuilt from `SettingsTile`, `SettingsSwitch`, `PickerSheet` and
  `GroupLabel`, so every section follows; the section list and section pages use the design header.
- **Downloads, artist, playlist:** screen title and counter, `SectionHeader` and `StateMessage` states, 20 px gutters,
  and one 18/800 `SectionHeading` for all pages.
- **Brand:** launcher icon is the mark in `#03202E` on `#7FD6FF` (adaptive icon).
- **README:** Lidarr is no longer listed as a network destination.

**Not done:** the library/server switcher sheet (`H-Switcher`), home notices strip, speaker group, the artist hero,
playlist and smart-playlist editors, queue cache page, `AppColors` removal (33 files still read it), pre-Android 8
launcher PNGs, and a shuffle button on the album page. The search black screen could not be reproduced without a
device.
