# Rondo v2: progress

Read this first after losing context. The brief is `docs/v2-brief.md`; the boards are in `design/v2/` (canvas version in its README).

## Phases

- [x] 1 Shared parts
- [x] 2 Player
- [x] 3 Library, playlists, artist, album
- [x] 4 Search and music I don't own
- [x] 5 First run and Octo
- [x] 6 Settings, states, tablet, widgets
- [x] 7 Home
- [x] 8 On this phone and library check-up

## Fixes after the first build (2026-12-24)

Boards read again: canvas version `1798112686-8c08`.

- Artist page, "You play these most" (`ArtistSongs`): rows of 52 (`SongRowView.compact`, only used there) and a heading of 44. The second line names every artist of the song. Saved and kept marks sit on the right.
- Genres (`Genres`): rows of 50 without lines. `genreCoversOf` chooses the covers from the songs the phone already has, going from the genre with the most albums down, so the choice doesn't change with the sort order and asks the server nothing.
- Home (`HomeV1`, `HomeV1Full`): the rows of version 1 in its order, with its settings, stored values and defaults.
  - Off until switched on in Settings, Home: Where you left off, Comes back, On the way, Kept on Home, Genres.
  - The order is stored under a new name (`home_rows`), so an order chosen in the first v2 build is forgotten.
  - `pinsEnabled` shows the pin button, `offlineModeToggle` the offline button; both are switches in Settings, Home.
  - Recent releases have no box, so "Colour cards from cover art" (`recentReleasesTinted`) is gone. The date shows only when the server sends a day and a month, and it isn't in the future.
  - The line under a mix (`mixReason`) comes from its rule. Daily Mix has none.
  - Offline there is only the notice, as in version 1, with a way to the address for away.
  - `HomeNew` still greets someone who has played nothing yet.
  - Drift was built later: see the last chapter.
- Other rows, measured on every board test at 411 wide: only the chosen order in the sort sheet was too tall (60, now 50), because its button stood inside the padding of `RadioRow`. A numbered album song is 56 where `CatAlbum` has 54, within the 2 allowed.

## Baseline (commit 34ea431, before any change)

- `flutter analyze`: 681 issues: 640 info, 41 warnings, 0 errors.
- `flutter test` (without `test/smoke`), run in two halves at the same time: two failures:
  - `test/domain/playback/local_playback_target_test.dart`: "keeps retrying a queue that was meant to play" (expected 4 attempts, got 3; it depends on timing).
  - `test/presentation/tablet/tablet_pages_test.dart`: "Playlist: cover and controls left, songs right".

## Where the copy comes from

Cloned from the `fork-plan` checkout at 34ea431, because it holds the newest phone work. Not in the copy: uncommitted changes there in 10 files plus 3 new test files (popular tracks and Octo), and the local branches `fork/offline-likes-queue` (9 commits) and `fork/phone-covers` (3 commits).

## Where everything goes

### Pages (routes)

| Today | In v2 |
|---|---|
| home | Home tab |
| browse | Library tab |
| browse, search opened from the bar | Search tab (own page and branch) |
| downloads (tab) | "On this phone", opened from the arrow in Library |
| settings (tab), settingsSection | Settings, opened from Home and the server sheet |
| palette | Settings, Look |
| queueCache | Settings, Storage (also About, as today) |
| tasteProfile | Settings, Sound, "Your taste"; also from Mix |
| devQueues | stays a route without a link, as today |
| login, addServer, library | First run; Settings, Servers |
| album, artist, artistPopular, artistDiscography, genre, playlist | same pages, restyled |
| catalogArtist, catalogAlbum | same pages, boards `CatArtist`, `CatAlbum` |
| favourites, favouriteSongs | the heart in Library; Home row |
| onRepeat, generatedPlaylist, instantMix | Home, Mix |
| stats (ListenBrainz) | from Journal and Your year |
| searchResults | Search |

### Menu actions (`context_menu.dart`)

Every entry of `ContextMenuEntry` stays. Drawn rows come first, the others below them in today's order.

