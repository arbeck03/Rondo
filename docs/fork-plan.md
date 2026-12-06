# Fork plan: mobile Subsonic client, "Black & Ice" design

Status: **approved 2026-12-05**, with the decisions below. These override the rest of this document where they differ.

## Decisions

| # | Question | Decision |
|---|---|---|
| 1 | Desktop and TV | **Remove** (Phase 1b). |
| — | iOS, CarPlay, Android Auto | **Remove.** Rondo is **Android phones only**. Android home-screen widgets and notification/lock-screen media controls stay. |
| 2 | Identity | Name **Rondo**. Logo and style from design board **10c · Orbit** (`design/brand/rondo-10.dc.html`): a three-quarter arc with a dot, ice `#F3F6F8` on black, wordmark in Manrope 700. Application ID **`org.arbeck03.rondo`** (your `rondo.arbeck03.org`, reversed as Android requires) and deep-link scheme **`rondo://`**, both confirmed 2026-12-05. They are set in one place per side: the `rondo` map at the top of `android/app/build.gradle` and `lib/src/config/app_identity.dart` (a test checks that both agree). There is no `fork_identity.env` / `apply_identity.sh`: with iOS gone, two files are simpler than a generator. Repository: `github.com/arbeck03/Rondo`. |
| 3 | Lyrics blur | **Keep.** Blur is allowed; the "no blur" rule is dropped. |
| 4 | Support screen | **Drop.** "Send the app log" moves to About. |
| 5 | Fonts | My choice: **Manrope** (default) plus **Inter** and **Onest** as alternatives in the font picker and cover editor. Gilroy, Montserrat and Archivo are removed. All three remaining fonts are OFL-licensed and their licences ship with them. |
| 6 | Animated covers | Keep, **off by default**. |
| 7 | Palette colours | Derive on-accent and error for the other palettes. |
| 8 | Palette settings page | Keep, **debug builds only**. |
| 9 | Test server | The URL and account are kept outside the repository (`~/.config/rondo/test-server.env`). Navidrome 0.65.0, OpenSubsonic, with the `songLyrics` extension. |

Base: upstream `b03877e` (unchanged since the design analysis). Branch: `worktree-fork-plan`.

## Phase 1 result (2026-12-05)

Phase 1 and 1b were done together on `worktree-fork-plan`, in these commits:

| Commit | What |
|---|---|
| `a615c7d` | Android-phone only: desktop, TV, web, iOS, CarPlay and Android Auto removed; notification controls moved to `core/media_notification`. |
| `33c92e5` | Outbound services removed: Sentry, Plausible, Updatify, the GitHub release check, in-app review, Jellybox Link/Cloud settings and sign-in rows, the UPnP device-list upload, the Support page (app log share moved to About). fanart.tv only with the user's own project key. User-Agent `Rondo/<version> (https://github.com/arbeck03/Rondo)`. Animated covers default to Never. |
| identity commit | Application id `org.arbeck03.rondo` (debug `.debug`, "Rondo Debug"), `rondo://`, Kotlin packages moved off `com.prodigytech`, channels, log file, Subsonic `c=Rondo`, ListenBrainz client name. |
| icon commit | 10c launcher icon (adaptive + monochrome + legacy PNGs), widget logo, status-bar icon, login logo, black splash. |
| hygiene commit | README fork notice and outbound host list, SECURITY/CONTRIBUTING, workflows and fastlane moved to `*-disabled`, FUNDING and App Store badge removed. |

Bugs found and fixed on the way: the home-screen widget's shuffle/repeat/like buttons sent `jellybox.*` actions after the handler moved to `rondo.*` (introduced in `a615c7d`); the cover-art content authority ignored the `.debug` suffix, so notification artwork could not load in debug builds.

**Outbound hosts left in the app**, all documented in the README: the user's server; `lrclib.net` (lyrics fallback, setting on by default); `ws.audioscrobbler.com` and `api.listenbrainz.org` (only when connected); `webservice.fanart.tv` (only with the user's key); `artwork.m8tec.top` (animated covers, off by default); `api.deezer.com` (Discover, on by default) and Deezer's CDN (previews, off by default), added back 2026-12-06 (see `docs/catalog-lidarr-plan.md`); the user's own Lidarr and `musicbrainz.org` (only with Lidarr); Chromecast/DLNA on the local network. `coverartarchive.org` appears only in `core/musicbrainz/cover_art_finder.dart`, which nothing in `lib` uses.

**Deferred**: the continuity/cloud providers stay in the code but are inert (the `optional_features` stub has `available => false`); they go with Jellyfin in Phase 2, as do `jellyboxTunnelDomain`, the relay notices, `server_auth_headers.clientName` and the Jellyfin `JellyboxRemote` endpoint. Internal storage keys (`jellybox:liked-songs:` etc., `jellyboxArtwork`) keep their names; a fresh install under the new id has no old data to migrate. The `optional_features` package and the `flutter_chrome_cast` version suffix `+jellybox.1` are unchanged.

