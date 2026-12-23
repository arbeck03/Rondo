# Build Rondo v2

You are working on **Rondo**, my Flutter Android player for Navidrome and other Subsonic servers (github.com/arbeck03/rondo). I have a finished redesign of the whole app. Your job is to build all of it, **in a copy of the repo**.

## The design

**https://claude.ai/artifact/Wj4gFb9Jgx59GoWNA7DYBw**

It is a private design canvas called "Rondo, rethought", id `f0b8867d-d74f-4231-9677-a2d16cac9c76`. Read it with your Claude artifact tools, signed in to my account: list its files, then read them. A plain web fetch won't open it.

- `project/canvas.json` lists the pages and boards.
- `project/<Board>.dc.html` is one board, with the exact sizes, colours, icons (inline SVG) and wording. `{{name}}` is a value filled in by the small script at the end of the file.
- The table "All boards" at the end of this prompt says what each board is and which Dart files it touches.
- Skip the page "Set aside" (id `aside`). Nothing on it gets built.

Only read the canvas, never change it. Save the boards you use into `design/v2/` in the copy, with a note of the canvas version, so you can keep working without the link. If I put `rondo-v2-design.zip` next to the repo, it has the same boards as ready-made pictures (`shots/`) and plain HTML; unzip it in the copy.

If you can't open the canvas and there is no zip, stop and tell me. Don't build from imagination.

The new design replaces the older boards in `design/screens` and `design/tablet` wherever they disagree. Leave the old files where they are.

## Work in a copy

**Never change my original repo folder.** No edits, no branches, no commits, no stash, no `flutter clean`, no build in it. You may only read it.

1. Find the original folder and run `git status` there. If it has changes that aren't committed, tell me what they are in one line and go on without them.
2. Make the copy beside it. From the original's parent folder:
   `git clone --no-hardlinks <original folder> rondo-v2-work`
   If that name is taken, choose another. Don't overwrite anything. If there is no local folder, clone from GitHub instead.
3. In the copy, remove the connection back, so nothing can be pushed by mistake: `git remote remove origin`.
4. In the copy, create the branch `rondo-v2`.
5. From here on, every command runs inside the copy. Check with `pwd` and `git remote -v` (it must print nothing) before your first commit and at the start of every phase.

Signing keys and other ignored files aren't in the copy. Don't bring them over. Build debug versions only. Don't install a build over the Rondo on my phone or uninstall it, because that can delete my downloads and history. The debug build already has its own application id (`.debug`), so it installs next to it.

At the end the copy stays where it is. I decide when and how it goes into the real repo.

## Before you write code

All of this happens in the copy.

1. Read `README.md`, `docs/redesign-plan.md`, `docs/recommendations-v2-plan.md`, `docs/catalog-lidarr-plan.md`, `pubspec.yaml`, and `test/presentation/themes/style_rules_test.dart`.
2. Read "All boards" below, then the boards `Kit`, `RingUse`, `Map`, `Now`, `Home`, `Library`, `Search`, `Settings`.
3. Run `flutter analyze` and `flutter test`. Write down what already fails, so you don't blame yourself for it later.
4. Write `docs/v2-progress.md`. It holds: a list of every action, menu item, setting and route in the app today with the place it gets in v2; a checklist of all boards; the baseline test result; decisions you made. Update it after every phase. If you lose context, read it first and carry on from there.

## Rules that hold everywhere

**Nothing gets lost.** This is a new look plus new features, not a smaller app. If the app can do something today and no board shows it, keep it and put it in the closest fitting menu or settings page. That includes Instant mix, Learn from my listening, Your taste, Animation speed, the halo, hiding ratings, tinted album pages, palettes, queue cache, and the dev pages.

**Never fake data.** Every number, reason and label on screen has to come from something the app really knows. If the data isn't there, leave that line out. Some lines on the boards go further than today's data: "Same key as the last song", the Calm to Loud slider, "Bus" in the journal. Check what the server sends before you build these. As far as I know, there is no key or tempo in the Subsonic data Rondo parses today.

**Don't show controls that do nothing.** See "Drawn but maybe missing" below.