| Action | In v2 |
|---|---|
| play, resume, playNext, addToQueue, addToPlaylist, like, download, goToArtist, goToAlbum | item menu, drawn rows |
| instantMix, genreMix, pin, metadataLinks, editCover | item menu, below the drawn rows |
| removeFromQueue | swipe in Queue, and the menu there |
| removeFromPlaylist | playlist song menu; PlaylistEdit |
| editSmartRules, saveSmartAsPlaylist, deleteSmartPlaylist, deletePlaylist, removeMix | playlist menu |
| addToLidarr, addToLibrary, preview, downloadToServer, deleteFromServer, showFullAlbum | menus of music that isn't in the library, and server files |

### Settings (`AppSetting`)

| Setting | Page in v2 |
|---|---|
| streamQualityWifi, streamQualityCellular, downloadQuality | Quality |
| offlineModeToggle, contentUpdateInterval, downloadSyncOnCellular | Quality, under the drawn rows |
| forwardCacheLimit, forwardCacheWindow, image cache, queue cache | Storage |
| infinitePlayback | Queue switch; Sound |
| smartRecommendations, Your taste, volumeNormalization | Sound |
| lyricsAlignment, lyricsTextSize, lyricsBlur, lrclibLyrics | Look, Lyrics (LRCLIB also in Connections and Privacy) |
| keepScreenOn, animationSpeed | Look, Landscape player |
| colorTheme, appFont, artworkAccent, nowPlayingHalo, ratingsHidden, albumArtTint, animatedCovers, desktopAnimatedCovers | Look |
| defaultStartPage, defaultBrowseTab, letterRuler | Look, Navigation |
| recentlyAddedHidden, recentReleasesHidden, generatedPlaylistsDisabled, recentlyPlayedHidden, favouritesHidden, homePlaylistsHidden, frequentlyPlayedHidden, pinsEnabled, pinLongevity, offlineModeToggle | Arrange Home |
| homePlaylistSort, homePlaylistSortDescending | the playlists row on Home, as today |
| browseLayout, browseSort, artistBrowseScope | "Show albums as" sheet; Artists chip |
| fanartArtistBackgrounds, catalogDiscovery, catalogPreviews, lidarr*, listenBrainz*, lastFmUser | Connections |
| manualOffline | server sheet; notices |
| playerVolume, repeatMode, playerTimeDisplay, sleepTimerLast, showFullAlbums, rendererVolumes | remembered by the player and pages, no row, as today |
| hideContinuityInCastPicker, deviceName, tvMiniPlayer, tvRememberLyrics, tvLyricsShown, linkSync, lidarrMonitorArtistConfirmed | no row today either; kept |
| accounts, addresses, Octo, log out | Servers |
| changelog, updates, source code, licence, version | About |

## Decisions

- Onest is already the default font, so nothing changes for people who chose another one.
- "Default start page" only ever had Home and Browse, so nobody has Downloads or Settings stored. Unknown names fall back to Home.
- New colour roles in `AppPalette`: track, placeholder, chevron, sheetHandle. Black & Ice uses the values of the design; other palettes derive them from raised and muted.
- The main button is the text colour with a background-coloured label, so it also works in light palettes.

- Phase 1: persistent notices (offline, update, plugin) stay above the pages for
  now; messages that go away by themselves sit above the bar.
- Phase 1: the contrast guideline runs at 200% text, because at 13 px it samples
  the blurred edges of thin letters. The exact 4.5:1 is checked on the palettes.
- Phase 1: `design/palettes.json` got the new Black & Ice values, since a test
  compares the app with it.
- Phase 1: Back on the first page of Library or Search goes to Home. Back on
  Search empties the field first.
- Phase 2: the stars moved from the player to the song menu ("Your rating");
  on a tablet they stay under the title. The song menu now also has Play next
  and Add to queue while the song plays, as drawn.
- Phase 2: the queue has no ⋯ per row, as drawn. Holding a song opens its menu
  (with Remove from queue), the handle moves it. Played songs are above the
  current one, a scroll away.
- Phase 2: Lyrics always opens, also without words, because the page now says
  what is going on and can search again. Lyrics start at the left; a side
  chosen in Settings stays.