**Tests removed with their features**: `core/telemetry/redact_test.dart` (the telemetry redaction only fed Sentry/Plausible; the local log redacts on its own), `core/updates/release_checker_test.dart`, `review_prompt_provider_test.dart`, the picker's "sharing the device list" and "continuity sign-in row" groups (replaced by one test that no sign-in row appears), the Link cases in the fanart tests, the cast-failure "report submitted" case. New: `test/config/app_identity_test.dart`, `test/smoke/subsonic_server_smoke_test.dart` (opt-in, `RONDO_SMOKE=1`).

## Phase 3 result (2026-12-06)

Done before Phase 2 so the screens can be rebuilt on it; Jellyfin and Emby are still in the code.

| Commit | What |
|---|---|
| `fca8c4f` | `ColorTheme` = the nine palettes of `palettes.json`, Black & Ice default; old stored names fall back to it (the "original" upgrade pin and its test are gone). `AppPalette` ThemeExtension with the tokens, `ThemeData`/`ColorScheme` built from it with the design's radii; `AppColors` derived from the palette so current screens keep working. Manrope 400–800 bundled with OFL and the default; Inter (now with its OFL) and Onest kept; Gilroy, Montserrat, Archivo removed. `RondoText` type scale. |
| `d2ecbef` | `lib/src/presentation/design/`: ScreenTitle, SectionHeader, GroupLabel, ListRow (⋯ menu), SettingsTile, SettingsSwitch/RondoSwitch, CoverArt/CoverTile, RondoChip/SegmentedTabs, ActionSheet, PickerSheet, ConfirmDialog, Primary/SecondaryButton, RondoTextField, StateMessage, NoticeBanner, ProgressLine. `LetterRuler` restyled as the A–Z index. Strings via `intl_en.arb` + `intl_utils`. |

Derived colours: on-accent is Black & Ice's own, otherwise a dark tint of the accent or white (higher contrast); error is `#FF8A80` on dark and `#B3261E` on light palettes. Cloud & Grape's volt shuffle colour is 1.1:1 on white, so shuffle uses its accent. Blur is allowed (decision above), overriding "no blur" below.

Tests: `app_palette_test` (palettes match `palettes.json`; text, muted, on-accent and error ≥ 4.5:1 in all nine), `components_test` (behaviour), `design_golden_test` (tap-target, labelled-target and contrast guidelines in all nine palettes; goldens for Black & Ice and Paper & Cobalt at 360 px, text scale 1.0 and 1.3).

Not yet visible in the app beyond the new colours and font: the screens adopt the components in Phases 4–7.

## 0. What I found before planning

### 0.1 Design files

`design/` was not in the repository. I rebuilt it from your design artifact "JellyBox fork — mobile palette directions":

- `design/screens/` has the 115 `ice-*.dc.html` screens, copied unchanged.
- `design/INDEX.md` is generated from the artifact's `canvas.json`. It keeps the 10 groups and board titles.
- `design/palettes.json` is generated from the nine `X-Palette` boards.

Gaps in the source:

- Only Black & Ice states **on-accent** (`#03202E`) and **error** (`#FF8A80`); they come from your brief. For the other eight palettes I will derive on-accent as black or white, whichever has more contrast with the accent, and pick an error colour that reaches 4.5:1 on that palette's background. Section 7 asks you to confirm this.
- Three palettes are light: **B Paper & Cobalt**, **F Mist & Plum** and **I Cloud & Grape**.
- H and I add role colours: shuffle, favourite and downloaded. The other palettes use the accent for those roles.
- Palette H's tagline reads "OpenRouter colours". That is a brand reference, so it will not ship as user-facing text.

### 0.2 Baseline (Flutter 3.47.9 / Dart 3.13.7, the version in `.github/workflows`, run with the public `optional_features` stub)

| Check | Result |
|---|---|
| `flutter pub get` | OK |
| `flutter analyze` | **560 issues**: 2 errors, 38 warnings, 520 infos. Both errors are in `mediakeys_proxy/example/test/widget_test.dart` (the example app is missing); none are in app code. The top infos are `directives_ordering` 117, `avoid_redundant_argument_values` 89, `prefer_const_constructors` 34 and `discarded_futures` 33. |
| `flutter test` | **All passed**: 2354 passed, 17 skipped (the skips are live tests that need a Discord client or a real server), 0 failed, about 4 min 50 s |

Rule from here on: the issue count never goes above 560, and no new **error** or **warning** may appear in `lib/` or `test/`.

### 0.3 Facts that shape the plan