**The look:**
- Black background. `#14171A` only for the bar and sheets. `#22272C` for fields and quiet buttons.
- Ice blue means "on": playing, saved, loved, connected, switched on. Never decoration.
- The main button is white with black text. One per screen.
- Player controls are plain shapes. No circle, square or grey box behind play, previous, next, shuffle or repeat. I have rejected that twice.
- The ring with a dot, from the logo, is the shape for progress through something: an album, a timer, a download, a trip. Song position stays a straight line.
- Covers are always in full colour, also for music I don't own.
- No blur outside lyrics. A test enforces it.
- Loading shows the shape of the page, not a spinner.

**Palettes stay.** Boards show Black & Ice. All palettes in `ColorTheme` must keep working, light ones too, so take colours from `AppPalette` and never write a hex value in a widget. Update the Black & Ice values from "Sizes and colours" below. Add a token only when the existing ones can't express the role.

**Text.** New strings go through `lib/l10n/intl_en.arb` like the existing ones. Use the wording on the boards. Text in [square brackets] is a placeholder: real lyrics, real changelog.

**Accessibility.** Touch targets of 48 dp, a label on every icon button, 4.5:1 contrast for text, layouts that survive 200% text size, reduced motion respected.

**Safety.** Never commit a server address, login or key. No new analytics. A new network host needs a row in the README table and on the Privacy page. Database changes need a migration that keeps play history, downloads, pins and resume points, and a test for it.

## Not in this version

Don't build these: loop a passage, moments, a screen at the end of an album, saving the queue, a driving mode, and anything that treats albums as "records", "sides" or a "shelf". The word is always album. No "Try it like you'd say it" section on the search page.

## Phases

Finish a phase, check it, commit it, update `docs/v2-progress.md`, then go on to the next one without waiting for me. Each phase must leave a working app. Use small commits.

### 1. Shared parts

Tokens, type scale, Onest as the default font for new installs (keep the font people already chose). Then in `presentation/design/`: buttons, chips, segmented control, fields, rows, switches, sheets, dialogs, notices, empty states, icons, the ring, and the bar.

The bar is one rounded block, 12 dp from the sides: mini player on top, a thin progress line, three tabs below (Home, Library, Search). Without a song it is only the tabs. Lists scroll behind it and need enough bottom padding.

Four tabs become three. Downloads moves into Library, Settings opens from Home. Migrate the "Default start page" setting for people who had Downloads or Settings there. Android's back button and links from the widget and notification must still land in the right place.

### 2. Player

`Now`, `Lyrics`, `LyricsNone`, `Queue`, `PlayOn`, `Group`, `Casting`, `Sleep` (three modes), `SongMenu`, `FileInfo`, `Land`, `LandLyrics`.

The bar in the player has Lyrics, Play on, Sleep, Queue, Saved. Infinite playback is a switch inside the queue, between what I queued and what Rondo adds. Swiping the cover, volume keys, crossing between phone and speaker, and the resume logic must work as before.

### 3. Library, playlists, artist, album

`Library`, `Wall`, `Rows`, `Artists`, `Playlists`, `Songs`, `Genres`, `Genre`, `SortView`, `Favourites`, `Artist`, `ArtistMenu`, `Playlist`, `PlaylistEdit`, `AddTo`, `NewList`, `NewPlaylist`, `Smart`, `SmartEdit`, `RuleField`, `CoverEdit`.

There is no board for my own album page, on purpose. Keep its layout and everything it does, and restyle it with the shared parts from phase 1 so it belongs with the rest.

Wall view: covers edge to edge, no text. Give every cover a spoken label and show the title on long press. Remember the view per tab.

### 4. Search and music I don't own

`Search`, `Results`, `Ask`, `NoResults`, `CatArtist`, `CatAlbum`, `Get`, `GetNone`, `OnTheWay`.