- Phase 2: "Instrumental" shows only when LRCLIB marks the song so.
- Phase 2: Saved in the player and the menu now asks before removing the copy.
- Phase 2: a speaker can only be added to a group while one that can group is
  playing, so "Group with" shows only then. Ungroup and Done as drawn; with
  three or more speakers each one also has its own way out.
- Phase 2: "Bluetooth and other outputs" uses Android's own switcher (an API on
  14, a settings panel on 10 to 13, else the Bluetooth settings). No package.
- Phase 2: the unused button with the BETA badge (`PlaybackTargetButton`) is
  gone and so are five tests of its icon and badge; the tests of the sheet it
  opened stay.
- Phase 2: About this file leaves out what the server doesn't say, and the
  first line when the song isn't playing here. Loudness shows only when volume
  levelling is on.
- Phase 2: the picture tests of the playing song allow 0.02% difference,
  because its seek line follows the real clock.
- Phase 3, Library: Navidrome can't sort songs or reverse and complete album
  lists itself, so Rondo reads the whole list once (kept 10 minutes) and orders
  it. The view is remembered per tab; filters last until the app closes; the
  order can be turned around. The library switcher left the Library title (Home
  has it), the artist scope moved into the sort sheet, the letter ruler stayed.
  Playlists have no "last played", so they start at "Recently updated". Covers
  don't show length or format. A song's play count takes the place of its ⋯
  when sorted by Most played; holding it opens the menu.
- Phase 3, Playlist: the order lives in the ⋯ menu, and a line names it only
  when it isn't the playlist's own. A playlist that already has the song is
  greyed out in "Add to a playlist", with "Already in here".
- Phase 3, Rules: "Checked 3 h ago, changes every day" opens how often it
  changes. A missing picture file falls back to the drawn cover.
- Phase 3, Artist: own albums newest first, six of them, then "All N releases".
  Releases I don't own moved into the discography, behind "Missing N". The size
  of "Save all" is in the question that follows, because it has to be counted.
- Phase 3, Genre: an "All albums" grid stays under the drawn rows. Favourites:
  "See all" opens a grid.
- Phase 3, own album: the heart moved into the header; Play and Shuffle are the
  shared buttons. "Tint album pages" colours the top of the page as before.
- Song lengths read 4:08 instead of 04:08, as on the boards.

### Phase 4

- Search: the old quick filters are in the Filters sheet, the last chip of the row. Holding an earlier search puts it in the field. "Recently opened" stays under "Looking for".
- Results: the best match is the first item of the kind the existing ranker puts first. "See all" and the chips lead to the same tab per kind. The old separate results page had no link to it any more and is gone.
- Lyrics: only those saved with downloads. The Subsonic API can't search lyrics on the server. A result plays from its line when the lyrics have times.
- Plain words: every word must be understood, else it is a normal search. A lone genre, year or "loud" also stays a normal search. "Loud" and "quiet" need ReplayGain on most of the library and became a rule of playlists that keep themselves up to date.
- Under plain-words results it only says "Worked out on the phone from your file tags." The board adds "Nothing is sent anywhere", which isn't always true: before the library list is loaded the same words go through normal search.
- Did you mean: from names in the library.
- Get everything and Watch say what they do, so they replace the setting for what Lidarr gets of a new artist. "Get their new albums too" starts switched off, as drawn; the old one-time notice about it is replaced by the line under the switch.
- The Get buttons show without a Lidarr too and lead to connecting one, unless hidden in Settings.
- Get: only a version with exactly the same name shows the catalogue's cover. Pictures from Lidarr would mean a new network host.
- On the way: kept on the phone for each server and user. It goes on after a restart, asks each minute, and every 15 minutes once everything has waited two hours. Arrived albums stay a week. Holding a row takes it off the list. Get everything lists the artist's albums once Lidarr knows them.
- Artist menu: "Get their new albums" in place of "Tell me about new albums", because Rondo sends no message about them. Only with a connected Lidarr.
- Wide catalogue pages keep their layout with the new buttons.