- **The backend is already abstracted.** `MediaServerClient` returns domain `LibraryItem`s. The Subsonic client (`data/backend/subsonic/`) uses only `data/dto/subsonic/`. All Jellyfin DTOs (`data/dto/{item,artist,lyrics,media,…}`) and `data/backend/mappers/*` are used only by Jellyfin and Emby. Removing them is mostly deletion, plus work on about 45 shared files (§3.2).
- **Capabilities match your brief.** The Subsonic client resolves `similarAlbums:false`, `playlistFavourites:false`, `artistScopes:{albumArtists}`, and turns `lyrics` on only when the server advertises the `songLyrics` extension. LRCLIB is a separate fallback (`core/lyrics/lrclib_lyrics_source.dart`). Album sort options are Name, Album Artist, Date Added, Rating and Random; Date Liked and Recently Updated are never album sorts. **However**, Subsonic does declare `likedTimestamp:true` (from `starred`), so *favourite songs* can be sorted by Date Liked, and the design's Favourite songs screen shows that. I will keep it.
- **Libraries** already map to Subsonic music folders, with "All music" when there are none (`SubsonicClient.getLibraries`). The "All music" label is hard-coded English, so it moves to l10n.
- **The l10n setup is an empty shell.** `lib/l10n/intl_en.arb` has 0 strings, nothing calls `S.of(context)`, and there are at least 200 hard-coded `Text('…')` literals. "All strings through l10n" therefore means moving every string on each screen as it is redesigned. I have budgeted this per phase.
- **Smart playlists** are evaluated in the app against a local database, so they work on every Subsonic server.
- **Android TV ships in the same APK as the phone app**, through a leanback launcher entry and `presentation/tv/`. This matters for the desktop/TV question (§2).
- **Fonts**: Gilroy, Inter, Onest, Montserrat and Archivo, plus three icon fonts (JPlayer, Entypo, Phosphor Fill). The design's font picker (`ice-T-Pickers`) and playlist cover editor (`ice-P-Cover`) still offer Manrope, Inter, Onest, Montserrat and Archivo. See Q5.

## 1. Fork hygiene: outbound hosts and services

Every host the app or its CI can contact today, and what I plan to do with it:

| Host | Used by | Plan |
|---|---|---|
| `o4505940301840384.ingest.sentry.io` | Sentry crash reports (`core/telemetry/telemetry.dart`) | **Remove** `sentry_flutter` and the DSN. Keep the crash log on the device for "Send the app log". |
| `plausible.prodigytech.dev` (domain `jellybox.app`) | Plausible analytics | **Remove** the `plausible` package and every `Telemetry.*` event call. |
| Updatify (project `0ebf56de-…`) | Changelog bell, "What's new" | **Remove** `updatify_flutter`, `updatify_bell.dart` and the changelog. |
| `api.github.com/repos/…/releases/latest` | Update banner (`core/updates/release_checker.dart`) | **Remove**: banner, provider and checker. |
| `cloud.jellybox.app`, `*.tunnel.jellybox.app` | Jellybox Cloud / Link: continuity, relay, remote access | **Remove** the UI and wiring. Stub interfaces stay only where needed to compile. |
| Jellybox Link `/integrations/fanart` (through `conductorUrlProvider`) | fanart.tv when the user has no own key | **Remove the proxy path.** fanart.tv is called only with a key the user enters; with no key there are no fanart backgrounds. |
| `webservice.fanart.tv` | fanart.tv with the user's key | Keep, opt-in, user key only. |
| `artwork.m8tec.top` | Animated album covers, a third-party service not run by upstream | **Q6**. My default is to keep it but default it to **Never**, and say so in Settings. |
| `lrclib.net` | Lyrics fallback | Keep. Already a setting ("Find missing lyrics on LRCLIB"). |
| `musicbrainz.org`, `coverartarchive.org` | "View on MusicBrainz", Discord covers, playlist cover finder | Keep the MusicBrainz link. The Discord covers go with Discord (below). |
| `api.listenbrainz.org`, `listenbrainz.org`, `ws.audioscrobbler.com`, `www.last.fm` | Scrobbling, opt-in | Keep. |
| Discord IPC (local socket), `discord.gg` | Rich presence (desktop only), Support link | Rich presence does not work on phones, so **hide it** in the mobile Integrations screen. Remove the upstream Discord invite. |
| `buymeacoffee.com`, upstream e-mail, GitHub issues, App Store and Play links, `in_app_review` | Support page, rating prompt | **Remove.** For the Support screen, see Q4. |
| Chromecast / DLNA / AirPlay (local network) | Casting | Keep. Remove the "share device list with the developer" upload (`ice-N-ShareDevices`). |
| The user's Subsonic server | Everything else | Keep. |

**CI (`.github/workflows`, `.github/actions/optional-features`)**: every workflow except `flatpak.yaml` and `tests.yaml` publishes (App Store/TestFlight, Play, GitHub releases, an R2 Flatpak repo) or uses upstream secrets (`APPSTORE_*`, `MATCH_PASSWORD`, `PLAY_SERVICE_ACCOUNT_JSON`, `ANDROID_KEYSTORE_*`, `FLATPAK_GPG_PRIVATE_KEY`, `R2_*`, `OPTIONAL_FEATURES_DEPLOY_KEY`). Plan:

- Move the publishing workflows to `.github/workflows-disabled/`, where GitHub does not run them.
- Reduce `tests.yaml` to `pub get`, `analyze` and `test` against the in-repo stub, with no deploy key.
- Disable the fastlane lanes (`ios/fastlane`, `android/fastlane`) by removing the upstream app identifiers and match repository from `Appfile`/`Matchfile` and putting the identity placeholders in their place.
- Delete `pubspec_overrides.yaml.example`, which points at the private package.

