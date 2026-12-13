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

  static String m0(name) => "Drag to reorder ${name}";

  static String m1(name) => "Options for ${name}";

  static String m2(name) => "Resume ${name}";

  static String m3(server) => "${server} server found";

  static String m4(count) => "${count} min";

  static String m5(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m6(index, count) => "Track ${index} of ${count}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "addFavourite": MessageLookupByLibrary.simpleMessage("Add to favourites"),
    "albums": MessageLookupByLibrary.simpleMessage("Albums"),
    "artists": MessageLookupByLibrary.simpleMessage("Artists"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closePanel": MessageLookupByLibrary.simpleMessage("Close panel"),
    "closePlayer": MessageLookupByLibrary.simpleMessage("Close player"),
    "couldNotLoadLibraries": MessageLookupByLibrary.simpleMessage(
      "Could not load your libraries.",
    ),
    "couldNotLoadLyrics": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load lyrics",
    ),
    "dragToReorder": m0,
    "enterServerAddress": MessageLookupByLibrary.simpleMessage(
      "Enter a server address",
    ),
    "favourites": MessageLookupByLibrary.simpleMessage("Favourites"),
    "genres": MessageLookupByLibrary.simpleMessage("Genres"),
    "goBack": MessageLookupByLibrary.simpleMessage("Back"),
    "goForward": MessageLookupByLibrary.simpleMessage("Forward"),
    "goOffline": MessageLookupByLibrary.simpleMessage("Go offline"),
    "hideLyrics": MessageLookupByLibrary.simpleMessage("Hide lyrics"),
    "infinitePlayback": MessageLookupByLibrary.simpleMessage(
      "Infinite playback",
    ),
    "leaveOfflineMode": MessageLookupByLibrary.simpleMessage(
      "Leave offline mode",
    ),
    "letterIndex": MessageLookupByLibrary.simpleMessage("A to Z index"),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "logout": MessageLookupByLibrary.simpleMessage("Logout"),
    "lookingForLyrics": MessageLookupByLibrary.simpleMessage(
      "Looking for lyrics",
    ),
    "lyrics": MessageLookupByLibrary.simpleMessage("Lyrics"),
    "maximiseWindow": MessageLookupByLibrary.simpleMessage("Maximise"),
    "minimiseWindow": MessageLookupByLibrary.simpleMessage("Minimise"),
    "moreOptions": MessageLookupByLibrary.simpleMessage("More options"),
    "mute": MessageLookupByLibrary.simpleMessage("Mute"),
    "nextTrack": MessageLookupByLibrary.simpleMessage("Next track"),
    "noLibraries": MessageLookupByLibrary.simpleMessage(
      "No libraries found :(",
    ),
    "noLyrics": MessageLookupByLibrary.simpleMessage(
      "No lyrics for this track",
    ),
    "noServer": MessageLookupByLibrary.simpleMessage("No server"),
    "notBuiltYet": MessageLookupByLibrary.simpleMessage(
      "This page is built in a later milestone.",
    ),
    "notSignedIn": MessageLookupByLibrary.simpleMessage("Not signed in"),
    "nothingPlaying": MessageLookupByLibrary.simpleMessage("Nothing playing"),
    "nowPanel": MessageLookupByLibrary.simpleMessage("Now panel"),
    "offlineLibraries": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so your libraries can\'t be loaded.",
    ),
    "offlineMode": MessageLookupByLibrary.simpleMessage("Offline mode"),
    "openPlayer": MessageLookupByLibrary.simpleMessage("Open player"),
    "optionsFor": m1,
    "orStopAfter": MessageLookupByLibrary.simpleMessage("Or stop after"),
    "orStopAt": MessageLookupByLibrary.simpleMessage("Or stop at"),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "pause": MessageLookupByLibrary.simpleMessage("Pause"),
    "pickYourColors": MessageLookupByLibrary.simpleMessage("Pick your colors"),
    "pinSomething": MessageLookupByLibrary.simpleMessage("Pin something"),
    "pinned": MessageLookupByLibrary.simpleMessage("Pinned"),
    "pinnedAlbum": MessageLookupByLibrary.simpleMessage("Album"),
    "pinnedArtist": MessageLookupByLibrary.simpleMessage("Artist"),
    "pinnedEmpty": MessageLookupByLibrary.simpleMessage(
      "Pin albums, artists or playlists from their menu.",
    ),
    "pinnedGenre": MessageLookupByLibrary.simpleMessage("Genre"),
    "pinnedPlaylist": MessageLookupByLibrary.simpleMessage("Playlist"),
    "play": MessageLookupByLibrary.simpleMessage("Play"),
    "playOn": MessageLookupByLibrary.simpleMessage("Play on"),
    "playOnDevice": MessageLookupByLibrary.simpleMessage(
      "Play on another device",
    ),
    "playbackPosition": MessageLookupByLibrary.simpleMessage("Position"),
    "playingFromAlbum": MessageLookupByLibrary.simpleMessage(
      "Playing from album",
    ),
    "playlists": MessageLookupByLibrary.simpleMessage("Playlists"),
    "previousTrack": MessageLookupByLibrary.simpleMessage("Previous track"),
    "queue": MessageLookupByLibrary.simpleMessage("Queue"),
    "quickConnect": MessageLookupByLibrary.simpleMessage("Quick Connect"),
    "removeFavourite": MessageLookupByLibrary.simpleMessage(
      "Remove from favourites",
    ),
    "removeFromQueue": MessageLookupByLibrary.simpleMessage(
      "Remove from queue",
    ),
    "repeat": MessageLookupByLibrary.simpleMessage("Repeat"),
    "restoreWindow": MessageLookupByLibrary.simpleMessage("Restore"),
    "resumeItem": m2,
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saved": MessageLookupByLibrary.simpleMessage("Saved"),
    "scanAgain": MessageLookupByLibrary.simpleMessage("Scan again"),
    "searchPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Search albums, artists, songs, playlists",
    ),
    "seeAll": MessageLookupByLibrary.simpleMessage("See all"),
    "selectLibrary": MessageLookupByLibrary.simpleMessage("Select Library"),
    "serverFound": m3,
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
    "shuffle": MessageLookupByLibrary.simpleMessage("Shuffle"),
    "signIn": MessageLookupByLibrary.simpleMessage("Sign In"),
    "signInSubtitle": MessageLookupByLibrary.simpleMessage(
      "Navidrome, Subsonic or OpenSubsonic",
    ),
    "signInToRondo": MessageLookupByLibrary.simpleMessage("Sign in to Rondo"),
    "sleep": MessageLookupByLibrary.simpleMessage("Sleep"),
    "sleepClock": MessageLookupByLibrary.simpleMessage("Clock"),
    "sleepMinutes": m4,
    "sleepTime": MessageLookupByLibrary.simpleMessage("Time"),
    "sleepTimer": MessageLookupByLibrary.simpleMessage("Sleep timer"),
    "sleepTracks": MessageLookupByLibrary.simpleMessage("Tracks"),
    "songCount": m5,
    "songInfo": MessageLookupByLibrary.simpleMessage("Info"),
    "songOptions": MessageLookupByLibrary.simpleMessage("Song options"),
    "songs": MessageLookupByLibrary.simpleMessage("Songs"),
    "sortPlaylists": MessageLookupByLibrary.simpleMessage("Sort playlists"),
    "stageView": MessageLookupByLibrary.simpleMessage("Stage view"),
    "stats": MessageLookupByLibrary.simpleMessage("Stats"),
    "stopIn": MessageLookupByLibrary.simpleMessage("Stop in"),
    "stopTimer": MessageLookupByLibrary.simpleMessage("Stop timer"),
    "switchServer": MessageLookupByLibrary.simpleMessage("Switch server"),
    "tabBrowse": MessageLookupByLibrary.simpleMessage("Browse"),
    "tabDownloads": MessageLookupByLibrary.simpleMessage("Downloads"),
    "tabHome": MessageLookupByLibrary.simpleMessage("Home"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("Settings"),
    "trackOfCount": m6,
    "unmute": MessageLookupByLibrary.simpleMessage("Unmute"),
    "volume": MessageLookupByLibrary.simpleMessage("Volume"),
  };
}
