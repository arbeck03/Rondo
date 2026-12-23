# Rondo v2: progress

Read this first after losing context. The brief is `docs/v2-brief.md`; the boards are in `design/v2/` (canvas version in its README).

## Phases

- [x] 1 Shared parts
- [ ] 2 Player
- [ ] 3 Library, playlists, artist, album
- [ ] 4 Search and music I don't own
- [ ] 5 First run and Octo
- [ ] 6 Settings, states, tablet, widgets
- [ ] 7 Home
- [ ] 8 On this phone and library check-up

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
| recentlyAddedHidden, recentReleasesHidden, generatedPlaylistsDisabled, recentlyPlayedHidden, favouritesHidden, homePlaylistsHidden, frequentlyPlayedHidden, recentReleasesTinted, pinsEnabled, pinLongevity | Arrange Home |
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

## Left out

(nothing yet)

## Boards

Ticked when built and compared with its board.

- [ ] `Main` (guide): Music comes back
- [ ] `RingUse` (guide): The ring
- [ ] `Map` (guide): The map
- [ ] `Kit` (guide): The kit
- [ ] `Plan` (guide): The plan
- [ ] `Now` (look): Now playing
- [ ] `Lyrics` (look): Lyrics
- [ ] `Queue` (look): Queue
- [ ] `PlayOn` (look): Play on
- [ ] `Group` (look): Speaker group
- [ ] `Casting` (look): Playing on a speaker
- [ ] `Sleep` (look): Sleep timer
- [ ] `SongMenu` (look): Song menu
- [ ] `LyricsNone` (look): Lyrics: other states
- [ ] `FileInfo` (new): About this file
- [ ] `Land` (look): Landscape
- [ ] `LandLyrics` (look): Landscape lyrics
- [ ] `Home` (look): Home
- [ ] `ComesBack` (new): Comes back
- [ ] `Journal` (new): Journal
- [ ] `Year` (new): Your year
- [ ] `Switcher` (look): Server and library
- [ ] `HomeOffline` (look): Home with no server
- [ ] `HomeNew` (new): Home on day one
- [ ] `Mix` (new): A mix that explains itself
- [ ] `Update` (look): New version
- [ ] `Playlist` (look): Playlist
- [ ] `PlaylistEdit` (look): Playlist, editing
- [ ] `AddTo` (look): Add to a playlist
- [ ] `NewList` (look): New playlist, which kind
- [ ] `NewPlaylist` (look): New playlist, name
- [ ] `Smart` (look): Playlist with rules
- [ ] `SmartEdit` (look): Rules editor
- [ ] `RuleField` (look): Pick a rule
- [ ] `CoverEdit` (look): Cover maker
- [ ] `Library` (look): Library, albums
- [ ] `Wall` (new): Library, the wall
- [ ] `Rows` (look): Library, compact A to Z
- [ ] `Artists` (look): Library, artists
- [ ] `Playlists` (look): Library, playlists
- [ ] `Songs` (look): Library, songs
- [ ] `Genres` (look): Library, genres
- [ ] `Genre` (look): One genre
- [ ] `SortView` (look): Sort and view
- [ ] `Favourites` (look): Favourites
- [ ] `Artist` (look): Artist
- [ ] `ArtistMenu` (look): Artist menu
- [ ] `Search` (look): Search
- [ ] `Results` (look): Search results
- [ ] `Ask` (new): Search in plain words
- [ ] `NoResults` (look): Nothing found
- [ ] `CatArtist` (look): Artist you don’t own
- [ ] `CatAlbum` (look): Album you don’t own
- [ ] `Get` (look): Get an album
- [ ] `OnTheWay` (new): On the way
- [ ] `GetNone` (look): Get an album, problems
- [ ] `Offline` (look): On this phone
- [ ] `Pack` (new): Pack for a trip
- [ ] `Saving` (look): Saving to the phone
- [ ] `SaveRules` (new): What gets saved
- [ ] `RemoveSave` (look): Remove from phone
- [ ] `OfflineNone` (look): Nothing saved yet
- [ ] `Welcome` (look): Welcome
- [ ] `Address` (look): Where is your server?
- [ ] `AddressError` (look): Address, no answer
- [ ] `SignIn` (look): Sign in
- [ ] `SignInError` (look): Sign in, wrong password
- [ ] `Certificate` (look): Unknown certificate
- [ ] `Octo` (new): Octo server
- [ ] `OctoError` (new): Octo, no answer
- [ ] `OctoPassword` (new): Octo, password refused
- [ ] `PickLib` (look): Pick libraries
- [ ] `NoServer` (new): No server yet
- [ ] `Settings` (look): Settings
- [ ] `Servers` (look): Servers
- [ ] `EditAddress` (look): Away address
- [ ] `LogOut` (look): Log out
- [ ] `Sound` (look): Sound
- [ ] `Quality` (look): Quality and data
- [ ] `Storage` (look): Storage
- [ ] `ClearCache` (look): Clear recent listening
- [ ] `Look` (look): Look
- [ ] `HomeRows` (look): Arrange Home
- [ ] `Integrations` (look): Connections
- [ ] `OctoSet` (look): Octo settings
- [ ] `Connect` (look): Connect a service
- [ ] `Privacy` (new): Who Rondo talks to
- [ ] `Health` (new): Library check-up
- [ ] `HealthFix` (new): Check-up, missing covers
- [ ] `About` (look): About
- [ ] `Loading` (look): Loading, no spinner
- [ ] `NoServerNow` (look): Server unreachable
- [ ] `NotSaved` (new): Album not on phone
- [ ] `Broken` (look): Something failed
- [ ] `Notices` (look): Notices and undo
- [ ] `TabletHome` (look): Tablet, Home
- [ ] `TabletNow` (look): Tablet, player
- [ ] `Widgets` (new): Home screen widgets and notification