**Identity placeholders.** One file, `fork_identity.env`, will hold `APP_NAME`, `BUNDLE_ID`, `ANDROID_APP_ID`, `APP_GROUP` and `URL_SCHEME`, each marked `PLACEHOLDER_*`. A script, `tool/apply_identity.sh`, will write them into the places that cannot read Dart:

- `android/app/build.gradle`: `namespace`, `applicationId`
- the Kotlin package path `com/prodigytech/jellybox/`
- `AndroidManifest.xml`: the `jellybox://` scheme
- `ios/Runner.xcodeproj` (bundle IDs for Runner and NowPlayingWidget)
- `Runner.entitlements`, `NowPlayingWidgetExtension.entitlements` (`group.com.prodigytech.jellybox`)
- `CarPlayBridge.swift`, `WidgetCommandRunner.swift`, `NowPlayingWidget.swift`
- `home_screen_widgets` (Kotlin package, podspec)
- the Dart constants in `android_auto/`, `carplay/` and `home_widget/`

Dart reads the same values through `--dart-define-from-file`. Until you give me real values, the placeholders are syntactically valid IDs such as `org.example.placeholder`, so the app still builds.

**README / licence**: AGPL-3.0 stays, and the existing copyright notices and `LICENSE` files (including `home_screen_widgets/LICENSE` and `native_route_picker/LICENSE`) stay. The README gets a new header stating that this is a modified fork of JellyBox Player (link, upstream commit, licence), and loses the upstream download links, badges, donation links and screenshots.

## 2. Desktop and TV: decision needed (Q1)

There are two parts to remove besides the phone app:

- **Desktop**: about 6.5k lines of desktop-only widgets and core code (Studio Mode, floating panels, navigation rail, window chrome, SMTC, Discord, shaders, desktop album page), the `linux/`, `macos/` and `windows/` runners, and the `window_manager`, `media_kit_*` and `smtc_windows` dependencies.
- **TV**: `presentation/tv/` (32 files, about 6.7k lines), `core/platform/tv_*`, `TvHomeChannel.kt` and the leanback launcher entry. TV is in the **same APK** as the phone app.

**What keeping them compiling would cost:**

- *Jellyfin removal*: `tv_login_view.dart` has its own server-type and Quick Connect flow, and the desktop settings share the same widgets. That adds about 10 files to rework, all of them untestable here except by the widget tests.
- *Theming*: the new tokens replace `AppColors`. Desktop and TV widgets use about 40 `AppColors` fields and blur (`frosted_panel`, `aurora_background`, `studio_mode`). I would have to either keep two theme systems or remap desktop and TV mechanically, without designs for either. Both options are dead weight that every later phase must keep compiling and tested (desktop and TV have about 40 test files).
- *Android*: if TV code stays, the phone APK keeps advertising itself as a TV app, so TV users get an un-redesigned app.
- *CI time*: about 40% of the analyze and test surface.

**Recommendation: remove desktop and TV** in one revertible phase (Phase 1b), *before* the Jellyfin removal so that phase is smaller. The steps:

- Drop the `linux/`, `macos/`, `windows/` and `web/` runners.
- Drop `presentation/tv`, the leanback intent and desktop-only widgets.
- Drop `mediakeys_proxy/` (macOS media keys), `just_audio_media_kit` and the desktop-only dependencies.
- Mark the app phone-only on iOS (`TARGETED_DEVICE_FAMILY = 1`). This needs your decision in Q2.

The alternative is to keep everything compiling: desktop and TV keep the old look, I remap only the colour tokens, and I fix whatever stops compiling.

## 3. Phases

Each phase runs on its own branch off the previous one (`fork/1-hygiene`, `fork/1b-mobile-only`, …) with small commits and no pushes. It ends with build, analyze (≤ baseline), tests, and a report. The order below assumes Q1 = remove.

### Phase 1: Fork hygiene
- Identity placeholders and `tool/apply_identity.sh` as described in §1. App display name: `PLACEHOLDER_APP_NAME`.
- Remove Sentry, Plausible, Updatify, the release checker, `in_app_review`, store links and the support/donation contacts.
- Remove the Link fanart proxy. Default animated covers to Never (pending Q6).
- Make the `telemetryOptOut` setting and the "Opt out of analytics" row obsolete.
- Disable the CI workflows and fastlane lanes; update README and CONTRIBUTING.
- **Tests removed**: `core/telemetry/redact_test.dart`, but only if `redact.dart` goes. It also redacts the local app log, so I will probably keep both. Also the release checker, update banner and Updatify tests.
- **Verify**: analyze, tests, `flutter build apk --debug` here. I cannot build iOS on Linux; I will check the iOS project with `plutil`/`xcodeproj` lint only, and say so.

### Phase 1b: Mobile only (only if Q1 = remove)
- Delete the desktop and TV code, runners and dependencies listed in §2, with their tests.
- Collapse the `isDesktop` / `kTabletBreakpoint` branches in about 65 files to the phone path.