- **Playing songs I don't own:** Octo ready means they play in full. Otherwise use the 30-second preview if it is switched on. Otherwise show the list without play buttons. The line under "Songs" says which one it is.
- **Lyrics search:** search the lyrics already stored on the phone. If the server can search lyrics, use that too. Don't download the whole library's lyrics to do this.
- **Plain words:** a small local parser, no AI service. It understands genre, year and decade, length, rating, favourite, play count, last played, date added, and "loud" or "quiet" only if ReplayGain covers most of the library. Turn the words into the existing `SmartRules`, show what was understood as chips I can remove, and offer "Keep as playlist". If it understands nothing, do a normal search and don't mention it.
- **On the way:** one list of what Lidarr is getting, from the existing import watcher, plus albums I asked Rondo to remember. The remembered list is local and works without Lidarr.

### 5. First run and Octo

`Welcome`, `Address`, `AddressError`, `SignIn`, `SignInError`, `Certificate`, `Octo`, `OctoError`, `OctoPassword`, `PickLib`, `NoServer`.

Setup has four steps: address, sign in, Octo, libraries. The Octo step is new:
- It comes after sign in, because Octo uses the same account.
- Show it only when `OctoState.supported` is true. Otherwise there are three steps and the progress marks show three.
- "Test and connect" calls the existing `octoProvider.notifier.save(...)`. `ready` shows "Octo answered" and Continue, `unavailable` shows `OctoError`, `needsPassword` shows `OctoPassword`.
- The address must start with `https://`, as it does today.
- "Skip for now" is always there, saves nothing, and never comes back to nag. Octo can be set up later in Settings, Connections (`OctoSet`).
- Adding a second server goes through the same step, with settings kept per server and user as today.

### 6. Settings, states, tablet, widgets

`Settings`, `Servers`, `EditAddress`, `LogOut`, `Sound`, `Quality`, `Storage`, `ClearCache`, `Look`, `HomeRows`, `Integrations`, `Connect`, `OctoSet`, `Privacy`, `About`, `Update`, `Switcher`, `Loading`, `NoServerNow`, `NotSaved`, `Broken`, `Notices`, `TabletHome`, `TabletNow`, `Widgets`.

- Check the list in `docs/v2-progress.md`: every setting that exists today must have a place.
- Privacy: one list of hosts in code, used by this page. Store only the time of the last contact, on the phone. "Cut everything but my server" switches off every outside service at once. Say what will stop working before it does, and make it possible to switch back.
- Tablet: only Home and the player are drawn. Give the other tablet pages the same parts and keep their two-pane layouts.
- Widgets: restyle the existing one first, then add the others.

### 7. Home

`Home`, `ComesBack`, `HomeOffline`, `HomeNew`, `Mix`, `Journal`, `Year`. Build everything that is drawn.

**Where you left off** uses the existing resume points. The ring shows how far into the album I am.

**Comes back** is a set of plain rules over the play history on the phone. Each one gives an album and the true reason for it:

| Reason | Rule to start from |
|---|---|
| A year ago today | Played on this date in an earlier year, within 3 days |
| Not since June | At least 8 plays, none in the last 120 days |
| 9 times in May, then never | At least 5 plays in one month, none in the 60 days after |
| You always play it in winter | Played in the same season in at least 2 years, and it is that season now |
| Never finished | Started and stopped before the last two songs, at least 14 days ago |
| Goes with what's on | Same artist or close genre as today's listening, not played in 60 days |

Count an album as played when at least half of its songs were played in one sitting. Show an album once, under its strongest reason. No more than two of the same kind in a row, no album played in the last 7 days. Keep the list stable for a day. Offline, show only saved albums. With too little history, show fewer or hide the row. Never pad it with random albums. Put the rules in plain Dart classes with tests and a fixed clock.

**Mix:** built on the existing recommender. Each song shows its strongest reason, taken from the score that really picked it. Removing a song counts as a skip.

**Journal and Your year:** from local history, no account needed. Hours are the added lengths of the played songs. Colours come from the covers. If history starts mid-year, say since when it counts. ListenBrainz statistics stay available from here for people who connected it.

Respect "Arrange Home". Offline it must open instantly from what is stored.

### 8. On this phone and library check-up

`Offline`, `Pack`, `Saving`, `SaveRules`, `RemoveSave`, `OfflineNone`, `Health`, `HealthFix`.