### Phase 5

- The steps after signing in are on the library page, because Octo and the libraries need a session. A flag kept only while the app runs says that setup is under way; signing in again to a known server skips it.
- There is no back arrow on the Octo step: the sign-in is done by then, and going back would mean logging out.
- "Skip for now" after a failed test also forgets the address that was tried.
- `PickLib` shows switches, but the server can only be asked for one music folder or for all of them. So it is one choice, with "All music" first; that choice is new, and is in the library menu on Home too. No album counts: the server doesn't give them. A cover from each library's newest album stands for it.
- With one library there is nothing to pick, so that step passes by itself, as before.
- The address is checked before signing in. A server that can't be recognised can still be used with "Go on anyway".
- The question about an unknown certificate can now come at the address too. It shows the whole fingerprint, because a short one is easier to fake.
- Servers used before are listed on the address step. Quick Connect and the choice between two APIs are on the sign-in step. The colour picker left the sign-in page; it is in Settings.
- Adding a second server shows the Octo and library steps too. Before, it took the first library.
- New hosts: `demo.navidrome.org` and `www.navidrome.org`, both only after a tap.

### Phase 6

- Quality keeps all seven steps, each with MB per hour. The offline switch is in the switcher. Another server's libraries can be picked after switching to it.
- Logging out of one server deletes the songs saved from it; "Log out, but keep saved songs" and logging out of every server keep them.
- The app icon can be picked in Look (six icons, or the one of the colours). The extra colour palettes stay.
- "Cut everything but my server" keeps the sign-ins, so switching it back needs no typing. Privacy also lists coverartarchive.org.
- The notice for a new version has only "Look"; Later is in the sheet it opens. The signed-out notice is for the other servers.
- With one server address the text leaves out "at home or away".
- Tablet: the queue panel is off until Queue is tapped, and only where it fits. Smaller tablets get a narrow rail. Shuffle, repeat, like and the sleep timer moved from the bar to the full player, which starts with lyrics if there are any, else the queue.

- Widgets: built and unit tested, but never seen on a real phone. The player widget is black like the board, no longer coloured by the cover. Shuffle, repeat and like show only where they fit.
- Widgets: the ring shows the place in the album; a tap is play or pause. "Comes back" shows one album a day, written seven days ahead. A tap on "Left halfway" goes on playing. The lists are refreshed only when such a widget is placed.
- The notification is drawn by Android, so nothing changed there.

### Phase 7

- Comes back: made once a day and then kept; up to two albums that go with today's listening join when there is something to go by. A single (under 4 songs) never comes back. A replaced file gets a new id, so its old plays are matched by artist and title. "A year ago today" is only said on the day itself, else "A year ago this week". "Bought, never finished" became "Never finished": Rondo doesn't know what was bought. Seasons turn around in southern countries, by the phone's region.
- "In winter" also needs three of four plays to be in that season.
- Rows of Home, the button beside its title and what it shows offline: see "Fixes after the first build".
- Mixes: "Evening hours" and the like from what plays at that time of day, the genre skipped least, and "Never played" with the real number. The board's names "Quiet hours" and "Loud ones" would claim something the app doesn't know. Daily Mix, Rediscover and the ListenBrainz ones come after them; "Discover" is the same as "Never played" and gave way to it.
- Mix: Calm to Loud needs ReplayGain in most files and is hidden without it. "Never played" has no Known to Forgotten. Songs show the largest part of their score as the reason.
- Journal: hours are the added lengths of the played songs. Week and Month use the ring of Your year. The ListenBrainz page opens from the bottom of it. Pick a day uses the calendar of the system.
- Your year: "Hear them" plays the unopened albums. The picture is shared through the package that is already in the app.
- Play buttons on covers lost their circle.

### Phase 8