### Phase 2: Remove Jellyfin and Emby
Order: cut the dependents first, then delete the leaves.
1. **Shared types that survive, simplified:**
   - `ServerType` becomes `subsonic`-only (or is removed).
   - `ServerIdentity`, `ServerProbe` and `server_probe_service.dart` keep the Subsonic and OpenSubsonic probe.
   - `ServerAddresses` loses `relay`/`relayDenied`; home and remote addresses stay.
   - `connectivity_provider.dart` loses the relay and tunnel checks.
   - `account_store.dart` keeps `serverType` in its JSON as a read-only field.
2. **Delete:**
   - `data/api/{jellyfin,emby}`, `data/api/api.dart`
   - `data/backend/{jellyfin,emby,mappers}`, `mediabrowser_*`, `quick_connect.dart`, `remote_access.dart`
   - `server_discovery_protocol.dart`, `server_discovery_service.dart`, `server_discovery_provider.dart`, `discovered_servers_provider.dart`. Subsonic has no UDP discovery; the "server found" state in the design comes from the URL probe.
   - `data/dto/*` except `subsonic/`
   - `data/params/quick_connect_secret`, and `playstate_data` if it is Jellyfin-only
   - `presentation/widgets/{quick_connect_dialog,server_api_selector,plugin_notice_banner,jellybox_cloud_*,link_*,continuity_intro,device_name_form}.dart`
   - the Jellyfin and Emby logos in `resources/svg_pictures.dart`, `utils/server_logo.dart` and `assets/`
   - `data/cloud/cloud_host_adapter.dart` and `cloud_provider.dart`. The stub keeps `CloudHost` only if something still needs it to compile.
3. `auth_provider.dart` and `login_page.dart` become Subsonic-only.
4. Regenerate the freezed/json and retrofit code (`build_runner`) and remove the orphaned `.g.dart` files.

**Tests removed** (their feature is removed):
- `data/backend/emby/*` (3 files), `data/backend/jellyfin/*` (3)
- `data/backend/mappers/{item_dto_mapper,subtitle_track_mapper}_test.dart`
- `data/backend/mediabrowser_{home,top_songs}_test.dart`
- `data/services/server_discovery_service_test.dart`, `domain/providers/discovered_servers_provider_test.dart`
- `presentation/widgets/quick_connect_dialog_test.dart`

**Tests edited** to drop Jellyfin and Emby cases (14): `auth_provider`, `auth_accounts`, `connectivity_provider`, `login_page`, `server_logo`, `login_logo`, `server_probe_service`, `stream_proxy_*`, `download_database`, `browse_sort`, `current_library_provider`, `listenbrainz_account_provider`, `artwork_cache`, `candidate_plan`, `redact`.

No migration: the new app ID cannot upgrade over upstream.

### Phase 3: Theme tokens, typography, shared components
- **`AppPalette`** (a `ThemeExtension`) built from `design/palettes.json`. It has background, surface, raised (also used for dividers), text, muted, accent, onAccent and error, plus optional shuffle, favourite and downloaded colours. `ColorScheme` is built from it, both light and dark.
- `ColorTheme` becomes the nine palettes, with Black & Ice as the default. The existing setting key is reused; unknown stored values fall back to Black & Ice.
- **Manrope 400–800** added as a bundled asset with `OFL.txt`; Gilroy removed (Q5).
- **No blur**, enforced three ways:
  - `BackdropFilter` and `ImageFilter.blur` are removed from mobile code.
  - Cupertino and Material defaults that blur are overridden: `CupertinoNavigationBar`/`CupertinoTabBar` backgrounds made opaque, modal barriers kept non-blurred.
  - iOS 26 "Liquid Glass" stays off. Flutter draws its own widgets, so the only native surfaces are the AirPlay route picker (`native_route_picker`) and system sheets; I will check the picker.
- **Shared components**, each with a widget test:
  - `ScreenTitle`: large, bold, left-aligned.
  - `SectionHeader` with "See all".
  - `ListRow`: song, album, artist and playlist rows; minimum 44 px; ⋯ menu.
  - `CoverTile`.
  - `ActionSheet`: the bottom menus seen in `ice-*Menu`.
  - `ConfirmDialog`.
  - `PickerSheet`: radio list.
  - `SettingsTile` and `SettingsSwitch`.
  - `TextField` (46 px, raised fill).
  - `PrimaryButton`.
  - `EmptyState` / `OfflineState` / `ErrorState`.
  - `SegmentedTabs`: the browse chips.
  - `AzIndex`.
  - `ProgressLine`: 2 px.
- **Goldens**: one golden per component under Black & Ice and one light palette (Paper & Cobalt), at 360 px and at text scale 1.0 and 1.3.

### Phase 4: App shell, tabs, mini player, player
- Four-branch `StatefulShellRoute`: Home, Browse, Downloads, Settings. Support moves into Settings (pending Q4). Each tab has a 2 px accent bar above it.
- Docked mini player with a 2 px progress line.
- Now playing (`/now-playing`) with a queue, lyrics, sleep timer and the "Play on" sheet showing This device, Chromecast, DLNA and AirPlay/System. There are no Link devices and no speaker groups.
- Landscape player, landscape lyrics and landscape queue.
- Lyrics states (loading, empty, error), with the `songLyrics` extension first, then LRCLIB.
- CarPlay, Android Auto, widgets and media notifications: no changes. Regression check through the existing tests only (I cannot drive CarPlay or AA here).