- **Pack for a trip:** hours away gives the amount of music. Fill it from the chosen sources, show the size and free space before starting, use the existing downloader, survive an app restart. "Remove it all when I'm home" removes only what this pack added, never something I saved myself.
- **Save rules:** respect Wi-Fi only and the size limit. Automatic saving may only delete what it saved itself.
- **Check-up:** scan in the background, in pages, without hammering the server. It never changes files. A cover chosen here is stored on the phone.

## Drawn but maybe missing

I drew these controls without checking that the app can do them. Look first:

- Sound: Crossfade, Stop when headphones are unplugged, Skip buttons, Per song or Per album volume.
- Quality: mobile data used this month.
- Storage: choosing where files go.
- Look: Launcher icon, Larger covers in lists.
- Rule fields that are not in `SmartField`.

If the app does it already, connect it. If it is small and safe to add, add it with a test. If it is not, as I expect for crossfade, leave the control out and list it in `docs/v2-progress.md` under "Left out", with the reason.

## Checking your work

After each phase:

1. `dart run build_runner build` if you touched generated code, then `flutter analyze` and `flutter test`. Nothing new may fail. If a test checks the old look, update it. Don't delete a test to get it green.
2. Add widget tests for new screens and unit tests for new logic (Comes back, the word parser, pack size, save rules, the Octo step).
3. Compare each screen with its board. If you have an emulator, take screenshots at 411 × 854. If not, use golden tests at that size with Onest loaded. Fix what differs in size, spacing, colour and wording.
4. Try each screen with a long title, no cover, an empty list, no connection, a light palette, and 200% text.
5. Tick off the boards in `docs/v2-progress.md`.

## When to stop and ask me

Only for these:
- a change that would lose or rewrite user data
- a new package, or a new outside service
- a board that can't work with what the server offers, where leaving a part out isn't enough

For everything else, choose the simpler option, write it down in `docs/v2-progress.md`, and keep going.

Stay in the copy. Don't push, don't merge into `main`, don't change the version number, and don't make a release. When all phases are done, give me: the path of the copy, what works, what you left out and why, what I should try on my phone first, and the test results.

Start now with "Work in a copy", then "Before you write code", then phase 1.

---

## Sizes and colours

Black & Ice. Sizes in dp, type as [size, weight, letter spacing]. Other palettes fill the same roles through `AppPalette`.

```json
{
 "color": {
  "background": "#000000",
  "surface": "#14171A",
  "raised": "#22272C",
  "divider": "#23282D",
  "track": "#343B41",
  "text": "#F3F6F8",
  "muted": "#A9B2BA",
  "placeholder": "#8D969E",
  "chevron": "#6B747C",
  "accent": "#7FD6FF",
  "onAccent": "#03202E",
  "error": "#FF8A80",
  "sheetHandle": "#4A535B",
  "scrim": "rgba(0,0,0,0.68)"
 },
 "roles": {
  "primaryButton": "text fill, background-coloured label",
  "quietButton": "raised fill, text label",
  "accent": "only for something that is on, playing, saved, loved or connected",
  "destructive": "error-coloured label, no fill"
 },
 "font": {
  "family": "Onest",
  "artistName": [
   46,
   600
  ],
  "pageTitle": [
   32,
   600,
   "-0.03em"
  ],
  "playerTitle": [
   28,
   600
  ],
  "sheetTitle": [
   22,
   600,
   "-0.02em"
  ],
  "section": [
   20,
   600,
   "-0.02em"
  ],
  "rowTitle": [
   16,
   600
  ],
  "menuRow": [
   16,
   500
  ],
  "button": [
   15,
   600
  ],
  "chip": [
   14,
   600
  ],
  "second": [
   13,
   400
  ],
  "numbers": "tabular"
 },
 "size": {
  "pageMargin": 20,
  "songRow": 62,
  "row": 64,
  "menuRow": 52,
  "settingsRow": 60,
  "touch": 48,
  "button": 48,
  "buttonLarge": 56,
  "chip": 38,
  "field": 54,
  "tile": 166,
  "rowCover": 46
 },
 "radius": {
  "bar": 26,
  "sheet": 30,
  "chip": 19,
  "field": 16,
  "cover": 10,
  "rowCover": 8,
  "button": "half the height"
 },
 "bar": {
  "sideMargin": 12,
  "bottomMargin": 22,
  "note": "mini player on top, progress line on the divider, three tabs under it"
 }
}
```

