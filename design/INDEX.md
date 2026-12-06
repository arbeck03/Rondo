# Design index — Black & Ice (mobile)

Rebuilt from the design artifact's `canvas.json` (page "Black & Ice"): 115 screens in 10 groups, plus
the brand board `brand/ice-brand.dc.html` (group "0 · Brand").

Source: artifact "Rondo — mobile design" (`f6b5f2a4-3b36-43f9-ade4-0a39af984bf2`), **version
`1796527951-6b13`**, copied 2026-12-06 together with `canvas.json`. Compared with the copy of 2026-12-05,
14 screens changed, all in wording or brand only: "the app" became "Rondo", and the placeholder logo
became the Rondo mark (Splash, Sign in ×3, About, Changelog, Certificate, Share devices, fanart.tv,
Last.fm, Remote address, Device name; `ice-H-Offline` only re-escaped an `&`). No layout changed.
Palette directions A–I are in `palettes.json`; their sample Home/Album/Now playing boards are not copied.
All titles, artists and numbers in the screens are invented sample data.

## 1 · Start and sign-in

| # | Screen | File | Size |
|---|---|---|---|
| 1 | Splash | `screens/ice-S-Splash.dc.html` | 390×844 |
| 2 | Sign in | `screens/ice-S-SignIn.dc.html` | 390×844 |
| 3 | Sign in · server found | `screens/ice-S-Filled.dc.html` | 390×844 |
| 4 | Sign in · error | `screens/ice-S-Error.dc.html` | 390×844 |
| 5 | Untrusted certificate | `screens/ice-S-Certificate.dc.html` | 390×844 |
| 6 | Select library | `screens/ice-S-Library.dc.html` | 390×844 |
| 7 | Select library · offline | `screens/ice-S-LibraryOffline.dc.html` | 390×844 |

## 2 · Home

| # | Screen | File | Size |
|---|---|---|---|
| 8 | Home · full scroll | `screens/ice-H-Full.dc.html` | 390×2018 |
| 9 | Library and server switcher | `screens/ice-H-Switcher.dc.html` | 390×844 |
| 10 | Pinned | `screens/ice-H-Pins.dc.html` | 390×844 |
| 11 | Pinned · empty | `screens/ice-H-PinsEmpty.dc.html` | 390×844 |
| 12 | Home · server unreachable | `screens/ice-H-Offline.dc.html` | 390×844 |
| 13 | Home · manual offline mode | `screens/ice-H-ManualOffline.dc.html` | 390×844 |
| 14 | Home · notices and messages | `screens/ice-H-Notices.dc.html` | 390×844 |
| 15 | Changelog | `screens/ice-H-Changelog.dc.html` | 390×844 |
| 16 | Made for you · genre mix | `screens/ice-H-Mix.dc.html` | 390×844 |
| 17 | Instant mix | `screens/ice-H-InstantMix.dc.html` | 390×844 |
| 18 | On Repeat | `screens/ice-H-OnRepeat.dc.html` | 390×844 |
| 19 | Favourites | `screens/ice-H-Favourites.dc.html` | 390×1106 |
| 20 | Favourite songs | `screens/ice-H-FavSongs.dc.html` | 390×844 |
| 21 | Favourites · empty | `screens/ice-H-FavEmpty.dc.html` | 390×844 |

## 3 · Browse and search

| # | Screen | File | Size |
|---|---|---|---|
| 22 | Albums · cards and A–Z index | `screens/ice-B-Albums.dc.html` | 390×844 |
| 23 | Albums · rows | `screens/ice-B-AlbumRows.dc.html` | 390×844 |
| 24 | Sort albums | `screens/ice-B-Sort.dc.html` | 390×844 |
| 25 | Artists | `screens/ice-B-Artists.dc.html` | 390×844 |
| 26 | Genres | `screens/ice-B-Genres.dc.html` | 390×844 |
| 27 | Genre albums | `screens/ice-B-Genre.dc.html` | 390×844 |
| 28 | Playlists and smart playlists | `screens/ice-B-Playlists.dc.html` | 390×844 |
| 29 | New playlist menu | `screens/ice-B-NewMenu.dc.html` | 390×844 |
| 30 | Delete playlist | `screens/ice-B-DeletePlaylist.dc.html` | 390×844 |
| 31 | Songs | `screens/ice-B-Songs.dc.html` | 390×844 |
| 32 | Search · typing | `screens/ice-B-SearchField.dc.html` | 390×844 |
| 33 | Search results · all | `screens/ice-B-Results.dc.html` | 390×1288 |
| 34 | Search results · one category | `screens/ice-B-Category.dc.html` | 390×844 |
| 35 | Search · nothing found | `screens/ice-B-NoResults.dc.html` | 390×844 |
| 36 | Browse · offline | `screens/ice-B-Offline.dc.html` | 390×844 |

