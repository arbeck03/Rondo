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
      desc: 'Options for {name}',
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
    return Intl.message('Play', name: 'play', desc: 'Play', args: []);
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
    return Intl.message('Shuffle', name: 'shuffle', desc: 'Shuffle', args: []);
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

  /// `Sign in`
  String get signIn {
    return Intl.message(
      'Sign in',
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

  /// `Log out`
  String get logout {
    return Intl.message(
      'Log out',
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
      desc: 'Songs, albums, lyrics, artists',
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
      desc: 'Try again',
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

  /// `Albums`
  String get albums {
    return Intl.message('Albums', name: 'albums', desc: 'Albums', args: []);
  }

  /// `Artists`
  String get artists {
    return Intl.message('Artists', name: 'artists', desc: 'Artists', args: []);
  }

  /// `Playlists`
  String get playlists {
    return Intl.message(
      'Playlists',
      name: 'playlists',
      desc: 'Playlists',
      args: [],
    );
  }

  /// `Songs`
  String get songs {
    return Intl.message('Songs', name: 'songs', desc: 'Songs', args: []);
  }

  /// `Genres`
  String get genres {
    return Intl.message('Genres', name: 'genres', desc: 'Genres', args: []);
  }

  /// `Favourite`
  String get favourite {
    return Intl.message(
      'Favourite',
      name: 'favourite',
      desc: 'Read out for the heart of a loved song.',
      args: [],
    );
  }

  /// `Favourites`
  String get favourites {
    return Intl.message(
      'Favourites',
      name: 'favourites',
      desc: 'Title of the page with everything loved.',
      args: [],
    );
  }

  /// `{count, plural, =1{1 album} other{{count} albums}}`
  String albumCount(int count) {
    return Intl.plural(
      count,
      one: '1 album',
      other: '$count albums',
      name: 'albumCount',
      desc: 'How many albums.',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 artist} other{{count} artists}}`
  String artistCount(int count) {
    return Intl.plural(
      count,
      one: '1 artist',
      other: '$count artists',
      name: 'artistCount',
      desc: 'How many artists.',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 playlist} other{{count} playlists}}`
  String playlistCount(int count) {
    return Intl.plural(
      count,
      one: '1 playlist',
      other: '$count playlists',
      name: 'playlistCount',
      desc: 'How many playlists.',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 genre} other{{count} genres}}`
  String genreCount(int count) {
    return Intl.plural(
      count,
      one: '1 genre',
      other: '$count genres',
      name: 'genreCount',
      desc: 'How many genres.',
      args: [count],
    );
  }

  /// `New playlist`
  String get newPlaylist {
    return Intl.message(
      'New playlist',
      name: 'newPlaylist',
      desc: 'New playlist',
      args: [],
    );
  }

  /// `Playing now`
  String get playingNow {
    return Intl.message(
      'Playing now',
      name: 'playingNow',
      desc: 'Read out for the song that plays.',
      args: [],
    );
  }

  /// `Play {name}`
  String playNamed(String name) {
    return Intl.message(
      'Play $name',
      name: 'playNamed',
      desc: 'Button that plays an album, artist or playlist.',
      args: [name],
    );
  }

  /// `Play all`
  String get playAll {
    return Intl.message(
      'Play all',
      name: 'playAll',
      desc: 'Play all',
      args: [],
    );
  }

  /// `Show {what} as`
  String showAs(String what) {
    return Intl.message(
      'Show $what as',
      name: 'showAs',
      desc:
          'Title of the sheet that sets view and order. what: albums, artists…',
      args: [what],
    );
  }

  /// `Order {what}`
  String orderOf(String what) {
    return Intl.message(
      'Order $what',
      name: 'orderOf',
      desc:
          'Title of the same sheet for songs, which have one view. what: songs.',
      args: [what],
    );
  }

  /// `Covers`
  String get viewCovers {
    return Intl.message(
      'Covers',
      name: 'viewCovers',
      desc: 'View: a grid of covers with names.',
      args: [],
    );
  }

  /// `Wall`
  String get viewWall {
    return Intl.message(
      'Wall',
      name: 'viewWall',
      desc: 'View: covers side by side, no text.',
      args: [],
    );
  }

  /// `List`
  String get viewList {
    return Intl.message(
      'List',
      name: 'viewList',
      desc: 'View: rows.',
      args: [],
    );
  }

  /// `Order`
  String get order {
    return Intl.message('Order', name: 'order', desc: 'Order', args: []);
  }

  /// `Newest first`
  String get sortNewest {
    return Intl.message(
      'Newest first',
      name: 'sortNewest',
      desc: 'Newest first',
      args: [],
    );
  }

  /// `Oldest first`
  String get sortOldest {
    return Intl.message(
      'Oldest first',
      name: 'sortOldest',
      desc: 'Oldest first',
      args: [],
    );
  }

  /// `Name`
  String get sortName {
    return Intl.message('Name', name: 'sortName', desc: 'Name', args: []);
  }

  /// `Artist`
  String get sortArtist {
    return Intl.message('Artist', name: 'sortArtist', desc: 'Artist', args: []);
  }

  /// `Release year`
  String get sortReleaseYear {
    return Intl.message(
      'Release year',
      name: 'sortReleaseYear',
      desc: 'Release year',
      args: [],
    );
  }

  /// `Longest since last played`
  String get sortLongestSincePlayed {
    return Intl.message(
      'Longest since last played',
      name: 'sortLongestSincePlayed',
      desc: 'Longest since last played',
      args: [],
    );
  }

  /// `Most played`
  String get sortMostPlayed {
    return Intl.message(
      'Most played',
      name: 'sortMostPlayed',
      desc: 'Most played',
      args: [],
    );
  }

  /// `Least played`
  String get sortLeastPlayed {
    return Intl.message(
      'Least played',
      name: 'sortLeastPlayed',
      desc: 'Least played',
      args: [],
    );
  }

  /// `Most albums`
  String get sortMostAlbums {
    return Intl.message(
      'Most albums',
      name: 'sortMostAlbums',
      desc: 'Most albums',
      args: [],
    );
  }

  /// `Fewest albums`
  String get sortFewestAlbums {
    return Intl.message(
      'Fewest albums',
      name: 'sortFewestAlbums',
      desc: 'Fewest albums',
      args: [],
    );
  }

  /// `Random`
  String get sortRandom {
    return Intl.message('Random', name: 'sortRandom', desc: 'Random', args: []);
  }

  /// `Rating`
  String get sortRating {
    return Intl.message('Rating', name: 'sortRating', desc: 'Rating', args: []);
  }

  /// `Recently updated`
  String get sortRecentlyUpdated {
    return Intl.message(
      'Recently updated',
      name: 'sortRecentlyUpdated',
      desc: 'Recently updated',
      args: [],
    );
  }

  /// `Recently loved`
  String get sortLiked {
    return Intl.message(
      'Recently loved',
      name: 'sortLiked',
      desc: 'Recently loved',
      args: [],
    );
  }

  /// `By name`
  String get sortByName {
    return Intl.message(
      'By name',
      name: 'sortByName',
      desc: 'The order, above the list.',
      args: [],
    );
  }

  /// `By name, Z to A`
  String get sortByNameReversed {
    return Intl.message(
      'By name, Z to A',
      name: 'sortByNameReversed',
      desc: 'By name, Z to A',
      args: [],
    );
  }

  /// `By artist`
  String get sortByArtist {
    return Intl.message(
      'By artist',
      name: 'sortByArtist',
      desc: 'By artist',
      args: [],
    );
  }

  /// `By artist, Z to A`
  String get sortByArtistReversed {
    return Intl.message(
      'By artist, Z to A',
      name: 'sortByArtistReversed',
      desc: 'By artist, Z to A',
      args: [],
    );
  }

  /// `By release year`
  String get sortByYear {
    return Intl.message(
      'By release year',
      name: 'sortByYear',
      desc: 'By release year',
      args: [],
    );
  }

  /// `Oldest release first`
  String get sortByYearReversed {
    return Intl.message(
      'Oldest release first',
      name: 'sortByYearReversed',
      desc: 'Oldest release first',
      args: [],
    );
  }

  /// `By rating`
  String get sortByRating {
    return Intl.message(
      'By rating',
      name: 'sortByRating',
      desc: 'By rating',
      args: [],
    );
  }

  /// `Lowest rating first`
  String get sortByRatingReversed {
    return Intl.message(
      'Lowest rating first',
      name: 'sortByRatingReversed',
      desc: 'Lowest rating first',
      args: [],
    );
  }

  /// `Last played`
  String get sortRecentlyPlayed {
    return Intl.message(
      'Last played',
      name: 'sortRecentlyPlayed',
      desc: 'Last played',
      args: [],
    );
  }

  /// `Longest unchanged`
  String get sortUpdatedReversed {
    return Intl.message(
      'Longest unchanged',
      name: 'sortUpdatedReversed',
      desc: 'Longest unchanged',
      args: [],
    );
  }

  /// `In random order`
  String get sortInRandomOrder {
    return Intl.message(
      'In random order',
      name: 'sortInRandomOrder',
      desc: 'In random order',
      args: [],
    );
  }

  /// `Loved first`
  String get sortLikedReversed {
    return Intl.message(
      'Loved first',
      name: 'sortLikedReversed',
      desc: 'Loved first',
      args: [],
    );
  }

  /// `Turn the order around`
  String get reverseOrder {
    return Intl.message(
      'Turn the order around',
      name: 'reverseOrder',
      desc: 'Button beside the chosen order.',
      args: [],
    );
  }

  /// `Only what’s on this phone`
  String get onlyOnThisPhone {
    return Intl.message(
      'Only what’s on this phone',
      name: 'onlyOnThisPhone',
      desc: 'Only what’s on this phone',
      args: [],
    );
  }

  /// `Only albums I haven’t finished`
  String get onlyUnfinishedAlbums {
    return Intl.message(
      'Only albums I haven’t finished',
      name: 'onlyUnfinishedAlbums',
      desc: 'Only albums I haven’t finished',
      args: [],
    );
  }

  /// `Going by what this phone has played`
  String get onlyUnfinishedAlbumsNote {
    return Intl.message(
      'Going by what this phone has played',
      name: 'onlyUnfinishedAlbumsNote',
      desc: 'Going by what this phone has played',
      args: [],
    );
  }

  /// `Which artists`
  String get whichArtists {
    return Intl.message(
      'Which artists',
      name: 'whichArtists',
      desc: 'Heading above: album artists or everyone.',
      args: [],
    );
  }

  /// `Album artists`
  String get albumArtistsOnly {
    return Intl.message(
      'Album artists',
      name: 'albumArtistsOnly',
      desc: 'Album artists',
      args: [],
    );
  }

  /// `All artists`
  String get allArtists {
    return Intl.message(
      'All artists',
      name: 'allArtists',
      desc: 'All artists',
      args: [],
    );
  }

  /// `Nothing here`
  String get nothingHere {
    return Intl.message(
      'Nothing here',
      name: 'nothingHere',
      desc: 'Nothing here',
      args: [],
    );
  }

  /// `Nothing in your library fits. Change what the list shows.`
  String get nothingMatchesFilter {
    return Intl.message(
      'Nothing in your library fits. Change what the list shows.',
      name: 'nothingMatchesFilter',
      desc: 'Nothing in your library fits. Change what the list shows.',
      args: [],
    );
  }

  /// `Change`
  String get changeView {
    return Intl.message(
      'Change',
      name: 'changeView',
      desc: 'Button that opens the sort and view sheet.',
      args: [],
    );
  }

  /// `No albums yet`
  String get emptyAlbums {
    return Intl.message(
      'No albums yet',
      name: 'emptyAlbums',
      desc: 'No albums yet',
      args: [],
    );
  }

  /// `No artists yet`
  String get emptyArtists {
    return Intl.message(
      'No artists yet',
      name: 'emptyArtists',
      desc: 'No artists yet',
      args: [],
    );
  }

  /// `No playlists yet`
  String get emptyPlaylists {
    return Intl.message(
      'No playlists yet',
      name: 'emptyPlaylists',
      desc: 'No playlists yet',
      args: [],
    );
  }

  /// `No songs yet`
  String get emptySongs {
    return Intl.message(
      'No songs yet',
      name: 'emptySongs',
      desc: 'No songs yet',
      args: [],
    );
  }

  /// `No genres yet`
  String get emptyGenres {
    return Intl.message(
      'No genres yet',
      name: 'emptyGenres',
      desc: 'No genres yet',
      args: [],
    );
  }

  /// `Music you add to your server shows up here.`
  String get emptyLibraryHint {
    return Intl.message(
      'Music you add to your server shows up here.',
      name: 'emptyLibraryHint',
      desc: 'Music you add to your server shows up here.',
      args: [],
    );
  }

  /// `Make one, or let rules fill it.`
  String get emptyPlaylistsHint {
    return Intl.message(
      'Make one, or let rules fill it.',
      name: 'emptyPlaylistsHint',
      desc: 'Make one, or let rules fill it.',
      args: [],
    );
  }

  /// `Couldn’t load this`
  String get loadFailed {
    return Intl.message(
      'Couldn’t load this',
      name: 'loadFailed',
      desc: 'A page or list that failed.',
      args: [],
    );
  }

  /// `The server didn’t answer. Try again.`
  String get loadFailedHint {
    return Intl.message(
      'The server didn’t answer. Try again.',
      name: 'loadFailedHint',
      desc: 'The server didn’t answer. Try again.',
      args: [],
    );
  }

  /// `Keep themselves up to date`
  String get keepUpToDate {
    return Intl.message(
      'Keep themselves up to date',
      name: 'keepUpToDate',
      desc: 'Keep themselves up to date',
      args: [],
    );
  }

  /// `New`
  String get new_ {
    return Intl.message(
      'New',
      name: 'new_',
      desc: 'Button that makes a playlist with rules.',
      args: [],
    );
  }

  /// `{songs}, saved`
  String playlistSaved(String songs) {
    return Intl.message(
      '$songs, saved',
      name: 'playlistSaved',
      desc: 'Under a playlist that is on this phone. songs: "42 songs".',
      args: [songs],
    );
  }

  /// `Switch library, now {name}`
  String switchLibrary(String name) {
    return Intl.message(
      'Switch library, now $name',
      name: 'switchLibrary',
      desc: 'Button on the Library title.',
      args: [name],
    );
  }

  /// `Nothing to play in “{name}”`
  String nothingToPlay(String name) {
    return Intl.message(
      'Nothing to play in “$name”',
      name: 'nothingToPlay',
      desc: 'Nothing to play in “{name}”',
      args: [name],
    );
  }

  /// `Could not start playing “{name}”`
  String couldNotPlay(String name) {
    return Intl.message(
      'Could not start playing “$name”',
      name: 'couldNotPlay',
      desc: 'Could not start playing “{name}”',
      args: [name],
    );
  }

  /// `You’re offline. Your library is back once the server answers.`
  String get offlineLibrary {
    return Intl.message(
      'You’re offline. Your library is back once the server answers.',
      name: 'offlineLibrary',
      desc: 'You’re offline. Your library is back once the server answers.',
      args: [],
    );
  }

  /// `{title}, {artist}`
  String coverOf(String title, String artist) {
    return Intl.message(
      '$title, $artist',
      name: 'coverOf',
      desc: 'Read out for a cover without text.',
      args: [title, artist],
    );
  }

  /// `Pick songs myself`
  String get pickSongsMyself {
    return Intl.message(
      'Pick songs myself',
      name: 'pickSongsMyself',
      desc: 'Pick songs myself',
      args: [],
    );
  }

  /// `You add, order and remove`
  String get pickSongsMyselfNote {
    return Intl.message(
      'You add, order and remove',
      name: 'pickSongsMyselfNote',
      desc: 'You add, order and remove',
      args: [],
    );
  }

  /// `Set rules`
  String get setRules {
    return Intl.message(
      'Set rules',
      name: 'setRules',
      desc: 'Set rules',
      args: [],
    );
  }

  /// `Fills itself and stays up to date`
  String get setRulesNote {
    return Intl.message(
      'Fills itself and stays up to date',
      name: 'setRulesNote',
      desc: 'Fills itself and stays up to date',
      args: [],
    );
  }

  /// `Name`
  String get nameLabel {
    return Intl.message(
      'Name',
      name: 'nameLabel',
      desc: 'Label of the field for a playlist name.',
      args: [],
    );
  }

  /// `Rainy commute`
  String get playlistNameHint {
    return Intl.message(
      'Rainy commute',
      name: 'playlistNameHint',
      desc: 'Example in an empty playlist name field.',
      args: [],
    );
  }

  /// `Others on this server can see it`
  String get othersCanSee {
    return Intl.message(
      'Others on this server can see it',
      name: 'othersCanSee',
      desc: 'Others on this server can see it',
      args: [],
    );
  }

  /// `Create`
  String get create {
    return Intl.message('Create', name: 'create', desc: 'Create', args: []);
  }

  /// `Could not create the playlist`
  String get couldNotCreatePlaylist {
    return Intl.message(
      'Could not create the playlist',
      name: 'couldNotCreatePlaylist',
      desc: 'Could not create the playlist',
      args: [],
    );
  }

  /// `Add to a playlist`
  String get addToAPlaylist {
    return Intl.message(
      'Add to a playlist',
      name: 'addToAPlaylist',
      desc: 'Add to a playlist',
      args: [],
    );
  }

  /// `Already in here`
  String get alreadyInHere {
    return Intl.message(
      'Already in here',
      name: 'alreadyInHere',
      desc: 'Already in here',
      args: [],
    );
  }

  /// `{count, plural, =0{Add} =1{Add to 1 playlist} other{Add to {count} playlists}}`
  String addToPlaylists(int count) {
    return Intl.plural(
      count,
      zero: 'Add',
      one: 'Add to 1 playlist',
      other: 'Add to $count playlists',
      name: 'addToPlaylists',
      desc: 'Button. count: how many are chosen.',
      args: [count],
    );
  }

  /// `Copying to your library…`
  String get copyingToLibrary {
    return Intl.message(
      'Copying to your library…',
      name: 'copyingToLibrary',
      desc: 'Copying to your library…',
      args: [],
    );
  }

  /// `{songs} added to {where}`
  String addedToPlaylists(String songs, String where) {
    return Intl.message(
      '$songs added to $where',
      name: 'addedToPlaylists',
      desc:
          'Notice. songs: "3 songs". where: a playlist name or "2 playlists".',
      args: [songs, where],
    );
  }

  /// `Could not add “{name}”`
  String couldNotAdd(String name) {
    return Intl.message(
      'Could not add “$name”',
      name: 'couldNotAdd',
      desc: 'Could not add “{name}”',
      args: [name],
    );
  }

  /// `Nothing to add from “{name}”`
  String nothingToAdd(String name) {
    return Intl.message(
      'Nothing to add from “$name”',
      name: 'nothingToAdd',
      desc: 'Nothing to add from “{name}”',
      args: [name],
    );
  }

  /// `You have no playlists yet. Make the first one.`
  String get noPlaylistsToAddTo {
    return Intl.message(
      'You have no playlists yet. Make the first one.',
      name: 'noPlaylistsToAddTo',
      desc: 'You have no playlists yet. Make the first one.',
      args: [],
    );
  }

  /// `Could not add “{name}” to {playlist}`
  String couldNotAddTo(String name, String playlist) {
    return Intl.message(
      'Could not add “$name” to $playlist',
      name: 'couldNotAddTo',
      desc: 'Could not add “{name}” to {playlist}',
      args: [name, playlist],
    );
  }

  /// `{added} of {total} songs added to {playlist}`
  String addedSomeToPlaylist(String added, String total, String playlist) {
    return Intl.message(
      '$added of $total songs added to $playlist',
      name: 'addedSomeToPlaylist',
      desc: '{added} of {total} songs added to {playlist}',
      args: [added, total, playlist],
    );
  }

  /// `Search in this playlist`
  String get searchInPlaylist {
    return Intl.message(
      'Search in this playlist',
      name: 'searchInPlaylist',
      desc: 'Search in this playlist',
      args: [],
    );
  }

  /// `Edit this playlist`
  String get editThisPlaylist {
    return Intl.message(
      'Edit this playlist',
      name: 'editThisPlaylist',
      desc: 'Edit this playlist',
      args: [],
    );
  }

  /// `Close search`
  String get closeSearch {
    return Intl.message(
      'Close search',
      name: 'closeSearch',
      desc: 'Close search',
      args: [],
    );
  }

  /// `{hours} h {minutes}`
  String hoursMinutes(int hours, String minutes) {
    return Intl.message(
      '$hours h $minutes',
      name: 'hoursMinutes',
      desc: 'A length: 2 h 51.',
      args: [hours, minutes],
    );
  }

  /// `{minutes} min`
  String minutesOnly(int minutes) {
    return Intl.message(
      '$minutes min',
      name: 'minutesOnly',
      desc: 'A length under an hour.',
      args: [minutes],
    );
  }

  /// `Made by you in {year}`
  String madeByYouIn(String year) {
    return Intl.message(
      'Made by you in $year',
      name: 'madeByYouIn',
      desc: 'Made by you in {year}',
      args: [year],
    );
  }

  /// `Made by {name} in {year}`
  String madeByIn(String name, String year) {
    return Intl.message(
      'Made by $name in $year',
      name: 'madeByIn',
      desc: 'Made by {name} in {year}',
      args: [name, year],
    );
  }

  /// `Made by you`
  String get madeByYou {
    return Intl.message(
      'Made by you',
      name: 'madeByYou',
      desc: 'Made by you',
      args: [],
    );
  }

  /// `Made by {name}`
  String madeBy(String name) {
    return Intl.message(
      'Made by $name',
      name: 'madeBy',
      desc: 'Made by {name}',
      args: [name],
    );
  }

  /// `Order songs`
  String get orderSongs {
    return Intl.message(
      'Order songs',
      name: 'orderSongs',
      desc: 'Order songs',
      args: [],
    );
  }

  /// `Playlist order`
  String get playlistOrder {
    return Intl.message(
      'Playlist order',
      name: 'playlistOrder',
      desc: 'Playlist order',
      args: [],
    );
  }

  /// `Mix order`
  String get mixOrder {
    return Intl.message(
      'Mix order',
      name: 'mixOrder',
      desc: 'Mix order',
      args: [],
    );
  }

  /// `Title`
  String get titleLabel {
    return Intl.message(
      'Title',
      name: 'titleLabel',
      desc: 'Order by song title.',
      args: [],
    );
  }

  /// `Album`
  String get albumLabel {
    return Intl.message(
      'Album',
      name: 'albumLabel',
      desc: 'Order by album.',
      args: [],
    );
  }

  /// `No songs yet`
  String get noSongsYetTitle {
    return Intl.message(
      'No songs yet',
      name: 'noSongsYetTitle',
      desc: 'No songs yet',
      args: [],
    );
  }

  /// `Add songs from an album or the song menu.`
  String get noSongsYetNote {
    return Intl.message(
      'Add songs from an album or the song menu.',
      name: 'noSongsYetNote',
      desc: 'Add songs from an album or the song menu.',
      args: [],
    );
  }

  /// `No songs match`
  String get noSongsMatchTitle {
    return Intl.message(
      'No songs match',
      name: 'noSongsMatchTitle',
      desc: 'No songs match',
      args: [],
    );
  }

  /// `Try another word.`
  String get tryAnotherWord {
    return Intl.message(
      'Try another word.',
      name: 'tryAnotherWord',
      desc: 'Try another word.',
      args: [],
    );
  }

  /// `Remove from playlist`
  String get removeFromPlaylist {
    return Intl.message(
      'Remove from playlist',
      name: 'removeFromPlaylist',
      desc: 'Remove from playlist',
      args: [],
    );
  }

  /// `Taken out of the playlist`
  String get takenOut {
    return Intl.message(
      'Taken out of the playlist',
      name: 'takenOut',
      desc: 'Taken out of the playlist',
      args: [],
    );
  }

  /// `Something went wrong. Try again.`
  String get somethingWentWrong {
    return Intl.message(
      'Something went wrong. Try again.',
      name: 'somethingWentWrong',
      desc: 'Something went wrong. Try again.',
      args: [],
    );
  }

  /// `Could not check the rules. Showing the last result.`
  String get couldNotCheckRules {
    return Intl.message(
      'Could not check the rules. Showing the last result.',
      name: 'couldNotCheckRules',
      desc: 'Could not check the rules. Showing the last result.',
      args: [],
    );
  }

  /// `Go on with {song}, {time}`
  String resumeAt(String song, String time) {
    return Intl.message(
      'Go on with $song, $time',
      name: 'resumeAt',
      desc: 'Button. song: a title. time: 1:32.',
      args: [song, time],
    );
  }

  /// `{count, plural, =0{Choose songs} other{{count} chosen}}`
  String chosenCount(int count) {
    return Intl.plural(
      count,
      zero: 'Choose songs',
      other: '$count chosen',
      name: 'chosenCount',
      desc: 'Title while editing a playlist.',
      args: [count],
    );
  }

  /// `To the top`
  String get toTheTop {
    return Intl.message(
      'To the top',
      name: 'toTheTop',
      desc: 'To the top',
      args: [],
    );
  }

  /// `Copy to`
  String get copyTo {
    return Intl.message('Copy to', name: 'copyTo', desc: 'Copy to', args: []);
  }

  /// `Take out`
  String get takeOut {
    return Intl.message(
      'Take out',
      name: 'takeOut',
      desc: 'Take out',
      args: [],
    );
  }

  /// `Move {name}`
  String moveSong(String name) {
    return Intl.message(
      'Move $name',
      name: 'moveSong',
      desc: 'Spoken label of a drag handle.',
      args: [name],
    );
  }

  /// `Edit the cover of {name}`
  String editCoverOf(String name) {
    return Intl.message(
      'Edit the cover of $name',
      name: 'editCoverOf',
      desc: 'Edit the cover of {name}',
      args: [name],
    );
  }

  /// `Leave without saving?`
  String get discardChangesTitle {
    return Intl.message(
      'Leave without saving?',
      name: 'discardChangesTitle',
      desc: 'Leave without saving?',
      args: [],
    );
  }

  /// `Your changes to this playlist are lost.`
  String get discardChangesNote {
    return Intl.message(
      'Your changes to this playlist are lost.',
      name: 'discardChangesNote',
      desc: 'Your changes to this playlist are lost.',
      args: [],
    );
  }

  /// `Leave`
  String get leave {
    return Intl.message('Leave', name: 'leave', desc: 'Leave', args: []);
  }

  /// `Stay`
  String get stay {
    return Intl.message('Stay', name: 'stay', desc: 'Stay', args: []);
  }

  /// `Could not save the playlist. Nothing here is lost, try again.`
  String get couldNotSavePlaylist {
    return Intl.message(
      'Could not save the playlist. Nothing here is lost, try again.',
      name: 'couldNotSavePlaylist',
      desc: 'Could not save the playlist. Nothing here is lost, try again.',
      args: [],
    );
  }

  /// `Saved on this phone`
  String get savedOnThisPhone {
    return Intl.message(
      'Saved on this phone',
      name: 'savedOnThisPhone',
      desc: 'Saved on this phone',
      args: [],
    );
  }

  /// `Stop saving`
  String get stopSaving {
    return Intl.message(
      'Stop saving',
      name: 'stopSaving',
      desc: 'Stop saving',
      args: [],
    );
  }

  /// `Save on this phone`
  String get saveOnThisPhone {
    return Intl.message(
      'Save on this phone',
      name: 'saveOnThisPhone',
      desc: 'Save on this phone',
      args: [],
    );
  }

  /// `{count, plural, =1{Save 1 new song} other{Save {count} new songs}}`
  String saveNewSongs(int count) {
    return Intl.plural(
      count,
      one: 'Save 1 new song',
      other: 'Save $count new songs',
      name: 'saveNewSongs',
      desc: 'Button.',
      args: [count],
    );
  }

  /// `Checked {when}, changes {how}`
  String updatedAgo(String when, String how) {
    return Intl.message(
      'Checked $when, changes $how',
      name: 'updatedAgo',
      desc: 'Under a playlist of rules. when: "3 h ago". how: "every day".',
      args: [when, how],
    );
  }

  /// `Changes {how}`
  String changesHow(String how) {
    return Intl.message(
      'Changes $how',
      name: 'changesHow',
      desc: 'Changes {how}',
      args: [how],
    );
  }

  /// `every time you open it`
  String get everyTimeYouOpen {
    return Intl.message(
      'every time you open it',
      name: 'everyTimeYouOpen',
      desc: 'every time you open it',
      args: [],
    );
  }

  /// `every day`
  String get everyDay {
    return Intl.message(
      'every day',
      name: 'everyDay',
      desc: 'every day',
      args: [],
    );
  }

  /// `every week`
  String get everyWeek {
    return Intl.message(
      'every week',
      name: 'everyWeek',
      desc: 'every week',
      args: [],
    );
  }

  /// `only when you ask`
  String get onlyWhenYouAsk {
    return Intl.message(
      'only when you ask',
      name: 'onlyWhenYouAsk',
      desc: 'only when you ask',
      args: [],
    );
  }

  /// `Every time you open it`
  String get everyTimeYouOpenIt {
    return Intl.message(
      'Every time you open it',
      name: 'everyTimeYouOpenIt',
      desc: 'Every time you open it',
      args: [],
    );
  }

  /// `Every day`
  String get everyDayLabel {
    return Intl.message(
      'Every day',
      name: 'everyDayLabel',
      desc: 'Every day',
      args: [],
    );
  }

  /// `Every week`
  String get everyWeekLabel {
    return Intl.message(
      'Every week',
      name: 'everyWeekLabel',
      desc: 'Every week',
      args: [],
    );
  }

  /// `Only when you ask`
  String get onlyWhenYouAskLabel {
    return Intl.message(
      'Only when you ask',
      name: 'onlyWhenYouAskLabel',
      desc: 'Only when you ask',
      args: [],
    );
  }

  /// `How often should it change?`
  String get howOftenChanges {
    return Intl.message(
      'How often should it change?',
      name: 'howOftenChanges',
      desc: 'How often should it change?',
      args: [],
    );
  }

  /// `Check the rules now`
  String get checkNow {
    return Intl.message(
      'Check the rules now',
      name: 'checkNow',
      desc: 'Check the rules now',
      args: [],
    );
  }

  /// `Checking your library…`
  String get checking {
    return Intl.message(
      'Checking your library…',
      name: 'checking',
      desc: 'Checking your library…',
      args: [],
    );
  }

  /// `Change the rules`
  String get changeRules {
    return Intl.message(
      'Change the rules',
      name: 'changeRules',
      desc: 'Change the rules',
      args: [],
    );
  }

  /// `These rules cover a large part of the library, so only part of it was checked. A narrower rule helps.`
  String get rulesTruncated {
    return Intl.message(
      'These rules cover a large part of the library, so only part of it was checked. A narrower rule helps.',
      name: 'rulesTruncated',
      desc:
          'These rules cover a large part of the library, so only part of it was checked. A narrower rule helps.',
      args: [],
    );
  }

  /// `The saved songs stay as they were on {date}, because this playlist changes every time you open it.`
  String frozenDownload(String date) {
    return Intl.message(
      'The saved songs stay as they were on $date, because this playlist changes every time you open it.',
      name: 'frozenDownload',
      desc:
          'The saved songs stay as they were on {date}, because this playlist changes every time you open it.',
      args: [date],
    );
  }

  /// `Remove from this phone`
  String get removeSaved {
    return Intl.message(
      'Remove from this phone',
      name: 'removeSaved',
      desc: 'Remove from this phone',
      args: [],
    );
  }

  /// `{artist}, added {year}`
  String artistAdded(String artist, String year) {
    return Intl.message(
      '$artist, added $year',
      name: 'artistAdded',
      desc: 'Under a song.',
      args: [artist, year],
    );
  }

  /// `just now`
  String get justNow {
    return Intl.message(
      'just now',
      name: 'justNow',
      desc: 'just now',
      args: [],
    );
  }

  /// `{count} min ago`
  String minutesAgo(int count) {
    return Intl.message(
      '$count min ago',
      name: 'minutesAgo',
      desc: '{count} min ago',
      args: [count],
    );
  }

  /// `{count} h ago`
  String hoursAgo(int count) {
    return Intl.message(
      '$count h ago',
      name: 'hoursAgo',
      desc: '{count} h ago',
      args: [count],
    );
  }

  /// `yesterday`
  String get yesterday {
    return Intl.message(
      'yesterday',
      name: 'yesterday',
      desc: 'yesterday',
      args: [],
    );
  }

  /// `{count} days ago`
  String daysAgo(int count) {
    return Intl.message(
      '$count days ago',
      name: 'daysAgo',
      desc: '{count} days ago',
      args: [count],
    );
  }

  /// `No song fits these rules right now.`
  String get noRulesMatch {
    return Intl.message(
      'No song fits these rules right now.',
      name: 'noRulesMatch',
      desc: 'No song fits these rules right now.',
      args: [],
    );
  }

  /// `Songs`
  String get ruleSongs {
    return Intl.message('Songs', name: 'ruleSongs', desc: 'Songs', args: []);
  }

  /// ` or `
  String get ruleOr {
    return Intl.message(' or ', name: 'ruleOr', desc: ' or ', args: []);
  }

  /// ` and `
  String get ruleAnd {
    return Intl.message(' and ', name: 'ruleAnd', desc: ' and ', args: []);
  }

  /// `{list} or {last}`
  String ruleListOr(String list, String last) {
    return Intl.message(
      '$list or $last',
      name: 'ruleListOr',
      desc: '{list} or {last}',
      args: [list, last],
    );
  }

  /// `called *{value}*`
  String ruleTitleIs(String value) {
    return Intl.message(
      'called *$value*',
      name: 'ruleTitleIs',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `with *{value}* in the title`
  String ruleTitleHas(String value) {
    return Intl.message(
      'with *$value* in the title',
      name: 'ruleTitleHas',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `without *{value}* in the title`
  String ruleTitleHasNot(String value) {
    return Intl.message(
      'without *$value* in the title',
      name: 'ruleTitleHasNot',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `by *{value}*`
  String ruleBy(String value) {
    return Intl.message(
      'by *$value*',
      name: 'ruleBy',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `not by *{value}*`
  String ruleNotBy(String value) {
    return Intl.message(
      'not by *$value*',
      name: 'ruleNotBy',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `by someone with *{value}* in the name`
  String ruleArtistHas(String value) {
    return Intl.message(
      'by someone with *$value* in the name',
      name: 'ruleArtistHas',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `not by anyone with *{value}* in the name`
  String ruleArtistHasNot(String value) {
    return Intl.message(
      'not by anyone with *$value* in the name',
      name: 'ruleArtistHasNot',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `on albums by *{value}*`
  String ruleAlbumsBy(String value) {
    return Intl.message(
      'on albums by *$value*',
      name: 'ruleAlbumsBy',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `not on albums by *{value}*`
  String ruleNotAlbumsBy(String value) {
    return Intl.message(
      'not on albums by *$value*',
      name: 'ruleNotAlbumsBy',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `on albums by someone with *{value}* in the name`
  String ruleAlbumsByHas(String value) {
    return Intl.message(
      'on albums by someone with *$value* in the name',
      name: 'ruleAlbumsByHas',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `not on albums by anyone with *{value}* in the name`
  String ruleAlbumsByHasNot(String value) {
    return Intl.message(
      'not on albums by anyone with *$value* in the name',
      name: 'ruleAlbumsByHasNot',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `from *{value}*`
  String ruleFrom(String value) {
    return Intl.message(
      'from *$value*',
      name: 'ruleFrom',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `not from *{value}*`
  String ruleNotFrom(String value) {
    return Intl.message(
      'not from *$value*',
      name: 'ruleNotFrom',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `from albums with *{value}* in the title`
  String ruleAlbumHas(String value) {
    return Intl.message(
      'from albums with *$value* in the title',
      name: 'ruleAlbumHas',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `not from albums with *{value}* in the title`
  String ruleAlbumHasNot(String value) {
    return Intl.message(
      'not from albums with *$value* in the title',
      name: 'ruleAlbumHasNot',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `in *{value}*`
  String ruleGenre(String value) {
    return Intl.message(
      'in *$value*',
      name: 'ruleGenre',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `except *{value}*`
  String ruleNotGenre(String value) {
    return Intl.message(
      'except *$value*',
      name: 'ruleNotGenre',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `in genres with *{value}* in the name`
  String ruleGenreHas(String value) {
    return Intl.message(
      'in genres with *$value* in the name',
      name: 'ruleGenreHas',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `except genres with *{value}* in the name`
  String ruleGenreHasNot(String value) {
    return Intl.message(
      'except genres with *$value* in the name',
      name: 'ruleGenreHasNot',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `*without a genre*`
  String get ruleNoGenre {
    return Intl.message(
      '*without a genre*',
      name: 'ruleNoGenre',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [],
    );
  }

  /// `from *{value}*`
  String ruleYearIs(String value) {
    return Intl.message(
      'from *$value*',
      name: 'ruleYearIs',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `from *after {value}*`
  String ruleYearAfter(String value) {
    return Intl.message(
      'from *after $value*',
      name: 'ruleYearAfter',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `from *before {value}*`
  String ruleYearBefore(String value) {
    return Intl.message(
      'from *before $value*',
      name: 'ruleYearBefore',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `from *{low} to {high}*`
  String ruleYearBetween(String low, String high) {
    return Intl.message(
      'from *$low to $high*',
      name: 'ruleYearBetween',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [low, high],
    );
  }

  /// `*without a year*`
  String get ruleNoYear {
    return Intl.message(
      '*without a year*',
      name: 'ruleNoYear',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [],
    );
  }

  /// `*with a year*`
  String get ruleHasYear {
    return Intl.message(
      '*with a year*',
      name: 'ruleHasYear',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [],
    );
  }

  /// `rated *{value} stars*`
  String ruleRated(String value) {
    return Intl.message(
      'rated *$value stars*',
      name: 'ruleRated',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `rated *more than {value} stars*`
  String ruleRatedOver(String value) {
    return Intl.message(
      'rated *more than $value stars*',
      name: 'ruleRatedOver',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `rated *less than {value} stars*`
  String ruleRatedUnder(String value) {
    return Intl.message(
      'rated *less than $value stars*',
      name: 'ruleRatedUnder',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `rated *{low} to {high} stars*`
  String ruleRatedBetween(String low, String high) {
    return Intl.message(
      'rated *$low to $high stars*',
      name: 'ruleRatedBetween',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [low, high],
    );
  }

  /// `*without a rating*`
  String get ruleNotRated {
    return Intl.message(
      '*without a rating*',
      name: 'ruleNotRated',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [],
    );
  }

  /// `*with a rating*`
  String get ruleHasRating {
    return Intl.message(
      '*with a rating*',
      name: 'ruleHasRating',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [],
    );
  }

  /// `that last *{value} min*`
  String ruleLasts(String value) {
    return Intl.message(
      'that last *$value min*',
      name: 'ruleLasts',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `*longer than {value} min*`
  String ruleLonger(String value) {
    return Intl.message(
      '*longer than $value min*',
      name: 'ruleLonger',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `*shorter than {value} min*`
  String ruleShorter(String value) {
    return Intl.message(
      '*shorter than $value min*',
      name: 'ruleShorter',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `that last *{low} to {high} min*`
  String ruleLastsBetween(String low, String high) {
    return Intl.message(
      'that last *$low to $high min*',
      name: 'ruleLastsBetween',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [low, high],
    );
  }

  /// `saved as *{value}*`
  String ruleFormat(String value) {
    return Intl.message(
      'saved as *$value*',
      name: 'ruleFormat',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `not saved as *{value}*`
  String ruleNotFormat(String value) {
    return Intl.message(
      'not saved as *$value*',
      name: 'ruleNotFormat',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `*you marked as favourite*`
  String get ruleFavourite {
    return Intl.message(
      '*you marked as favourite*',
      name: 'ruleFavourite',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [],
    );
  }

  /// `*not among your favourites*`
  String get ruleNotFavourite {
    return Intl.message(
      '*not among your favourites*',
      name: 'ruleNotFavourite',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [],
    );
  }

  /// `{count, plural, =0{*played 0 times*} =1{*played once*} other{*played {count} times*}}`
  String rulePlayed(int count) {
    return Intl.plural(
      count,
      zero: '*played 0 times*',
      one: '*played once*',
      other: '*played $count times*',
      name: 'rulePlayed',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [count],
    );
  }

  /// `{count, plural, =0{*played at least once*} =1{*played more than once*} other{*played more than {count} times*}}`
  String rulePlayedOver(int count) {
    return Intl.plural(
      count,
      zero: '*played at least once*',
      one: '*played more than once*',
      other: '*played more than $count times*',
      name: 'rulePlayedOver',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [count],
    );
  }

  /// `{count, plural, =1{*never played*} other{*played less than {count} times*}}`
  String rulePlayedUnder(int count) {
    return Intl.plural(
      count,
      one: '*never played*',
      other: '*played less than $count times*',
      name: 'rulePlayedUnder',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [count],
    );
  }

  /// `*played {low} to {high} times*`
  String rulePlayedBetween(String low, String high) {
    return Intl.message(
      '*played $low to $high times*',
      name: 'rulePlayedBetween',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [low, high],
    );
  }

  /// `played *in the last {period}*`
  String rulePlayedInLast(String period) {
    return Intl.message(
      'played *in the last $period*',
      name: 'rulePlayedInLast',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [period],
    );
  }

  /// `*not played in the last {period}*`
  String ruleNotPlayedInLast(String period) {
    return Intl.message(
      '*not played in the last $period*',
      name: 'ruleNotPlayedInLast',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [period],
    );
  }

  /// `*never played*`
  String get ruleNeverPlayed {
    return Intl.message(
      '*never played*',
      name: 'ruleNeverPlayed',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [],
    );
  }

  /// `*played before*`
  String get ruleEverPlayed {
    return Intl.message(
      '*played before*',
      name: 'ruleEverPlayed',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [],
    );
  }

  /// `added *in the last {period}*`
  String ruleAddedInLast(String period) {
    return Intl.message(
      'added *in the last $period*',
      name: 'ruleAddedInLast',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [period],
    );
  }

  /// `added *more than {period} ago*`
  String ruleAddedBefore(String period) {
    return Intl.message(
      'added *more than $period ago*',
      name: 'ruleAddedBefore',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [period],
    );
  }

  /// `*without a date added*`
  String get ruleNoAddedDate {
    return Intl.message(
      '*without a date added*',
      name: 'ruleNoAddedDate',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [],
    );
  }

  /// `*with a date added*`
  String get ruleHasAddedDate {
    return Intl.message(
      '*with a date added*',
      name: 'ruleHasAddedDate',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [],
    );
  }

  /// `in the playlist *{value}*`
  String ruleInPlaylist(String value) {
    return Intl.message(
      'in the playlist *$value*',
      name: 'ruleInPlaylist',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `not in the playlist *{value}*`
  String ruleNotInPlaylist(String value) {
    return Intl.message(
      'not in the playlist *$value*',
      name: 'ruleNotInPlaylist',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [value],
    );
  }

  /// `{plays} here in the last {period}`
  String rulePlaysHere(String plays, String period) {
    return Intl.message(
      '$plays here in the last $period',
      name: 'rulePlaysHere',
      desc: '{plays} here in the last {period}',
      args: [plays, period],
    );
  }

  /// `{count, plural, =1{day} other{{count} days}}`
  String periodDays(int count) {
    return Intl.plural(
      count,
      one: 'day',
      other: '$count days',
      name: 'periodDays',
      desc: '{count, plural, =1{day} other{{count} days}}',
      args: [count],
    );
  }

  /// `{count, plural, =1{week} other{{count} weeks}}`
  String periodWeeks(int count) {
    return Intl.plural(
      count,
      one: 'week',
      other: '$count weeks',
      name: 'periodWeeks',
      desc: '{count, plural, =1{week} other{{count} weeks}}',
      args: [count],
    );
  }

  /// `{count, plural, =1{month} other{{count} months}}`
  String periodMonths(int count) {
    return Intl.plural(
      count,
      one: 'month',
      other: '$count months',
      name: 'periodMonths',
      desc: '{count, plural, =1{month} other{{count} months}}',
      args: [count],
    );
  }

  /// `*a rule that isn’t finished*`
  String get ruleUnfinished {
    return Intl.message(
      '*a rule that isn’t finished*',
      name: 'ruleUnfinished',
      desc:
          'Part of the sentence that says what a playlist of rules holds. Text between * and * is bold.',
      args: [],
    );
  }

  /// `{count, plural, =1{At most 1 song} other{At most {count} songs}}`
  String atMostSongs(int count) {
    return Intl.plural(
      count,
      one: 'At most 1 song',
      other: 'At most $count songs',
      name: 'atMostSongs',
      desc: '{count, plural, =1{At most 1 song} other{At most {count} songs}}',
      args: [count],
    );
  }

  /// `At most {count} min`
  String atMostMinutes(int count) {
    return Intl.message(
      'At most $count min',
      name: 'atMostMinutes',
      desc: 'At most {count} min',
      args: [count],
    );
  }

  /// `{count, plural, =1{At most 1 song per artist} other{At most {count} songs per artist}}`
  String perArtist(int count) {
    return Intl.plural(
      count,
      one: 'At most 1 song per artist',
      other: 'At most $count songs per artist',
      name: 'perArtist',
      desc:
          '{count, plural, =1{At most 1 song per artist} other{At most {count} songs per artist}}',
      args: [count],
    );
  }

  /// `No limit`
  String get noLimit {
    return Intl.message(
      'No limit',
      name: 'noLimit',
      desc: 'No limit',
      args: [],
    );
  }

  /// `At most`
  String get atMost {
    return Intl.message('At most', name: 'atMost', desc: 'At most', args: []);
  }

  /// `Songs per artist`
  String get songsPerArtist {
    return Intl.message(
      'Songs per artist',
      name: 'songsPerArtist',
      desc: 'Songs per artist',
      args: [],
    );
  }

  /// `Random order`
  String get orderRandom {
    return Intl.message(
      'Random order',
      name: 'orderRandom',
      desc: 'Random order',
      args: [],
    );
  }

  /// `Title, A to Z`
  String get orderTitle {
    return Intl.message(
      'Title, A to Z',
      name: 'orderTitle',
      desc: 'Title, A to Z',
      args: [],
    );
  }

  /// `Title, Z to A`
  String get orderTitleDown {
    return Intl.message(
      'Title, Z to A',
      name: 'orderTitleDown',
      desc: 'Title, Z to A',
      args: [],
    );
  }

  /// `Artist, A to Z`
  String get orderArtist {
    return Intl.message(
      'Artist, A to Z',
      name: 'orderArtist',
      desc: 'Artist, A to Z',
      args: [],
    );
  }

  /// `Artist, Z to A`
  String get orderArtistDown {
    return Intl.message(
      'Artist, Z to A',
      name: 'orderArtistDown',
      desc: 'Artist, Z to A',
      args: [],
    );
  }

  /// `Album, A to Z`
  String get orderAlbum {
    return Intl.message(
      'Album, A to Z',
      name: 'orderAlbum',
      desc: 'Album, A to Z',
      args: [],
    );
  }

  /// `Album, Z to A`
  String get orderAlbumDown {
    return Intl.message(
      'Album, Z to A',
      name: 'orderAlbumDown',
      desc: 'Album, Z to A',
      args: [],
    );
  }

  /// `Latest year first`
  String get orderYearDown {
    return Intl.message(
      'Latest year first',
      name: 'orderYearDown',
      desc: 'Latest year first',
      args: [],
    );
  }

  /// `Earliest year first`
  String get orderYear {
    return Intl.message(
      'Earliest year first',
      name: 'orderYear',
      desc: 'Earliest year first',
      args: [],
    );
  }

  /// `Longest first`
  String get orderLongest {
    return Intl.message(
      'Longest first',
      name: 'orderLongest',
      desc: 'Longest first',
      args: [],
    );
  }

  /// `Shortest first`
  String get orderShortest {
    return Intl.message(
      'Shortest first',
      name: 'orderShortest',
      desc: 'Shortest first',
      args: [],
    );
  }

  /// `Most played first`
  String get orderMostPlayed {
    return Intl.message(
      'Most played first',
      name: 'orderMostPlayed',
      desc: 'Most played first',
      args: [],
    );
  }

  /// `Least played first`
  String get orderLeastPlayed {
    return Intl.message(
      'Least played first',
      name: 'orderLeastPlayed',
      desc: 'Least played first',
      args: [],
    );
  }

  /// `Last played first`
  String get orderPlayedLast {
    return Intl.message(
      'Last played first',
      name: 'orderPlayedLast',
      desc: 'Last played first',
      args: [],
    );
  }

  /// `Longest since last played first`
  String get orderPlayedLongAgo {
    return Intl.message(
      'Longest since last played first',
      name: 'orderPlayedLongAgo',
      desc: 'Longest since last played first',
      args: [],
    );
  }

  /// `Newest first`
  String get orderNewest {
    return Intl.message(
      'Newest first',
      name: 'orderNewest',
      desc: 'Newest first',
      args: [],
    );
  }

  /// `Oldest first`
  String get orderOldest {
    return Intl.message(
      'Oldest first',
      name: 'orderOldest',
      desc: 'Oldest first',
      args: [],
    );
  }

  /// `Best rated first`
  String get orderBest {
    return Intl.message(
      'Best rated first',
      name: 'orderBest',
      desc: 'Best rated first',
      args: [],
    );
  }

  /// `Lowest rated first`
  String get orderWorst {
    return Intl.message(
      'Lowest rated first',
      name: 'orderWorst',
      desc: 'Lowest rated first',
      args: [],
    );
  }

  /// `Most played lately first`
  String get orderPlayedLately {
    return Intl.message(
      'Most played lately first',
      name: 'orderPlayedLately',
      desc: 'Most played lately first',
      args: [],
    );
  }

  /// `Least played lately first`
  String get orderPlayedLatelyDown {
    return Intl.message(
      'Least played lately first',
      name: 'orderPlayedLatelyDown',
      desc: 'Least played lately first',
      args: [],
    );
  }

  /// `Songs that match`
  String get songsThatMatch {
    return Intl.message(
      'Songs that match',
      name: 'songsThatMatch',
      desc: 'Songs that match',
      args: [],
    );
  }

  /// `all`
  String get allOf {
    return Intl.message(
      'all',
      name: 'allOf',
      desc: 'Of these rules.',
      args: [],
    );
  }

  /// `any`
  String get anyOf {
    return Intl.message(
      'any',
      name: 'anyOf',
      desc: 'Of these rules.',
      args: [],
    );
  }

  /// `of these`
  String get ofThese {
    return Intl.message(
      'of these',
      name: 'ofThese',
      desc: 'of these',
      args: [],
    );
  }

  /// `Rule`
  String get rule {
    return Intl.message('Rule', name: 'rule', desc: 'Rule', args: []);
  }

  /// `Group of rules`
  String get groupOfRules {
    return Intl.message(
      'Group of rules',
      name: 'groupOfRules',
      desc: 'Group of rules',
      args: [],
    );
  }

  /// `Remove this rule`
  String get removeRule {
    return Intl.message(
      'Remove this rule',
      name: 'removeRule',
      desc: 'Remove this rule',
      args: [],
    );
  }

  /// `Remove this group`
  String get removeGroup {
    return Intl.message(
      'Remove this group',
      name: 'removeGroup',
      desc: 'Remove this group',
      args: [],
    );
  }

  /// `Choose`
  String get choose {
    return Intl.message('Choose', name: 'choose', desc: 'Choose', args: []);
  }

  /// `What should the rule look at?`
  String get whatRule {
    return Intl.message(
      'What should the rule look at?',
      name: 'whatRule',
      desc: 'What should the rule look at?',
      args: [],
    );
  }

  /// `How you listen`
  String get howYouListen {
    return Intl.message(
      'How you listen',
      name: 'howYouListen',
      desc: 'How you listen',
      args: [],
    );
  }

  /// `The song`
  String get theSong {
    return Intl.message(
      'The song',
      name: 'theSong',
      desc: 'The song',
      args: [],
    );
  }

  /// `The file`
  String get theFile {
    return Intl.message(
      'The file',
      name: 'theFile',
      desc: 'The file',
      args: [],
    );
  }

  /// `Title`
  String get fieldTitle {
    return Intl.message('Title', name: 'fieldTitle', desc: 'Title', args: []);
  }

  /// `Artist`
  String get fieldArtist {
    return Intl.message(
      'Artist',
      name: 'fieldArtist',
      desc: 'Artist',
      args: [],
    );
  }

  /// `Album artist`
  String get fieldAlbumArtist {
    return Intl.message(
      'Album artist',
      name: 'fieldAlbumArtist',
      desc: 'Album artist',
      args: [],
    );
  }

  /// `Album`
  String get fieldAlbum {
    return Intl.message('Album', name: 'fieldAlbum', desc: 'Album', args: []);
  }

  /// `Genre`
  String get fieldGenre {
    return Intl.message('Genre', name: 'fieldGenre', desc: 'Genre', args: []);
  }

  /// `Year`
  String get fieldYear {
    return Intl.message('Year', name: 'fieldYear', desc: 'Year', args: []);
  }

  /// `Length`
  String get fieldLength {
    return Intl.message(
      'Length',
      name: 'fieldLength',
      desc: 'Length',
      args: [],
    );
  }

  /// `Format`
  String get fieldFormat {
    return Intl.message(
      'Format',
      name: 'fieldFormat',
      desc: 'Format',
      args: [],
    );
  }

  /// `Favourite`
  String get fieldFavourite {
    return Intl.message(
      'Favourite',
      name: 'fieldFavourite',
      desc: 'Favourite',
      args: [],
    );
  }

  /// `Rating`
  String get fieldRating {
    return Intl.message(
      'Rating',
      name: 'fieldRating',
      desc: 'Rating',
      args: [],
    );
  }

  /// `Plays`
  String get fieldPlays {
    return Intl.message('Plays', name: 'fieldPlays', desc: 'Plays', args: []);
  }

  /// `Last played`
  String get fieldLastPlayed {
    return Intl.message(
      'Last played',
      name: 'fieldLastPlayed',
      desc: 'Last played',
      args: [],
    );
  }

  /// `Added`
  String get fieldAdded {
    return Intl.message('Added', name: 'fieldAdded', desc: 'Added', args: []);
  }

  /// `Playlist`
  String get fieldPlaylist {
    return Intl.message(
      'Playlist',
      name: 'fieldPlaylist',
      desc: 'Playlist',
      args: [],
    );
  }

  /// `Plays on this phone`
  String get fieldPlaysHere {
    return Intl.message(
      'Plays on this phone',
      name: 'fieldPlaysHere',
      desc: 'Plays on this phone',
      args: [],
    );
  }

  /// `Plays in Rondo`
  String get fieldPlaysLinked {
    return Intl.message(
      'Plays in Rondo',
      name: 'fieldPlaysLinked',
      desc: 'Plays in Rondo',
      args: [],
    );
  }

  /// `is`
  String get opIs {
    return Intl.message('is', name: 'opIs', desc: 'is', args: []);
  }

  /// `isn’t`
  String get opIsnt {
    return Intl.message('isn’t', name: 'opIsnt', desc: 'isn’t', args: []);
  }

  /// `contains`
  String get opContains {
    return Intl.message(
      'contains',
      name: 'opContains',
      desc: 'contains',
      args: [],
    );
  }

  /// `doesn’t contain`
  String get opContainsNot {
    return Intl.message(
      'doesn’t contain',
      name: 'opContainsNot',
      desc: 'doesn’t contain',
      args: [],
    );
  }

  /// `more than`
  String get opMore {
    return Intl.message(
      'more than',
      name: 'opMore',
      desc: 'more than',
      args: [],
    );
  }

  /// `less than`
  String get opLess {
    return Intl.message(
      'less than',
      name: 'opLess',
      desc: 'less than',
      args: [],
    );
  }

  /// `between`
  String get opBetween {
    return Intl.message(
      'between',
      name: 'opBetween',
      desc: 'between',
      args: [],
    );
  }

  /// `in the last`
  String get opInLast {
    return Intl.message(
      'in the last',
      name: 'opInLast',
      desc: 'in the last',
      args: [],
    );
  }

  /// `not in the last`
  String get opNotInLast {
    return Intl.message(
      'not in the last',
      name: 'opNotInLast',
      desc: 'not in the last',
      args: [],
    );
  }

  /// `longer ago than`
  String get opBefore {
    return Intl.message(
      'longer ago than',
      name: 'opBefore',
      desc: 'longer ago than',
      args: [],
    );
  }

  /// `never`
  String get opNever {
    return Intl.message('never', name: 'opNever', desc: 'never', args: []);
  }

  /// `ever`
  String get opEver {
    return Intl.message('ever', name: 'opEver', desc: 'ever', args: []);
  }

  /// `is in`
  String get opIn {
    return Intl.message('is in', name: 'opIn', desc: 'is in', args: []);
  }

  /// `isn’t in`
  String get opNotIn {
    return Intl.message(
      'isn’t in',
      name: 'opNotIn',
      desc: 'isn’t in',
      args: [],
    );
  }

  /// `longer than`
  String get opLonger {
    return Intl.message(
      'longer than',
      name: 'opLonger',
      desc: 'longer than',
      args: [],
    );
  }

  /// `shorter than`
  String get opShorter {
    return Intl.message(
      'shorter than',
      name: 'opShorter',
      desc: 'shorter than',
      args: [],
    );
  }

  /// `is missing`
  String get opMissing {
    return Intl.message(
      'is missing',
      name: 'opMissing',
      desc: 'is missing',
      args: [],
    );
  }

  /// `is known`
  String get opKnown {
    return Intl.message(
      'is known',
      name: 'opKnown',
      desc: 'is known',
      args: [],
    );
  }

  /// `yes`
  String get opYes {
    return Intl.message('yes', name: 'opYes', desc: 'yes', args: []);
  }

  /// `no`
  String get opNo {
    return Intl.message('no', name: 'opNo', desc: 'no', args: []);
  }

  /// `{count, plural, =1{1 star} other{{count} stars}}`
  String valueStars(int count) {
    return Intl.plural(
      count,
      one: '1 star',
      other: '$count stars',
      name: 'valueStars',
      desc: '{count, plural, =1{1 star} other{{count} stars}}',
      args: [count],
    );
  }

  /// `{value} in {period}`
  String valueTimesIn(String value, String period) {
    return Intl.message(
      '$value in $period',
      name: 'valueTimesIn',
      desc: 'Plays in a period: 3 in 2 weeks.',
      args: [value, period],
    );
  }

  /// `{low} to {high}`
  String rangeOf(String low, String high) {
    return Intl.message(
      '$low to $high',
      name: 'rangeOf',
      desc: '{low} to {high}',
      args: [low, high],
    );
  }

  /// `Save new matches to this phone`
  String get saveNewMatches {
    return Intl.message(
      'Save new matches to this phone',
      name: 'saveNewMatches',
      desc: 'Save new matches to this phone',
      args: [],
    );
  }

  /// `{count, plural, =0{No songs match now} =1{1 song matches now} other{{count} songs match now}}`
  String matchNow(int count) {
    return Intl.plural(
      count,
      zero: 'No songs match now',
      one: '1 song matches now',
      other: '$count songs match now',
      name: 'matchNow',
      desc:
          '{count, plural, =0{No songs match now} =1{1 song matches now} other{{count} songs match now}}',
      args: [count],
    );
  }

  /// `At least {count} songs match now`
  String atLeastMatchNow(int count) {
    return Intl.message(
      'At least $count songs match now',
      name: 'atLeastMatchNow',
      desc: 'At least {count} songs match now',
      args: [count],
    );
  }

  /// `{count} of them make it into the list.`
  String keptOf(int count) {
    return Intl.message(
      '$count of them make it into the list.',
      name: 'keptOf',
      desc: '{count} of them make it into the list.',
      args: [count],
    );
  }

  /// `Checked {count} songs…`
  String checkedSongs(int count) {
    return Intl.message(
      'Checked $count songs…',
      name: 'checkedSongs',
      desc: 'Checked {count} songs…',
      args: [count],
    );
  }

  /// `Add a rule to see which songs match.`
  String get addRuleFirst {
    return Intl.message(
      'Add a rule to see which songs match.',
      name: 'addRuleFirst',
      desc: 'Add a rule to see which songs match.',
      args: [],
    );
  }

  /// `Finish the rules in red to see which songs match.`
  String get finishRules {
    return Intl.message(
      'Finish the rules in red to see which songs match.',
      name: 'finishRules',
      desc: 'Finish the rules in red to see which songs match.',
      args: [],
    );
  }

  /// `Could not check the library. Try again later.`
  String get couldNotCheckLibrary {
    return Intl.message(
      'Could not check the library. Try again later.',
      name: 'couldNotCheckLibrary',
      desc: 'Could not check the library. Try again later.',
      args: [],
    );
  }

  /// `Start from`
  String get startFrom {
    return Intl.message(
      'Start from',
      name: 'startFrom',
      desc: 'Start from',
      args: [],
    );
  }

  /// `New playlist`
  String get newRulesPlaylist {
    return Intl.message(
      'New playlist',
      name: 'newRulesPlaylist',
      desc: 'New playlist',
      args: [],
    );
  }

  /// `A playlist in these rules already uses this one.`
  String get ruleCycle {
    return Intl.message(
      'A playlist in these rules already uses this one.',
      name: 'ruleCycle',
      desc: 'A playlist in these rules already uses this one.',
      args: [],
    );
  }

  /// `Some rules aren’t finished.`
  String get rulesIncomplete {
    return Intl.message(
      'Some rules aren’t finished.',
      name: 'rulesIncomplete',
      desc: 'Some rules aren’t finished.',
      args: [],
    );
  }

  /// `Could not save. Try again.`
  String get couldNotSaveRules {
    return Intl.message(
      'Could not save. Try again.',
      name: 'couldNotSaveRules',
      desc: 'Could not save. Try again.',
      args: [],
    );
  }

  /// `Text`
  String get text {
    return Intl.message(
      'Text',
      name: 'text',
      desc: 'Label of a field.',
      args: [],
    );
  }

  /// `Number`
  String get number {
    return Intl.message(
      'Number',
      name: 'number',
      desc: 'Label of a field.',
      args: [],
    );
  }

  /// `From`
  String get fromNumber {
    return Intl.message(
      'From',
      name: 'fromNumber',
      desc: 'Label of the lower number.',
      args: [],
    );
  }

  /// `To`
  String get toNumber {
    return Intl.message(
      'To',
      name: 'toNumber',
      desc: 'Label of the higher number.',
      args: [],
    );
  }

  /// `Minutes`
  String get minutesLabel {
    return Intl.message(
      'Minutes',
      name: 'minutesLabel',
      desc: 'Minutes',
      args: [],
    );
  }

  /// `Songs`
  String get songsLabel {
    return Intl.message('Songs', name: 'songsLabel', desc: 'Songs', args: []);
  }

  /// `How long`
  String get timePeriod {
    return Intl.message(
      'How long',
      name: 'timePeriod',
      desc: 'How long',
      args: [],
    );
  }

  /// `Days`
  String get days {
    return Intl.message('Days', name: 'days', desc: 'Days', args: []);
  }

  /// `Weeks`
  String get weeks {
    return Intl.message('Weeks', name: 'weeks', desc: 'Weeks', args: []);
  }

  /// `Months`
  String get months {
    return Intl.message('Months', name: 'months', desc: 'Months', args: []);
  }

  /// `Use`
  String get use {
    return Intl.message(
      'Use',
      name: 'use',
      desc: 'Button that takes what was typed.',
      args: [],
    );
  }

  /// `Nothing found.`
  String get nothingFound {
    return Intl.message(
      'Nothing found.',
      name: 'nothingFound',
      desc: 'Nothing found.',
      args: [],
    );
  }

  /// `Could not load the list.`
  String get couldNotLoadList {
    return Intl.message(
      'Could not load the list.',
      name: 'couldNotLoadList',
      desc: 'Could not load the list.',
      args: [],
    );
  }

  /// `Stars`
  String get starsChoice {
    return Intl.message('Stars', name: 'starsChoice', desc: 'Stars', args: []);
  }

  /// `Search`
  String get searchInList {
    return Intl.message(
      'Search',
      name: 'searchInList',
      desc: 'Hint of the field above a list to choose from.',
      args: [],
    );
  }

  /// `Keep the saved songs?`
  String get keepDownloadTitle {
    return Intl.message(
      'Keep the saved songs?',
      name: 'keepDownloadTitle',
      desc: 'Keep the saved songs?',
      args: [],
    );
  }

  /// `“{name}” will change every time you open it, so its saved songs can’t follow. You can keep the ones that are on this phone now, or remove them.`
  String keepDownloadNote(String name) {
    return Intl.message(
      '“$name” will change every time you open it, so its saved songs can’t follow. You can keep the ones that are on this phone now, or remove them.',
      name: 'keepDownloadNote',
      desc:
          '“{name}” will change every time you open it, so its saved songs can’t follow. You can keep the ones that are on this phone now, or remove them.',
      args: [name],
    );
  }

  /// `Keep them`
  String get keepSaved {
    return Intl.message(
      'Keep them',
      name: 'keepSaved',
      desc: 'Keep them',
      args: [],
    );
  }

  /// `Delete {name}?`
  String deleteNamed(String name) {
    return Intl.message(
      'Delete $name?',
      name: 'deleteNamed',
      desc: 'Delete {name}?',
      args: [name],
    );
  }

  /// `Its rules and its songs on this phone are deleted. The songs stay in your library.`
  String get deleteRulesSaved {
    return Intl.message(
      'Its rules and its songs on this phone are deleted. The songs stay in your library.',
      name: 'deleteRulesSaved',
      desc:
          'Its rules and its songs on this phone are deleted. The songs stay in your library.',
      args: [],
    );
  }

  /// `Its rules are deleted. The songs stay in your library.`
  String get deleteRules {
    return Intl.message(
      'Its rules are deleted. The songs stay in your library.',
      name: 'deleteRules',
      desc: 'Its rules are deleted. The songs stay in your library.',
      args: [],
    );
  }

  /// `Delete`
  String get delete {
    return Intl.message('Delete', name: 'delete', desc: 'Delete', args: []);
  }

  /// `Saved “{name}” to your server`
  String savedToServer(String name) {
    return Intl.message(
      'Saved “$name” to your server',
      name: 'savedToServer',
      desc: 'Saved “{name}” to your server',
      args: [name],
    );
  }

  /// `Save as a normal playlist`
  String get saveAsPlaylist {
    return Intl.message(
      'Save as a normal playlist',
      name: 'saveAsPlaylist',
      desc: 'Save as a normal playlist',
      args: [],
    );
  }

  /// `Keeps the songs of now on your server. It won’t change when the rules find others.`
  String get saveAsPlaylistNote {
    return Intl.message(
      'Keeps the songs of now on your server. It won’t change when the rules find others.',
      name: 'saveAsPlaylistNote',
      desc:
          'Keeps the songs of now on your server. It won’t change when the rules find others.',
      args: [],
    );
  }

  /// `Cover`
  String get coverTitle {
    return Intl.message(
      'Cover',
      name: 'coverTitle',
      desc: 'Title of the page that makes a playlist cover.',
      args: [],
    );
  }

  /// `Save cover`
  String get saveCover {
    return Intl.message(
      'Save cover',
      name: 'saveCover',
      desc: 'Save cover',
      args: [],
    );
  }

  /// `Picture`
  String get pictureTab {
    return Intl.message(
      'Picture',
      name: 'pictureTab',
      desc: 'Picture',
      args: [],
    );
  }

  /// `Words`
  String get wordsTab {
    return Intl.message('Words', name: 'wordsTab', desc: 'Words', args: []);
  }

  /// `Colour`
  String get colourTab {
    return Intl.message('Colour', name: 'colourTab', desc: 'Colour', args: []);
  }

  /// `From songs in this playlist`
  String get fromSongsHere {
    return Intl.message(
      'From songs in this playlist',
      name: 'fromSongsHere',
      desc: 'From songs in this playlist',
      args: [],
    );
  }

  /// `Four covers together`
  String get fourCovers {
    return Intl.message(
      'Four covers together',
      name: 'fourCovers',
      desc: 'Four covers together',
      args: [],
    );
  }

  /// `Drawn by Rondo`
  String get drawnPicture {
    return Intl.message(
      'Drawn by Rondo',
      name: 'drawnPicture',
      desc: 'Drawn by Rondo',
      args: [],
    );
  }

  /// `Another one`
  String get shuffleShapes {
    return Intl.message(
      'Another one',
      name: 'shuffleShapes',
      desc: 'Another one',
      args: [],
    );
  }

  /// `Use {name}`
  String useCoverOf(String name) {
    return Intl.message(
      'Use $name',
      name: 'useCoverOf',
      desc: 'Use {name}',
      args: [name],
    );
  }

  /// `Icon`
  String get iconOnIt {
    return Intl.message('Icon', name: 'iconOnIt', desc: 'Icon', args: []);
  }

  /// `No icon`
  String get noIcon {
    return Intl.message('No icon', name: 'noIcon', desc: 'No icon', args: []);
  }

  /// `Words on the cover`
  String get wordsOnIt {
    return Intl.message(
      'Words on the cover',
      name: 'wordsOnIt',
      desc: 'Words on the cover',
      args: [],
    );
  }

  /// `Where`
  String get wordsWhere {
    return Intl.message('Where', name: 'wordsWhere', desc: 'Where', args: []);
  }

  /// `Hidden`
  String get wordsHidden {
    return Intl.message(
      'Hidden',
      name: 'wordsHidden',
      desc: 'Hidden',
      args: [],
    );
  }

  /// `Top`
  String get wordsTop {
    return Intl.message('Top', name: 'wordsTop', desc: 'Top', args: []);
  }

  /// `Centre`
  String get wordsCentre {
    return Intl.message(
      'Centre',
      name: 'wordsCentre',
      desc: 'Centre',
      args: [],
    );
  }

  /// `Bottom`
  String get wordsBottom {
    return Intl.message(
      'Bottom',
      name: 'wordsBottom',
      desc: 'Bottom',
      args: [],
    );
  }

  /// `Size`
  String get wordsSize {
    return Intl.message('Size', name: 'wordsSize', desc: 'Size', args: []);
  }

  /// `Letters`
  String get wordsFont {
    return Intl.message(
      'Letters',
      name: 'wordsFont',
      desc: 'Letters',
      args: [],
    );
  }

  /// `Use the original cover`
  String get useOriginal {
    return Intl.message(
      'Use the original cover',
      name: 'useOriginal',
      desc: 'Use the original cover',
      args: [],
    );
  }

  /// `Could not save the cover. Try again.`
  String get couldNotSaveCover {
    return Intl.message(
      'Could not save the cover. Try again.',
      name: 'couldNotSaveCover',
      desc: 'Could not save the cover. Try again.',
      args: [],
    );
  }

  /// `Colours of the cover`
  String get coloursOnIt {
    return Intl.message(
      'Colours of the cover',
      name: 'coloursOnIt',
      desc: 'Colours of the cover',
      args: [],
    );
  }

  /// `Colours {number}`
  String colourNumber(int number) {
    return Intl.message(
      'Colours $number',
      name: 'colourNumber',
      desc: 'Colours {number}',
      args: [number],
    );
  }

  /// `Picture {number}`
  String shapeNumber(int number) {
    return Intl.message(
      'Picture $number',
      name: 'shapeNumber',
      desc: 'Picture {number}',
      args: [number],
    );
  }

  /// `Favourite songs`
  String get favouriteSongs {
    return Intl.message(
      'Favourite songs',
      name: 'favouriteSongs',
      desc: 'Favourite songs',
      args: [],
    );
  }

  /// `Most played in the last 30 days`
  String get mostPlayedLately {
    return Intl.message(
      'Most played in the last 30 days',
      name: 'mostPlayedLately',
      desc: 'Most played in the last 30 days',
      args: [],
    );
  }

  /// `Based on {name}`
  String basedOn(String name) {
    return Intl.message(
      'Based on $name',
      name: 'basedOn',
      desc: 'Based on {name}',
      args: [name],
    );
  }

  /// `This mix is no longer available`
  String get mixGone {
    return Intl.message(
      'This mix is no longer available',
      name: 'mixGone',
      desc: 'This mix is no longer available',
      args: [],
    );
  }

  /// `Make a new one from any song, album or artist.`
  String get mixGoneNote {
    return Intl.message(
      'Make a new one from any song, album or artist.',
      name: 'mixGoneNote',
      desc: 'Make a new one from any song, album or artist.',
      args: [],
    );
  }

  /// `Nothing played in the last 30 days`
  String get nothingPlayedLately {
    return Intl.message(
      'Nothing played in the last 30 days',
      name: 'nothingPlayedLately',
      desc: 'Nothing played in the last 30 days',
      args: [],
    );
  }

  /// `Play some music and it turns up here.`
  String get playSomeMusic {
    return Intl.message(
      'Play some music and it turns up here.',
      name: 'playSomeMusic',
      desc: 'Play some music and it turns up here.',
      args: [],
    );
  }

  /// `No favourite songs yet`
  String get noFavouriteSongs {
    return Intl.message(
      'No favourite songs yet',
      name: 'noFavouriteSongs',
      desc: 'No favourite songs yet',
      args: [],
    );
  }

  /// `Tap the heart on a song to keep it here.`
  String get noFavouriteSongsNote {
    return Intl.message(
      'Tap the heart on a song to keep it here.',
      name: 'noFavouriteSongsNote',
      desc: 'Tap the heart on a song to keep it here.',
      args: [],
    );
  }

  /// `Your favourite songs aren’t saved on this phone.`
  String get favouritesNotSaved {
    return Intl.message(
      'Your favourite songs aren’t saved on this phone.',
      name: 'favouritesNotSaved',
      desc: 'Your favourite songs aren’t saved on this phone.',
      args: [],
    );
  }

  /// `You’re offline, and this list isn’t saved on this phone.`
  String get listNeedsConnection {
    return Intl.message(
      'You’re offline, and this list isn’t saved on this phone.',
      name: 'listNeedsConnection',
      desc: 'You’re offline, and this list isn’t saved on this phone.',
      args: [],
    );
  }

  /// `Could not load the songs`
  String get couldNotLoadSongs {
    return Intl.message(
      'Could not load the songs',
      name: 'couldNotLoadSongs',
      desc: 'Could not load the songs',
      args: [],
    );
  }

  /// `Date added`
  String get sortDateAdded {
    return Intl.message(
      'Date added',
      name: 'sortDateAdded',
      desc: 'An order.',
      args: [],
    );
  }

  /// `When you marked it`
  String get dateFavourite {
    return Intl.message(
      'When you marked it',
      name: 'dateFavourite',
      desc: 'An order.',
      args: [],
    );
  }

  /// `{value} min`
  String minutesOf(String value) {
    return Intl.message(
      '$value min',
      name: 'minutesOf',
      desc: 'A length that need not be whole: 2.5 min.',
      args: [value],
    );
  }

  /// `{count, plural, =1{a day} other{{count} days}}`
  String agoDays(int count) {
    return Intl.plural(
      count,
      one: 'a day',
      other: '$count days',
      name: 'agoDays',
      desc: '{count, plural, =1{a day} other{{count} days}}',
      args: [count],
    );
  }

  /// `{count, plural, =1{a week} other{{count} weeks}}`
  String agoWeeks(int count) {
    return Intl.plural(
      count,
      one: 'a week',
      other: '$count weeks',
      name: 'agoWeeks',
      desc: '{count, plural, =1{a week} other{{count} weeks}}',
      args: [count],
    );
  }

  /// `{count, plural, =1{a month} other{{count} months}}`
  String agoMonths(int count) {
    return Intl.plural(
      count,
      one: 'a month',
      other: '$count months',
      name: 'agoMonths',
      desc: '{count, plural, =1{a month} other{{count} months}}',
      args: [count],
    );
  }

  /// `Changes`
  String get changesLabel {
    return Intl.message(
      'Changes',
      name: 'changesLabel',
      desc: 'Setting: how often a playlist of rules is filled again.',
      args: [],
    );
  }

  /// `today`
  String get today {
    return Intl.message(
      'today',
      name: 'today',
      desc: 'When something was last played or loved: "last played today".',
      args: [],
    );
  }

  /// `on {day}`
  String onWeekday(String day) {
    return Intl.message(
      'on $day',
      name: 'onWeekday',
      desc: '"loved on Sunday"',
      args: [day],
    );
  }

  /// `in {month}`
  String inMonth(String month) {
    return Intl.message(
      'in $month',
      name: 'inMonth',
      desc: '"loved in November"',
      args: [month],
    );
  }

  /// `in {year}`
  String inYear(String year) {
    return Intl.message(
      'in $year',
      name: 'inYear',
      desc: '"loved in 2023"',
      args: [year],
    );
  }

  /// `loved {when}`
  String lovedWhen(String when) {
    return Intl.message(
      'loved $when',
      name: 'lovedWhen',
      desc: '"loved on Sunday"',
      args: [when],
    );
  }

  /// `last played {when}`
  String lastPlayedWhen(String when) {
    return Intl.message(
      'last played $when',
      name: 'lastPlayedWhen',
      desc: '"last played in May"',
      args: [when],
    );
  }

  /// `playing now`
  String get playingNowRow {
    return Intl.message(
      'playing now',
      name: 'playingNowRow',
      desc: 'Under an album: it is on now.',
      args: [],
    );
  }

  /// `never played`
  String get neverPlayedRow {
    return Intl.message(
      'never played',
      name: 'neverPlayedRow',
      desc: 'Under an album.',
      args: [],
    );
  }

  /// `Nothing loved yet`
  String get noFavourites {
    return Intl.message(
      'Nothing loved yet',
      name: 'noFavourites',
      desc: 'Nothing loved yet',
      args: [],
    );
  }

  /// `Tap the heart on a song, an album or an artist and it lands here.`
  String get noFavouritesNote {
    return Intl.message(
      'Tap the heart on a song, an album or an artist and it lands here.',
      name: 'noFavouritesNote',
      desc: 'Tap the heart on a song, an album or an artist and it lands here.',
      args: [],
    );
  }

  /// `You’re offline. Your favourites are back once the server answers.`
  String get offlineFavourites {
    return Intl.message(
      'You’re offline. Your favourites are back once the server answers.',
      name: 'offlineFavourites',
      desc: 'You’re offline. Your favourites are back once the server answers.',
      args: [],
    );
  }

  /// `Could not load your favourites`
  String get couldNotLoadFavourites {
    return Intl.message(
      'Could not load your favourites',
      name: 'couldNotLoadFavourites',
      desc: 'Could not load your favourites',
      args: [],
    );
  }

  /// `Shuffle all`
  String get shuffleAll {
    return Intl.message(
      'Shuffle all',
      name: 'shuffleAll',
      desc: 'Shuffle all',
      args: [],
    );
  }

  /// `Make a mix`
  String get makeAMix {
    return Intl.message(
      'Make a mix',
      name: 'makeAMix',
      desc: 'Make a mix',
      args: [],
    );
  }

  /// `You play these most`
  String get youPlayTheseMost {
    return Intl.message(
      'You play these most',
      name: 'youPlayTheseMost',
      desc: 'You play these most',
      args: [],
    );
  }

  /// `Unplayed`
  String get unplayedAlbums {
    return Intl.message(
      'Unplayed',
      name: 'unplayedAlbums',
      desc: 'Section on a genre’s page.',
      args: [],
    );
  }

  /// `{count, plural, =1{1 album you own and haven’t heard.} other{{count} albums you own and haven’t heard.}}`
  String unplayedAlbumsNote(int count) {
    return Intl.plural(
      count,
      one: '1 album you own and haven’t heard.',
      other: '$count albums you own and haven’t heard.',
      name: 'unplayedAlbumsNote',
      desc:
          '{count, plural, =1{1 album you own and haven’t heard.} other{{count} albums you own and haven’t heard.}}',
      args: [count],
    );
  }

  /// `All albums`
  String get allAlbums {
    return Intl.message(
      'All albums',
      name: 'allAlbums',
      desc: 'All albums',
      args: [],
    );
  }

  /// `You’re offline. This genre needs a connection.`
  String get offlineGenre {
    return Intl.message(
      'You’re offline. This genre needs a connection.',
      name: 'offlineGenre',
      desc: 'You’re offline. This genre needs a connection.',
      args: [],
    );
  }

  /// `Nothing in {name} here`
  String genreEmpty(String name) {
    return Intl.message(
      'Nothing in $name here',
      name: 'genreEmpty',
      desc: 'Nothing in {name} here',
      args: [name],
    );
  }

  /// `No album in this library has this genre.`
  String get genreEmptyNote {
    return Intl.message(
      'No album in this library has this genre.',
      name: 'genreEmptyNote',
      desc: 'No album in this library has this genre.',
      args: [],
    );
  }

  /// `Nothing to play in “{name}”`
  String nothingToPlayIn(String name) {
    return Intl.message(
      'Nothing to play in “$name”',
      name: 'nothingToPlayIn',
      desc: 'Nothing to play in “{name}”',
      args: [name],
    );
  }

  /// `Could not update “{name}”`
  String couldNotUpdate(String name) {
    return Intl.message(
      'Could not update “$name”',
      name: 'couldNotUpdate',
      desc: 'Could not update “{name}”',
      args: [name],
    );
  }

  /// `{count, plural, =1{1 album in your library} other{{count} albums in your library}}`
  String albumsInLibrary(int count) {
    return Intl.plural(
      count,
      one: '1 album in your library',
      other: '$count albums in your library',
      name: 'albumsInLibrary',
      desc:
          '{count, plural, =1{1 album in your library} other{{count} albums in your library}}',
      args: [count],
    );
  }

  /// `Play the lot`
  String get playTheLot {
    return Intl.message(
      'Play the lot',
      name: 'playTheLot',
      desc: 'Play the lot',
      args: [],
    );
  }

  /// `Mix`
  String get mix {
    return Intl.message(
      'Mix',
      name: 'mix',
      desc: 'Button: a mix from this artist.',
      args: [],
    );
  }

  /// `Missing {number}`
  String missingCount(int number) {
    return Intl.message(
      'Missing $number',
      name: 'missingCount',
      desc: 'Opens the releases that are not in the library.',
      args: [number],
    );
  }

  /// `{count, plural, =1{1 release} other{All {count} releases}}`
  String allReleases(int count) {
    return Intl.plural(
      count,
      one: '1 release',
      other: 'All $count releases',
      name: 'allReleases',
      desc: '{count, plural, =1{1 release} other{All {count} releases}}',
      args: [count],
    );
  }

  /// `About`
  String get aboutArtist {
    return Intl.message(
      'About',
      name: 'aboutArtist',
      desc: 'Section on an artist’s page.',
      args: [],
    );
  }

  /// `First release here in {year}`
  String firstReleaseIn(String year) {
    return Intl.message(
      'First release here in $year',
      name: 'firstReleaseIn',
      desc: 'First release here in {year}',
      args: [year],
    );
  }

  /// `Read more`
  String get readMore {
    return Intl.message(
      'Read more',
      name: 'readMore',
      desc: 'Read more',
      args: [],
    );
  }

  /// `Read less`
  String get readLess {
    return Intl.message(
      'Read less',
      name: 'readLess',
      desc: 'Read less',
      args: [],
    );
  }

  /// `Similar, in your library`
  String get similarInLibrary {
    return Intl.message(
      'Similar, in your library',
      name: 'similarInLibrary',
      desc: 'Similar, in your library',
      args: [],
    );
  }

  /// `Similar, not in your library`
  String get similarElsewhere {
    return Intl.message(
      'Similar, not in your library',
      name: 'similarElsewhere',
      desc: 'Similar, not in your library',
      args: [],
    );
  }

  /// `Appears on`
  String get appearsOn {
    return Intl.message(
      'Appears on',
      name: 'appearsOn',
      desc: 'Appears on',
      args: [],
    );
  }

  /// `Popular tracks`
  String get popularTracks {
    return Intl.message(
      'Popular tracks',
      name: 'popularTracks',
      desc: 'Popular tracks',
      args: [],
    );
  }

  /// `Latest release`
  String get latestRelease {
    return Intl.message(
      'Latest release',
      name: 'latestRelease',
      desc: 'Latest release',
      args: [],
    );
  }

  /// `Shuffle everything`
  String get shuffleEverything {
    return Intl.message(
      'Shuffle everything',
      name: 'shuffleEverything',
      desc: 'Shuffle everything',
      args: [],
    );
  }

  /// `Mix from this artist`
  String get mixFromArtist {
    return Intl.message(
      'Mix from this artist',
      name: 'mixFromArtist',
      desc: 'Mix from this artist',
      args: [],
    );
  }

  /// `Play after this song`
  String get playAfterThisSong {
    return Intl.message(
      'Play after this song',
      name: 'playAfterThisSong',
      desc: 'Play after this song',
      args: [],
    );
  }

  /// `{count, plural, =1{Save the album} other{Save all {count} albums}}`
  String saveAllAlbums(int count) {
    return Intl.plural(
      count,
      one: 'Save the album',
      other: 'Save all $count albums',
      name: 'saveAllAlbums',
      desc:
          '{count, plural, =1{Save the album} other{Save all {count} albums}}',
      args: [count],
    );
  }

  /// `Keep on Home`
  String get keepOnHome {
    return Intl.message(
      'Keep on Home',
      name: 'keepOnHome',
      desc: 'Keep on Home',
      args: [],
    );
  }

  /// `Take off Home`
  String get takeOffHome {
    return Intl.message(
      'Take off Home',
      name: 'takeOffHome',
      desc: 'Take off Home',
      args: [],
    );
  }

  /// `Save {name}?`
  String saveArtistTitle(String name) {
    return Intl.message(
      'Save $name?',
      name: 'saveArtistTitle',
      desc: 'Save {name}?',
      args: [name],
    );
  }

  /// `{albums}, {size}, will be saved on this phone.`
  String saveArtistNote(String albums, String size) {
    return Intl.message(
      '$albums, $size, will be saved on this phone.',
      name: 'saveArtistNote',
      desc: '"5 albums, 1.4 GB, will be saved on this phone."',
      args: [albums, size],
    );
  }

  /// `{albums} will be saved on this phone.`
  String saveArtistNoteNoSize(String albums) {
    return Intl.message(
      '$albums will be saved on this phone.',
      name: 'saveArtistNoteNoSize',
      desc: '{albums} will be saved on this phone.',
      args: [albums],
    );
  }

  /// `Everything by {name} is already on this phone`
  String everythingSaved(String name) {
    return Intl.message(
      'Everything by $name is already on this phone',
      name: 'everythingSaved',
      desc: 'Everything by {name} is already on this phone',
      args: [name],
    );
  }

  /// `{count, plural, =1{Saving 1 album} other{Saving {count} albums}}`
  String savingAlbums(int count) {
    return Intl.plural(
      count,
      one: 'Saving 1 album',
      other: 'Saving $count albums',
      name: 'savingAlbums',
      desc: '{count, plural, =1{Saving 1 album} other{Saving {count} albums}}',
      args: [count],
    );
  }

  /// `Could not save {failed} of {total} albums`
  String couldNotSaveSome(String failed, String total) {
    return Intl.message(
      'Could not save $failed of $total albums',
      name: 'couldNotSaveSome',
      desc: 'Could not save {failed} of {total} albums',
      args: [failed, total],
    );
  }

  /// `Saving needs a connection to the server`
  String get savingNeedsServer {
    return Intl.message(
      'Saving needs a connection to the server',
      name: 'savingNeedsServer',
      desc: 'Saving needs a connection to the server',
      args: [],
    );
  }

  /// `Add to favourites`
  String get addToFavourites {
    return Intl.message(
      'Add to favourites',
      name: 'addToFavourites',
      desc: 'Add to favourites',
      args: [],
    );
  }

  /// `Remove from favourites`
  String get removeFromFavourites {
    return Intl.message(
      'Remove from favourites',
      name: 'removeFromFavourites',
      desc: 'Remove from favourites',
      args: [],
    );
  }

  /// `Discography`
  String get discography {
    return Intl.message(
      'Discography',
      name: 'discography',
      desc: 'Discography',
      args: [],
    );
  }

  /// `Missing {number}`
  String missingReleases(int number) {
    return Intl.message(
      'Missing $number',
      name: 'missingReleases',
      desc: 'Filter: releases that are not in the library.',
      args: [number],
    );
  }

  /// `No release matches`
  String get noReleasesMatch {
    return Intl.message(
      'No release matches',
      name: 'noReleasesMatch',
      desc: 'No release matches',
      args: [],
    );
  }

  /// `No popular tracks found`
  String get noPopular {
    return Intl.message(
      'No popular tracks found',
      name: 'noPopular',
      desc: 'No popular tracks found',
      args: [],
    );
  }

  /// `No song matches`
  String get noSongsMatch {
    return Intl.message(
      'No song matches',
      name: 'noSongsMatch',
      desc: 'No song matches',
      args: [],
    );
  }

  /// `Search releases`
  String get searchReleases {
    return Intl.message(
      'Search releases',
      name: 'searchReleases',
      desc: 'Search releases',
      args: [],
    );
  }

  /// `Search songs`
  String get searchSongs {
    return Intl.message(
      'Search songs',
      name: 'searchSongs',
      desc: 'Search songs',
      args: [],
    );
  }

  /// `Newest first`
  String get newestReleases {
    return Intl.message(
      'Newest first',
      name: 'newestReleases',
      desc: 'Newest first',
      args: [],
    );
  }

  /// `Oldest first`
  String get oldestReleases {
    return Intl.message(
      'Oldest first',
      name: 'oldestReleases',
      desc: 'Oldest first',
      args: [],
    );
  }

  /// `Title`
  String get byTitle {
    return Intl.message('Title', name: 'byTitle', desc: 'Title', args: []);
  }

  /// `Album`
  String get byAlbum {
    return Intl.message('Album', name: 'byAlbum', desc: 'Album', args: []);
  }

  /// `Most popular`
  String get mostPopular {
    return Intl.message(
      'Most popular',
      name: 'mostPopular',
      desc: 'Most popular',
      args: [],
    );
  }

  /// `Order of the releases`
  String get orderReleases {
    return Intl.message(
      'Order of the releases',
      name: 'orderReleases',
      desc: 'Order of the releases',
      args: [],
    );
  }

  /// `Order of the songs`
  String get orderPopular {
    return Intl.message(
      'Order of the songs',
      name: 'orderPopular',
      desc: 'Order of the songs',
      args: [],
    );
  }

  /// `most played on Deezer`
  String get mostPlayedOnDeezer {
    return Intl.message(
      'most played on Deezer',
      name: 'mostPlayedOnDeezer',
      desc: 'most played on Deezer',
      args: [],
    );
  }

  /// `by plays on your server`
  String get byPlaysOnServer {
    return Intl.message(
      'by plays on your server',
      name: 'byPlaysOnServer',
      desc: 'by plays on your server',
      args: [],
    );
  }

  /// `{number} in your library`
  String inYourLibraryCount(int number) {
    return Intl.message(
      '$number in your library',
      name: 'inYourLibraryCount',
      desc: '"8 songs, 4 in your library"',
      args: [number],
    );
  }

  /// `All {number}`
  String filterAll(int number) {
    return Intl.message(
      'All $number',
      name: 'filterAll',
      desc: 'Filter: every release.',
      args: [number],
    );
  }

  /// `Disc {number}`
  String discNumber(int number) {
    return Intl.message(
      'Disc $number',
      name: 'discNumber',
      desc: 'Heading above the songs of a disc.',
      args: [number],
    );
  }

  /// `Other`
  String get discOther {
    return Intl.message(
      'Other',
      name: 'discOther',
      desc: 'Heading above songs without a disc number.',
      args: [],
    );
  }

  /// `Play this disc`
  String get playDisc {
    return Intl.message(
      'Play this disc',
      name: 'playDisc',
      desc: 'Play this disc',
      args: [],
    );
  }

  /// `Also in your library`
  String get alsoInLibrary {
    return Intl.message(
      'Also in your library',
      name: 'alsoInLibrary',
      desc: 'Also in your library',
      args: [],
    );
  }

  /// `More from {name}`
  String moreFrom(String name) {
    return Intl.message(
      'More from $name',
      name: 'moreFrom',
      desc: 'More from {name}',
      args: [name],
    );
  }

  /// `You may also like`
  String get youMayLike {
    return Intl.message(
      'You may also like',
      name: 'youMayLike',
      desc: 'You may also like',
      args: [],
    );
  }

  /// `No songs in this album`
  String get noSongsInAlbum {
    return Intl.message(
      'No songs in this album',
      name: 'noSongsInAlbum',
      desc: 'No songs in this album',
      args: [],
    );
  }

  /// `You’re offline and this album isn’t on this phone.`
  String get albumNotSaved {
    return Intl.message(
      'You’re offline and this album isn’t on this phone.',
      name: 'albumNotSaved',
      desc: 'You’re offline and this album isn’t on this phone.',
      args: [],
    );
  }

  /// `Could not load this album.`
  String get couldNotLoadAlbum {
    return Intl.message(
      'Could not load this album.',
      name: 'couldNotLoadAlbum',
      desc: 'Could not load this album.',
      args: [],
    );
  }

  /// `Add to queue`
  String get addToQueue {
    return Intl.message(
      'Add to queue',
      name: 'addToQueue',
      desc: 'Add to queue',
      args: [],
    );
  }

  /// `Added “{name}” to the queue`
  String addedToQueue(String name) {
    return Intl.message(
      'Added “$name” to the queue',
      name: 'addedToQueue',
      desc: 'Added “{name}” to the queue',
      args: [name],
    );
  }

  /// `Nothing added`
  String get nothingAdded {
    return Intl.message(
      'Nothing added',
      name: 'nothingAdded',
      desc: 'Nothing added',
      args: [],
    );
  }

  /// `Not available offline`
  String get notOffline {
    return Intl.message(
      'Not available offline',
      name: 'notOffline',
      desc: 'Not available offline',
      args: [],
    );
  }

  /// `Loudness`
  String get fieldLoudness {
    return Intl.message(
      'Loudness',
      name: 'fieldLoudness',
      desc: 'Loudness',
      args: [],
    );
  }

  /// `high`
  String get opHigh {
    return Intl.message('high', name: 'opHigh', desc: 'high', args: []);
  }

  /// `low`
  String get opLow {
    return Intl.message('low', name: 'opLow', desc: 'low', args: []);
  }

  /// `that are *loud*`
  String get ruleLoud {
    return Intl.message(
      'that are *loud*',
      name: 'ruleLoud',
      desc: 'that are *loud*',
      args: [],
    );
  }

  /// `that are *quiet*`
  String get ruleQuiet {
    return Intl.message(
      'that are *quiet*',
      name: 'ruleQuiet',
      desc: 'that are *quiet*',
      args: [],
    );
  }

  /// `{field}: {value}`
  String chipOf(String field, String value) {
    return Intl.message(
      '$field: $value',
      name: 'chipOf',
      desc: 'A rule as a chip: "Length: under 3:00"',
      args: [field, value],
    );
  }

  /// `over {value}`
  String chipOver(String value) {
    return Intl.message(
      'over $value',
      name: 'chipOver',
      desc: 'over {value}',
      args: [value],
    );
  }

  /// `under {value}`
  String chipUnder(String value) {
    return Intl.message(
      'under $value',
      name: 'chipUnder',
      desc: 'under {value}',
      args: [value],
    );
  }

  /// `in the last {value}`
  String chipInLast(String value) {
    return Intl.message(
      'in the last $value',
      name: 'chipInLast',
      desc: 'in the last {value}',
      args: [value],
    );
  }

  /// `not in the last {value}`
  String chipNotInLast(String value) {
    return Intl.message(
      'not in the last $value',
      name: 'chipNotInLast',
      desc: 'not in the last {value}',
      args: [value],
    );
  }

  /// `none`
  String get chipNone {
    return Intl.message('none', name: 'chipNone', desc: 'none', args: []);
  }

  /// `Looking for`
  String get lookingFor {
    return Intl.message(
      'Looking for',
      name: 'lookingFor',
      desc: 'Search page: heading over earlier searches.',
      args: [],
    );
  }

  /// `Recently opened`
  String get recentlyOpened {
    return Intl.message(
      'Recently opened',
      name: 'recentlyOpened',
      desc: 'Search page: heading over what was opened from results.',
      args: [],
    );
  }

  /// `Clear all`
  String get clearAll {
    return Intl.message(
      'Clear all',
      name: 'clearAll',
      desc: 'Clear all',
      args: [],
    );
  }

  /// `Forget {name}`
  String forgetNamed(String name) {
    return Intl.message(
      'Forget $name',
      name: 'forgetNamed',
      desc: 'Forget {name}',
      args: [name],
    );
  }

  /// `All`
  String get searchAll {
    return Intl.message(
      'All',
      name: 'searchAll',
      desc: 'Search: the tab with every kind of result.',
      args: [],
    );
  }

  /// `Filters`
  String get searchFilters {
    return Intl.message(
      'Filters',
      name: 'searchFilters',
      desc: 'Filters',
      args: [],
    );
  }

  /// `Filters, {count}`
  String searchFiltersOn(int count) {
    return Intl.message(
      'Filters, $count',
      name: 'searchFiltersOn',
      desc: 'Filters, {count}',
      args: [count],
    );
  }

  /// `In the lyrics`
  String get inTheLyrics {
    return Intl.message(
      'In the lyrics',
      name: 'inTheLyrics',
      desc: 'In the lyrics',
      args: [],
    );
  }

  /// `“{line}” at {time}`
  String lyricLineAt(String line, String time) {
    return Intl.message(
      '“$line” at $time',
      name: 'lyricLineAt',
      desc: 'A line of lyrics and when it is sung.',
      args: [line, time],
    );
  }

  /// `“{line}”`
  String lyricLine(String line) {
    return Intl.message(
      '“$line”',
      name: 'lyricLine',
      desc: '“{line}”',
      args: [line],
    );
  }

  /// `Searches the lyrics of the songs saved on this phone.`
  String get lyricsSearchHint {
    return Intl.message(
      'Searches the lyrics of the songs saved on this phone.',
      name: 'lyricsSearchHint',
      desc: 'Under the results of the Lyrics tab.',
      args: [],
    );
  }

  /// `No saved lyrics have these words`
  String get noLyricsFound {
    return Intl.message(
      'No saved lyrics have these words',
      name: 'noLyricsFound',
      desc: 'No saved lyrics have these words',
      args: [],
    );
  }

  /// `Not in your library`
  String get notInYourLibrary {
    return Intl.message(
      'Not in your library',
      name: 'notInYourLibrary',
      desc: 'Not in your library',
      args: [],
    );
  }

  /// `Outside your library`
  String get outsideLibrary {
    return Intl.message(
      'Outside your library',
      name: 'outsideLibrary',
      desc: 'Outside your library',
      args: [],
    );
  }

  /// `More`
  String get moreLabel {
    return Intl.message('More', name: 'moreLabel', desc: 'More', args: []);
  }

  /// `Look`
  String get lookLabel {
    return Intl.message(
      'Look',
      name: 'lookLabel',
      desc: 'Opens an artist or album that is not in the library.',
      args: [],
    );
  }

  /// `Artist`
  String get kindArtist {
    return Intl.message('Artist', name: 'kindArtist', desc: 'Artist', args: []);
  }

  /// `Album`
  String get kindAlbum {
    return Intl.message('Album', name: 'kindAlbum', desc: 'Album', args: []);
  }

  /// `Playlist`
  String get kindPlaylist {
    return Intl.message(
      'Playlist',
      name: 'kindPlaylist',
      desc: 'Playlist',
      args: [],
    );
  }

  /// `Song`
  String get kindSong {
    return Intl.message('Song', name: 'kindSong', desc: 'Song', args: []);
  }

  /// `{count, plural, =1{1 song} other{All {count} songs}}`
  String allSongsCount(int count) {
    return Intl.plural(
      count,
      one: '1 song',
      other: 'All $count songs',
      name: 'allSongsCount',
      desc: 'Opens every song found.',
      args: [count],
    );
  }

  /// `{count, plural, =1{Nothing in 1 song matches “{query}”.} other{Nothing in {songs} songs matches “{query}”.}}`
  String nothingInSongs(int count, String query, String songs) {
    return Intl.plural(
      count,
      one: 'Nothing in 1 song matches “$query”.',
      other: 'Nothing in $songs songs matches “$query”.',
      name: 'nothingInSongs',
      desc: '{songs} is the number with commas.',
      args: [count, query, songs],
    );
  }

  /// `Nothing matches “{query}”.`
  String nothingMatches(String query) {
    return Intl.message(
      'Nothing matches “$query”.',
      name: 'nothingMatches',
      desc: 'Nothing matches “{query}”.',
      args: [query],
    );
  }

  /// `Did you mean *{name}*?`
  String didYouMean(String name) {
    return Intl.message(
      'Did you mean *$name*?',
      name: 'didYouMean',
      desc: 'Bold is between asterisks.',
      args: [name],
    );
  }

  /// `From {name}’s catalogue. Your search text was sent there. You can turn this off in Settings.`
  String fromCatalogue(String name) {
    return Intl.message(
      'From $name’s catalogue. Your search text was sent there. You can turn this off in Settings.',
      name: 'fromCatalogue',
      desc:
          'From {name}’s catalogue. Your search text was sent there. You can turn this off in Settings.',
      args: [name],
    );
  }

  /// `Rondo read this as`
  String get readThisAs {
    return Intl.message(
      'Rondo read this as',
      name: 'readThisAs',
      desc: 'Rondo read this as',
      args: [],
    );
  }

  /// `{count, plural, =1{Play 1 song} other{Play {count} songs}}`
  String playSongsCount(int count) {
    return Intl.plural(
      count,
      one: 'Play 1 song',
      other: 'Play $count songs',
      name: 'playSongsCount',
      desc: 'Main button.',
      args: [count],
    );
  }

  /// `Keep as playlist`
  String get keepAsPlaylist {
    return Intl.message(
      'Keep as playlist',
      name: 'keepAsPlaylist',
      desc: 'Keep as playlist',
      args: [],
    );
  }

  /// `Worked out on the phone from your file tags.`
  String get workedOutHere {
    return Intl.message(
      'Worked out on the phone from your file tags.',
      name: 'workedOutHere',
      desc: 'Worked out on the phone from your file tags.',
      args: [],
    );
  }

  /// `Search for “{query}” instead`
  String searchWordsInstead(String query) {
    return Intl.message(
      'Search for “$query” instead',
      name: 'searchWordsInstead',
      desc: 'Search for “{query}” instead',
      args: [query],
    );
  }

  /// `No songs fit`
  String get noSongsFit {
    return Intl.message(
      'No songs fit',
      name: 'noSongsFit',
      desc: 'No songs fit',
      args: [],
    );
  }

  /// `Take something off to see more.`
  String get takeOffToSeeMore {
    return Intl.message(
      'Take something off to see more.',
      name: 'takeOffToSeeMore',
      desc: 'Take something off to see more.',
      args: [],
    );
  }

  /// `You’re offline, so search needs a connection.`
  String get searchNeedsConnection {
    return Intl.message(
      'You’re offline, so search needs a connection.',
      name: 'searchNeedsConnection',
      desc: 'You’re offline, so search needs a connection.',
      args: [],
    );
  }

  /// `Search didn’t work`
  String get searchFailed {
    return Intl.message(
      'Search didn’t work',
      name: 'searchFailed',
      desc: 'Search didn’t work',
      args: [],
    );
  }

  /// `Check the connection and try again.`
  String get checkConnection {
    return Intl.message(
      'Check the connection and try again.',
      name: 'checkConnection',
      desc: 'Check the connection and try again.',
      args: [],
    );
  }

  /// `Sounds like “{query}”`
  String soundsLike(String query) {
    return Intl.message(
      'Sounds like “$query”',
      name: 'soundsLike',
      desc: 'Sounds like “{query}”',
      args: [query],
    );
  }

  /// `Search everything`
  String get searchEverything {
    return Intl.message(
      'Search everything',
      name: 'searchEverything',
      desc: 'Search everything',
      args: [],
    );
  }

  /// `Songs, albums, artists, playlists and saved lyrics.`
  String get searchEverythingBody {
    return Intl.message(
      'Songs, albums, artists, playlists and saved lyrics.',
      name: 'searchEverythingBody',
      desc: 'Songs, albums, artists, playlists and saved lyrics.',
      args: [],
    );
  }

  /// `Get {name}`
  String getNamed(String name) {
    return Intl.message(
      'Get $name',
      name: 'getNamed',
      desc: 'Sheet that asks Lidarr for an album or artist.',
      args: [name],
    );
  }

  /// `Get`
  String get getLabel {
    return Intl.message(
      'Get',
      name: 'getLabel',
      desc: 'Small button beside an album that is not in the library.',
      args: [],
    );
  }

  /// `Get everything`
  String get getEverything {
    return Intl.message(
      'Get everything',
      name: 'getEverything',
      desc: 'Asks Lidarr for all albums of an artist.',
      args: [],
    );
  }

  /// `Get this album`
  String get getThisAlbum {
    return Intl.message(
      'Get this album',
      name: 'getThisAlbum',
      desc: 'Get this album',
      args: [],
    );
  }

  /// `Watch`
  String get watchArtist {
    return Intl.message(
      'Watch',
      name: 'watchArtist',
      desc: 'Has Lidarr get what an artist releases from now on.',
      args: [],
    );
  }

  /// `Watching`
  String get watchingArtist {
    return Intl.message(
      'Watching',
      name: 'watchingArtist',
      desc: 'Watching',
      args: [],
    );
  }

  /// `Get their new albums`
  String get watchTheirNew {
    return Intl.message(
      'Get their new albums',
      name: 'watchTheirNew',
      desc: 'Menu row; Lidarr does it.',
      args: [],
    );
  }

  /// `Lidarr watches for them`
  String get lidarrWatches {
    return Intl.message(
      'Lidarr watches for them',
      name: 'lidarrWatches',
      desc: 'Lidarr watches for them',
      args: [],
    );
  }

  /// `Remember it`
  String get rememberIt {
    return Intl.message(
      'Remember it',
      name: 'rememberIt',
      desc: 'Puts an album on the list of remembered albums.',
      args: [],
    );
  }

  /// `Remembered`
  String get rememberedIt {
    return Intl.message(
      'Remembered',
      name: 'rememberedIt',
      desc: 'Remembered',
      args: [],
    );
  }

  /// `Forget it`
  String get forgetIt {
    return Intl.message(
      'Forget it',
      name: 'forgetIt',
      desc: 'Forget it',
      args: [],
    );
  }

  /// `On the way`
  String get onTheWay {
    return Intl.message(
      'On the way',
      name: 'onTheWay',
      desc: 'On the way',
      args: [],
    );
  }

  /// `What you asked for, and where it is.`
  String get onTheWayNote {
    return Intl.message(
      'What you asked for, and where it is.',
      name: 'onTheWayNote',
      desc: 'What you asked for, and where it is.',
      args: [],
    );
  }

  /// `On the way, {percent} percent`
  String onTheWayPercent(String percent) {
    return Intl.message(
      'On the way, $percent percent',
      name: 'onTheWayPercent',
      desc: 'Screen readers: the ring of an album being downloaded.',
      args: [percent],
    );
  }

  /// `Remembered for later`
  String get rememberedForLater {
    return Intl.message(
      'Remembered for later',
      name: 'rememberedForLater',
      desc: 'Remembered for later',
      args: [],
    );
  }

  /// `Nothing on the way`
  String get nothingOnTheWay {
    return Intl.message(
      'Nothing on the way',
      name: 'nothingOnTheWay',
      desc: 'Nothing on the way',
      args: [],
    );
  }

  /// `Albums you ask for or remember show up here.`
  String get nothingOnTheWayNote {
    return Intl.message(
      'Albums you ask for or remember show up here.',
      name: 'nothingOnTheWayNote',
      desc: 'Albums you ask for or remember show up here.',
      args: [],
    );
  }

  /// `Asked`
  String get stageAsked {
    return Intl.message('Asked', name: 'stageAsked', desc: 'Asked', args: []);
  }

  /// `Found`
  String get stageFound {
    return Intl.message('Found', name: 'stageFound', desc: 'Found', args: []);
  }

  /// `Downloading`
  String get stageDownloading {
    return Intl.message(
      'Downloading',
      name: 'stageDownloading',
      desc: 'Downloading',
      args: [],
    );
  }

  /// `In your library`
  String get stageArrived {
    return Intl.message(
      'In your library',
      name: 'stageArrived',
      desc: 'In your library',
      args: [],
    );
  }

  /// `{percent}%`
  String wayPercent(String percent) {
    return Intl.message(
      '$percent%',
      name: 'wayPercent',
      desc: '{percent}%',
      args: [percent],
    );
  }

  /// `about {minutes} min left`
  String wayMinutesLeft(int minutes) {
    return Intl.message(
      'about $minutes min left',
      name: 'wayMinutesLeft',
      desc: 'about {minutes} min left',
      args: [minutes],
    );
  }

  /// `about {hours} h left`
  String wayHoursLeft(int hours) {
    return Intl.message(
      'about $hours h left',
      name: 'wayHoursLeft',
      desc: 'Time until an album is downloaded.',
      args: [hours],
    );
  }

  /// `waiting to start`
  String get wayWaiting {
    return Intl.message(
      'waiting to start',
      name: 'wayWaiting',
      desc: 'waiting to start',
      args: [],
    );
  }

  /// `asked just now`
  String get wayAskedNow {
    return Intl.message(
      'asked just now',
      name: 'wayAskedNow',
      desc: 'asked just now',
      args: [],
    );
  }

  /// `Nothing found yet`
  String get wayNothingYet {
    return Intl.message(
      'Nothing found yet',
      name: 'wayNothingYet',
      desc: 'Nothing found yet',
      args: [],
    );
  }

  /// `Stopped. Have a look in Lidarr.`
  String get wayProblem {
    return Intl.message(
      'Stopped. Have a look in Lidarr.',
      name: 'wayProblem',
      desc: 'Stopped. Have a look in Lidarr.',
      args: [],
    );
  }

  /// `arrived {when}`
  String wayArrived(String when) {
    return Intl.message(
      'arrived $when',
      name: 'wayArrived',
      desc: '{when} is "today" or "on Sunday".',
      args: [when],
    );
  }

  /// `Looking up the albums of {name}`
  String wayListing(String name) {
    return Intl.message(
      'Looking up the albums of $name',
      name: 'wayListing',
      desc: 'While Lidarr lists what an artist released.',
      args: [name],
    );
  }

  /// `Take off this list`
  String get takeOffList {
    return Intl.message(
      'Take off this list',
      name: 'takeOffList',
      desc: 'Lidarr goes on getting the album.',
      args: [],
    );
  }

  /// `Your server hasn’t added {name} yet. Try again in a few minutes.`
  String notOnServerYet(String name) {
    return Intl.message(
      'Your server hasn’t added $name yet. Try again in a few minutes.',
      name: 'notOnServerYet',
      desc: 'Your server hasn’t added {name} yet. Try again in a few minutes.',
      args: [name],
    );
  }

  /// `Lidarr settings`
  String get lidarrSettings {
    return Intl.message(
      'Lidarr settings',
      name: 'lidarrSettings',
      desc: 'Lidarr settings',
      args: [],
    );
  }

  /// `Asking Lidarr about this album`
  String get askingAboutAlbum {
    return Intl.message(
      'Asking Lidarr about this album',
      name: 'askingAboutAlbum',
      desc: 'Asking Lidarr about this album',
      args: [],
    );
  }

  /// `Asking Lidarr about this artist`
  String get askingAboutArtist {
    return Intl.message(
      'Asking Lidarr about this artist',
      name: 'askingAboutArtist',
      desc: 'Asking Lidarr about this artist',
      args: [],
    );
  }

  /// `Lidarr found it.`
  String get lidarrFoundOne {
    return Intl.message(
      'Lidarr found it.',
      name: 'lidarrFoundOne',
      desc: 'Lidarr found it.',
      args: [],
    );
  }

  /// `{count, plural, =2{Lidarr found two versions. Pick the one you want.} other{Lidarr found {count} versions. Pick the one you want.}}`
  String lidarrFoundVersions(int count) {
    return Intl.plural(
      count,
      two: 'Lidarr found two versions. Pick the one you want.',
      other: 'Lidarr found $count versions. Pick the one you want.',
      name: 'lidarrFoundVersions',
      desc:
          '{count, plural, =2{Lidarr found two versions. Pick the one you want.} other{Lidarr found {count} versions. Pick the one you want.}}',
      args: [count],
    );
  }

  /// `Lidarr isn’t sure. Pick the one you mean.`
  String get lidarrFoundOthers {
    return Intl.message(
      'Lidarr isn’t sure. Pick the one you mean.',
      name: 'lidarrFoundOthers',
      desc: 'Lidarr isn’t sure. Pick the one you mean.',
      args: [],
    );
  }

  /// `Lidarr has it already.`
  String get lidarrHasIt {
    return Intl.message(
      'Lidarr has it already.',
      name: 'lidarrHasIt',
      desc: 'Lidarr has it already.',
      args: [],
    );
  }

  /// `Lidarr is getting it already.`
  String get lidarrGetsIt {
    return Intl.message(
      'Lidarr is getting it already.',
      name: 'lidarrGetsIt',
      desc: 'Lidarr is getting it already.',
      args: [],
    );
  }

  /// `Get their new albums too`
  String get getTheirNew {
    return Intl.message(
      'Get their new albums too',
      name: 'getTheirNew',
      desc: 'Get their new albums too',
      args: [],
    );
  }

  /// `Lidarr will watch {name} from now on`
  String getTheirNewNote(String name) {
    return Intl.message(
      'Lidarr will watch $name from now on',
      name: 'getTheirNewNote',
      desc: 'Lidarr will watch {name} from now on',
      args: [name],
    );
  }

  /// `Lidarr gets every album it knows by {name}.`
  String getAllNote(String name) {
    return Intl.message(
      'Lidarr gets every album it knows by $name.',
      name: 'getAllNote',
      desc: 'Lidarr gets every album it knows by {name}.',
      args: [name],
    );
  }

  /// `Lidarr gets what {name} releases from now on. Older albums stay as they are.`
  String watchNote(String name) {
    return Intl.message(
      'Lidarr gets what $name releases from now on. Older albums stay as they are.',
      name: 'watchNote',
      desc:
          'Lidarr gets what {name} releases from now on. Older albums stay as they are.',
      args: [name],
    );
  }

  /// `Quality`
  String get quality {
    return Intl.message('Quality', name: 'quality', desc: 'Quality', args: []);
  }

  /// `Goes to {folder} on your server`
  String goesTo(String folder) {
    return Intl.message(
      'Goes to $folder on your server',
      name: 'goesTo',
      desc: 'The folder Lidarr puts music in.',
      args: [folder],
    );
  }

  /// `Folder`
  String get folder {
    return Intl.message('Folder', name: 'folder', desc: 'Folder', args: []);
  }

  /// `Send to Lidarr`
  String get sendToLidarr {
    return Intl.message(
      'Send to Lidarr',
      name: 'sendToLidarr',
      desc: 'Send to Lidarr',
      args: [],
    );
  }

  /// `{name} is sent to Lidarr`
  String sentToLidarr(String name) {
    return Intl.message(
      '$name is sent to Lidarr',
      name: 'sentToLidarr',
      desc: '{name} is sent to Lidarr',
      args: [name],
    );
  }

  /// `Lidarr doesn’t know this album`
  String get lidarrUnknownAlbum {
    return Intl.message(
      'Lidarr doesn’t know this album',
      name: 'lidarrUnknownAlbum',
      desc: 'Lidarr doesn’t know this album',
      args: [],
    );
  }

  /// `It may be listed under another name on MusicBrainz. You can still keep it on your list.`
  String get lidarrUnknownAlbumNote {
    return Intl.message(
      'It may be listed under another name on MusicBrainz. You can still keep it on your list.',
      name: 'lidarrUnknownAlbumNote',
      desc:
          'It may be listed under another name on MusicBrainz. You can still keep it on your list.',
      args: [],
    );
  }

  /// `Lidarr doesn’t know this artist`
  String get lidarrUnknownArtist {
    return Intl.message(
      'Lidarr doesn’t know this artist',
      name: 'lidarrUnknownArtist',
      desc: 'Lidarr doesn’t know this artist',
      args: [],
    );
  }

  /// `They may be listed under another name on MusicBrainz.`
  String get lidarrUnknownArtistNote {
    return Intl.message(
      'They may be listed under another name on MusicBrainz.',
      name: 'lidarrUnknownArtistNote',
      desc: 'They may be listed under another name on MusicBrainz.',
      args: [],
    );
  }

  /// `Open MusicBrainz`
  String get openMusicBrainz {
    return Intl.message(
      'Open MusicBrainz',
      name: 'openMusicBrainz',
      desc: 'Open MusicBrainz',
      args: [],
    );
  }

  /// `Lidarr isn’t connected`
  String get lidarrNotConnected {
    return Intl.message(
      'Lidarr isn’t connected',
      name: 'lidarrNotConnected',
      desc: 'Lidarr isn’t connected',
      args: [],
    );
  }

  /// `Lidarr is a separate program that finds albums and puts them on your server. You need your own.`
  String get lidarrNotConnectedNote {
    return Intl.message(
      'Lidarr is a separate program that finds albums and puts them on your server. You need your own.',
      name: 'lidarrNotConnectedNote',
      desc:
          'Lidarr is a separate program that finds albums and puts them on your server. You need your own.',
      args: [],
    );
  }

  /// `Connect Lidarr`
  String get connectLidarr {
    return Intl.message(
      'Connect Lidarr',
      name: 'connectLidarr',
      desc: 'Connect Lidarr',
      args: [],
    );
  }

  /// `Lidarr has no folder for music yet. Choose one in Lidarr first.`
  String get lidarrNoFolder {
    return Intl.message(
      'Lidarr has no folder for music yet. Choose one in Lidarr first.',
      name: 'lidarrNoFolder',
      desc: 'Lidarr has no folder for music yet. Choose one in Lidarr first.',
      args: [],
    );
  }

  /// `That didn’t work`
  String get didntWork {
    return Intl.message(
      'That didn’t work',
      name: 'didntWork',
      desc: 'That didn’t work',
      args: [],
    );
  }

  /// `Not in your library yet`
  String get notInLibraryYet {
    return Intl.message(
      'Not in your library yet',
      name: 'notInLibraryYet',
      desc: 'Album page; the album is not in the library.',
      args: [],
    );
  }

  /// `In your library`
  String get inYourLibrary {
    return Intl.message(
      'In your library',
      name: 'inYourLibrary',
      desc: 'In your library',
      args: [],
    );
  }

  /// `{count, plural, =1{1 album on {source}.} other{{count} albums on {source}.}}`
  String albumsOnSource(int count, String source) {
    return Intl.plural(
      count,
      one: '1 album on $source.',
      other: '$count albums on $source.',
      name: 'albumsOnSource',
      desc: 'After "Not in your library."',
      args: [count, source],
    );
  }

  /// `Not in your library.`
  String get notInYourLibraryDot {
    return Intl.message(
      'Not in your library.',
      name: 'notInYourLibraryDot',
      desc: 'Not in your library.',
      args: [],
    );
  }

  /// `{amount} fans`
  String fansCount(String amount) {
    return Intl.message(
      '$amount fans',
      name: 'fansCount',
      desc: '{amount} is like "214K".',
      args: [amount],
    );
  }

  /// `Open on {source}`
  String openOnSource(String source) {
    return Intl.message(
      'Open on $source',
      name: 'openOnSource',
      desc: 'Open on {source}',
      args: [source],
    );
  }

  /// `played through Octo`
  String get playedThroughOcto {
    return Intl.message(
      'played through Octo',
      name: 'playedThroughOcto',
      desc: 'Beside the heading Songs: how these play.',
      args: [],
    );
  }

  /// `30-second previews`
  String get previewsOnly {
    return Intl.message(
      '30-second previews',
      name: 'previewsOnly',
      desc: '30-second previews',
      args: [],
    );
  }

  /// `Preview {name}`
  String previewNamed(String name) {
    return Intl.message(
      'Preview $name',
      name: 'previewNamed',
      desc: 'Preview {name}',
      args: [name],
    );
  }

  /// `Stop the preview of {name}`
  String stopPreviewNamed(String name) {
    return Intl.message(
      'Stop the preview of $name',
      name: 'stopPreviewNamed',
      desc: 'Stop the preview of {name}',
      args: [name],
    );
  }

  /// `This album didn’t load`
  String get albumDidntLoad {
    return Intl.message(
      'This album didn’t load',
      name: 'albumDidntLoad',
      desc: 'This album didn’t load',
      args: [],
    );
  }

  /// `The albums didn’t load`
  String get albumsDidntLoad {
    return Intl.message(
      'The albums didn’t load',
      name: 'albumsDidntLoad',
      desc: 'The albums didn’t load',
      args: [],
    );
  }

  /// `Active since {year}`
  String activeSince(String year) {
    return Intl.message(
      'Active since $year',
      name: 'activeSince',
      desc: 'Active since {year}',
      args: [year],
    );
  }

  /// `{count, plural, =1{1 more album} other{{count} more albums}}`
  String moreAlbums(int count) {
    return Intl.plural(
      count,
      one: '1 more album',
      other: '$count more albums',
      name: 'moreAlbums',
      desc: 'Opens all albums of an artist.',
      args: [count],
    );
  }

  /// `Play popular tracks`
  String get playPopular {
    return Intl.message(
      'Play popular tracks',
      name: 'playPopular',
      desc: 'Play popular tracks',
      args: [],
    );
  }

  /// `Shuffle popular tracks`
  String get shufflePopular {
    return Intl.message(
      'Shuffle popular tracks',
      name: 'shufflePopular',
      desc: 'Shuffle popular tracks',
      args: [],
    );
  }

  /// `Stop watching`
  String get stopWatching {
    return Intl.message(
      'Stop watching',
      name: 'stopWatching',
      desc: 'Lidarr no longer gets what an artist releases.',
      args: [],
    );
  }

  /// `Lidarr is watching for new albums by {name} already.`
  String lidarrWatchesAlready(String name) {
    return Intl.message(
      'Lidarr is watching for new albums by $name already.',
      name: 'lidarrWatchesAlready',
      desc: 'Lidarr is watching for new albums by {name} already.',
      args: [name],
    );
  }

  /// `Your music, on your phone.`
  String get welcomeTitle {
    return Intl.message(
      'Your music, on your phone.',
      name: 'welcomeTitle',
      desc: 'Your music, on your phone.',
      args: [],
    );
  }

  /// `Rondo plays the library on your own server: Navidrome, or anything that speaks Subsonic.`
  String get welcomeText {
    return Intl.message(
      'Rondo plays the library on your own server: Navidrome, or anything that speaks Subsonic.',
      name: 'welcomeText',
      desc:
          'Rondo plays the library on your own server: Navidrome, or anything that speaks Subsonic.',
      args: [],
    );
  }

  /// `Connect my server`
  String get connectMyServer {
    return Intl.message(
      'Connect my server',
      name: 'connectMyServer',
      desc: 'Connect my server',
      args: [],
    );
  }

  /// `I don’t have a server yet`
  String get noServerYet {
    return Intl.message(
      'I don’t have a server yet',
      name: 'noServerYet',
      desc: 'I don’t have a server yet',
      args: [],
    );
  }

  /// `Step {number} of {count}`
  String setupStep(int number, int count) {
    return Intl.message(
      'Step $number of $count',
      name: 'setupStep',
      desc: 'Read out for the progress marks of setup.',
      args: [number, count],
    );
  }

  /// `Where does your music live?`
  String get whereMusicLives {
    return Intl.message(
      'Where does your music live?',
      name: 'whereMusicLives',
      desc: 'Where does your music live?',
      args: [],
    );
  }

  /// `Rondo looks around your Wi-Fi first.`
  String get looksAroundWifi {
    return Intl.message(
      'Rondo looks around your Wi-Fi first.',
      name: 'looksAroundWifi',
      desc: 'Rondo looks around your Wi-Fi first.',
      args: [],
    );
  }

  /// `Still looking`
  String get stillLooking {
    return Intl.message(
      'Still looking',
      name: 'stillLooking',
      desc: 'Still looking',
      args: [],
    );
  }

  /// `Or type the address`
  String get orTypeAddress {
    return Intl.message(
      'Or type the address',
      name: 'orTypeAddress',
      desc: 'Or type the address',
      args: [],
    );
  }

  /// `Address`
  String get address {
    return Intl.message('Address', name: 'address', desc: 'Address', args: []);
  }

  /// `Continue`
  String get continueLabel {
    return Intl.message(
      'Continue',
      name: 'continueLabel',
      desc: 'Continue',
      args: [],
    );
  }

  /// `That address is incomplete. It should look like 192.168.1.10:4533 or music.example.com.`
  String get addressIncomplete {
    return Intl.message(
      'That address is incomplete. It should look like 192.168.1.10:4533 or music.example.com.',
      name: 'addressIncomplete',
      desc:
          'That address is incomplete. It should look like 192.168.1.10:4533 or music.example.com.',
      args: [],
    );
  }

  /// `Nothing answered at this address.`
  String get nothingAnsweredHere {
    return Intl.message(
      'Nothing answered at this address.',
      name: 'nothingAnsweredHere',
      desc: 'Nothing answered at this address.',
      args: [],
    );
  }

  /// `Still nothing?`
  String get stillNothing {
    return Intl.message(
      'Still nothing?',
      name: 'stillNothing',
      desc: 'Still nothing?',
      args: [],
    );
  }

  /// `Check the phone is on the same Wi-Fi as the server.`
  String get tipSameWifi {
    return Intl.message(
      'Check the phone is on the same Wi-Fi as the server.',
      name: 'tipSameWifi',
      desc: 'Check the phone is on the same Wi-Fi as the server.',
      args: [],
    );
  }

  /// `Open the address in a browser on this phone.`
  String get tipOpenInBrowser {
    return Intl.message(
      'Open the address in a browser on this phone.',
      name: 'tipOpenInBrowser',
      desc: 'Open the address in a browser on this phone.',
      args: [],
    );
  }

  /// `Try both http and https.`
  String get tipHttpAndHttps {
    return Intl.message(
      'Try both http and https.',
      name: 'tipHttpAndHttps',
      desc: 'Try both http and https.',
      args: [],
    );
  }

  /// `Go on anyway`
  String get goOnAnyway {
    return Intl.message(
      'Go on anyway',
      name: 'goOnAnyway',
      desc: 'Signs in although the server could not be recognised.',
      args: [],
    );
  }

  /// `Servers you’ve used`
  String get savedServers {
    return Intl.message(
      'Servers you’ve used',
      name: 'savedServers',
      desc: 'Servers you’ve used',
      args: [],
    );
  }

  /// `Who’s listening?`
  String get whosListening {
    return Intl.message(
      'Who’s listening?',
      name: 'whosListening',
      desc: 'Who’s listening?',
      args: [],
    );
  }

  /// `*{server}* at {host}`
  String atHost(String server, String host) {
    return Intl.message(
      '*$server* at $host',
      name: 'atHost',
      desc: 'The server name between the stars is drawn in the accent.',
      args: [server, host],
    );
  }

  /// `User name`
  String get userName {
    return Intl.message(
      'User name',
      name: 'userName',
      desc: 'User name',
      args: [],
    );
  }

  /// `Type your user name.`
  String get userNameNeeded {
    return Intl.message(
      'Type your user name.',
      name: 'userNameNeeded',
      desc: 'Type your user name.',
      args: [],
    );
  }

  /// `Show password`
  String get showPassword {
    return Intl.message(
      'Show password',
      name: 'showPassword',
      desc: 'Show password',
      args: [],
    );
  }

  /// `Hide password`
  String get hidePassword {
    return Intl.message(
      'Hide password',
      name: 'hidePassword',
      desc: 'Hide password',
      args: [],
    );
  }

  /// `Kept in Android’s secure storage and sent only to your server.`
  String get passwordKept {
    return Intl.message(
      'Kept in Android’s secure storage and sent only to your server.',
      name: 'passwordKept',
      desc: 'Kept in Android’s secure storage and sent only to your server.',
      args: [],
    );
  }

  /// `Your server didn’t accept that name and password.`
  String get passwordRefused {
    return Intl.message(
      'Your server didn’t accept that name and password.',
      name: 'passwordRefused',
      desc: 'Your server didn’t accept that name and password.',
      args: [],
    );
  }

  /// `Forgotten it? You can only reset it on the server itself.`
  String get passwordForgotten {
    return Intl.message(
      'Forgotten it? You can only reset it on the server itself.',
      name: 'passwordForgotten',
      desc: 'Forgotten it? You can only reset it on the server itself.',
      args: [],
    );
  }

  /// `Is this your server?`
  String get isThisYourServer {
    return Intl.message(
      'Is this your server?',
      name: 'isThisYourServer',
      desc: 'Is this your server?',
      args: [],
    );
  }

  /// `{host} signed its own certificate, so nobody else can vouch for it. That’s normal at home. It isn’t in a café.`
  String certificateSelfSigned(String host) {
    return Intl.message(
      '$host signed its own certificate, so nobody else can vouch for it. That’s normal at home. It isn’t in a café.',
      name: 'certificateSelfSigned',
      desc:
          '{host} signed its own certificate, so nobody else can vouch for it. That’s normal at home. It isn’t in a café.',
      args: [host],
    );
  }

  /// `{host} uses a certificate that this phone can’t check.`
  String certificateUnknown(String host) {
    return Intl.message(
      '$host uses a certificate that this phone can’t check.',
      name: 'certificateUnknown',
      desc: '{host} uses a certificate that this phone can’t check.',
      args: [host],
    );
  }

  /// `Name`
  String get certificateName {
    return Intl.message(
      'Name',
      name: 'certificateName',
      desc: 'Name',
      args: [],
    );
  }

  /// `Issued by`
  String get certificateIssuer {
    return Intl.message(
      'Issued by',
      name: 'certificateIssuer',
      desc: 'Issued by',
      args: [],
    );
  }

  /// `Valid until`
  String get certificateValidUntil {
    return Intl.message(
      'Valid until',
      name: 'certificateValidUntil',
      desc: 'Valid until',
      args: [],
    );
  }

  /// `Expired`
  String get certificateExpired {
    return Intl.message(
      'Expired',
      name: 'certificateExpired',
      desc: 'Expired',
      args: [],
    );
  }

  /// `Fingerprint`
  String get certificateFingerprint {
    return Intl.message(
      'Fingerprint',
      name: 'certificateFingerprint',
      desc: 'Fingerprint',
      args: [],
    );
  }

  /// `Rondo trusts {host} from then on, even if its certificate changes.`
  String certificateTrusted(String host) {
    return Intl.message(
      'Rondo trusts $host from then on, even if its certificate changes.',
      name: 'certificateTrusted',
      desc:
          'Rondo trusts {host} from then on, even if its certificate changes.',
      args: [host],
    );
  }

  /// `No, stop`
  String get noStop {
    return Intl.message('No, stop', name: 'noStop', desc: 'No, stop', args: []);
  }

  /// `Yes, it’s mine`
  String get yesItsMine {
    return Intl.message(
      'Yes, it’s mine',
      name: 'yesItsMine',
      desc: 'Yes, it’s mine',
      args: [],
    );
  }

  /// `Do you use Octo?`
  String get doYouUseOcto {
    return Intl.message(
      'Do you use Octo?',
      name: 'doYouUseOcto',
      desc: 'Do you use Octo?',
      args: [],
    );
  }

  /// `Octo runs next to your server and plays songs you don’t own yet. Skip this if you don’t use it.`
  String get octoExplained {
    return Intl.message(
      'Octo runs next to your server and plays songs you don’t own yet. Skip this if you don’t use it.',
      name: 'octoExplained',
      desc:
          'Octo runs next to your server and plays songs you don’t own yet. Skip this if you don’t use it.',
      args: [],
    );
  }

  /// `Octo address`
  String get octoAddress {
    return Intl.message(
      'Octo address',
      name: 'octoAddress',
      desc: 'Octo address',
      args: [],
    );
  }

  /// `Signs in with the same name and password as your music server.`
  String get octoSameLogin {
    return Intl.message(
      'Signs in with the same name and password as your music server.',
      name: 'octoSameLogin',
      desc: 'Signs in with the same name and password as your music server.',
      args: [],
    );
  }

  /// `Octo answered`
  String get octoAnswered {
    return Intl.message(
      'Octo answered',
      name: 'octoAnswered',
      desc: 'Octo answered',
      args: [],
    );
  }

  /// `Missing songs now play like any other`
  String get octoAnsweredText {
    return Intl.message(
      'Missing songs now play like any other',
      name: 'octoAnsweredText',
      desc: 'Missing songs now play like any other',
      args: [],
    );
  }

  /// `Test and connect`
  String get testAndConnect {
    return Intl.message(
      'Test and connect',
      name: 'testAndConnect',
      desc: 'Test and connect',
      args: [],
    );
  }

  /// `Skip for now`
  String get skipForNow {
    return Intl.message(
      'Skip for now',
      name: 'skipForNow',
      desc: 'Skip for now',
      args: [],
    );
  }

  /// `The address has to start with https.`
  String get octoTipHttps {
    return Intl.message(
      'The address has to start with https.',
      name: 'octoTipHttps',
      desc: 'The address has to start with https.',
      args: [],
    );
  }

  /// `Use Octo’s own address, not Navidrome’s.`
  String get octoTipOwnAddress {
    return Intl.message(
      'Use Octo’s own address, not Navidrome’s.',
      name: 'octoTipOwnAddress',
      desc: 'Use Octo’s own address, not Navidrome’s.',
      args: [],
    );
  }

  /// `You can add it later in Settings, Connections.`
  String get octoTipLater {
    return Intl.message(
      'You can add it later in Settings, Connections.',
      name: 'octoTipLater',
      desc: 'You can add it later in Settings, Connections.',
      args: [],
    );
  }

  /// `Server password`
  String get serverPassword {
    return Intl.message(
      'Server password',
      name: 'serverPassword',
      desc: 'Server password',
      args: [],
    );
  }

  /// `Octo didn’t accept your saved sign-in. Type your server password once more.`
  String get octoPasswordRefused {
    return Intl.message(
      'Octo didn’t accept your saved sign-in. Type your server password once more.',
      name: 'octoPasswordRefused',
      desc:
          'Octo didn’t accept your saved sign-in. Type your server password once more.',
      args: [],
    );
  }

  /// `What should Rondo show?`
  String get whatShouldRondoShow {
    return Intl.message(
      'What should Rondo show?',
      name: 'whatShouldRondoShow',
      desc: 'What should Rondo show?',
      args: [],
    );
  }

  /// `You can change this at any time from Home.`
  String get changeFromHome {
    return Intl.message(
      'You can change this at any time from Home.',
      name: 'changeFromHome',
      desc: 'You can change this at any time from Home.',
      args: [],
    );
  }

  /// `Open my library`
  String get openMyLibrary {
    return Intl.message(
      'Open my library',
      name: 'openMyLibrary',
      desc: 'Open my library',
      args: [],
    );
  }

  /// `You’ll need two things`
  String get youNeedTwoThings {
    return Intl.message(
      'You’ll need two things',
      name: 'youNeedTwoThings',
      desc: 'You’ll need two things',
      args: [],
    );
  }

  /// `A computer that stays on`
  String get needComputer {
    return Intl.message(
      'A computer that stays on',
      name: 'needComputer',
      desc: 'A computer that stays on',
      args: [],
    );
  }

  /// `An old laptop, a Raspberry Pi or a NAS. It holds your music files.`
  String get needComputerText {
    return Intl.message(
      'An old laptop, a Raspberry Pi or a NAS. It holds your music files.',
      name: 'needComputerText',
      desc:
          'An old laptop, a Raspberry Pi or a NAS. It holds your music files.',
      args: [],
    );
  }

  /// `A music server on it`
  String get needServer {
    return Intl.message(
      'A music server on it',
      name: 'needServer',
      desc: 'A music server on it',
      args: [],
    );
  }

  /// `Navidrome is free and what Rondo is tested with. Its website walks you through the setup.`
  String get needServerText {
    return Intl.message(
      'Navidrome is free and what Rondo is tested with. Its website walks you through the setup.',
      name: 'needServerText',
      desc:
          'Navidrome is free and what Rondo is tested with. Its website walks you through the setup.',
      args: [],
    );
  }

  /// `Open navidrome.org`
  String get openNavidrome {
    return Intl.message(
      'Open navidrome.org',
      name: 'openNavidrome',
      desc: 'Open navidrome.org',
      args: [],
    );
  }

  /// `Just want to look around?`
  String get justLookAround {
    return Intl.message(
      'Just want to look around?',
      name: 'justLookAround',
      desc: 'Just want to look around?',
      args: [],
    );
  }

  /// `Navidrome runs a public demo with free music. Rondo can connect to it for you.`
  String get demoText {
    return Intl.message(
      'Navidrome runs a public demo with free music. Rondo can connect to it for you.',
      name: 'demoText',
      desc:
          'Navidrome runs a public demo with free music. Rondo can connect to it for you.',
      args: [],
    );
  }

  /// `Try the demo`
  String get tryTheDemo {
    return Intl.message(
      'Try the demo',
      name: 'tryTheDemo',
      desc: 'Try the demo',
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