## All boards

A board called `Now` is the file `project/Now.dc.html`. Phone boards are 411 × 854, and 1 px on a board is 1 dp.

**look** = the feature exists, change how it looks. **new** = build it. Paths are under `lib/src/presentation/` unless the file name says otherwise (`*_provider.dart` is in `domain/providers/`). Check them; this table was made from version 1.2.6 (commit 43cec39).

Music, names, numbers and addresses on the boards are invented. Text in [square brackets] is a placeholder.

### The idea

| Board | File | Kind | Today in the code | Notes |
|---|---|---|---|---|
| Music comes back | `Main` | guide |  |  |
| The ring | `RingUse` | guide |  | Where the ring is used. |
| The map | `Map` | guide |  | Where everything lives now. |
| The kit | `Kit` | guide |  | Colours, type, buttons, controls. |
| The plan | `Plan` | guide |  | Order of work. |

### Listening

| Board | File | Kind | Today in the code | Notes |
|---|---|---|---|---|
| Now playing | `Now` | look | widgets/bottom_player.dart, player_controls.dart, position_slider.dart | No boxes behind controls. Five tools in the bar. |
| Lyrics | `Lyrics` | look | widgets/lyrics_overlay.dart | Keep size, alignment and blur settings. |
| Queue | `Queue` | look | widgets/now_playing_queue_view.dart | Infinite playback switch sits where `_InfinitePlayDivider` is. |
| Play on | `PlayOn` | look | widgets/playback_target_picker.dart | Phone, Cast, DLNA, Android output switcher. |
| Speaker group | `Group` | look | widgets/playback_target_picker.dart, speaker_groups_provider.dart | Keep the existing group rules. |
| Playing on a speaker | `Casting` | look | widgets/bottom_player.dart, external_playback_provider.dart |  |
| Sleep timer | `Sleep` | look | widgets/sleep_timer.dart, sleep_timer_provider.dart | Tap Songs and Clock on the board for the other two modes. Same three modes and limits as today. |
| Song menu | `SongMenu` | look | song actions sheet, design/sheets.dart | Rows not drawn (Instant mix, Edit cover, View on…, etc.) stay, below the drawn ones. |
| Lyrics: other states | `LyricsNone` | look | widgets/lyrics_overlay.dart | Four states stacked on one board for reference; show one at a time. |
| About this file | `FileInfo` | new | new sheet; server_files_provider.dart | Show only fields the server returns. |
| Landscape | `Land` | look | widgets/landscape_player.dart |  |
| Landscape lyrics | `LandLyrics` | look | widgets/landscape_player.dart, singer_view.dart |  |

### Home

| Board | File | Kind | Today in the code | Notes |
|---|---|---|---|---|
| Home | `Home` | look | pages/home_page.dart, resume_points_provider.dart, home_sections_provider.dart | Comes back is new. |
| Comes back | `ComesBack` | new | new page; play_history_database.dart | Rules in phase 7. |
| Journal | `Journal` | new | replaces the entry to pages/stats_page.dart | Keep every ListenBrainz statistic reachable from here. |
| Your year | `Year` | new | new page; play_history_database.dart |  |
| Server and library | `Switcher` | look | widgets/library_selector_button.dart, server_accounts.dart, manual offline |  |
| Home with no server | `HomeOffline` | look | pages/home_page.dart, widgets/offline_banner.dart |  |
| Home on day one | `HomeNew` | new | pages/home_page.dart | Shown while there is no play history. |
| A mix that explains itself | `Mix` | new | pages/generated_playlist, pages/instant_mix, core/recommendations | Reasons must be true. See "Never fake data". |
| New version | `Update` | look | widgets/app_update.dart | Bracketed lines are placeholders for the real changelog. |

### Playlists