- What Rondo saves by itself is remembered in the settings file of the phone, not in the database, so there is no migration. For each album it remembers which songs it brought, and only those are ever deleted. Songs that were there before, and songs a saved playlist needs, stay.
- "Home again" means: on Wi-Fi at the server's home address, after being gone at least 2 hours (train), 9 hours (flight), 40 hours (weekend) or 4 days (longer). When Rondo can't tell, the bag stays, and "Remove it now" is on the page.
- An album Rondo saved can be kept with "Keep it for good" (long press). One deleted by hand doesn't come back by itself.
- "Albums I'm in the middle of" keeps at most ten. Switching it off only stops new ones.
- "New favourites" starts with what is liked after switching it on. These never go by themselves.
- "Never use more than" counts saved songs and recent listening, and holds for every way of saving. At least 500 MB of the phone always stays free.
- Saving lists what is arriving first and what is done last; the board has it the other way round. The time left only shows once it can be measured.
- On this phone also lists all saved songs below the albums, so nothing of the old page is lost. "Other apps" and free space come from Android.
- The check-up reads the library Rondo already has and asks the server for one small cover at a time. Answers are kept, so the next one only asks about new albums.
- Gaps: only albums with at least three songs count, and only numbers below the highest one. The same album twice needs the exact same name, so a deluxe edition isn't a double.
- "Skip" in the cover list means that album isn't offered again.
- Left out: "Where" (choosing a storage place; Rondo has one place), "Use a photo" for covers (needs a new package).

### Polish