### Phase 5: Sign-in, home, browse, search
- Splash, sign-in (with error and certificate states), library picker, offline library.
- Home sections: Recently added, Recent releases, Made for you, On Repeat, Jump back in, Favourites, Pins, the library/server switcher, and the offline and manual-offline states.
- Browse tabs: Albums (cards or rows, A–Z), Artists, Genres, Playlists, Songs, the sort sheet, and the offline state.
- Search: typing, all results, one category, nothing found.

### Phase 6: Album, artist, playlists, smart playlists
- Album: resume, discs, about text and menus. Artist: popular songs, newest release, albums, appears on. There is no "Not in your library" section and no similar artists.
- Menus for album, artist, genre and song; add to playlist; new playlist; delete playlist.
- Playlist, playlist sort, in-playlist search, and the cover editor.
- Smart playlist, its editor and pickers, save as playlist, delete, and the stale-download note.

### Phase 7: Downloads and settings
- Downloads: list, progress, downloaded album, empty state, delete.
- Settings:
  - List and Servers (add, home/remote address, log out).
  - Connection: Network, Quality, Cache, Downloads and Sync only, with no Link section.
  - Home, Interface (palette picker), Player, and the pickers.
  - Integrations: ListenBrainz, Last.fm, fanart.tv with own keys only. No Discord on mobile, no Lidarr.
  - About (version, licence, source link), Queue cache, and Palette settings (Q8).

### Phase 8: Genre mixes
- Replace the stub's `GenrePlaylistGenerator` with our own implementation, inside `packages/optional_features`. The interface does not change: `generate()` and `songsFor()` work through `GenrePlaylistSource`.
- Policy:
  - Pick the top genres from the most-played songs (with a fallback to the largest genres for new users).
  - Build 3–6 mixes with 40 songs each, mostly played songs plus some unplayed ones, at most 2 songs per album and spread across artists.
  - Choose cover songs that have artwork.
  - Use a daily seed so the mixes stay stable through the day.
- No "discovery" mixes, since those need the external catalogue.
- Pure Dart unit tests with a fake source. The private package's tests do not exist here; I write our own.
- The ID prefix `jellybox:genre-mix:` is internal and stored in the local database. I will keep it, so that IDs stay compatible within this fork's own versions. It is not user-visible.

### Testing against a real server
I will run **Navidrome locally** (the official binary, `ND_MUSICFOLDER` pointing at a few CC-licensed tracks with tags and covers), bound to `127.0.0.1`. Credentials stay in an untracked `.env.local`, and nothing is committed. I also need **one Subsonic server without OpenSubsonic extensions** to check the capability fallback; I will use a second instance or a stub, unless you can give me one.

## 4. Design screens mapped to routes and widgets

Legend: **E** = existing route or widget, restyled. **N** = new widget. **S** = skipped (reason given). **P** = partial (some parts skipped).

### 1 · Start and sign-in
| Screen | Status | Route / widget |
|---|---|---|
| Splash | E | `/` `InitialPage` |
| Sign in | E | `/login`, `/add-server` `LoginPage` (Subsonic-only) |
| Sign in · server found | E | `LoginPage` + `ServerProbeService` (URL probe, not UDP) |
| Sign in · error | E | `LoginPage` |
| Untrusted certificate | E | `CertificateTrustDialog` → `ConfirmDialog` style |
| Select library | E | `/library` `LibraryPage` |
| Select library · offline | E | `LibraryPage` offline state |

### 2 · Home
| Screen | Status | Route / widget |
|---|---|---|
| Home · full scroll | P | `/home` `HomePage`; the **Changelog bell is skipped** (Updatify removed) |
| Library and server switcher | E | `LibrarySelectorButton` → `ActionSheet` |
| Pinned / Pinned · empty | E | `PinnedItemsButton` sheet |
| Home · server unreachable | E | `OfflineNotice` / `OfflineBanner` |
| Home · manual offline mode | E | `ManualOfflineBanner`, `OfflineModeButton` |
| Home · notices and messages | P | Keep "Playing on…", section error + Retry, "refreshed" toast. **Skip "Version x is available / Download"** (update check removed). |
| Changelog | S | Updatify removed |
| Made for you · genre mix | E | `home/generated-playlist` `GeneratedPlaylistPage` (Phase 8 generator) |
| Instant mix | E | `instant-mix` `InstantMixPage` |
| On Repeat | E | `on-repeat` `OnRepeatPage` |
| Favourites / Favourite songs / Favourites · empty | E | `favourites`, `favourite-songs` |

### 3 · Browse and search
| Screen | Status | Route / widget |
|---|---|---|
| Albums · cards and A–Z, Albums · rows | E | `/browse` `BrowsePage` + `LetterRuler` → `AzIndex` |
| Sort albums | E | `SortMenuButton` → `PickerSheet` (Name, Album Artist, Date Added, Rating, Random; Rating only if `albumRatingSort`) |
| Artists | E | `BrowsePage` (no scope switch: Subsonic has only Album Artists) |
| Genres / Genre albums | E | `BrowsePage`, `genre` `GenreAlbumsPage` |
| Playlists and smart playlists | E | `BrowsePage` playlists tab |
| New playlist menu / Delete playlist | E | `ActionSheet`, `ConfirmDialog` |
| Songs | E | `BrowsePage` songs tab |
| Search · typing / results all / one category / nothing found | E | `search-results` `SearchResultsPage`, `SearchResultsSliver`, `SearchSongsSliver` |
| Browse · offline | E | offline state |