## 4 · Album and artist

| # | Screen | File | Size |
|---|---|---|---|
| 37 | Album · full scroll | `screens/ice-A-Album.dc.html` | 390×1532 |
| 38 | Album · unavailable offline | `screens/ice-A-AlbumOffline.dc.html` | 390×844 |
| 39 | Album menu | `screens/ice-A-AlbumMenu.dc.html` | 390×844 |
| 40 | Song menu | `screens/ice-A-SongMenu.dc.html` | 390×844 |
| 41 | Add to playlist | `screens/ice-A-AddToPlaylist.dc.html` | 390×844 |
| 42 | New playlist | `screens/ice-A-NewPlaylist.dc.html` | 390×844 |
| 43 | Artist · full scroll | `screens/ice-A-Artist.dc.html` | 390×1927 |
| 44 | Artist menu | `screens/ice-A-ArtistMenu.dc.html` | 390×844 |
| 45 | Genre menu | `screens/ice-A-GenreMenu.dc.html` | 390×844 |

## 5 · Not in your library and Lidarr

| # | Screen | File | Size |
|---|---|---|---|
| 46 | Catalog artist | `screens/ice-C-Artist.dc.html` | 390×844 |
| 47 | Catalog album · previews | `screens/ice-C-Album.dc.html` | 390×844 |
| 48 | Lidarr states | `screens/ice-C-Status.dc.html` | 390×844 |
| 49 | Add to Lidarr | `screens/ice-C-Add.dc.html` | 390×844 |
| 50 | Monitor artist notice | `screens/ice-C-Confirm.dc.html` | 390×844 |
| 51 | Lidarr not connected | `screens/ice-C-NotConnected.dc.html` | 390×844 |
| 52 | Lidarr lookup | `screens/ice-C-Looking.dc.html` | 390×844 |
| 53 | Search again | `screens/ice-C-SearchAgain.dc.html` | 390×844 |

## 6 · Playlists and smart playlists

| # | Screen | File | Size |
|---|---|---|---|
| 54 | Playlist | `screens/ice-P-Playlist.dc.html` | 390×844 |
| 55 | Playlist sort | `screens/ice-P-Sort.dc.html` | 390×844 |
| 56 | Song in playlist | `screens/ice-P-SongMenu.dc.html` | 390×844 |
| 57 | Playlist · search and empty | `screens/ice-P-SearchIn.dc.html` | 390×844 |
| 58 | Playlist cover editor | `screens/ice-P-Cover.dc.html` | 390×1032 |
| 59 | Smart playlist | `screens/ice-P-Smart.dc.html` | 390×844 |
| 60 | Smart playlist · download note | `screens/ice-P-SmartStale.dc.html` | 390×844 |
| 61 | Smart playlist editor | `screens/ice-P-Editor.dc.html` | 390×1526 |
| 62 | Editor · states and errors | `screens/ice-P-EditorErrors.dc.html` | 390×844 |
| 63 | Rule field | `screens/ice-P-FieldPicker.dc.html` | 390×844 |
| 64 | Choose values | `screens/ice-P-RefPicker.dc.html` | 390×844 |
| 65 | Save as playlist | `screens/ice-P-SaveAs.dc.html` | 390×844 |
| 66 | Delete smart playlist | `screens/ice-P-DeleteSmart.dc.html` | 390×844 |

## 7 · Player