| Board | File | Kind | Today in the code | Notes |
|---|---|---|---|---|
| Playlist | `Playlist` | look | pages/playlist_page.dart, widgets/playlist_controls.dart |  |
| Playlist, editing | `PlaylistEdit` | look | pages/playlist_page.dart | Multi-select is new if it is missing. |
| Add to a playlist | `AddTo` | look | widgets/playlist_picker_sheet.dart |  |
| New playlist, which kind | `NewList` | look | widgets/create_playlist_form.dart, smart_playlist/ |  |
| New playlist, name | `NewPlaylist` | look | widgets/create_playlist_form.dart |  |
| Playlist with rules | `Smart` | look | widgets/smart_playlist/, smart_playlists_provider.dart |  |
| Rules editor | `SmartEdit` | look | widgets/smart_playlist/ |  |
| Pick a rule | `RuleField` | look | widgets/smart_playlist/, core/smart_playlists/smart_rules.dart | Show the fields in `SmartField`. Drop drawn ones that do not exist (Skips, Finished, Lyrics, Speed, Bitrate, On this phone, Folder). |
| Cover maker | `CoverEdit` | look | widgets/playlist_cover_editor.dart |  |

### Library

| Board | File | Kind | Today in the code | Notes |
|---|---|---|---|---|
| Library, albums | `Library` | look | pages/browse (BrowsePage) | Hearts opens Favourites, arrow opens On this phone. |
| Library, the wall | `Wall` | new | pages/browse | A third view next to covers and list. |
| Library, compact A to Z | `Rows` | look | pages/browse, widgets/letter_ruler.dart |  |
| Library, artists | `Artists` | look | pages/browse |  |
| Library, playlists | `Playlists` | look | pages/browse |  |
| Library, songs | `Songs` | look | pages/browse, widgets/song_list_sliver.dart |  |
| Library, genres | `Genres` | look | pages/browse, design/genre_art.dart |  |
| One genre | `Genre` | look | pages/genre_albums_page.dart | Unplayed row is new. |
| Sort and view | `SortView` | look | widgets/sort_menu_button.dart, items_filter_provider.dart |  |
| Favourites | `Favourites` | look | pages/favourites_page.dart, favourite_songs_page.dart |  |
| Artist | `Artist` | look | pages/artist/mobile_artist_page.dart, artist_parts.dart | Popular and Discography pages stay. |
| Artist menu | `ArtistMenu` | look | artist actions sheet | "Tell me about new albums" is only shown with Lidarr. |

### Search

| Board | File | Kind | Today in the code | Notes |
|---|---|---|---|---|
| Search | `Search` | look | widgets/search/, search_history_provider.dart |  |
| Search results | `Results` | look | pages/search_results_page.dart, search_ranking_provider.dart | The Lyrics tab is new. |
| Search in plain words | `Ask` | new | new parser in core/search | Reached by typing in the normal search field. No suggestions section on the search page. |
| Nothing found | `NoResults` | look | pages/search_results_page.dart, catalog_provider.dart |  |

### Not yours yet

| Board | File | Kind | Today in the code | Notes |
|---|---|---|---|---|
| Artist you don’t own | `CatArtist` | look | pages/artist/mobile_catalog_artist_page.dart, widgets/not_in_library_badge.dart | Covers in full colour. |
| Album you don’t own | `CatAlbum` | look | pages/catalog/catalog_album_page.dart | Covers in full colour. The line under Songs says what really happens: Octo, preview, or nothing. |
| Get an album | `Get` | look | widgets/lidarr_add_sheet.dart |  |
| On the way | `OnTheWay` | new | new page; lidarr_provider.dart, lidarr_import_watcher.dart | "Remember it" is a local list. |
| Get an album, problems | `GetNone` | look | widgets/lidarr_add_sheet.dart | Three states stacked on one board; show one at a time. |

### On this phone

| Board | File | Kind | Today in the code | Notes |
|---|---|---|---|---|
| On this phone | `Offline` | look | pages/downloads_page.dart | Moves from a tab into Library. |
| Pack for a trip | `Pack` | new | new page; download_manager_provider.dart |  |
| Saving to the phone | `Saving` | look | pages/downloads_page.dart, download_activity_provider.dart |  |
| What gets saved | `SaveRules` | new | download_manager_provider.dart, forward_cache_provider.dart |  |
| Remove from phone | `RemoveSave` | look | design/dialogs.dart, sheets.dart |  |
| Nothing saved yet | `OfflineNone` | look | pages/downloads_page.dart |  |

### First run

