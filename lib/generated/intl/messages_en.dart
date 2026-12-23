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

  static String m0(first, second) => "${first} and ${second}";

  static String m1(name) => "Move ${name}";

  static String m2(count) =>
      "${Intl.plural(count, two: 'Both play the same thing. Move the top slider and they change together.', other: 'They all play the same thing. Move the top slider and they change together.')}";

  static String m3(name) => "Group with ${name}";

  static String m4(quality) =>
      "Your server converts it to ${quality} on the way.";

  static String m5(time) => "In ${time}";

  static String m6(name) => "Take ${name} out of the group";

  static String m7(time) => "${time} left";

  static String m8(count) =>
      "${Intl.plural(count, one: 'minute', other: 'minutes')}";

  static String m9(cast) =>
      "${Intl.select(cast, {'yes': 'No Cast or DLNA devices found on this network.', 'other': 'No DLNA devices found on this network.'})}";

  static String m10(name) => "Options for ${name}";

  static String m11(name) => "Remove ${name} from this phone?";

  static String m12(name) => "Resume ${name}";

  static String m13(server) => "${server} server found";

  static String m14(count) => "${count} min";

  static String m15(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m16(count) =>
      "${Intl.plural(count, one: 'song', other: 'songs')}";

  static String m17(time) => "Stops at ${time}";

  static String m18(count) =>
      "${Intl.plural(count, zero: 'Not yet', one: 'Once', other: '${count} times')}";

  static String m19(index, count) => "Track ${index} of ${count}";

  static String m20(name) => "Volume of ${name}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "aboutThisFile": MessageLookupByLibrary.simpleMessage("About this file"),
    "addFavourite": MessageLookupByLibrary.simpleMessage("Add to favourites"),
    "addTo": MessageLookupByLibrary.simpleMessage("Add to"),
    "and": m0,
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "change": MessageLookupByLibrary.simpleMessage("Change"),
    "clear": MessageLookupByLibrary.simpleMessage("Clear"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closeLyrics": MessageLookupByLibrary.simpleMessage("Close lyrics"),
    "closePlayer": MessageLookupByLibrary.simpleMessage("Close player"),
    "couldNotLoadLibraries": MessageLookupByLibrary.simpleMessage(
      "Could not load your libraries.",
    ),
    "couldNotLoadLyrics": MessageLookupByLibrary.simpleMessage(
      "Couldn’t load lyrics",
    ),
    "dismiss": MessageLookupByLibrary.simpleMessage("Dismiss"),
    "done": MessageLookupByLibrary.simpleMessage("Done"),
    "dragToReorder": m1,
    "enterServerAddress": MessageLookupByLibrary.simpleMessage(
      "Enter a server address",
    ),
    "fileAdded": MessageLookupByLibrary.simpleMessage("Added"),
    "fileBitrate": MessageLookupByLibrary.simpleMessage("Bitrate"),
    "fileFormat": MessageLookupByLibrary.simpleMessage("Format"),
    "fileLoudness": MessageLookupByLibrary.simpleMessage("Loudness"),
    "fileOnServer": MessageLookupByLibrary.simpleMessage("On your server"),
    "filePlayed": MessageLookupByLibrary.simpleMessage("Played"),
    "filePlaysFrom": MessageLookupByLibrary.simpleMessage(
      "Where it plays from",
    ),
    "fileSize": MessageLookupByLibrary.simpleMessage("Size"),
    "finishesEachSong": MessageLookupByLibrary.simpleMessage(
      "Finishes each song",
    ),
    "goOffline": MessageLookupByLibrary.simpleMessage("Go offline"),
    "goOnline": MessageLookupByLibrary.simpleMessage("Go online"),
    "groupHint": m2,
    "groupWith": m3,
    "hearCopy": MessageLookupByLibrary.simpleMessage(
      "You hear a smaller copy.",
    ),
    "hearCopyHint": m4,
    "hearOriginal": MessageLookupByLibrary.simpleMessage(
      "You hear the original.",
    ),
    "hearOriginalHint": MessageLookupByLibrary.simpleMessage(
      "Rondo plays the file as it is, without converting it.",
    ),
    "hideLyrics": MessageLookupByLibrary.simpleMessage("Hide lyrics"),
    "inMinutes": m5,
    "infinitePlayback": MessageLookupByLibrary.simpleMessage(
      "Infinite playback",
    ),
    "infinitePlaybackHint": MessageLookupByLibrary.simpleMessage(
      "Keeps going with songs that fit",
    ),
    "instrumental": MessageLookupByLibrary.simpleMessage("Instrumental"),
    "instrumentalHint": MessageLookupByLibrary.simpleMessage(
      "Marked as having no words. Nothing to read, just listen.",
    ),
    "keepIt": MessageLookupByLibrary.simpleMessage("Keep it"),
    "leaveGroup": m6,
    "leaveOfflineMode": MessageLookupByLibrary.simpleMessage(
      "Leave offline mode",
    ),
    "letterIndex": MessageLookupByLibrary.simpleMessage("A to Z index"),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "logout": MessageLookupByLibrary.simpleMessage("Logout"),
    "lookingForDevices": MessageLookupByLibrary.simpleMessage(
      "Looking for devices",
    ),
    "lookingForLyrics": MessageLookupByLibrary.simpleMessage(
      "Looking for lyrics",
    ),
    "love": MessageLookupByLibrary.simpleMessage("Love"),
    "loved": MessageLookupByLibrary.simpleMessage("Loved"),
    "lyrics": MessageLookupByLibrary.simpleMessage("Lyrics"),
    "lyricsErrorHint": MessageLookupByLibrary.simpleMessage(
      "There was no answer. The music isn’t affected.",
    ),
    "lyricsLookupBoth": MessageLookupByLibrary.simpleMessage(
      "Your server first, then LRCLIB.",
    ),
    "lyricsLookupServer": MessageLookupByLibrary.simpleMessage(
      "Asking your server.",
    ),
    "minutesLeft": m7,
    "minutesWord": m8,
    "moreOptions": MessageLookupByLibrary.simpleMessage("More options"),
    "mute": MessageLookupByLibrary.simpleMessage("Mute"),
    "nextTrack": MessageLookupByLibrary.simpleMessage("Next track"),
    "nextUp": MessageLookupByLibrary.simpleMessage("Next up"),
    "noDevices": m9,
    "noLibraries": MessageLookupByLibrary.simpleMessage(
      "No libraries found :(",
    ),
    "noLyrics": MessageLookupByLibrary.simpleMessage("No lyrics for this song"),
    "noLyricsBoth": MessageLookupByLibrary.simpleMessage(
      "Neither your server nor LRCLIB has them. If you do, add an .lrc file next to the song.",
    ),
    "noLyricsOffline": MessageLookupByLibrary.simpleMessage(
      "There are none saved on this phone, and your server can’t be asked right now.",
    ),
    "noLyricsServer": MessageLookupByLibrary.simpleMessage(
      "Your server doesn’t have them. If you do, add an .lrc file next to the song.",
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
    "onTheClock": MessageLookupByLibrary.simpleMessage("on the clock"),
    "onThisPhone": MessageLookupByLibrary.simpleMessage("On this phone"),
    "onlySavedPlays": MessageLookupByLibrary.simpleMessage(
      "Only saved music plays",
    ),
    "openPlayer": MessageLookupByLibrary.simpleMessage("Open player"),
    "optionsFor": m10,
    "orStopAfter": MessageLookupByLibrary.simpleMessage("Or stop after"),
    "orStopAt": MessageLookupByLibrary.simpleMessage("Or stop at"),
    "otherOutputs": MessageLookupByLibrary.simpleMessage(
      "Bluetooth and other outputs",
    ),
    "otherOutputsFailed": MessageLookupByLibrary.simpleMessage(
      "Android has no output switcher here",
    ),
    "otherOutputsHint": MessageLookupByLibrary.simpleMessage(
      "Opens Android’s output switcher",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "pause": MessageLookupByLibrary.simpleMessage("Pause"),
    "perAlbum": MessageLookupByLibrary.simpleMessage("per album"),
    "perSong": MessageLookupByLibrary.simpleMessage("per song"),
    "pickYourColors": MessageLookupByLibrary.simpleMessage("Pick your colors"),
    "pinned": MessageLookupByLibrary.simpleMessage("Pinned"),
    "play": MessageLookupByLibrary.simpleMessage("Play"),
    "playNext": MessageLookupByLibrary.simpleMessage("Play next"),
    "playOn": MessageLookupByLibrary.simpleMessage("Play on"),
    "playOnDevice": MessageLookupByLibrary.simpleMessage(
      "Play on another device",
    ),
    "playSongsLikeThis": MessageLookupByLibrary.simpleMessage(
      "Play songs like this",
    ),
    "playingFromAlbum": MessageLookupByLibrary.simpleMessage(
      "Playing from album",
    ),
    "playingHere": MessageLookupByLibrary.simpleMessage("Playing here"),
    "playingOn": MessageLookupByLibrary.simpleMessage("Playing on"),
    "playsFromOcto": MessageLookupByLibrary.simpleMessage(
      "Octo, not in your library",
    ),
    "playsFromPhone": MessageLookupByLibrary.simpleMessage(
      "This phone, saved copy",
    ),
    "playsFromServer": MessageLookupByLibrary.simpleMessage("Your server"),
    "previousTrack": MessageLookupByLibrary.simpleMessage("Previous track"),
    "queue": MessageLookupByLibrary.simpleMessage("Queue"),
    "quickConnect": MessageLookupByLibrary.simpleMessage("Quick Connect"),
    "remove": MessageLookupByLibrary.simpleMessage("Remove"),
    "removeFavourite": MessageLookupByLibrary.simpleMessage(
      "Remove from favourites",
    ),
    "removeFromPhoneHint": MessageLookupByLibrary.simpleMessage(
      "It stays in your library and on your server, and plays whenever you’re connected.",
    ),
    "removeFromQueue": MessageLookupByLibrary.simpleMessage(
      "Remove from queue",
    ),
    "removeSongFromPhone": m11,
    "repeat": MessageLookupByLibrary.simpleMessage("Repeat"),
    "resumeItem": m12,
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saved": MessageLookupByLibrary.simpleMessage("Saved"),
    "savedStillPlays": MessageLookupByLibrary.simpleMessage(
      "What’s on this phone still plays",
    ),
    "scanAgain": MessageLookupByLibrary.simpleMessage("Scan again"),
    "searchAgain": MessageLookupByLibrary.simpleMessage("Search again"),
    "searchHint": MessageLookupByLibrary.simpleMessage(
      "Songs, albums, lyrics, artists",
    ),
    "seeAll": MessageLookupByLibrary.simpleMessage("See all"),
    "selectLibrary": MessageLookupByLibrary.simpleMessage("Select Library"),
    "serverFound": m13,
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
    "sleepAmount": MessageLookupByLibrary.simpleMessage("Amount"),
    "sleepClock": MessageLookupByLibrary.simpleMessage("Clock"),
    "sleepMinutes": m14,
    "sleepSongs": MessageLookupByLibrary.simpleMessage("Songs"),
    "sleepTime": MessageLookupByLibrary.simpleMessage("Time"),
    "sleepTracks": MessageLookupByLibrary.simpleMessage("Tracks"),
    "songCount": m15,
    "songOptions": MessageLookupByLibrary.simpleMessage("Song options"),
    "songsWord": m16,
    "sortPlaylists": MessageLookupByLibrary.simpleMessage("Sort playlists"),
    "speakerGroup": MessageLookupByLibrary.simpleMessage("Speaker group"),
    "startTimer": MessageLookupByLibrary.simpleMessage("Start timer"),
    "stopIn": MessageLookupByLibrary.simpleMessage("Stop in"),
    "stopTimer": MessageLookupByLibrary.simpleMessage("Stop timer"),
    "stopsAt": m17,
    "switchServer": MessageLookupByLibrary.simpleMessage("Switch server"),
    "tabHome": MessageLookupByLibrary.simpleMessage("Home"),
    "tabLibrary": MessageLookupByLibrary.simpleMessage("Library"),
    "tabSearch": MessageLookupByLibrary.simpleMessage("Search"),
    "thisDevice": MessageLookupByLibrary.simpleMessage("This device"),
    "thisPhone": MessageLookupByLibrary.simpleMessage("This phone"),
    "thisTablet": MessageLookupByLibrary.simpleMessage("This tablet"),
    "timesPlayed": m18,
    "together": MessageLookupByLibrary.simpleMessage("Together"),
    "trackOfCount": m19,
    "tryAgain": MessageLookupByLibrary.simpleMessage("Try again"),
    "typeSongs": MessageLookupByLibrary.simpleMessage("How many songs?"),
    "ungroup": MessageLookupByLibrary.simpleMessage("Ungroup"),
    "unmute": MessageLookupByLibrary.simpleMessage("Unmute"),
    "viewOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "View on MusicBrainz",
    ),
    "volume": MessageLookupByLibrary.simpleMessage("Volume"),
    "volumeOf": m20,
    "yourRating": MessageLookupByLibrary.simpleMessage("Your rating"),
  };
}