- The last circle behind a play button (newest release of an artist I don't own) is gone.
- Removed as unused: `LibrarySelectorButton`, `RoundIconButton`, `AccentPlayButton`. What they did is on Home, in the switcher and in the menus.
- `test/app_routes_test.dart` starts the whole app with its own router and walks through the pages.
- "Send the app log" is back in About, and "See the log" is on the page that didn't load, as the boards draw them. An earlier version had taken the row out. Passwords and keys in addresses are blanked before anything is written.
- Not done: older texts in stats, search filters, the taste page and a few menus are still written in the code, not in `intl_en.arb`. New texts are all in the file.

## Left out

- Journal, where something was played ("Kitchen speaker", "Bus"): the history doesn't record it.
- Mix, "Same key as the last song": the server sends no keys.
- Crossfade, and choosing whether headphones that come out stop the music (they always do).
- Skip buttons, mobile data used this month, choosing where files go: none of it exists.
- Larger covers in lists: "Show albums as" does this.

- NewList, "Start from a mix": there is no saved mix to start from.
- Smart, "N left, cleared since" and "Up to 2 GB": Rondo doesn't know the first
  and has no size limit for a playlist.
- RuleField: Skips, Finished, Lyrics, Speed, Bitrate, On this phone, Folder.
  They aren't in `SmartField`, and most aren't in what the server sends.
- CoverEdit, "Use a photo": needs a new package to pick a picture.
- Artist, "Listening since 2021": history starts with this phone.
- Renaming a playlist on the server: the client has no call for it.

## Boards

Ticked when built and compared with its board.

- [ ] `Main` (guide): Music comes back
- [ ] `RingUse` (guide): The ring
- [ ] `Map` (guide): The map
- [ ] `Kit` (guide): The kit
- [ ] `Plan` (guide): The plan
- [x] `Now` (look): Now playing
- [x] `Lyrics` (look): Lyrics
- [x] `Queue` (look): Queue
- [x] `PlayOn` (look): Play on
- [x] `Group` (look): Speaker group
- [x] `Casting` (look): Playing on a speaker
- [x] `Sleep` (look): Sleep timer
- [x] `SongMenu` (look): Song menu
- [x] `LyricsNone` (look): Lyrics: other states
- [x] `FileInfo` (new): About this file
- [x] `Land` (look): Landscape
- [x] `LandLyrics` (look): Landscape lyrics
- [x] `HomeV1`, `HomeV1Full` (look): Home; they replace `Home`
- [x] `ComesBack` (new): Comes back
- [x] `Journal` (new): Journal
- [x] `Year` (new): Your year
- [x] `Switcher` (look): Server and library
- [x] `HomeOffline` (look): Home with no server; replaced by the notice of version 1
- [x] `HomeNew` (new): Home on day one
- [x] `Mix` (new): A mix that explains itself
- [x] `Update` (look): New version
- [x] `Playlist` (look): Playlist
- [x] `PlaylistEdit` (look): Playlist, editing
- [x] `AddTo` (look): Add to a playlist
- [x] `NewList` (look): New playlist, which kind
- [x] `NewPlaylist` (look): New playlist, name
- [x] `Smart` (look): Playlist with rules
- [x] `SmartEdit` (look): Rules editor
- [x] `RuleField` (look): Pick a rule
- [x] `CoverEdit` (look): Cover maker
- [x] `Library` (look): Library, albums
- [x] `Wall` (new): Library, the wall
- [x] `Rows` (look): Library, compact A to Z
- [x] `Artists` (look): Library, artists
- [x] `Playlists` (look): Library, playlists
- [x] `Songs` (look): Library, songs
- [x] `Genres` (look): Library, genres
- [x] `Genre` (look): One genre
- [x] `SortView` (look): Sort and view
- [x] `Favourites` (look): Favourites
- [x] `Artist` (look): Artist
- [x] `ArtistMenu` (look): Artist menu
- [x] `Search` (look): Search
- [x] `Results` (look): Search results
- [x] `Ask` (new): Search in plain words
- [x] `NoResults` (look): Nothing found
- [x] `CatArtist` (look): Artist you don’t own
- [x] `CatAlbum` (look): Album you don’t own
- [x] `Get` (look): Get an album
- [x] `OnTheWay` (new): On the way
- [x] `GetNone` (look): Get an album, problems
- [x] `Offline` (look): On this phone
- [x] `Pack` (new): Pack for a trip
- [x] `Saving` (look): Saving to the phone
- [x] `SaveRules` (new): What gets saved
- [x] `RemoveSave` (look): Remove from phone
- [x] `OfflineNone` (look): Nothing saved yet
- [x] `Welcome` (look): Welcome
- [x] `Address` (look): Where is your server?
- [x] `AddressError` (look): Address, no answer
- [x] `SignIn` (look): Sign in
- [x] `SignInError` (look): Sign in, wrong password
- [x] `Certificate` (look): Unknown certificate
- [x] `Octo` (new): Octo server
- [x] `OctoError` (new): Octo, no answer
- [x] `OctoPassword` (new): Octo, password refused
- [x] `PickLib` (look): Pick libraries
- [x] `NoServer` (new): No server yet
- [x] `Settings` (look): Settings
- [x] `Servers` (look): Servers
- [x] `EditAddress` (look): Away address
- [x] `LogOut` (look): Log out
- [x] `Sound` (look): Sound
- [x] `Quality` (look): Quality and data
- [x] `Storage` (look): Storage
- [x] `ClearCache` (look): Clear recent listening
- [x] `Look` (look): Look
- [x] `HomeRows` (look): Arrange Home
- [x] `Integrations` (look): Connections
- [x] `OctoSet` (look): Octo settings
- [x] `Connect` (look): Connect a service
- [x] `Privacy` (new): Who Rondo talks to
- [x] `Health` (new): Library check-up
- [x] `HealthFix` (new): Check-up, missing covers
- [x] `About` (look): About
- [x] `Loading` (look): Loading, no spinner
- [x] `NoServerNow` (look): Server unreachable
- [x] `NotSaved` (new): Album not on phone
- [x] `Broken` (look): Something failed
- [x] `Notices` (look): Notices and undo
- [x] `TabletHome` (look): Tablet, Home
- [x] `TabletNow` (look): Tablet, player
- [x] `Widgets` (new): Home screen widgets and notification

## After trying it on the phone (2026-12-24)

- **Favourites in Library:** the favourite songs are the first playlist in Playlists (they stood in Albums for a few builds), with their
  own cover and count, and open the favourite songs. Not shown without favourites or while the list is narrowed. The
  heart button and Home's See all open the same page.
- **Favourites is a playlist:** cover, Play, Shuffle, save, search, order and every song, no See all. Favourite albums,
  artists and playlists are one line under the buttons that opens them. This leaves the `Favourites` board.
- **Lyrics:** every line has one size (28); only colour and blur change, so no word jumps to another row. This leaves
  the boards' larger current line (30 against 25). Sideways, the middle line keeps one size and place for the whole
  song. The scroll takes 500 ms, and nothing moves with reduced motion.
- **Artist:** the order asked for: about, latest release, popular tracks, albums (then singles and EPs, other
  releases), the songs played most, appears on, similar. Releases are sideways lines of covers as in Rondo 1.2.6, the
  library's and the missing ones together without source marks. The latest release shows for owned music too. The
  discography keeps its "Missing" filter. Two versions with merged lists of rows were turned down before.
- **Pack:** the bar's height was counted twice under the button, which left the black strip.
- **Size of everything:** Settings > Look, 80 to 130%. The binding (`core/ui_scale.dart`) gives the view another density,
  so letters, covers, buttons and touch scale together and pages lay out anew. A narrow phone grows only until its pages
  are 300 dp wide.

## Edge to edge player and catalogue album (2026-12-24)

- **Player on a phone held upright** (`now_playing_edge.dart`, `PlayerDeck`): board `NowEdge`. `EdgeLayout` works out the
  cover from the space above the seek line; a title of one line always counts, so the cover is the same for every song.
  Below 40% of the screen the next song goes first, then the cover shrinks further. Tablets and landscape are unchanged.
- **Next song:** `barNextItemProvider`. The queue is in playing order, shuffled or not. Repeat counts on this phone only:
  a speaker plays the queue once.
- **Cover:** the small cached one first, the sharp one over it. The old cover stays until the new one can be drawn.
- **Status bar icons** are light over the cover only; lyrics and queue have the page's colour behind them.
- **Album you don't own:** a centred cover of 214 with the text under it (a header like the playlist's was built first and
  replaced). The artist is found by name
  (`artistPageNamed`): the library's own page, else the catalogue's. The wide layout is unchanged.