| Board | File | Kind | Today in the code | Notes |
|---|---|---|---|---|
| Welcome | `Welcome` | look | pages/login_page.dart |  |
| Where is your server? | `Address` | look | pages/login_page.dart, discovered_servers_provider.dart |  |
| Address, no answer | `AddressError` | look | pages/login_page.dart, widgets/server_url_field.dart |  |
| Sign in | `SignIn` | look | pages/login_page.dart | Keep every sign-in way the app has now. |
| Sign in, wrong password | `SignInError` | look | pages/login_page.dart |  |
| Unknown certificate | `Certificate` | look | widgets/certificate_trust_dialog.dart |  |
| Octo server | `Octo` | new | new step; octo_provider.dart, widgets/octo_settings.dart | After the test it shows "Octo answered". |
| Octo, no answer | `OctoError` | new | new step; octo_provider.dart | Status `unavailable`. |
| Octo, password refused | `OctoPassword` | new | new step; OctoPasswordForm | Status `needsPassword`. |
| Pick libraries | `PickLib` | look | pages/library_page.dart, libraries_provider.dart |  |
| No server yet | `NoServer` | new | pages/login_page.dart | Offer the demo only if Navidrome's public demo still works. |

### Settings

| Board | File | Kind | Today in the code | Notes |
|---|---|---|---|---|
| Settings | `Settings` | look | pages/settings/settings_page.dart | Opens from Home and from the server sheet, no longer a tab. |
| Servers | `Servers` | look | settings/servers_settings.dart, widgets/server_accounts.dart |  |
| Away address | `EditAddress` | look | widgets/server_address_settings.dart |  |
| Log out | `LogOut` | look | settings/servers_settings.dart |  |
| Sound | `Sound` | look | settings/player_settings.dart | See "Drawn but maybe missing". |
| Quality and data | `Quality` | look | settings/connection_settings.dart | Monthly mobile use is new. |
| Storage | `Storage` | look | settings/connection_settings.dart, queue_cache_page.dart |  |
| Clear recent listening | `ClearCache` | look | queue_cache_page.dart |  |
| Look | `Look` | look | pages/color_pallete_page.dart, settings/interface_settings.dart | Show all palettes in `ColorTheme`, not only the nine drawn. |
| Arrange Home | `HomeRows` | look | settings/home_settings.dart | Drag to reorder. |
| Connections | `Integrations` | look | settings/integrations_settings.dart | Titled Connections. |
| Octo settings | `OctoSet` | look | widgets/octo_settings.dart |  |
| Connect a service | `Connect` | look | widgets/lidarr_connect_form.dart and the other connect forms |  |
| Who Rondo talks to | `Privacy` | new | new page; hosts from the README table | Last contact time per host, kept on the phone. |
| Library check-up | `Health` | new | new page; core/smart_playlists candidate scan |  |
| Check-up, missing covers | `HealthFix` | new | new page; musicbrainz_provider.dart, playlist_covers_provider.dart | A cover chosen here is local to Rondo. |
| About | `About` | look | settings/about_settings.dart, changelog_sheet.dart |  |

### When things go wrong

| Board | File | Kind | Today in the code | Notes |
|---|---|---|---|---|
| Loading, no spinner | `Loading` | look | widgets/shimmer.dart |  |
| Server unreachable | `NoServerNow` | look | design/states.dart |  |
| Album not on phone | `NotSaved` | new | design/states.dart, download_manager_provider.dart | "Save when I'm home" queues the download for the next connection. |
| Something failed | `Broken` | look | design/states.dart |  |
| Notices and undo | `Notices` | look | widgets/top_messenger.dart, design/states.dart | Moves from the top to just above the bar. |

### Tablet and widgets

| Board | File | Kind | Today in the code | Notes |
|---|---|---|---|---|
| Tablet, Home | `TabletHome` | look | tablet/, pages/home_page.dart | Rail keeps `TabletLayout` breakpoints. |
| Tablet, player | `TabletNow` | look | tablet/ |  |
| Home screen widgets and notification | `Widgets` | new | NowPlayingWidget.kt, res/layout/widget_now_playing.xml, core/home_widget | One widget exists today. The others are new. |
