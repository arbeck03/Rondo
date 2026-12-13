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

  static String m8(letter) => "Jump to ${letter}";

  static String m9(count) =>
      "${Intl.plural(count, one: 'Its downloaded song will be deleted from this computer.', other: 'Its ${count} downloaded songs will be deleted from this computer.')}";

  static String m10(name) => "Log out of ${name}?";

  static String m11(minutes) => "${minutes} min";

  static String m12(name) => "More from ${name}";

  static String m13(name) => "Nothing to play in \"${name}\"";

  static String m14(name) => "Nothing to resume in \"${name}\"";

  static String m15(name) => "Options for ${name}";

  static String m16(count) =>
      "${Intl.plural(count, one: '1 play', other: '${count} plays')}";

  static String m17(name) => "Play ${name}";

  static String m18(name) => "Remove the download of \"${name}\"?";

  static String m19(time) => "Resume at ${time}";

  static String m20(name) => "Resume ${name}";

  static String m21(name, time) => "Resume · ${name} ${time}";

  static String m22(server) => "${server} server found";

  static String m23(count) => "Show all ${count} songs";

  static String m24(count) => "${count} min";

  static String m25(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m26(index, count) => "Song ${index} of ${count}";

  static String m27(count) =>
      "${Intl.plural(count, one: '1 selected', other: '${count} selected')}";

  static String m28(index, count) => "Track ${index} of ${count}";

  static String m29(when) => "Updates: ${when}";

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
    "hideLyrics": MessageLookupByLibrary.simpleMessage("Hide lyrics"),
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
    "jumpBackIn": MessageLookupByLibrary.simpleMessage("Jump back in"),
    "jumpTo": m8,
    "jumpToLetter": MessageLookupByLibrary.simpleMessage("Jump to letter"),
    "last30Days": MessageLookupByLibrary.simpleMessage("Last 30 days"),
    "leaveOfflineMode": MessageLookupByLibrary.simpleMessage(
      "Leave offline mode",
    ),
    "letterIndex": MessageLookupByLibrary.simpleMessage("A to Z index"),
    "likedSongs": MessageLookupByLibrary.simpleMessage("Liked songs"),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "logOut": MessageLookupByLibrary.simpleMessage("Log out"),
    "logOutDeletesDownloads": m9,
    "logOutMessage": MessageLookupByLibrary.simpleMessage(
      "You will be signed out of this server.",
    ),
    "logOutOf": m10,
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "logout": MessageLookupByLibrary.simpleMessage("Logout"),
    "lookingForLyrics": MessageLookupByLibrary.simpleMessage(
      "Looking for lyrics",
    ),
    "lyrics": MessageLookupByLibrary.simpleMessage("Lyrics"),
    "madeForYou": MessageLookupByLibrary.simpleMessage("Made for you"),
    "manageServers": MessageLookupByLibrary.simpleMessage("Manage servers"),
    "maximiseWindow": MessageLookupByLibrary.simpleMessage("Maximise"),
    "minimiseWindow": MessageLookupByLibrary.simpleMessage("Minimise"),
    "minutesLength": m11,
    "moreForAlbum": MessageLookupByLibrary.simpleMessage("More for this album"),
    "moreForArtist": MessageLookupByLibrary.simpleMessage(
      "More for this artist",
    ),
    "moreForPlaylist": MessageLookupByLibrary.simpleMessage(
      "More for this playlist",
    ),
    "moreFrom": m12,
    "moreOptions": MessageLookupByLibrary.simpleMessage("More options"),
    "mute": MessageLookupByLibrary.simpleMessage("Mute"),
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
    "nothingToDownload": MessageLookupByLibrary.simpleMessage(
      "Nothing to download",
    ),
    "nothingToPlay": m13,
    "nothingToResume": m14,
    "nowPanel": MessageLookupByLibrary.simpleMessage("Now panel"),
    "offlineBrowseMessage": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so only downloads are shown.",
    ),
    "offlineLibraries": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so your libraries can\'t be loaded.",
    ),
    "offlineMode": MessageLookupByLibrary.simpleMessage("Offline mode"),
    "openItem": MessageLookupByLibrary.simpleMessage("Open"),
    "openPlayer": MessageLookupByLibrary.simpleMessage("Open player"),
    "openServer": MessageLookupByLibrary.simpleMessage("Open"),
    "optionsFor": m15,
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
    "playCount": m16,
    "playDisc": MessageLookupByLibrary.simpleMessage("Play disc"),
    "playItem": m17,
    "playNext": MessageLookupByLibrary.simpleMessage("Play next"),
    "playOn": MessageLookupByLibrary.simpleMessage("Play on"),
    "playOnDevice": MessageLookupByLibrary.simpleMessage(
      "Play on another device",
    ),
    "playbackPosition": MessageLookupByLibrary.simpleMessage("Position"),
    "playingFromAlbum": MessageLookupByLibrary.simpleMessage(
      "Playing from album",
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
    "queue": MessageLookupByLibrary.simpleMessage("Queue"),
    "quickConnect": MessageLookupByLibrary.simpleMessage("Quick Connect"),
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
    "removeDownloadOf": m18,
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
    "resumeAt": m19,
    "resumeItem": m20,
    "resumeSong": m21,
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "rows": MessageLookupByLibrary.simpleMessage("Rows"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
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
    "serverFound": m22,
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
    "showAllSongs": m23,
    "showOnHome": MessageLookupByLibrary.simpleMessage("Show on Home"),
    "shuffle": MessageLookupByLibrary.simpleMessage("Shuffle"),
    "shuffleFavourites": MessageLookupByLibrary.simpleMessage(
      "Shuffle favourites",
    ),
    "signIn": MessageLookupByLibrary.simpleMessage("Sign In"),
    "signInAgain": MessageLookupByLibrary.simpleMessage("Sign in again"),
    "signInButton": MessageLookupByLibrary.simpleMessage("Sign in"),
    "signInSubtitle": MessageLookupByLibrary.simpleMessage(
      "Navidrome, Subsonic or OpenSubsonic",
    ),
    "signInToRondo": MessageLookupByLibrary.simpleMessage("Sign in to Rondo"),
    "signingIn": MessageLookupByLibrary.simpleMessage("Signing in…"),
    "sleep": MessageLookupByLibrary.simpleMessage("Sleep"),
    "sleepClock": MessageLookupByLibrary.simpleMessage("Clock"),
    "sleepMinutes": m24,
    "sleepTime": MessageLookupByLibrary.simpleMessage("Time"),
    "sleepTimer": MessageLookupByLibrary.simpleMessage("Sleep timer"),
    "sleepTracks": MessageLookupByLibrary.simpleMessage("Tracks"),
    "smartPlaylists": MessageLookupByLibrary.simpleMessage("Smart playlists"),
    "smartTruncated": MessageLookupByLibrary.simpleMessage(
      "These rules cover a large part of the library, so only part of it was checked.",
    ),
    "songCount": m25,
    "songInfo": MessageLookupByLibrary.simpleMessage("Info"),
    "songOfSongs": m26,
    "songOptions": MessageLookupByLibrary.simpleMessage("Song options"),
    "songs": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsSelected": m27,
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
    "trackOfCount": m28,
    "trustCertificate": MessageLookupByLibrary.simpleMessage(
      "Trust this certificate",
    ),
    "unmute": MessageLookupByLibrary.simpleMessage("Unmute"),
    "unpinFromHome": MessageLookupByLibrary.simpleMessage("Unpin from home"),
    "updatesByHand": MessageLookupByLibrary.simpleMessage(
      "Updates when you ask",
    ),
    "updatesDaily": MessageLookupByLibrary.simpleMessage("Updates daily"),
    "updatesEvery": m29,
    "updatesLive": MessageLookupByLibrary.simpleMessage("Updates as you play"),
    "updatesWeekly": MessageLookupByLibrary.simpleMessage("Updates weekly"),
    "volume": MessageLookupByLibrary.simpleMessage("Volume"),
    "welcomeTagline": MessageLookupByLibrary.simpleMessage(
      "Your Navidrome, Subsonic or OpenSubsonic library, on your desktop.",
    ),
    "youMayAlsoLike": MessageLookupByLibrary.simpleMessage("You may also like"),
  };
}