| # | Screen | File | Size |
|---|---|---|---|
| 67 | Now playing | `screens/ice-N-Playing.dc.html` | 390×844 |
| 68 | Now playing · on another device | `screens/ice-N-Casting.dc.html` | 390×844 |
| 69 | Lyrics · synced | `screens/ice-N-Lyrics.dc.html` | 390×844 |
| 70 | Lyrics · loading, empty, error | `screens/ice-N-LyricsNone.dc.html` | 390×844 |
| 71 | Queue | `screens/ice-N-Queue.dc.html` | 390×844 |
| 72 | Queue song menu | `screens/ice-N-QueueMenu.dc.html` | 390×844 |
| 73 | Now playing menu | `screens/ice-N-Menu.dc.html` | 390×844 |
| 74 | Play on | `screens/ice-N-PlayOn.dc.html` | 390×844 |
| 75 | Speaker group | `screens/ice-N-Group.dc.html` | 390×844 |
| 76 | Play on · states | `screens/ice-N-PlayOnStates.dc.html` | 390×844 |
| 77 | Share device list | `screens/ice-N-ShareDevices.dc.html` | 390×844 |
| 78 | Sleep timer | `screens/ice-N-Sleep.dc.html` | 390×844 |
| 79 | Landscape player | `screens/ice-N-Landscape.dc.html` | 844×390 |
| 80 | Landscape · lyrics | `screens/ice-N-LandLyrics.dc.html` | 844×390 |
| 81 | Landscape · queue | `screens/ice-N-LandQueue.dc.html` | 844×390 |

## 8 · Downloads

| # | Screen | File | Size |
|---|---|---|---|
| 82 | Downloads | `screens/ice-D-List.dc.html` | 390×848 |
| 83 | Downloads · in progress | `screens/ice-D-Progress.dc.html` | 390×844 |
| 84 | Downloaded album | `screens/ice-D-Album.dc.html` | 390×844 |
| 85 | Downloads · empty | `screens/ice-D-Empty.dc.html` | 390×844 |
| 86 | Delete download | `screens/ice-D-Delete.dc.html` | 390×844 |

## 9 · Settings: servers and connection

| # | Screen | File | Size |
|---|---|---|---|
| 87 | Settings | `screens/ice-T-List.dc.html` | 390×844 |
| 88 | Servers | `screens/ice-T-Servers.dc.html` | 390×844 |
| 89 | Home address | `screens/ice-T-HomeAddress.dc.html` | 390×844 |
| 90 | Remote address | `screens/ice-T-RemoteAddress.dc.html` | 390×844 |
| 91 | Log out of server | `screens/ice-T-LogoutServer.dc.html` | 390×844 |
| 92 | Connection · full scroll | `screens/ice-T-Connection.dc.html` | 390×1836 |
| 93 | Picker · streaming quality | `screens/ice-T-Quality.dc.html` | 390×844 |
| 94 | Picker · cache limit | `screens/ice-T-CacheLimit.dc.html` | 390×844 |
| 95 | Empty cache | `screens/ice-T-EmptyCache.dc.html` | 390×844 |
| 96 | Clear image cache | `screens/ice-T-ClearImages.dc.html` | 390×844 |
| 97 | Cloud sign in | `screens/ice-T-CloudForm.dc.html` | 390×844 |
| 98 | Cloud connected | `screens/ice-T-CloudConnected.dc.html` | 390×844 |
| 99 | Link a TV | `screens/ice-T-LinkTv.dc.html` | 390×844 |
| 100 | What Link sees | `screens/ice-T-Privacy.dc.html` | 390×844 |
| 101 | Device name | `screens/ice-T-DeviceName.dc.html` | 390×844 |

## 10 · Settings: look, player, integrations, about

| # | Screen | File | Size |
|---|---|---|---|
| 102 | Home settings | `screens/ice-T-Home.dc.html` | 390×844 |
| 103 | Interface · full scroll | `screens/ice-T-Interface.dc.html` | 390×1180 |
| 104 | Pickers · interface | `screens/ice-T-Pickers.dc.html` | 390×844 |
| 105 | Player settings · full scroll | `screens/ice-T-Player.dc.html` | 390×1041 |
| 106 | Pickers · player | `screens/ice-T-PlayerPickers.dc.html` | 390×844 |
| 107 | Integrations · full scroll | `screens/ice-T-Integrations.dc.html` | 390×1474 |
| 108 | Connect ListenBrainz | `screens/ice-T-ListenBrainz.dc.html` | 390×844 |
| 109 | Connect Last.fm | `screens/ice-T-Lastfm.dc.html` | 390×844 |
| 110 | Connect Lidarr | `screens/ice-T-Lidarr.dc.html` | 390×844 |
| 111 | fanart.tv keys | `screens/ice-T-Fanart.dc.html` | 390×844 |
| 112 | Support | `screens/ice-T-Support.dc.html` | 390×844 |
| 113 | About | `screens/ice-T-About.dc.html` | 390×844 |
| 114 | Palette settings | `screens/ice-T-Palette.dc.html` | 390×880 |
| 115 | Queue cache | `screens/ice-T-QueueCache.dc.html` | 390×844 |