## Album and playlist screens (2026-12-24)

- **One set of parts** (`collection_parts.dart`): `CollectionHeader`, `CollectionActions` with `CollectionPlayButton`, and
  `CollectionSongRow` (54 high, 48 in the catalogue). Used by the library's album, the catalogue's album, playlists and
  playlists with rules. Mixes, favourites, On repeat and the tablet layout keep `SongListPage` and `SongRowView`.
- **Play** is a circle in the accent colour here because it was asked for; the player keeps bare icons.
- **Moved:** an album's Shuffle, and how often a playlist with rules changes, are in the options menu. The heart of a loved
  song and the "Cached track" cloud are no longer in these rows.
- **Kept though the boards lack them:** the album's stars (when ratings are on), "Resume at", search and options on every
  playlist.
- **Long playlists:** all rows have the height of a prototype, so 1000 songs cost no more than the ones in view.
- While another device plays, the button can't tell what list it plays from, so it always offers Play.

## Home: arranging it, and See all (2026-12-24)

- **Recently added** is off until it is switched on (2026-12-26); it then comes first.
- **Arrange Home** under the last row opens Settings, Home, where rows are dragged into order and switched on or off. It is
  there too when every row is off, but not on day one or without a server.
- **See all** at Recently played and Frequently played opens `PlayedAlbumsPage` (route `played/:order`): up to 500 albums, as
  many as a server gives in one answer. Recently played starts with the instant mixes, as the row does.

## Drift (2026-12-24)

Music that goes on without end, started from the ring on top of Home. Boards `Drift`, `DriftOn`, `DriftTune`, `DriftSong`, `DriftWhy`.

- **Where:** `DriftEngine` (`core/drift`) scores and chooses, `DriftNotifier` (`driftProvider`) looks after the queue,
  `SoundNotifier` (`soundProvider`) fetches the sound file, `pages/home/drift_*.dart` draw it.
- **Queue:** the set is `rondo:drift`. Five songs ahead; after a skip, a heart or a change in Tune its own songs are chosen
  again. Songs queued by hand play first and are never removed. Infinite Play and "Where you left off" leave it alone.
- **Tune** and "Less of this artist" go back to usual at 5 in the morning. "Never in Drift" stays until undone, or until the
  song is asked for by name.
