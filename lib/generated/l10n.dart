// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Cancel`
  String get cancel {
    return Intl.message(
      'Cancel',
      name: 'cancel',
      desc: 'Dismisses a dialog without doing anything.',
      args: [],
    );
  }

  /// `Close`
  String get close {
    return Intl.message(
      'Close',
      name: 'close',
      desc: 'Tooltip of the button that closes a sheet.',
      args: [],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message(
      'Retry',
      name: 'retry',
      desc: 'Tries a failed request again.',
      args: [],
    );
  }

  /// `Options for {name}`
  String optionsFor(String name) {
    return Intl.message(
      'Options for $name',
      name: 'optionsFor',
      desc: 'Tooltip and screen-reader label of the ⋯ button on a row.',
      args: [name],
    );
  }

  /// `See all`
  String get seeAll {
    return Intl.message(
      'See all',
      name: 'seeAll',
      desc: 'Opens the full list behind a home-page section.',
      args: [],
    );
  }

  /// `A to Z index`
  String get letterIndex {
    return Intl.message(
      'A to Z index',
      name: 'letterIndex',
      desc:
          'Screen-reader label of the letter strip used to jump through a list.',
      args: [],
    );
  }

  /// `Home`
  String get tabHome {
    return Intl.message(
      'Home',
      name: 'tabHome',
      desc: 'Bottom tab: home page.',
      args: [],
    );
  }

  /// `Play`
  String get play {
    return Intl.message(
      'Play',
      name: 'play',
      desc: 'Button that starts playback.',
      args: [],
    );
  }

  /// `Pause`
  String get pause {
    return Intl.message(
      'Pause',
      name: 'pause',
      desc: 'Button that pauses playback.',
      args: [],
    );
  }

  /// `Next track`
  String get nextTrack {
    return Intl.message(
      'Next track',
      name: 'nextTrack',
      desc: 'Button that skips to the next song.',
      args: [],
    );
  }

  /// `Previous track`
  String get previousTrack {
    return Intl.message(
      'Previous track',
      name: 'previousTrack',
      desc: 'Button that goes back to the previous song.',
      args: [],
    );
  }

  /// `Play on another device`
  String get playOnDevice {
    return Intl.message(
      'Play on another device',
      name: 'playOnDevice',
      desc: 'Button that opens the device picker.',
      args: [],
    );
  }

  /// `Open player`
  String get openPlayer {
    return Intl.message(
      'Open player',
      name: 'openPlayer',
      desc: 'Screen-reader action of the mini player.',
      args: [],
    );
  }

  /// `Close player`
  String get closePlayer {
    return Intl.message(
      'Close player',
      name: 'closePlayer',
      desc: 'Button that closes the full-screen player.',
      args: [],
    );
  }

  /// `Playing from album`
  String get playingFromAlbum {
    return Intl.message(
      'Playing from album',
      name: 'playingFromAlbum',
      desc: 'Small label above the album name at the top of the player.',
      args: [],
    );
  }

  /// `Song options`
  String get songOptions {
    return Intl.message(
      'Song options',
      name: 'songOptions',
      desc: 'Tooltip of the ⋯ button in the player.',
      args: [],
    );
  }

  /// `Lyrics`
  String get lyrics {
    return Intl.message(
      'Lyrics',
      name: 'lyrics',
      desc: 'Player action that shows lyrics.',
      args: [],
    );
  }

  /// `Hide lyrics`
  String get hideLyrics {
    return Intl.message(
      'Hide lyrics',
      name: 'hideLyrics',
      desc: 'Player action that hides lyrics.',
      args: [],
    );
  }

  /// `No lyrics for this song`
  String get noLyrics {
    return Intl.message(
      'No lyrics for this song',
      name: 'noLyrics',
      desc: 'Tooltip when the song has no lyrics.',
      args: [],
    );
  }

  /// `Looking for lyrics`
  String get lookingForLyrics {
    return Intl.message(
      'Looking for lyrics',
      name: 'lookingForLyrics',
      desc: 'Tooltip while lyrics are being searched.',
      args: [],
    );
  }

  /// `Play on`
  String get playOn {
    return Intl.message(
      'Play on',
      name: 'playOn',
      desc: 'Player action that opens the device picker.',
      args: [],
    );
  }

  /// `Sleep`
  String get sleep {
    return Intl.message(
      'Sleep',
      name: 'sleep',
      desc: 'Player action that opens the sleep timer.',
      args: [],
    );
  }

  /// `Queue`
  String get queue {
    return Intl.message(
      'Queue',
      name: 'queue',
      desc: 'Player action that shows the queue.',
      args: [],
    );
  }

  /// `Save`
  String get save {
    return Intl.message(
      'Save',
      name: 'save',
      desc: 'Player action that downloads the song.',
      args: [],
    );
  }

  /// `Saved`
  String get saved {
    return Intl.message(
      'Saved',
      name: 'saved',
      desc: 'Player action label once the song is downloaded.',
      args: [],
    );
  }

  /// `Shuffle`
  String get shuffle {
    return Intl.message(
      'Shuffle',
      name: 'shuffle',
      desc: 'Shuffle button.',
      args: [],
    );
  }

  /// `Repeat`
  String get repeat {
    return Intl.message(
      'Repeat',
      name: 'repeat',
      desc: 'Repeat button.',
      args: [],
    );
  }

  /// `Add to favourites`
  String get addFavourite {
    return Intl.message(
      'Add to favourites',
      name: 'addFavourite',
      desc: 'Heart button when the song is not a favourite.',
      args: [],
    );
  }

  /// `Remove from favourites`
  String get removeFavourite {
    return Intl.message(
      'Remove from favourites',
      name: 'removeFavourite',
      desc: 'Heart button when the song is a favourite.',
      args: [],
    );
  }

  /// `More options`
  String get moreOptions {
    return Intl.message(
      'More options',
      name: 'moreOptions',
      desc: 'Tooltip of a ⋯ button that opens actions.',
      args: [],
    );
  }

  /// `{count, plural, =1{1 song} other{{count} songs}}`
  String songCount(int count) {
    return Intl.plural(
      count,
      one: '1 song',
      other: '$count songs',
      name: 'songCount',
      desc: 'Number of songs, e.g. under "Queue" in the player header.',
      args: [count],
    );
  }

  /// `Infinite playback`
  String get infinitePlayback {
    return Intl.message(
      'Infinite playback',
      name: 'infinitePlayback',
      desc: 'Divider in the queue before songs added automatically.',
      args: [],
    );
  }

  /// `Move {name}`
  String dragToReorder(String name) {
    return Intl.message(
      'Move $name',
      name: 'dragToReorder',
      desc: 'Screen-reader label of a queue row drag handle.',
      args: [name],
    );
  }

  /// `Scan again`
  String get scanAgain {
    return Intl.message(
      'Scan again',
      name: 'scanAgain',
      desc: 'Button that searches for playback devices again.',
      args: [],
    );
  }

  /// `Stop in`
  String get stopIn {
    return Intl.message(
      'Stop in',
      name: 'stopIn',
      desc: 'Sleep timer sheet title.',
      args: [],
    );
  }

  /// `Time`
  String get sleepTime {
    return Intl.message(
      'Time',
      name: 'sleepTime',
      desc: 'Sleep timer: stop after a number of minutes.',
      args: [],
    );
  }

  /// `Tracks`
  String get sleepTracks {
    return Intl.message(
      'Tracks',
      name: 'sleepTracks',
      desc: 'Sleep timer: stop after a number of tracks.',
      args: [],
    );
  }

  /// `Clock`
  String get sleepClock {
    return Intl.message(
      'Clock',
      name: 'sleepClock',
      desc: 'Sleep timer: stop at a time of day.',
      args: [],
    );
  }

  /// `Or stop after`
  String get orStopAfter {
    return Intl.message(
      'Or stop after',
      name: 'orStopAfter',
      desc: 'Sleep timer group heading above the track count.',
      args: [],
    );
  }

  /// `Or stop at`
  String get orStopAt {
    return Intl.message(
      'Or stop at',
      name: 'orStopAt',
      desc: 'Sleep timer group heading above the time of day.',
      args: [],
    );
  }

  /// `Stop timer`
  String get stopTimer {
    return Intl.message(
      'Stop timer',
      name: 'stopTimer',
      desc: 'Button that cancels a running sleep timer.',
      args: [],
    );
  }

  /// `{count} min`
  String sleepMinutes(int count) {
    return Intl.message(
      '$count min',
      name: 'sleepMinutes',
      desc: 'Sleep timer length in minutes.',
      args: [count],
    );
  }

  /// `Remove from queue`
  String get removeFromQueue {
    return Intl.message(
      'Remove from queue',
      name: 'removeFromQueue',
      desc: 'Song menu action in the queue.',
      args: [],
    );
  }

  /// `Couldn’t load lyrics`
  String get couldNotLoadLyrics {
    return Intl.message(
      'Couldn’t load lyrics',
      name: 'couldNotLoadLyrics',
      desc: 'Shown in the lyrics view when the lyrics request failed.',
      args: [],
    );
  }

  /// `Pinned`
  String get pinned {
    return Intl.message(
      'Pinned',
      name: 'pinned',
      desc: 'Button that opens the pinned items.',
      args: [],
    );
  }

  /// `Go offline`
  String get goOffline {
    return Intl.message(
      'Go offline',
      name: 'goOffline',
      desc: 'Button that turns on offline mode.',
      args: [],
    );
  }

  /// `Leave offline mode`
  String get leaveOfflineMode {
    return Intl.message(
      'Leave offline mode',
      name: 'leaveOfflineMode',
      desc: 'Button that turns off offline mode.',
      args: [],
    );
  }

  /// `Sort playlists`
  String get sortPlaylists {
    return Intl.message(
      'Sort playlists',
      name: 'sortPlaylists',
      desc: 'Sort button next to Playlists on Home.',
      args: [],
    );
  }

  /// `Track {index} of {count}`
  String trackOfCount(int index, int count) {
    return Intl.message(
      'Track $index of $count',
      name: 'trackOfCount',
      desc: 'Screen-reader progress of a set to resume.',
      args: [index, count],
    );
  }

  /// `Resume {name}`
  String resumeItem(String name) {
    return Intl.message(
      'Resume $name',
      name: 'resumeItem',
      desc: 'Play button on a Jump back in card.',
      args: [name],
    );
  }

  /// `Sign in to Rondo`
  String get signInToRondo {
    return Intl.message(
      'Sign in to Rondo',
      name: 'signInToRondo',
      desc: 'Title of the sign-in screen.',
      args: [],
    );
  }

  /// `Navidrome, Subsonic or OpenSubsonic`
  String get signInSubtitle {
    return Intl.message(
      'Navidrome, Subsonic or OpenSubsonic',
      name: 'signInSubtitle',
      desc: 'Server types accepted on the sign-in screen.',
      args: [],
    );
  }

  /// `Server URL`
  String get serverUrl {
    return Intl.message(
      'Server URL',
      name: 'serverUrl',
      desc: 'Label of the server address field.',
      args: [],
    );
  }

  /// `Login`
  String get login {
    return Intl.message(
      'Login',
      name: 'login',
      desc: 'Label of the user name field.',
      args: [],
    );
  }

  /// `Password`
  String get password {
    return Intl.message(
      'Password',
      name: 'password',
      desc: 'Label of the password field.',
      args: [],
    );
  }

  /// `Sign In`
  String get signIn {
    return Intl.message(
      'Sign In',
      name: 'signIn',
      desc: 'Button that submits the sign-in form.',
      args: [],
    );
  }

  /// `{server} server found`
  String serverFound(String server) {
    return Intl.message(
      '$server server found',
      name: 'serverFound',
      desc: 'Confirmation under the server address after a successful probe.',
      args: [server],
    );
  }

  /// `Server URL is required`
  String get serverUrlRequired {
    return Intl.message(
      'Server URL is required',
      name: 'serverUrlRequired',
      desc: 'Error when quick connect is used without a server address.',
      args: [],
    );
  }

  /// `Server URL and login are required`
  String get serverUrlAndLoginRequired {
    return Intl.message(
      'Server URL and login are required',
      name: 'serverUrlAndLoginRequired',
      desc:
          'Error when the form is submitted without a server address or user name.',
      args: [],
    );
  }

  /// `Server URL is invalid. Try something like 192.168.1.10:4533 or music.example.com`
  String get serverUrlInvalid {
    return Intl.message(
      'Server URL is invalid. Try something like 192.168.1.10:4533 or music.example.com',
      name: 'serverUrlInvalid',
      desc: 'Error when the server address is not a valid URL.',
      args: [],
    );
  }

  /// `Quick Connect`
  String get quickConnect {
    return Intl.message(
      'Quick Connect',
      name: 'quickConnect',
      desc: 'Link that starts a Jellyfin quick connect sign-in.',
      args: [],
    );
  }

  /// `Enter a server address`
  String get enterServerAddress {
    return Intl.message(
      'Enter a server address',
      name: 'enterServerAddress',
      desc: 'Tooltip of the edit button on the discovered server field.',
      args: [],
    );
  }

  /// `Pick your colors`
  String get pickYourColors {
    return Intl.message(
      'Pick your colors',
      name: 'pickYourColors',
      desc: 'Label above the palette picker on the sign-in screen.',
      args: [],
    );
  }

  /// `Loading…`
  String get loading {
    return Intl.message(
      'Loading…',
      name: 'loading',
      desc: 'Label under the logo on the splash screen.',
      args: [],
    );
  }

  /// `Select Library`
  String get selectLibrary {
    return Intl.message(
      'Select Library',
      name: 'selectLibrary',
      desc: 'Title of the library picker.',
      args: [],
    );
  }

  /// `No libraries found :(`
  String get noLibraries {
    return Intl.message(
      'No libraries found :(',
      name: 'noLibraries',
      desc: 'Empty state when the server has no music libraries.',
      args: [],
    );
  }

  /// `Switch server`
  String get switchServer {
    return Intl.message(
      'Switch server',
      name: 'switchServer',
      desc: 'Button that opens the server switcher.',
      args: [],
    );
  }

  /// `Logout`
  String get logout {
    return Intl.message(
      'Logout',
      name: 'logout',
      desc: 'Button that signs out of the current server.',
      args: [],
    );
  }

  /// `Could not load your libraries.`
  String get couldNotLoadLibraries {
    return Intl.message(
      'Could not load your libraries.',
      name: 'couldNotLoadLibraries',
      desc: 'Error state on the library picker.',
      args: [],
    );
  }

  /// `You're offline, so your libraries can't be loaded.`
  String get offlineLibraries {
    return Intl.message(
      'You\'re offline, so your libraries can\'t be loaded.',
      name: 'offlineLibraries',
      desc: 'Offline state on the library picker.',
      args: [],
    );
  }

  /// `Not in library`
  String get notInLibrary {
    return Intl.message(
      'Not in library',
      name: 'notInLibrary',
      desc: 'Badge on an item the user\'s library does not hold.',
      args: [],
    );
  }

  /// `This item is not hosted in your Navidrome library. It streams on demand.`
  String get notInLibraryHint {
    return Intl.message(
      'This item is not hosted in your Navidrome library. It streams on demand.',
      name: 'notInLibraryHint',
      desc: 'Tooltip of the Not in library badge.',
      args: [],
    );
  }

  /// `Library`
  String get tabLibrary {
    return Intl.message(
      'Library',
      name: 'tabLibrary',
      desc: 'Tab of the bar: the music library.',
      args: [],
    );
  }

  /// `Search`
  String get tabSearch {
    return Intl.message(
      'Search',
      name: 'tabSearch',
      desc: 'Tab of the bar: search.',
      args: [],
    );
  }

  /// `Settings`
  String get settings {
    return Intl.message(
      'Settings',
      name: 'settings',
      desc: 'Title of the settings and the button that opens them.',
      args: [],
    );
  }

  /// `On this phone`
  String get onThisPhone {
    return Intl.message(
      'On this phone',
      name: 'onThisPhone',
      desc: 'Page with saved music, and the button that opens it.',
      args: [],
    );
  }

  /// `Songs, albums, lyrics, artists`
  String get searchHint {
    return Intl.message(
      'Songs, albums, lyrics, artists',
      name: 'searchHint',
      desc: 'Hint of the empty search field.',
      args: [],
    );
  }

  /// `Clear`
  String get clear {
    return Intl.message(
      'Clear',
      name: 'clear',
      desc: 'Empties a search field.',
      args: [],
    );
  }

  /// `Back`
  String get back {
    return Intl.message(
      'Back',
      name: 'back',
      desc: 'Button that goes back one page.',
      args: [],
    );
  }

  /// `Your server isn’t answering`
  String get serverSilentNotice {
    return Intl.message(
      'Your server isn’t answering',
      name: 'serverSilentNotice',
      desc: 'Notice: the server cannot be reached.',
      args: [],
    );
  }

  /// `What’s on this phone still plays`
  String get savedStillPlays {
    return Intl.message(
      'What’s on this phone still plays',
      name: 'savedStillPlays',
      desc: 'Second line of the notice that the server is silent.',
      args: [],
    );
  }

  /// `You’re offline by choice`
  String get offlineByChoice {
    return Intl.message(
      'You’re offline by choice',
      name: 'offlineByChoice',
      desc: 'Notice while offline was switched on by hand.',
      args: [],
    );
  }

  /// `Only saved music plays`
  String get onlySavedPlays {
    return Intl.message(
      'Only saved music plays',
      name: 'onlySavedPlays',
      desc: 'Second line of the offline-by-choice notice.',
      args: [],
    );
  }

  /// `Go online`
  String get goOnline {
    return Intl.message(
      'Go online',
      name: 'goOnline',
      desc: 'Ends offline by choice.',
      args: [],
    );
  }

  /// `Dismiss`
  String get dismiss {
    return Intl.message(
      'Dismiss',
      name: 'dismiss',
      desc: 'Closes a notice.',
      args: [],
    );
  }

  /// `Next up`
  String get nextUp {
    return Intl.message(
      'Next up',
      name: 'nextUp',
      desc: 'Heading over the songs after the current one in the queue.',
      args: [],
    );
  }

  /// `{time} left`
  String minutesLeft(String time) {
    return Intl.message(
      '$time left',
      name: 'minutesLeft',
      desc: 'How much of the queue is still to play.',
      args: [time],
    );
  }

  /// `Keeps going with songs that fit`
  String get infinitePlaybackHint {
    return Intl.message(
      'Keeps going with songs that fit',
      name: 'infinitePlaybackHint',
      desc: 'Under the Infinite playback switch in the queue.',
      args: [],
    );
  }

  /// `Your server first, then LRCLIB.`
  String get lyricsLookupBoth {
    return Intl.message(
      'Your server first, then LRCLIB.',
      name: 'lyricsLookupBoth',
      desc: 'Where lyrics are being looked for.',
      args: [],
    );
  }

  /// `Asking your server.`
  String get lyricsLookupServer {
    return Intl.message(
      'Asking your server.',
      name: 'lyricsLookupServer',
      desc: 'Where lyrics are being looked for, LRCLIB off.',
      args: [],
    );
  }

  /// `Neither your server nor LRCLIB has them. If you do, add an .lrc file next to the song.`
  String get noLyricsBoth {
    return Intl.message(
      'Neither your server nor LRCLIB has them. If you do, add an .lrc file next to the song.',
      name: 'noLyricsBoth',
      desc: 'No lyrics were found.',
      args: [],
    );
  }

  /// `Your server doesn’t have them. If you do, add an .lrc file next to the song.`
  String get noLyricsServer {
    return Intl.message(
      'Your server doesn’t have them. If you do, add an .lrc file next to the song.',
      name: 'noLyricsServer',
      desc: 'No lyrics were found, LRCLIB off.',
      args: [],
    );
  }

  /// `There are none saved on this phone, and your server can’t be asked right now.`
  String get noLyricsOffline {
    return Intl.message(
      'There are none saved on this phone, and your server can’t be asked right now.',
      name: 'noLyricsOffline',
      desc: 'No lyrics were found while offline.',
      args: [],
    );
  }

  /// `Search again`
  String get searchAgain {
    return Intl.message(
      'Search again',
      name: 'searchAgain',
      desc: 'Looks for lyrics once more.',
      args: [],
    );
  }

  /// `Instrumental`
  String get instrumental {
    return Intl.message(
      'Instrumental',
      name: 'instrumental',
      desc: 'The song has no words.',
      args: [],
    );
  }

  /// `Marked as having no words. Nothing to read, just listen.`
  String get instrumentalHint {
    return Intl.message(
      'Marked as having no words. Nothing to read, just listen.',
      name: 'instrumentalHint',
      desc: 'The song has no words.',
      args: [],
    );
  }

  /// `There was no answer. The music isn’t affected.`
  String get lyricsErrorHint {
    return Intl.message(
      'There was no answer. The music isn’t affected.',
      name: 'lyricsErrorHint',
      desc: 'Lyrics could not be fetched.',
      args: [],
    );
  }

  /// `Try again`
  String get tryAgain {
    return Intl.message(
      'Try again',
      name: 'tryAgain',
      desc: 'Button that repeats what failed.',
      args: [],
    );
  }

  /// `Songs`
  String get sleepSongs {
    return Intl.message(
      'Songs',
      name: 'sleepSongs',
      desc: 'Sleep timer: stop after a number of songs.',
      args: [],
    );
  }

  /// `Start timer`
  String get startTimer {
    return Intl.message(
      'Start timer',
      name: 'startTimer',
      desc: 'Starts the sleep timer.',
      args: [],
    );
  }

  /// `{count, plural, one{minute} other{minutes}}`
  String minutesWord(int count) {
    return Intl.plural(
      count,
      one: 'minute',
      other: 'minutes',
      name: 'minutesWord',
      desc: 'Unit under the number on the sleep dial.',
      args: [count],
    );
  }

  /// `{count, plural, one{song} other{songs}}`
  String songsWord(int count) {
    return Intl.plural(
      count,
      one: 'song',
      other: 'songs',
      name: 'songsWord',
      desc: 'Unit under the number on the sleep dial.',
      args: [count],
    );
  }

  /// `on the clock`
  String get onTheClock {
    return Intl.message(
      'on the clock',
      name: 'onTheClock',
      desc: 'Unit under the time on the sleep dial.',
      args: [],
    );
  }

  /// `Stops at {time}`
  String stopsAt(String time) {
    return Intl.message(
      'Stops at $time',
      name: 'stopsAt',
      desc: 'When the sleep timer stops the music.',
      args: [time],
    );
  }

  /// `Finishes each song`
  String get finishesEachSong {
    return Intl.message(
      'Finishes each song',
      name: 'finishesEachSong',
      desc: 'The sleep timer in songs never cuts one off.',
      args: [],
    );
  }

  /// `In {time}`
  String inMinutes(String time) {
    return Intl.message(
      'In $time',
      name: 'inMinutes',
      desc: 'How far away the sleep time is.',
      args: [time],
    );
  }

  /// `Amount`
  String get sleepAmount {
    return Intl.message(
      'Amount',
      name: 'sleepAmount',
      desc: 'Slider of the sleep timer.',
      args: [],
    );
  }

  /// `How many songs?`
  String get typeSongs {
    return Intl.message(
      'How many songs?',
      name: 'typeSongs',
      desc: 'Dialog to type the number of songs.',
      args: [],
    );
  }

  /// `Playing on`
  String get playingOn {
    return Intl.message(
      'Playing on',
      name: 'playingOn',
      desc: 'Over the name of the speaker in use.',
      args: [],
    );
  }

  /// `Change`
  String get change {
    return Intl.message(
      'Change',
      name: 'change',
      desc: 'Opens the list of devices.',
      args: [],
    );
  }

  /// `This phone`
  String get thisPhone {
    return Intl.message(
      'This phone',
      name: 'thisPhone',
      desc: 'The phone itself, as a playback device.',
      args: [],
    );
  }

  /// `This tablet`
  String get thisTablet {
    return Intl.message(
      'This tablet',
      name: 'thisTablet',
      desc: 'The tablet itself, as a playback device.',
      args: [],
    );
  }

  /// `Playing here`
  String get playingHere {
    return Intl.message(
      'Playing here',
      name: 'playingHere',
      desc: 'Under the device that plays now.',
      args: [],
    );
  }

  /// `Bluetooth and other outputs`
  String get otherOutputs {
    return Intl.message(
      'Bluetooth and other outputs',
      name: 'otherOutputs',
      desc: 'Opens the output switcher of Android.',
      args: [],
    );
  }

  /// `Opens Android’s output switcher`
  String get otherOutputsHint {
    return Intl.message(
      'Opens Android’s output switcher',
      name: 'otherOutputsHint',
      desc: 'Under Bluetooth and other outputs.',
      args: [],
    );
  }

  /// `Android has no output switcher here`
  String get otherOutputsFailed {
    return Intl.message(
      'Android has no output switcher here',
      name: 'otherOutputsFailed',
      desc: 'The output switcher could not be opened.',
      args: [],
    );
  }

  /// `Group with {name}`
  String groupWith(String name) {
    return Intl.message(
      'Group with $name',
      name: 'groupWith',
      desc: 'Button that adds a speaker to the group.',
      args: [name],
    );
  }

  /// `{count, plural, =2{Both play the same thing. Move the top slider and they change together.} other{They all play the same thing. Move the top slider and they change together.}}`
  String groupHint(int count) {
    return Intl.plural(
      count,
      two:
          'Both play the same thing. Move the top slider and they change together.',
      other:
          'They all play the same thing. Move the top slider and they change together.',
      name: 'groupHint',
      desc: 'Explains a speaker group.',
      args: [count],
    );
  }

  /// `Together`
  String get together {
    return Intl.message(
      'Together',
      name: 'together',
      desc: 'The volume of the whole speaker group.',
      args: [],
    );
  }

  /// `Ungroup`
  String get ungroup {
    return Intl.message(
      'Ungroup',
      name: 'ungroup',
      desc: 'Lets each speaker play for itself again.',
      args: [],
    );
  }

  /// `Take {name} out of the group`
  String leaveGroup(String name) {
    return Intl.message(
      'Take $name out of the group',
      name: 'leaveGroup',
      desc: 'Button that removes one speaker from the group.',
      args: [name],
    );
  }

  /// `Volume of {name}`
  String volumeOf(String name) {
    return Intl.message(
      'Volume of $name',
      name: 'volumeOf',
      desc: 'Slider label.',
      args: [name],
    );
  }

  /// `{first} and {second}`
  String and(String first, String second) {
    return Intl.message(
      '$first and $second',
      name: 'and',
      desc: 'Joins two names.',
      args: [first, second],
    );
  }

  /// `Done`
  String get done {
    return Intl.message(
      'Done',
      name: 'done',
      desc: 'Closes a sheet.',
      args: [],
    );
  }

  /// `{cast, select, yes{No Cast or DLNA devices found on this network.} other{No DLNA devices found on this network.}}`
  String noDevices(String cast) {
    return Intl.select(
      cast,
      {
        'yes': 'No Cast or DLNA devices found on this network.',
        'other': 'No DLNA devices found on this network.',
      },
      name: 'noDevices',
      desc: 'Nothing to play on.',
      args: [cast],
    );
  }

  /// `Loved`
  String get loved {
    return Intl.message(
      'Loved',
      name: 'loved',
      desc: 'Menu tile: this is a favourite.',
      args: [],
    );
  }

  /// `Love`
  String get love {
    return Intl.message(
      'Love',
      name: 'love',
      desc: 'Menu tile: make this a favourite.',
      args: [],
    );
  }

  /// `Play next`
  String get playNext {
    return Intl.message(
      'Play next',
      name: 'playNext',
      desc: 'Menu tile.',
      args: [],
    );
  }

  /// `Add to`
  String get addTo {
    return Intl.message(
      'Add to',
      name: 'addTo',
      desc: 'Menu tile: add to a playlist.',
      args: [],
    );
  }

  /// `Your rating`
  String get yourRating {
    return Intl.message(
      'Your rating',
      name: 'yourRating',
      desc: 'Menu row with stars.',
      args: [],
    );
  }

  /// `Play songs like this`
  String get playSongsLikeThis {
    return Intl.message(
      'Play songs like this',
      name: 'playSongsLikeThis',
      desc: 'Menu row: starts a mix from this song.',
      args: [],
    );
  }

  /// `About this file`
  String get aboutThisFile {
    return Intl.message(
      'About this file',
      name: 'aboutThisFile',
      desc: 'Menu row and sheet title.',
      args: [],
    );
  }

  /// `You hear the original.`
  String get hearOriginal {
    return Intl.message(
      'You hear the original.',
      name: 'hearOriginal',
      desc: 'The file is played as it is.',
      args: [],
    );
  }

  /// `Rondo plays the file as it is, without converting it.`
  String get hearOriginalHint {
    return Intl.message(
      'Rondo plays the file as it is, without converting it.',
      name: 'hearOriginalHint',
      desc: 'The file is played as it is.',
      args: [],
    );
  }

  /// `You hear a smaller copy.`
  String get hearCopy {
    return Intl.message(
      'You hear a smaller copy.',
      name: 'hearCopy',
      desc: 'The server converts the file while streaming.',
      args: [],
    );
  }

  /// `Your server converts it to {quality} on the way.`
  String hearCopyHint(String quality) {
    return Intl.message(
      'Your server converts it to $quality on the way.',
      name: 'hearCopyHint',
      desc: 'The server converts the file while streaming.',
      args: [quality],
    );
  }

  /// `Format`
  String get fileFormat {
    return Intl.message(
      'Format',
      name: 'fileFormat',
      desc: 'File detail.',
      args: [],
    );
  }

  /// `Bitrate`
  String get fileBitrate {
    return Intl.message(
      'Bitrate',
      name: 'fileBitrate',
      desc: 'File detail.',
      args: [],
    );
  }

  /// `Size`
  String get fileSize {
    return Intl.message(
      'Size',
      name: 'fileSize',
      desc: 'File detail.',
      args: [],
    );
  }

  /// `Loudness`
  String get fileLoudness {
    return Intl.message(
      'Loudness',
      name: 'fileLoudness',
      desc: 'File detail: volume change.',
      args: [],
    );
  }

  /// `per song`
  String get perSong {
    return Intl.message(
      'per song',
      name: 'perSong',
      desc: 'Loudness mode.',
      args: [],
    );
  }

  /// `per album`
  String get perAlbum {
    return Intl.message(
      'per album',
      name: 'perAlbum',
      desc: 'Loudness mode.',
      args: [],
    );
  }

  /// `Where it plays from`
  String get filePlaysFrom {
    return Intl.message(
      'Where it plays from',
      name: 'filePlaysFrom',
      desc: 'File detail.',
      args: [],
    );
  }

  /// `This phone, saved copy`
  String get playsFromPhone {
    return Intl.message(
      'This phone, saved copy',
      name: 'playsFromPhone',
      desc: 'File detail.',
      args: [],
    );
  }

  /// `Your server`
  String get playsFromServer {
    return Intl.message(
      'Your server',
      name: 'playsFromServer',
      desc: 'File detail.',
      args: [],
    );
  }

  /// `Octo, not in your library`
  String get playsFromOcto {
    return Intl.message(
      'Octo, not in your library',
      name: 'playsFromOcto',
      desc: 'File detail.',
      args: [],
    );
  }

  /// `On your server`
  String get fileOnServer {
    return Intl.message(
      'On your server',
      name: 'fileOnServer',
      desc: 'File detail: path.',
      args: [],
    );
  }

  /// `Added`
  String get fileAdded {
    return Intl.message(
      'Added',
      name: 'fileAdded',
      desc: 'File detail: date.',
      args: [],
    );
  }

  /// `Played`
  String get filePlayed {
    return Intl.message(
      'Played',
      name: 'filePlayed',
      desc: 'File detail: count.',
      args: [],
    );
  }

  /// `{count, plural, =0{Not yet} one{Once} other{{count} times}}`
  String timesPlayed(int count) {
    return Intl.plural(
      count,
      zero: 'Not yet',
      one: 'Once',
      other: '$count times',
      name: 'timesPlayed',
      desc: 'File detail.',
      args: [count],
    );
  }

  /// `View on MusicBrainz`
  String get viewOnMusicBrainz {
    return Intl.message(
      'View on MusicBrainz',
      name: 'viewOnMusicBrainz',
      desc: 'Opens the recording there.',
      args: [],
    );
  }

  /// `Remove {name} from this phone?`
  String removeSongFromPhone(String name) {
    return Intl.message(
      'Remove $name from this phone?',
      name: 'removeSongFromPhone',
      desc: 'Dialog title.',
      args: [name],
    );
  }

  /// `It stays in your library and on your server, and plays whenever you’re connected.`
  String get removeFromPhoneHint {
    return Intl.message(
      'It stays in your library and on your server, and plays whenever you’re connected.',
      name: 'removeFromPhoneHint',
      desc: 'Dialog text.',
      args: [],
    );
  }

  /// `Keep it`
  String get keepIt {
    return Intl.message(
      'Keep it',
      name: 'keepIt',
      desc: 'Dialog button.',
      args: [],
    );
  }

  /// `Remove`
  String get remove {
    return Intl.message(
      'Remove',
      name: 'remove',
      desc: 'Dialog button.',
      args: [],
    );
  }

  /// `Mute`
  String get mute {
    return Intl.message('Mute', name: 'mute', desc: 'Button.', args: []);
  }

  /// `Unmute`
  String get unmute {
    return Intl.message('Unmute', name: 'unmute', desc: 'Button.', args: []);
  }

  /// `Volume`
  String get volume {
    return Intl.message(
      'Volume',
      name: 'volume',
      desc: 'Slider label.',
      args: [],
    );
  }

  /// `This device`
  String get thisDevice {
    return Intl.message(
      'This device',
      name: 'thisDevice',
      desc: 'The computer itself, as a playback device.',
      args: [],
    );
  }

  /// `Looking for devices`
  String get lookingForDevices {
    return Intl.message(
      'Looking for devices',
      name: 'lookingForDevices',
      desc: 'While scanning the network.',
      args: [],
    );
  }

  /// `Speaker group`
  String get speakerGroup {
    return Intl.message(
      'Speaker group',
      name: 'speakerGroup',
      desc: 'Button that opens the volumes of a group.',
      args: [],
    );
  }

  /// `Close lyrics`
  String get closeLyrics {
    return Intl.message(
      'Close lyrics',
      name: 'closeLyrics',
      desc: 'Button.',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[Locale.fromSubtags(languageCode: 'en')];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