### 4 · Album and artist
| Screen | Status | Route / widget |
|---|---|---|
| Album · full scroll | E | `album` `AlbumPage` (mobile), `ResumeSetButton`, `DiscHeader`; there is no "similar albums" row on Subsonic |
| Album · unavailable offline | E | offline state |
| Album menu / Song menu | E | `ContextMenu` → `ActionSheet`; "View on MusicBrainz" kept |
| Add to playlist / New playlist | E | `PlaylistPickerSheet`, `CreatePlaylistForm` |
| Artist · full scroll | P | `artist` `ArtistPage`; **skip "Not in your library"** (catalogue cut) |
| Artist menu / Genre menu | E | `ActionSheet` |

### 5 · Not in your library and Lidarr: all skipped
Catalog artist, Catalog album · previews, Lidarr states, Add to Lidarr, Monitor artist notice, Lidarr not connected, Lidarr lookup, Search again: **S** (catalogue and previews cut, Lidarr later). The `catalog-artist` and `catalog-album` routes are removed. `CatalogSource` stays in the stub because the app's interfaces need it to compile.

### 6 · Playlists and smart playlists
| Screen | Status | Route / widget |
|---|---|---|
| Playlist / Playlist sort / Song in playlist / search and empty | E | `playlist` `PlaylistPage`, `PlaylistControls` |
| Playlist cover editor | E | `PlaylistCoverEditor` (font list per Q5) |
| Smart playlist / download note | E | `PlaylistPage` with `smart_playlist` widgets |
| Smart playlist editor / states and errors / Rule field / Choose values | E | `widgets/smart_playlist/*` |
| Save as playlist / Delete smart playlist | E | `ActionSheet`, `ConfirmDialog` |

The Rule field list contains "Plays on this device" and "Playlist". Both exist in `core/smart_playlists` today and stay.

### 7 · Player
| Screen | Status | Route / widget |
|---|---|---|
| Now playing | E | `/now-playing`, `MobileCoverScaffold`, `SwipeableArtwork` (blur removed) |
| Now playing · on another device | E | `PlayingElsewhereStrip` (Chromecast, DLNA or AirPlay only) |
| Lyrics · synced / loading, empty, error | E | `LyricsOverlay`, lyrics sources |
| Queue / Queue song menu | E | `NowPlayingQueueView` |
| Now playing menu | E | `ActionSheet` |
| Play on | P | `PlaybackTargetPicker`: **skip Link devices** ("Study laptop", "Living room TV", BETA) |
| Speaker group | S | Postponed |
| Play on · states | P | Keep "Connecting…" and "Nothing found / Scan again". **Skip** the continuity states ("Continuity not available", "Waking up", "different server", "Could not take over"). |
| Share device list | S | Sends data to the upstream developer |
| Sleep timer | E | `SleepTimer` |
| Landscape player / lyrics / queue | E | `LandscapePlayer` |

### 8 · Downloads
| Screen | Status | Route / widget |
|---|---|---|
| Downloads / in progress / empty | E | `/downloads` `DownloadsPage` |
| Downloaded album | E | `DownloadedAlbumView` |
| Delete download | E | `ConfirmDialog` |

### 9 · Settings: servers and connection
| Screen | Status | Route / widget |
|---|---|---|
| Settings | P | `/settings` `SettingsPage`; **drop "Link"** from the Connection subtitle; Support row per Q4 |
| Servers | E | `servers_settings` + `ServerAccounts` |
| Home address / Remote address | E | `ServerAddressSettings` |
| Log out of server | E | `ConfirmDialog` |
| Connection · full scroll | P | `connection_settings`; **skip the Link block** (Link, Link a TV, sync, What Link sees, hide continuity, car takes queue, device name) |
| Streaming quality / Cache limit / Empty cache / Clear image cache | E | `PickerSheet`, `ConfirmDialog` |
| Cloud sign in / Cloud connected / Link a TV / What Link sees / Device name | S | Cross-device sync cut |

### 10 · Settings: look, player, integrations, about
| Screen | Status | Route / widget |
|---|---|---|
| Home settings | E | `home_settings` |
| Interface / Pickers · interface | E | `interface_settings` (nine palettes; font list per Q5) |
| Player settings / Pickers · player | P | `player_settings`; "Blur of other lines" per Q3 |
| Integrations · full scroll | P | `integrations_settings`; **skip Lidarr**; **hide Discord** on mobile; fanart own keys only |
| Connect ListenBrainz / Connect Last.fm | E | existing forms |
| Connect Lidarr | S | Postponed |
| fanart.tv keys | P | `FanartKeysForm`. The text "Leave both empty to go back to Link" becomes "Leave empty to turn fanart.tv off". |
| Support | ? | Q4 |
| About | P | `about_settings`; **drop the analytics opt-out and Changelog**; keep version, "Based on JellyBox Player · AGPL-3.0" and the source link (URL from Q2) |
| Palette settings | ? | Q8 (`/settings/palette`, a debug tool) |
| Queue cache | E | `queue-cache` `QueueCachePage` |