- **Reasons** are only shown when true. Without one, nothing is shown.
- **Sound** is optional. `/rondo-sound/v1/info` and `/vectors` are asked at most once a day, preferably on Wi-Fi (after three
  days on any network), login in headers only. 404, 401, 429, 503, a redirect or a broken file are quiet and keep the
  last good file. Without sound: no Calm and Loud, the pad has only Known and New, and the other four parts of the score
  are scaled up.
- **Nothing about listening leaves the phone** for Drift.
- **Other than the boards:** no "Songs I don't own" (needs Octo, step 4 of the plan); "Saved" is called Favourites; the ring
  is closed when nothing plays; Forgotten and Never played are hidden when they would be empty; a switch in Settings, Home.
- **Infinite Play** forgot which songs it had added when something else was queued at that moment; fixed on the way.
- **Replay** (`test/smoke/drift_replay_smoke_test.dart`) on one stored library: 9719 songs, 471 last-play dates, all from
  December 2026, 247 steps, no sound and no similar artists. That is little to go on. The song
  or artist really played next, among the first 20 or 50 suggested:

| | song in 20 | artist in 20 | song in 50 |
|---|---|---|---|
| Today's recommender | 4.9 % | 35.6 % | 9.7 % |
| Drift, the plan's weights | 2.8 % | 26.7 % | 4.0 % |
| Drift, same artist 0.25 | 3.2 % | 35.2 % | 9.3 % |

- **Still to do:** measure sound against a real server ("sound stays only if the replay gets better"), then learned weights
  and songs that aren't in the library.

## Add songs to playlists (2026-12-25, not in a release yet)

- **One screen** for the edit screen and a new playlist: `pages/add_songs_page.dart`, with `song_finder_provider.dart`
  (search, suggestions, similar songs, lines) and `core/playlists/song_basket.dart` (what is ticked).
- **The list never moves under a finger:** every line knows its height; changes wait for a finger or a scroll to end, and
  what is on the screen keeps its place.
- **Saving** sends the whole list (`replacePlaylistItems`), so trying again can't double or lose songs.
- **Paste a list:** `pages/add_lines_page.dart` and `core/playlists/song_lines.dart`. The phone's copy of the library first,
  the server for the rest, 4 lines at a time.
- **Other than the boards:** "All … songs" after the first 12 results; the album shown for a line with several matches;
  "Paste a list" makes the first heading 10 dp taller.
- **The pencil** also shows on an empty playlist, and only when the server gave the whole list: saving replaces it all.

## Built-in covers (2026-12-26, not in a release yet)

Boards `CoversFinal`, `PhoneHold`, `PhoneDefault`, `PhoneOwn`, `PhoneDone`.

- **Default covers:** `core/playlist_cover/built_in_cover.dart` draws the set for Liked songs, On repeat and the daily mixes.
  The app shows them as `assets/images/built_in_*.jpg`, made from the goldens of `built_in_cover_test.dart`. A mix this
  version doesn't know gets the compass. The mixes the final set leaves out follow the flow boards: a moon for the evening,
  bars for the genre skipped least, a star for "Never played". The sun for the day's mixes is ours. The assets have new names because Android keeps copies by name.
- **Order everywhere:** the user's cover, the default cover, then what was shown before (`ImageService.ownCoverUri`).
- **A daily mix keeps its cover** when it is made anew: covers are kept under `EphemeralPlaylistId.coverKey`, without the day.
  One saved under a day's ID moves there at the first start.
- **Your own picture:** an album cover or a photo is copied beside the finished cover, 1024 px square, so it works offline
  and its sign and words can be changed later. Only the design is in the database. A device without the picture shows the
  default cover and keeps the design.
- **Undo** puts back the cover from before, picture and all, for six seconds.
- **Photo picker:** `file_selector`, the system's own; no permission.
- **Other than the boards:** headings and chips keep the app's sizes; the drawn shapes, "Four covers together" and all signs
  stay, below what the boards show; "No sign" comes first.
- **Not checked on a phone:** the photo picker itself, and HEIC photos.
