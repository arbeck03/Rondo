// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(name) => "Added to ${name}";

  static String m1(count) =>
      "${Intl.plural(count, one: '1 album', other: '${count} albums')}";

  static String m2(name) => "${name} and more";

  static String m3(host) =>
      "${host} uses a certificate Rondo can’t verify. Trust it only if you set up this server yourself.";

  static String m4(name) => "Could not start playing \"${name}\"";

  static String m5(number) => "Disc ${number}";

  static String m6(name) => "Drag to reorder ${name}";

  static String m7(hours, minutes) => "${hours} h ${minutes} min";

  static String m8(gain) => "${gain} dB album";

  static String m9(format, bits) => "${format} · ${bits}-bit";

  static String m10(gain) => "${gain} dB track";

  static String m11(letter) => "Jump to ${letter}";

  static String m12(count) =>
      "${Intl.plural(count, one: 'Its downloaded song will be deleted from this computer.', other: 'Its ${count} downloaded songs will be deleted from this computer.')}";

  static String m13(name) => "Log out of ${name}?";

  static String m14(alignment) => "Text alignment: ${alignment}";

  static String m15(minutes) => "${minutes} min";

  static String m16(name) => "More from ${name}";

  static String m17(name) => "Nothing to play in \"${name}\"";

  static String m18(name) => "Nothing to resume in \"${name}\"";

  static String m19(name) => "Options for ${name}";

  static String m20(count) =>
      "${Intl.plural(count, one: '1 play', other: '${count} plays')}";

  static String m21(name) => "Play ${name}";

  static String m22(name) => "Next from ${name}";

  static String m23(count) => "Rate ${count} of 5";

  static String m24(count) => "Rating: ${count} of 5";

  static String m25(name) => "Remove the download of \"${name}\"?";

  static String m26(time) => "Resume at ${time}";

  static String m27(name) => "Resume ${name}";

  static String m28(name, time) => "Resume · ${name} ${time}";

  static String m29(server) => "${server} server found";

  static String m30(count) => "Show all ${count} songs";

  static String m31(count) => "After ${count} songs";

  static String m32(count) => "${count} min";

  static String m33(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m34(count) =>
      "${Intl.plural(count, one: 'Stops after this song', other: 'Stops after ${count} songs')}";

  static String m35(time) => "Stops at ${time}";

  static String m36(time) => "Stops in ${time}";

  static String m37(state) => "Sleep timer: ${state}";

  static String m38(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m39(index, count) => "Song ${index} of ${count}";

  static String m40(count) =>
      "${Intl.plural(count, one: '1 selected', other: '${count} selected')}";

  static String m41(time) => "Today, ${time}";

  static String m42(index, count) => "Track ${index} of ${count}";

  static String m43(when) => "Updates: ${when}";

  static String m44(time) => "Yesterday, ${time}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "addFavourite": MessageLookupByLibrary.simpleMessage("Add to favourites"),
    "addServer": MessageLookupByLibrary.simpleMessage("Add server"),
    "addToFavourites": MessageLookupByLibrary.simpleMessage(
      "Add to favourites",
    ),
    "addToPlaylist": MessageLookupByLibrary.simpleMessage("Add to playlist"),
    "addToQueue": MessageLookupByLibrary.simpleMessage("Add to queue"),
    "addedToPlaylist": m0,
    "addedToQueue": MessageLookupByLibrary.simpleMessage("Added to queue"),
    "album": MessageLookupByLibrary.simpleMessage("Album"),
    "albumArtists": MessageLookupByLibrary.simpleMessage("Album artists"),
    "albumCount": m1,
    "albumNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "You\'re offline and this album isn\'t downloaded.",
    ),
    "albums": MessageLookupByLibrary.simpleMessage("Albums"),
    "alignCentre": MessageLookupByLibrary.simpleMessage("Centre"),
    "alignLeft": MessageLookupByLibrary.simpleMessage("Left"),
    "alignRight": MessageLookupByLibrary.simpleMessage("Right"),
    "allArtists": MessageLookupByLibrary.simpleMessage("All artists"),
    "allGenres": MessageLookupByLibrary.simpleMessage("All genres"),
    "appearsOn": MessageLookupByLibrary.simpleMessage("Appears on"),
    "artist": MessageLookupByLibrary.simpleMessage("Artist"),
    "artistAndMore": m2,
    "artistOffline": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. This artist needs a connection.",
    ),
    "artists": MessageLookupByLibrary.simpleMessage("Artists"),
    "ascending": MessageLookupByLibrary.simpleMessage("Ascending"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cards": MessageLookupByLibrary.simpleMessage("Cards"),
    "certificateMessage": m3,
    "certificateTitle": MessageLookupByLibrary.simpleMessage(
      "This server’s certificate isn’t trusted",
    ),
    "clearSelection": MessageLookupByLibrary.simpleMessage("Clear selection"),
    "clearUpcoming": MessageLookupByLibrary.simpleMessage("Clear"),
    "clearUpcomingLabel": MessageLookupByLibrary.simpleMessage(
      "Clear the songs after this one",
    ),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closePanel": MessageLookupByLibrary.simpleMessage("Close panel"),
    "closePlayer": MessageLookupByLibrary.simpleMessage("Close player"),
    "continueLabel": MessageLookupByLibrary.simpleMessage("Continue"),
    "couldNotAddToPlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not add to the playlist",
    ),
    "couldNotCreatePlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not create the playlist",
    ),
    "couldNotFavourite": MessageLookupByLibrary.simpleMessage(
      "Could not add to favourites",
    ),
    "couldNotLoadAlbum": MessageLookupByLibrary.simpleMessage(
      "Could not load this album.",
    ),
    "couldNotLoadLibraries": MessageLookupByLibrary.simpleMessage(
      "Could not load your libraries.",
    ),
    "couldNotLoadLyrics": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load lyrics",
    ),
    "couldNotPlay": m4,
    "couldNotQueue": MessageLookupByLibrary.simpleMessage(
      "Could not add to the queue",
    ),
    "couldNotRefreshSmart": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t refresh. Showing the last result.",
    ),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "descending": MessageLookupByLibrary.simpleMessage("Descending"),
    "discNumber": m5,
    "download": MessageLookupByLibrary.simpleMessage("Download"),
    "downloadRemoved": MessageLookupByLibrary.simpleMessage("Download removed"),
    "downloaded": MessageLookupByLibrary.simpleMessage("Downloaded"),
    "dragToReorder": m6,
    "editRows": MessageLookupByLibrary.simpleMessage("Edit rows"),
    "enterServerAddress": MessageLookupByLibrary.simpleMessage(
      "Enter a server address",
    ),
    "favourite": MessageLookupByLibrary.simpleMessage("Favourite"),
    "favourites": MessageLookupByLibrary.simpleMessage("Favourites"),
    "favouritesNeedConnection": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. Favourites need a connection; liked songs you downloaded are in Downloads.",
    ),
    "fiveMinutesLess": MessageLookupByLibrary.simpleMessage("5 minutes less"),
    "fiveMinutesMore": MessageLookupByLibrary.simpleMessage("5 minutes more"),
    "frequentlyPlayed": MessageLookupByLibrary.simpleMessage(
      "Frequently played",
    ),
    "genre": MessageLookupByLibrary.simpleMessage("Genre"),
    "genreNeedsConnection": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. This genre needs a connection.",
    ),
    "genres": MessageLookupByLibrary.simpleMessage("Genres"),
    "goBack": MessageLookupByLibrary.simpleMessage("Back"),
    "goForward": MessageLookupByLibrary.simpleMessage("Forward"),
    "goOffline": MessageLookupByLibrary.simpleMessage("Go offline"),
    "goToAlbum": MessageLookupByLibrary.simpleMessage("Go to album"),
    "hideLyrics": MessageLookupByLibrary.simpleMessage("Hide lyrics"),
    "hideQueue": MessageLookupByLibrary.simpleMessage("Hide queue"),
    "homeOffline": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. Your downloads still play.",
    ),
    "homeRefreshed": MessageLookupByLibrary.simpleMessage(
      "Home page refreshed",
    ),
    "hoursLength": m7,
    "infinitePlayback": MessageLookupByLibrary.simpleMessage(
      "Infinite playback",
    ),
    "infinitePlaybackHint": MessageLookupByLibrary.simpleMessage(
      "Adds similar songs when the queue ends",
    ),
    "infoAdded": MessageLookupByLibrary.simpleMessage("Added"),
    "infoAlbumGain": m8,
    "infoBitDepth": m9,
    "infoBitrate": MessageLookupByLibrary.simpleMessage("Bitrate"),
    "infoFormat": MessageLookupByLibrary.simpleMessage("Format"),
    "infoLastPlayed": MessageLookupByLibrary.simpleMessage("Last played"),
    "infoPath": MessageLookupByLibrary.simpleMessage("Path"),
    "infoReplayGain": MessageLookupByLibrary.simpleMessage("ReplayGain"),
    "infoSampleRate": MessageLookupByLibrary.simpleMessage("Sample rate"),
    "infoTrackGain": m10,
    "jumpBackIn": MessageLookupByLibrary.simpleMessage("Jump back in"),
    "jumpTo": m11,
    "jumpToLetter": MessageLookupByLibrary.simpleMessage("Jump to letter"),
    "largerLyrics": MessageLookupByLibrary.simpleMessage("Larger lyrics text"),
    "last30Days": MessageLookupByLibrary.simpleMessage("Last 30 days"),
    "leaveOfflineMode": MessageLookupByLibrary.simpleMessage(
      "Leave offline mode",
    ),
    "leaveStageView": MessageLookupByLibrary.simpleMessage("Leave stage view"),
    "letterIndex": MessageLookupByLibrary.simpleMessage("A to Z index"),
    "likedSongs": MessageLookupByLibrary.simpleMessage("Liked songs"),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "logOut": MessageLookupByLibrary.simpleMessage("Log out"),
    "logOutDeletesDownloads": m12,
    "logOutMessage": MessageLookupByLibrary.simpleMessage(
      "You will be signed out of this server.",
    ),
    "logOutOf": m13,
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "logout": MessageLookupByLibrary.simpleMessage("Logout"),
    "lookingForLyrics": MessageLookupByLibrary.simpleMessage(
      "Looking for lyrics",
    ),
    "lyrics": MessageLookupByLibrary.simpleMessage("Lyrics"),
    "lyricsAlignmentButton": m14,
    "lyricsFromDownload": MessageLookupByLibrary.simpleMessage(
      "Saved with the download",
    ),
    "lyricsFromLrclib": MessageLookupByLibrary.simpleMessage("From LRCLIB"),
    "lyricsFromServer": MessageLookupByLibrary.simpleMessage(
      "From your server",
    ),
    "lyricsSynced": MessageLookupByLibrary.simpleMessage("Synced"),
    "madeForYou": MessageLookupByLibrary.simpleMessage("Made for you"),
    "manageServers": MessageLookupByLibrary.simpleMessage("Manage servers"),
    "maximiseWindow": MessageLookupByLibrary.simpleMessage("Maximise"),
    "miniPlayer": MessageLookupByLibrary.simpleMessage("Mini player"),
    "minimiseWindow": MessageLookupByLibrary.simpleMessage("Minimise"),
    "minutesLength": m15,
    "moreForAlbum": MessageLookupByLibrary.simpleMessage("More for this album"),
    "moreForArtist": MessageLookupByLibrary.simpleMessage(
      "More for this artist",
    ),
    "moreForPlaylist": MessageLookupByLibrary.simpleMessage(
      "More for this playlist",
    ),
    "moreFrom": m16,
    "moreOptions": MessageLookupByLibrary.simpleMessage("More options"),
    "moveDown": MessageLookupByLibrary.simpleMessage("Move down"),
    "moveUp": MessageLookupByLibrary.simpleMessage("Move up"),
    "mute": MessageLookupByLibrary.simpleMessage("Mute"),
    "needsConnection": MessageLookupByLibrary.simpleMessage(
      "This action needs a connection",
    ),
    "newLabel": MessageLookupByLibrary.simpleMessage("New"),
    "newPlaylist": MessageLookupByLibrary.simpleMessage("New playlist"),
    "newestRelease": MessageLookupByLibrary.simpleMessage("Newest release"),
    "nextTrack": MessageLookupByLibrary.simpleMessage("Next track"),
    "noFavouritesMessage": MessageLookupByLibrary.simpleMessage(
      "Use the heart on an album, artist or song to keep it here.",
    ),
    "noFavouritesYet": MessageLookupByLibrary.simpleMessage(
      "No favourites yet",
    ),
    "noLibraries": MessageLookupByLibrary.simpleMessage(
      "No libraries found :(",
    ),
    "noLibrariesFound": MessageLookupByLibrary.simpleMessage(
      "This server has no music libraries.",
    ),
    "noLyrics": MessageLookupByLibrary.simpleMessage(
      "No lyrics for this track",
    ),
    "noServer": MessageLookupByLibrary.simpleMessage("No server"),
    "noSongsInAlbum": MessageLookupByLibrary.simpleMessage(
      "No songs in this album",
    ),
    "noSongsMatch": MessageLookupByLibrary.simpleMessage("No songs match"),
    "noSongsYet": MessageLookupByLibrary.simpleMessage("No songs yet"),
    "notAvailableOffline": MessageLookupByLibrary.simpleMessage(
      "Not available offline",
    ),
    "notBuiltYet": MessageLookupByLibrary.simpleMessage(
      "This page is built in a later milestone.",
    ),
    "notSignedIn": MessageLookupByLibrary.simpleMessage("Not signed in"),
    "nothingDownloadedHere": MessageLookupByLibrary.simpleMessage(
      "Nothing downloaded here yet",
    ),
    "nothingHereYet": MessageLookupByLibrary.simpleMessage("Nothing here yet."),
    "nothingPlaying": MessageLookupByLibrary.simpleMessage("Nothing playing"),
    "nothingPlayingInfo": MessageLookupByLibrary.simpleMessage(
      "Play a song to see its details here.",
    ),
    "nothingToDownload": MessageLookupByLibrary.simpleMessage(
      "Nothing to download",
    ),
    "nothingToPlay": m17,
    "nothingToResume": m18,
    "nowPanel": MessageLookupByLibrary.simpleMessage("Now panel"),
    "offlineBrowseMessage": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so only downloads are shown.",
    ),
    "offlineLibraries": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so your libraries can\'t be loaded.",
    ),
    "offlineMode": MessageLookupByLibrary.simpleMessage("Offline mode"),
    "oneSongLess": MessageLookupByLibrary.simpleMessage("One song less"),
    "oneSongMore": MessageLookupByLibrary.simpleMessage("One song more"),
    "openItem": MessageLookupByLibrary.simpleMessage("Open"),
    "openPlayer": MessageLookupByLibrary.simpleMessage("Open player"),
    "openServer": MessageLookupByLibrary.simpleMessage("Open"),
    "optionsFor": m19,
    "orStopAfter": MessageLookupByLibrary.simpleMessage("Or stop after"),
    "orStopAt": MessageLookupByLibrary.simpleMessage("Or stop at"),
    "order": MessageLookupByLibrary.simpleMessage("Order"),
    "otherDisc": MessageLookupByLibrary.simpleMessage("Other"),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "pause": MessageLookupByLibrary.simpleMessage("Pause"),
    "pickYourColors": MessageLookupByLibrary.simpleMessage("Pick your colors"),
    "pinSomething": MessageLookupByLibrary.simpleMessage("Pin something"),
    "pinToHome": MessageLookupByLibrary.simpleMessage("Pin to home"),
    "pinned": MessageLookupByLibrary.simpleMessage("Pinned"),
    "pinnedAlbum": MessageLookupByLibrary.simpleMessage("Album"),
    "pinnedArtist": MessageLookupByLibrary.simpleMessage("Artist"),
    "pinnedEmpty": MessageLookupByLibrary.simpleMessage(
      "Pin albums, artists or playlists from their menu.",
    ),
    "pinnedGenre": MessageLookupByLibrary.simpleMessage("Genre"),
    "pinnedPlaylist": MessageLookupByLibrary.simpleMessage("Playlist"),
    "play": MessageLookupByLibrary.simpleMessage("Play"),
    "playCount": m20,
    "playDisc": MessageLookupByLibrary.simpleMessage("Play disc"),
    "playItem": m21,
    "playNext": MessageLookupByLibrary.simpleMessage("Play next"),
    "playOn": MessageLookupByLibrary.simpleMessage("Play on"),
    "playOnDevice": MessageLookupByLibrary.simpleMessage(
      "Play on another device",
    ),
    "playbackPosition": MessageLookupByLibrary.simpleMessage("Position"),
    "playingFrom": MessageLookupByLibrary.simpleMessage("Playing from"),
    "playingFromAlbum": MessageLookupByLibrary.simpleMessage(
      "Playing from album",
    ),
    "playingFromArtist": MessageLookupByLibrary.simpleMessage(
      "Playing from artist",
    ),
    "playingFromGenre": MessageLookupByLibrary.simpleMessage(
      "Playing from genre",
    ),
    "playingFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Playing from playlist",
    ),
    "playingNext": MessageLookupByLibrary.simpleMessage("Playing next"),
    "playlist": MessageLookupByLibrary.simpleMessage("Playlist"),
    "playlistName": MessageLookupByLibrary.simpleMessage("Playlist name"),
    "playlistOrder": MessageLookupByLibrary.simpleMessage("Playlist order"),
    "playlists": MessageLookupByLibrary.simpleMessage("Playlists"),
    "plays": MessageLookupByLibrary.simpleMessage("Plays"),
    "popular": MessageLookupByLibrary.simpleMessage("Popular"),
    "previousTrack": MessageLookupByLibrary.simpleMessage("Previous track"),
    "publicPlaylist": MessageLookupByLibrary.simpleMessage(
      "Others on the server can see it",
    ),
    "quarterEarlier": MessageLookupByLibrary.simpleMessage(
      "15 minutes earlier",
    ),
    "quarterLater": MessageLookupByLibrary.simpleMessage("15 minutes later"),
    "queue": MessageLookupByLibrary.simpleMessage("Queue"),
    "queueEmpty": MessageLookupByLibrary.simpleMessage("The queue is empty"),
    "queueEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Play an album, a playlist or a song to start one.",
    ),
    "queueNextFrom": m22,
    "queueNowPlaying": MessageLookupByLibrary.simpleMessage("Now playing"),
    "queuePlayed": MessageLookupByLibrary.simpleMessage("Played"),
    "queueUpNext": MessageLookupByLibrary.simpleMessage("Next up"),
    "quickConnect": MessageLookupByLibrary.simpleMessage("Quick Connect"),
    "rateStars": m23,
    "ratingLabel": m24,
    "readLess": MessageLookupByLibrary.simpleMessage("Read less"),
    "readMore": MessageLookupByLibrary.simpleMessage("Read more"),
    "recentReleases": MessageLookupByLibrary.simpleMessage("Recent releases"),
    "recentlyAdded": MessageLookupByLibrary.simpleMessage("Recently added"),
    "recentlyPlayed": MessageLookupByLibrary.simpleMessage("Recently played"),
    "refreshHome": MessageLookupByLibrary.simpleMessage("Refresh Home"),
    "refreshNow": MessageLookupByLibrary.simpleMessage("Refresh now"),
    "rememberServer": MessageLookupByLibrary.simpleMessage(
      "Remember this server on this computer",
    ),
    "removeDownload": MessageLookupByLibrary.simpleMessage("Remove download"),
    "removeDownloadMessage": MessageLookupByLibrary.simpleMessage(
      "Its songs will be deleted from this computer. You can download it again.",
    ),
    "removeDownloadOf": m25,
    "removeFavourite": MessageLookupByLibrary.simpleMessage(
      "Remove from favourites",
    ),
    "removeFromFavourites": MessageLookupByLibrary.simpleMessage(
      "Remove from favourites",
    ),
    "removeFromQueue": MessageLookupByLibrary.simpleMessage(
      "Remove from queue",
    ),
    "repeat": MessageLookupByLibrary.simpleMessage("Repeat"),
    "restoreWindow": MessageLookupByLibrary.simpleMessage("Restore"),
    "resumeAt": m26,
    "resumeItem": m27,
    "resumeSong": m28,
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "rows": MessageLookupByLibrary.simpleMessage("Rows"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveAsPlaylist": MessageLookupByLibrary.simpleMessage("Save as playlist"),
    "saved": MessageLookupByLibrary.simpleMessage("Saved"),
    "scanAgain": MessageLookupByLibrary.simpleMessage("Scan again"),
    "searchInPlaylist": MessageLookupByLibrary.simpleMessage(
      "Search in this playlist",
    ),
    "searchPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Search albums, artists, songs, playlists",
    ),
    "sectionFailed": MessageLookupByLibrary.simpleMessage(
      "Could not load this section.",
    ),
    "seeAll": MessageLookupByLibrary.simpleMessage("See all"),
    "seeLess": MessageLookupByLibrary.simpleMessage("See less"),
    "seeMore": MessageLookupByLibrary.simpleMessage("See more"),
    "selectLibrary": MessageLookupByLibrary.simpleMessage("Select Library"),
    "selectLibraryTitle": MessageLookupByLibrary.simpleMessage(
      "Select library",
    ),
    "serverFound": m29,
    "serverUrl": MessageLookupByLibrary.simpleMessage("Server URL"),
    "serverUrlAndLoginRequired": MessageLookupByLibrary.simpleMessage(
      "Server URL and login are required",
    ),
    "serverUrlInvalid": MessageLookupByLibrary.simpleMessage(
      "Server URL is invalid. Try something like 192.168.1.10:4533 or music.example.com",
    ),
    "serverUrlRequired": MessageLookupByLibrary.simpleMessage(
      "Server URL is required",
    ),
    "settingsAbout": MessageLookupByLibrary.simpleMessage("About"),
    "settingsConnection": MessageLookupByLibrary.simpleMessage("Connection"),
    "settingsDesktop": MessageLookupByLibrary.simpleMessage("Desktop"),
    "settingsHome": MessageLookupByLibrary.simpleMessage("Home"),
    "settingsIntegrations": MessageLookupByLibrary.simpleMessage(
      "Integrations",
    ),
    "settingsInterface": MessageLookupByLibrary.simpleMessage("Interface"),
    "settingsPlayer": MessageLookupByLibrary.simpleMessage("Player"),
    "settingsServers": MessageLookupByLibrary.simpleMessage("Servers"),
    "settingsSupport": MessageLookupByLibrary.simpleMessage("Support"),
    "showAllSongs": m30,
    "showOnHome": MessageLookupByLibrary.simpleMessage("Show on Home"),
    "shuffle": MessageLookupByLibrary.simpleMessage("Shuffle"),
    "shuffleFavourites": MessageLookupByLibrary.simpleMessage(
      "Shuffle favourites",
    ),
    "shuffleQueue": MessageLookupByLibrary.simpleMessage("Shuffle queue"),
    "signIn": MessageLookupByLibrary.simpleMessage("Sign In"),
    "signInAgain": MessageLookupByLibrary.simpleMessage("Sign in again"),
    "signInButton": MessageLookupByLibrary.simpleMessage("Sign in"),
    "signInSubtitle": MessageLookupByLibrary.simpleMessage(
      "Navidrome, Subsonic or OpenSubsonic",
    ),
    "signInToRondo": MessageLookupByLibrary.simpleMessage("Sign in to Rondo"),
    "signingIn": MessageLookupByLibrary.simpleMessage("Signing in…"),
    "sleep": MessageLookupByLibrary.simpleMessage("Sleep"),
    "sleepAfterSongs": m31,
    "sleepClock": MessageLookupByLibrary.simpleMessage("Clock"),
    "sleepEndOfSong": MessageLookupByLibrary.simpleMessage("End of this song"),
    "sleepMinutes": m32,
    "sleepSongs": m33,
    "sleepSongsLeft": m34,
    "sleepStopAfter": MessageLookupByLibrary.simpleMessage("Or stop after"),
    "sleepStopAt": MessageLookupByLibrary.simpleMessage("Or stop at"),
    "sleepStopsAt": m35,
    "sleepStopsIn": m36,
    "sleepTime": MessageLookupByLibrary.simpleMessage("Time"),
    "sleepTimer": MessageLookupByLibrary.simpleMessage("Sleep timer"),
    "sleepTimerOn": m37,
    "sleepTracks": MessageLookupByLibrary.simpleMessage("Tracks"),
    "smallerLyrics": MessageLookupByLibrary.simpleMessage(
      "Smaller lyrics text",
    ),
    "smartPlaylists": MessageLookupByLibrary.simpleMessage("Smart playlists"),
    "smartTruncated": MessageLookupByLibrary.simpleMessage(
      "These rules cover a large part of the library, so only part of it was checked.",
    ),
    "songCount": m38,
    "songInfo": MessageLookupByLibrary.simpleMessage("Info"),
    "songOfSongs": m39,
    "songOptions": MessageLookupByLibrary.simpleMessage("Song options"),
    "songs": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsSelected": m40,
    "sortAlbumArtist": MessageLookupByLibrary.simpleMessage("Album artist"),
    "sortBy": MessageLookupByLibrary.simpleMessage("Sort by"),
    "sortDateAdded": MessageLookupByLibrary.simpleMessage("Date added"),
    "sortDateLiked": MessageLookupByLibrary.simpleMessage("Date liked"),
    "sortName": MessageLookupByLibrary.simpleMessage("Name"),
    "sortPlaylists": MessageLookupByLibrary.simpleMessage("Sort playlists"),
    "sortRandom": MessageLookupByLibrary.simpleMessage("Random"),
    "sortRating": MessageLookupByLibrary.simpleMessage("Rating"),
    "sortRecentlyUpdated": MessageLookupByLibrary.simpleMessage(
      "Recently updated",
    ),
    "stageView": MessageLookupByLibrary.simpleMessage("Stage view"),
    "start": MessageLookupByLibrary.simpleMessage("Start"),
    "startArtistMix": MessageLookupByLibrary.simpleMessage("Start artist mix"),
    "startGenreMix": MessageLookupByLibrary.simpleMessage("Start genre mix"),
    "stats": MessageLookupByLibrary.simpleMessage("Stats"),
    "stopDownload": MessageLookupByLibrary.simpleMessage("Stop download"),
    "stopIn": MessageLookupByLibrary.simpleMessage("Stop in"),
    "stopTimer": MessageLookupByLibrary.simpleMessage("Stop timer"),
    "switchServer": MessageLookupByLibrary.simpleMessage("Switch server"),
    "tabBrowse": MessageLookupByLibrary.simpleMessage("Browse"),
    "tabDownloads": MessageLookupByLibrary.simpleMessage("Downloads"),
    "tabHome": MessageLookupByLibrary.simpleMessage("Home"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("Settings"),
    "tiles": MessageLookupByLibrary.simpleMessage("Tiles"),
    "title": MessageLookupByLibrary.simpleMessage("Title"),
    "todayAt": m41,
    "trackOfCount": m42,
    "trustCertificate": MessageLookupByLibrary.simpleMessage(
      "Trust this certificate",
    ),
    "unmute": MessageLookupByLibrary.simpleMessage("Unmute"),
    "unpinFromHome": MessageLookupByLibrary.simpleMessage("Unpin from home"),
    "updateTimer": MessageLookupByLibrary.simpleMessage("Update"),
    "updatesByHand": MessageLookupByLibrary.simpleMessage(
      "Updates when you ask",
    ),
    "updatesDaily": MessageLookupByLibrary.simpleMessage("Updates daily"),
    "updatesEvery": m43,
    "updatesLive": MessageLookupByLibrary.simpleMessage("Updates as you play"),
    "updatesWeekly": MessageLookupByLibrary.simpleMessage("Updates weekly"),
    "volume": MessageLookupByLibrary.simpleMessage("Volume"),
    "welcomeTagline": MessageLookupByLibrary.simpleMessage(
      "Your Navidrome, Subsonic or OpenSubsonic library, on your desktop.",
    ),
    "yesterdayAt": m44,
    "youMayAlsoLike": MessageLookupByLibrary.simpleMessage("You may also like"),
  };
}
