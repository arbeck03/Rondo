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
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "clear": MessageLookupByLibrary.simpleMessage("Clear"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closePlayer": MessageLookupByLibrary.simpleMessage("Close player"),
    "couldNotLoadLibraries": MessageLookupByLibrary.simpleMessage(
      "Could not load your libraries.",
    ),
    "couldNotLoadLyrics": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load lyrics",
    ),
    "dismiss": MessageLookupByLibrary.simpleMessage("Dismiss"),
    "dragToReorder": m0,
    "enterServerAddress": MessageLookupByLibrary.simpleMessage(
      "Enter a server address",
    ),
    "goOffline": MessageLookupByLibrary.simpleMessage("Go offline"),
    "goOnline": MessageLookupByLibrary.simpleMessage("Go online"),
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
    "moreOptions": MessageLookupByLibrary.simpleMessage("More options"),
    "nextTrack": MessageLookupByLibrary.simpleMessage("Next track"),
    "noLibraries": MessageLookupByLibrary.simpleMessage(
      "No libraries found :(",
    ),
    "noLyrics": MessageLookupByLibrary.simpleMessage(
      "No lyrics for this track",
    ),
    "notInLibrary": MessageLookupByLibrary.simpleMessage("Not in library"),
    "notInLibraryHint": MessageLookupByLibrary.simpleMessage(
      "This item is not hosted in your Navidrome library. It streams on demand.",
    ),
    "offlineByChoice": MessageLookupByLibrary.simpleMessage(
      "You’re offline by choice",
    ),
    "offlineLibraries": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so your libraries can\'t be loaded.",
    ),
    "onThisPhone": MessageLookupByLibrary.simpleMessage("On this phone"),
    "onlySavedPlays": MessageLookupByLibrary.simpleMessage(
      "Only saved music plays",
    ),
    "openPlayer": MessageLookupByLibrary.simpleMessage("Open player"),
    "optionsFor": m1,
    "orStopAfter": MessageLookupByLibrary.simpleMessage("Or stop after"),
    "orStopAt": MessageLookupByLibrary.simpleMessage("Or stop at"),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "pause": MessageLookupByLibrary.simpleMessage("Pause"),
    "pickYourColors": MessageLookupByLibrary.simpleMessage("Pick your colors"),
    "pinned": MessageLookupByLibrary.simpleMessage("Pinned"),
    "play": MessageLookupByLibrary.simpleMessage("Play"),
    "playOn": MessageLookupByLibrary.simpleMessage("Play on"),
    "playOnDevice": MessageLookupByLibrary.simpleMessage(
      "Play on another device",
    ),
    "playingFromAlbum": MessageLookupByLibrary.simpleMessage(
      "Playing from album",
    ),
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
    "resumeItem": m2,
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saved": MessageLookupByLibrary.simpleMessage("Saved"),
    "savedStillPlays": MessageLookupByLibrary.simpleMessage(
      "What’s on this phone still plays",
    ),
    "scanAgain": MessageLookupByLibrary.simpleMessage("Scan again"),
    "searchHint": MessageLookupByLibrary.simpleMessage(
      "Songs, albums, lyrics, artists",
    ),
    "seeAll": MessageLookupByLibrary.simpleMessage("See all"),
    "selectLibrary": MessageLookupByLibrary.simpleMessage("Select Library"),
    "serverFound": m3,
    "serverSilentNotice": MessageLookupByLibrary.simpleMessage(
      "Your server isn’t answering",
    ),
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
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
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
    "sleepTracks": MessageLookupByLibrary.simpleMessage("Tracks"),
    "songCount": m5,
    "songOptions": MessageLookupByLibrary.simpleMessage("Song options"),
    "sortPlaylists": MessageLookupByLibrary.simpleMessage("Sort playlists"),
    "stopIn": MessageLookupByLibrary.simpleMessage("Stop in"),
    "stopTimer": MessageLookupByLibrary.simpleMessage("Stop timer"),
    "switchServer": MessageLookupByLibrary.simpleMessage("Switch server"),
    "tabHome": MessageLookupByLibrary.simpleMessage("Home"),
    "tabLibrary": MessageLookupByLibrary.simpleMessage("Library"),
    "tabSearch": MessageLookupByLibrary.simpleMessage("Search"),
    "trackOfCount": m6,
  };
}