**Count:** 115 screens.
- **Skipped in full (17):** Changelog; the 8 catalogue/Lidarr screens; Speaker group; Share device list; Connect Lidarr; and 5 cloud/Link screens (Cloud sign in, Cloud connected, Link a TV, What Link sees, Device name).
- **Partial (11):** Home · full scroll, Home notices, Artist, Play on, Play on · states, Settings, Connection, Player settings, Integrations, fanart.tv keys, About.
- **Waiting on your answers (2):** Support (Q4) and Palette settings (Q8).
- **Built as designed:** the remaining 85, restyled from existing code.

## 5. Problems spotted in the design

These come from reading the HTML. Nothing was rendered.

- **Touch targets**: 175 buttons are 36 px and 28 are 28 px (chips, ⋯, sort and close buttons). I will keep the visual size and extend the hit area to 44 px.
- **Tiny text**: one 9 px label and ten 10 px labels (badges, the A–Z index). The minimum will be 11 px, and the text will scale with the system setting.
- **Fixed heights**: rows and headers use fixed heights and absolute positioning (64 of 115 files). With text scaled to 130 % or more they would clip, so the Flutter version uses minimum heights, not fixed ones.
- **Sheet backdrop**: the sheets are drawn over a copy of Home. I treat that as a backdrop only; a sheet sits over whatever screen opened it.
- **Placeholder text** in the design: `[App name]`, `[your support address]`, `[your community link]`, `[Your fork's artwork lookup policy]`, `[Release notes]`. These need your values (Q2, Q4) or get dropped.
- **Light palettes**: the Now playing screens use white text over cover art. Where the text sits on art (not on the background), it keeps a fixed light-on-scrim treatment in every palette. Without the scrim, light palettes would fail contrast.
- **"Blur of other lines"** (lyrics) contradicts the no-blur rule (Q3).

## 6. Features in the app that are missing from the design (please confirm)

| Feature (mobile) | Today | Proposal |
|---|---|---|
| Discord rich presence | Settings toggle; works only on desktop | Hide on mobile (it cannot work there) |
| Volume slider while casting | Hardware buttons and `VolumeHud`; desktop has a slider | The design has a volume control only in Speaker group (postponed). Keep the hardware buttons and HUD for cast volume. |
| Song ratings (stars) on rows | `RatingStars` | The design shows stars on Now playing only, plus a "Hide song ratings" toggle. Keep that. |
| `/settings/dev-queues` (debug page) | Debug builds | Keep in debug builds only, unstyled |
| Swipe to change track on the artwork | `SwipeableArtwork` | Keep (gesture, no visual change) |
| Vinyl pull-to-refresh | `VinylPullToRefresh` | Replace with the standard refresh indicator in accent colour. The design shows none. |

## 7. Open questions

1. **Desktop and TV**: remove (recommended) or keep compiling? See §2.
2. **Identity**: app name, icon, iOS bundle ID, Android application ID, iOS App Group, deep-link scheme, and the source-code URL for About. Also: iPhone only, or iPad too?
3. **Lyrics "Blur of other lines"**: drop the setting (my default), or turn it into a non-blur "dim other lines" setting?
4. **Support screen**: drop it (keep only "Send the app log" under About, which is my default), or keep it with your own e-mail and links?
5. **Fonts**: Manrope only (my default; Gilroy, Inter, Onest, Montserrat and Archivo removed, and the App font picker and the cover editor's font row hidden), or keep the four extra fonts the design lists for the picker and covers?
6. **Animated covers (`artwork.m8tec.top`)**: keep, opt-in and off by default (my default); keep as it is today; or remove?
7. **Palette colours**: may I derive on-accent and error for the eight non-default palettes as in §0.1?
8. **Palette settings page**: a developer tool in the design's About section. Keep it (debug builds only) or drop it?
9. **Test server**: is a local Navidrome acceptable, or do you have one I should use?

## 8. Risks

- **iOS, CarPlay, widgets and Android Auto** cannot be built or run on this Linux machine. iOS builds are unverified until you or CI build them on macOS. CarPlay and Android Auto are covered only by the existing unit tests.
- **Casting** (Chromecast, DLNA, AirPlay) cannot be verified without devices. Unit tests only.
- **The l10n migration** touches nearly every widget, so merge conflicts with upstream will be heavy. This fork will effectively diverge from upstream.
- **`build_runner`** regeneration after deleting the DTOs may churn the generated files; I will commit the generated code separately.
- **The private `optional_features`** is gone for good. Any upstream behaviour that depended on it (UPnP quirks, generated mixes) stays at the stub level unless we implement it ourselves (Phase 8 covers the mixes only).
- **Removing `serverType`** from the stored-account JSON could break reading accounts written by earlier builds of this fork. I keep the field readable.
