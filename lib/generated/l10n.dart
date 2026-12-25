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

  /// `Browse`
  String get tabBrowse {
    return Intl.message(
      'Browse',
      name: 'tabBrowse',
      desc: 'Bottom tab: the library browser.',
      args: [],
    );
  }

  /// `Downloads`
  String get tabDownloads {
    return Intl.message(
      'Downloads',
      name: 'tabDownloads',
      desc: 'Bottom tab: downloaded music.',
      args: [],
    );
  }

  /// `Settings`
  String get tabSettings {
    return Intl.message(
      'Settings',
      name: 'tabSettings',
      desc: 'Bottom tab: settings.',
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

  /// `No lyrics for this track`
  String get noLyrics {
    return Intl.message(
      'No lyrics for this track',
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

  /// `Drag to reorder {name}`
  String dragToReorder(String name) {
    return Intl.message(
      'Drag to reorder $name',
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

  /// `Couldn't load lyrics`
  String get couldNotLoadLyrics {
    return Intl.message(
      'Couldn\'t load lyrics',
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

  /// `Favourites`
  String get favourites {
    return Intl.message(
      'Favourites',
      name: 'favourites',
      desc: 'Sidebar entry and page title.',
      args: [],
    );
  }

  /// `Stats`
  String get stats {
    return Intl.message(
      'Stats',
      name: 'stats',
      desc: 'Sidebar entry and page title of the listening statistics.',
      args: [],
    );
  }

  /// `Albums`
  String get albums {
    return Intl.message(
      'Albums',
      name: 'albums',
      desc: 'Sidebar entry and page title.',
      args: [],
    );
  }

  /// `Artists`
  String get artists {
    return Intl.message(
      'Artists',
      name: 'artists',
      desc: 'Sidebar entry and page title.',
      args: [],
    );
  }

  /// `Genres`
  String get genres {
    return Intl.message(
      'Genres',
      name: 'genres',
      desc: 'Sidebar entry and page title.',
      args: [],
    );
  }

  /// `Playlists`
  String get playlists {
    return Intl.message(
      'Playlists',
      name: 'playlists',
      desc: 'Sidebar entry and page title.',
      args: [],
    );
  }

  /// `Songs`
  String get songs {
    return Intl.message(
      'Songs',
      name: 'songs',
      desc: 'Sidebar entry and page title.',
      args: [],
    );
  }

  /// `Offline mode`
  String get offlineMode {
    return Intl.message(
      'Offline mode',
      name: 'offlineMode',
      desc: 'Sidebar switch that hides everything that is not downloaded.',
      args: [],
    );
  }

  /// `Songs, albums, artists, words in lyrics`
  String get searchPlaceholder {
    return Intl.message(
      'Songs, albums, artists, words in lyrics',
      name: 'searchPlaceholder',
      desc: 'Hint in the desktop search field.',
      args: [],
    );
  }

  /// `Search only in`
  String get searchOnlyIn {
    return Intl.message(
      'Search only in',
      name: 'searchOnlyIn',
      desc: '',
      args: [],
    );
  }

  /// `Recent searches`
  String get recentSearches {
    return Intl.message(
      'Recent searches',
      name: 'recentSearches',
      desc: '',
      args: [],
    );
  }

  /// `Recently opened`
  String get recentlyOpened {
    return Intl.message(
      'Recently opened',
      name: 'recentlyOpened',
      desc: '',
      args: [],
    );
  }

  /// `Clear all`
  String get clearAll {
    return Intl.message('Clear all', name: 'clearAll', desc: '', args: []);
  }

  /// `move`
  String get searchMove {
    return Intl.message('move', name: 'searchMove', desc: '', args: []);
  }

  /// `open`
  String get searchOpen {
    return Intl.message('open', name: 'searchOpen', desc: '', args: []);
  }

  /// `Search everything`
  String get searchHistoryTitle {
    return Intl.message(
      'Search everything',
      name: 'searchHistoryTitle',
      desc: '',
      args: [],
    );
  }

  /// `Playlists, albums, artists and songs.`
  String get searchHistoryMessage {
    return Intl.message(
      'Playlists, albums, artists and songs.',
      name: 'searchHistoryMessage',
      desc: '',
      args: [],
    );
  }

  /// `Edit the search`
  String get edit {
    return Intl.message('Edit the search', name: 'edit', desc: '', args: []);
  }

  /// `Remove`
  String get remove {
    return Intl.message('Remove', name: 'remove', desc: '', args: []);
  }

  /// `Clear search`
  String get clearSearch {
    return Intl.message(
      'Clear search',
      name: 'clearSearch',
      desc: '',
      args: [],
    );
  }

  /// `Song`
  String get song {
    return Intl.message('Song', name: 'song', desc: '', args: []);
  }

  /// `Lossless`
  String get lossless {
    return Intl.message('Lossless', name: 'lossless', desc: '', args: []);
  }

  /// `Type`
  String get typeLabel {
    return Intl.message('Type', name: 'typeLabel', desc: '', args: []);
  }

  /// `Show only`
  String get showOnly {
    return Intl.message('Show only', name: 'showOnly', desc: '', args: []);
  }

  /// `Released`
  String get released {
    return Intl.message('Released', name: 'released', desc: '', args: []);
  }

  /// `Reset filters`
  String get resetFilters {
    return Intl.message(
      'Reset filters',
      name: 'resetFilters',
      desc: '',
      args: [],
    );
  }

  /// `All`
  String get allLabel {
    return Intl.message('All', name: 'allLabel', desc: '', args: []);
  }

  /// `Any`
  String get anyLabel {
    return Intl.message('Any', name: 'anyLabel', desc: '', args: []);
  }

  /// `Older`
  String get older {
    return Intl.message('Older', name: 'older', desc: '', args: []);
  }

  /// `More`
  String get moreLabel {
    return Intl.message('More', name: 'moreLabel', desc: '', args: []);
  }

  /// `Results for “{query}”`
  String resultsFor(Object query) {
    return Intl.message(
      'Results for “$query”',
      name: 'resultsFor',
      desc: '',
      args: [query],
    );
  }

  /// `{count, plural, one{{count} result} other{{count} results}}`
  String searchResultsCount(int count) {
    return Intl.plural(
      count,
      one: '$count result',
      other: '$count results',
      name: 'searchResultsCount',
      desc: '',
      args: [count],
    );
  }

  /// `{query} Mix`
  String searchMixName(Object query) {
    return Intl.message(
      '$query Mix',
      name: 'searchMixName',
      desc: '',
      args: [query],
    );
  }

  /// `{count} songs from your search`
  String searchMixSubtitle(int count) {
    return Intl.message(
      '$count songs from your search',
      name: 'searchMixSubtitle',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{{count} more song matches “{query}” without filters.} other{{count} more songs match “{query}” without filters.}}`
  String searchHiddenSongs(int count, Object query) {
    return Intl.plural(
      count,
      one: '$count more song matches “$query” without filters.',
      other: '$count more songs match “$query” without filters.',
      name: 'searchHiddenSongs',
      desc: '',
      args: [count, query],
    );
  }

  /// `Show all`
  String get showAll {
    return Intl.message('Show all', name: 'showAll', desc: '', args: []);
  }

  /// `Artists you don't track`
  String get artistsYouDontTrack {
    return Intl.message(
      'Artists you don\'t track',
      name: 'artistsYouDontTrack',
      desc: '',
      args: [],
    );
  }

  /// `Albums you don't have`
  String get albumsYouDontHave {
    return Intl.message(
      'Albums you don\'t have',
      name: 'albumsYouDontHave',
      desc: '',
      args: [],
    );
  }

  /// `Not in your library`
  String get notInYourLibrary {
    return Intl.message(
      'Not in your library',
      name: 'notInYourLibrary',
      desc: '',
      args: [],
    );
  }

  /// `Nothing found`
  String get searchNothingFound {
    return Intl.message(
      'Nothing found',
      name: 'searchNothingFound',
      desc: '',
      args: [],
    );
  }

  /// `Nothing matches these filters`
  String get searchNothingMatchesFilters {
    return Intl.message(
      'Nothing matches these filters',
      name: 'searchNothingMatchesFilters',
      desc: '',
      args: [],
    );
  }

  /// `Search failed`
  String get searchFailed {
    return Intl.message(
      'Search failed',
      name: 'searchFailed',
      desc: '',
      args: [],
    );
  }

  /// `Try another spelling, or a shorter word.`
  String get searchTryAnother {
    return Intl.message(
      'Try another spelling, or a shorter word.',
      name: 'searchTryAnother',
      desc: '',
      args: [],
    );
  }

  /// `Turn a filter off to see more.`
  String get searchTurnFilterOff {
    return Intl.message(
      'Turn a filter off to see more.',
      name: 'searchTurnFilterOff',
      desc: '',
      args: [],
    );
  }

  /// `Check the connection and try again.`
  String get searchCheckConnection {
    return Intl.message(
      'Check the connection and try again.',
      name: 'searchCheckConnection',
      desc: '',
      args: [],
    );
  }

  /// `You’re offline, so only the music on this computer is searched.`
  String get offlineSearchHint {
    return Intl.message(
      'You’re offline, so only the music on this computer is searched.',
      name: 'offlineSearchHint',
      desc: '',
      args: [],
    );
  }

  /// `Nothing on this computer matches “{query}”`
  String nothingSavedMatches(Object query) {
    return Intl.message(
      'Nothing on this computer matches “$query”',
      name: 'nothingSavedMatches',
      desc: '',
      args: [query],
    );
  }

  /// `You're offline, so search needs a connection.`
  String get searchOffline {
    return Intl.message(
      'You\'re offline, so search needs a connection.',
      name: 'searchOffline',
      desc: '',
      args: [],
    );
  }

  /// `Add to Lidarr`
  String get addToLidarr {
    return Intl.message(
      'Add to Lidarr',
      name: 'addToLidarr',
      desc: '',
      args: [],
    );
  }

  /// `Looking up “{title}” in Lidarr…`
  String lidarrLookingUp(Object title) {
    return Intl.message(
      'Looking up “$title” in Lidarr…',
      name: 'lidarrLookingUp',
      desc: '',
      args: [title],
    );
  }

  /// `Lidarr could not find “{title}”.`
  String lidarrCouldNotFind(Object title) {
    return Intl.message(
      'Lidarr could not find “$title”.',
      name: 'lidarrCouldNotFind',
      desc: '',
      args: [title],
    );
  }

  /// `Lidarr will add:`
  String get lidarrWillAdd {
    return Intl.message(
      'Lidarr will add:',
      name: 'lidarrWillAdd',
      desc: '',
      args: [],
    );
  }

  /// `Lidarr found these, pick the right one:`
  String get lidarrPick {
    return Intl.message(
      'Lidarr found these, pick the right one:',
      name: 'lidarrPick',
      desc: '',
      args: [],
    );
  }

  /// `Monitor artist`
  String get lidarrMonitorArtist {
    return Intl.message(
      'Monitor artist',
      name: 'lidarrMonitorArtist',
      desc: '',
      args: [],
    );
  }

  /// `Lidarr will also monitor the artist for new releases`
  String get lidarrMonitorArtistHint {
    return Intl.message(
      'Lidarr will also monitor the artist for new releases',
      name: 'lidarrMonitorArtistHint',
      desc: '',
      args: [],
    );
  }

  /// `Added “{name}” to Lidarr`
  String lidarrAdded(Object name) {
    return Intl.message(
      'Added “$name” to Lidarr',
      name: 'lidarrAdded',
      desc: '',
      args: [name],
    );
  }

  /// `“{name}” is already in Lidarr`
  String lidarrAlreadyAdded(Object name) {
    return Intl.message(
      '“$name” is already in Lidarr',
      name: 'lidarrAlreadyAdded',
      desc: '',
      args: [name],
    );
  }

  /// `Lidarr monitors “{title}”`
  String lidarrMonitors(Object title) {
    return Intl.message(
      'Lidarr monitors “$title”',
      name: 'lidarrMonitors',
      desc: '',
      args: [title],
    );
  }

  /// `Lidarr adds “{title}” at {percent}%`
  String lidarrDownloading(Object title, Object percent) {
    return Intl.message(
      'Lidarr adds “$title” at $percent%',
      name: 'lidarrDownloading',
      desc: '',
      args: [title, percent],
    );
  }

  /// `Lidarr added “{title}”`
  String lidarrDownloaded(Object title) {
    return Intl.message(
      'Lidarr added “$title”',
      name: 'lidarrDownloaded',
      desc: '',
      args: [title],
    );
  }

  /// `Lidarr has “{title}” but does not monitor it`
  String lidarrUnmonitored(Object title) {
    return Intl.message(
      'Lidarr has “$title” but does not monitor it',
      name: 'lidarrUnmonitored',
      desc: '',
      args: [title],
    );
  }

  /// `Monitor`
  String get lidarrMonitor {
    return Intl.message('Monitor', name: 'lidarrMonitor', desc: '', args: []);
  }

  /// `Connect your Lidarr server in Settings › Integrations.`
  String get lidarrConnectFirst {
    return Intl.message(
      'Connect your Lidarr server in Settings › Integrations.',
      name: 'lidarrConnectFirst',
      desc: '',
      args: [],
    );
  }

  /// `Root folder: {folder}`
  String lidarrRootFolder(Object folder) {
    return Intl.message(
      'Root folder: $folder',
      name: 'lidarrRootFolder',
      desc: '',
      args: [folder],
    );
  }

  /// `Quality: {quality}`
  String lidarrQuality(Object quality) {
    return Intl.message(
      'Quality: $quality',
      name: 'lidarrQuality',
      desc: '',
      args: [quality],
    );
  }

  /// `Only this album will be monitored`
  String get lidarrOnlyThisAlbum {
    return Intl.message(
      'Only this album will be monitored',
      name: 'lidarrOnlyThisAlbum',
      desc: '',
      args: [],
    );
  }

  /// `All albums will be monitored`
  String get lidarrAllAlbums {
    return Intl.message(
      'All albums will be monitored',
      name: 'lidarrAllAlbums',
      desc: '',
      args: [],
    );
  }

  /// `Reading Lidarr settings…`
  String get lidarrReadingSettings {
    return Intl.message(
      'Reading Lidarr settings…',
      name: 'lidarrReadingSettings',
      desc: '',
      args: [],
    );
  }

  /// `Could not read the Lidarr root folders.`
  String get lidarrCouldNotReadFolders {
    return Intl.message(
      'Could not read the Lidarr root folders.',
      name: 'lidarrCouldNotReadFolders',
      desc: '',
      args: [],
    );
  }

  /// `Choose a root folder for Lidarr in Settings first.`
  String get lidarrChooseRootFolder {
    return Intl.message(
      'Choose a root folder for Lidarr in Settings first.',
      name: 'lidarrChooseRootFolder',
      desc: '',
      args: [],
    );
  }

  /// `Add`
  String get add {
    return Intl.message('Add', name: 'add', desc: '', args: []);
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `{fans} fans on {source}`
  String catalogueFans(Object fans, Object source) {
    return Intl.message(
      '$fans fans on $source',
      name: 'catalogueFans',
      desc: '',
      args: [fans, source],
    );
  }

  /// `Open on {source}`
  String openOn(Object source) {
    return Intl.message(
      'Open on $source',
      name: 'openOn',
      desc: '',
      args: [source],
    );
  }

  /// `30-second previews from {source}`
  String previewsFrom(Object source) {
    return Intl.message(
      '30-second previews from $source',
      name: 'previewsFrom',
      desc: '',
      args: [source],
    );
  }

  /// `Open album`
  String get openAlbum {
    return Intl.message('Open album', name: 'openAlbum', desc: '', args: []);
  }

  /// `EPs`
  String get eps {
    return Intl.message('EPs', name: 'eps', desc: '', args: []);
  }

  /// `Singles`
  String get singles {
    return Intl.message('Singles', name: 'singles', desc: '', args: []);
  }

  /// `Compilations`
  String get compilations {
    return Intl.message(
      'Compilations',
      name: 'compilations',
      desc: '',
      args: [],
    );
  }

  /// `Live`
  String get liveReleases {
    return Intl.message('Live', name: 'liveReleases', desc: '', args: []);
  }

  /// `Other releases`
  String get otherReleases {
    return Intl.message(
      'Other releases',
      name: 'otherReleases',
      desc: '',
      args: [],
    );
  }

  /// `Could not load this artist.`
  String get catalogueCouldNotLoad {
    return Intl.message(
      'Could not load this artist.',
      name: 'catalogueCouldNotLoad',
      desc: '',
      args: [],
    );
  }

  /// `Could not load this album.`
  String get catalogueCouldNotLoadAlbum {
    return Intl.message(
      'Could not load this album.',
      name: 'catalogueCouldNotLoadAlbum',
      desc: '',
      args: [],
    );
  }

  /// `Previews are off`
  String get catalogueNoPreview {
    return Intl.message(
      'Previews are off',
      name: 'catalogueNoPreview',
      desc: '',
      args: [],
    );
  }

  /// `Not in your library`
  String get catalogueNotInLibrary {
    return Intl.message(
      'Not in your library',
      name: 'catalogueNotInLibrary',
      desc: '',
      args: [],
    );
  }

  /// `Play preview`
  String get playPreview {
    return Intl.message(
      'Play preview',
      name: 'playPreview',
      desc: '',
      args: [],
    );
  }

  /// `Stop preview`
  String get stopPreview {
    return Intl.message(
      'Stop preview',
      name: 'stopPreview',
      desc: '',
      args: [],
    );
  }

  /// `Back`
  String get goBack {
    return Intl.message(
      'Back',
      name: 'goBack',
      desc: 'Desktop title bar button.',
      args: [],
    );
  }

  /// `Forward`
  String get goForward {
    return Intl.message(
      'Forward',
      name: 'goForward',
      desc: 'Desktop title bar button.',
      args: [],
    );
  }

  /// `Minimise`
  String get minimiseWindow {
    return Intl.message(
      'Minimise',
      name: 'minimiseWindow',
      desc: 'Desktop window button.',
      args: [],
    );
  }

  /// `Maximise`
  String get maximiseWindow {
    return Intl.message(
      'Maximise',
      name: 'maximiseWindow',
      desc: 'Desktop window button.',
      args: [],
    );
  }

  /// `Restore`
  String get restoreWindow {
    return Intl.message(
      'Restore',
      name: 'restoreWindow',
      desc: 'Desktop window button.',
      args: [],
    );
  }

  /// `Nothing playing`
  String get nothingPlaying {
    return Intl.message(
      'Nothing playing',
      name: 'nothingPlaying',
      desc: 'Player bar when the queue is empty.',
      args: [],
    );
  }

  /// `Volume`
  String get volume {
    return Intl.message(
      'Volume',
      name: 'volume',
      desc: 'Label of the volume slider.',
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

  /// `Position`
  String get playbackPosition {
    return Intl.message(
      'Position',
      name: 'playbackPosition',
      desc: 'Label of the seek bar.',
      args: [],
    );
  }

  /// `Sleep timer`
  String get sleepTimer {
    return Intl.message(
      'Sleep timer',
      name: 'sleepTimer',
      desc: 'Button that opens the sleep timer.',
      args: [],
    );
  }

  /// `Full window player`
  String get stageView {
    return Intl.message(
      'Full window player',
      name: 'stageView',
      desc: 'Full-window player.',
      args: [],
    );
  }

  /// `Info`
  String get songInfo {
    return Intl.message(
      'Info',
      name: 'songInfo',
      desc: 'Tab of the Now panel with file details.',
      args: [],
    );
  }

  /// `Now panel`
  String get nowPanel {
    return Intl.message(
      'Now panel',
      name: 'nowPanel',
      desc: 'Name of the panel with queue, lyrics and info.',
      args: [],
    );
  }

  /// `Close panel`
  String get closePanel {
    return Intl.message(
      'Close panel',
      name: 'closePanel',
      desc: 'Button.',
      args: [],
    );
  }

  /// `Pin something`
  String get pinSomething {
    return Intl.message(
      'Pin something',
      name: 'pinSomething',
      desc: 'Button above the pinned list.',
      args: [],
    );
  }

  /// `Pin albums, artists or playlists here or from their menu.`
  String get pinnedEmpty {
    return Intl.message(
      'Pin albums, artists or playlists here or from their menu.',
      name: 'pinnedEmpty',
      desc: 'Shown when nothing is pinned.',
      args: [],
    );
  }

  /// `Album`
  String get pinnedAlbum {
    return Intl.message(
      'Album',
      name: 'pinnedAlbum',
      desc: 'Kind of a pinned item.',
      args: [],
    );
  }

  /// `Artist`
  String get pinnedArtist {
    return Intl.message(
      'Artist',
      name: 'pinnedArtist',
      desc: 'Kind of a pinned item.',
      args: [],
    );
  }

  /// `Playlist`
  String get pinnedPlaylist {
    return Intl.message(
      'Playlist',
      name: 'pinnedPlaylist',
      desc: 'Kind of a pinned item.',
      args: [],
    );
  }

  /// `Genre`
  String get pinnedGenre {
    return Intl.message(
      'Genre',
      name: 'pinnedGenre',
      desc: 'Kind of a pinned item.',
      args: [],
    );
  }

  /// `No server`
  String get noServer {
    return Intl.message(
      'No server',
      name: 'noServer',
      desc: 'Server card when not signed in.',
      args: [],
    );
  }

  /// `Not signed in`
  String get notSignedIn {
    return Intl.message(
      'Not signed in',
      name: 'notSignedIn',
      desc: 'Server card when not signed in.',
      args: [],
    );
  }

  /// `Servers`
  String get settingsServers {
    return Intl.message(
      'Servers',
      name: 'settingsServers',
      desc: 'Settings section.',
      args: [],
    );
  }

  /// `Connection`
  String get settingsConnection {
    return Intl.message(
      'Connection',
      name: 'settingsConnection',
      desc: 'Settings section.',
      args: [],
    );
  }

  /// `Home`
  String get settingsHome {
    return Intl.message(
      'Home',
      name: 'settingsHome',
      desc: 'Settings section.',
      args: [],
    );
  }

  /// `Interface`
  String get settingsInterface {
    return Intl.message(
      'Interface',
      name: 'settingsInterface',
      desc: 'Settings section.',
      args: [],
    );
  }

  /// `Player`
  String get settingsPlayer {
    return Intl.message(
      'Player',
      name: 'settingsPlayer',
      desc: 'Settings section.',
      args: [],
    );
  }

  /// `Integrations`
  String get settingsIntegrations {
    return Intl.message(
      'Integrations',
      name: 'settingsIntegrations',
      desc: 'Settings section.',
      args: [],
    );
  }

  /// `Desktop`
  String get settingsDesktop {
    return Intl.message(
      'Desktop',
      name: 'settingsDesktop',
      desc: 'Settings section.',
      args: [],
    );
  }

  /// `Support`
  String get settingsSupport {
    return Intl.message(
      'Support',
      name: 'settingsSupport',
      desc: 'Settings section.',
      args: [],
    );
  }

  /// `About`
  String get settingsAbout {
    return Intl.message(
      'About',
      name: 'settingsAbout',
      desc: 'Settings section.',
      args: [],
    );
  }

  /// `This page is built in a later milestone.`
  String get notBuiltYet {
    return Intl.message(
      'This page is built in a later milestone.',
      name: 'notBuiltYet',
      desc: 'Temporary placeholder during development.',
      args: [],
    );
  }

  /// `Could not load this section.`
  String get sectionFailed {
    return Intl.message(
      'Could not load this section.',
      name: 'sectionFailed',
      desc: '',
      args: [],
    );
  }

  /// `Recently added`
  String get recentlyAdded {
    return Intl.message(
      'Recently added',
      name: 'recentlyAdded',
      desc: '',
      args: [],
    );
  }

  /// `Recent releases`
  String get recentReleases {
    return Intl.message(
      'Recent releases',
      name: 'recentReleases',
      desc: '',
      args: [],
    );
  }

  /// `Made for you`
  String get madeForYou {
    return Intl.message('Made for you', name: 'madeForYou', desc: '', args: []);
  }

  /// `Recently played`
  String get recentlyPlayed {
    return Intl.message(
      'Recently played',
      name: 'recentlyPlayed',
      desc: '',
      args: [],
    );
  }

  /// `Frequently played`
  String get frequentlyPlayed {
    return Intl.message(
      'Frequently played',
      name: 'frequentlyPlayed',
      desc: '',
      args: [],
    );
  }

  /// `Open`
  String get openItem {
    return Intl.message('Open', name: 'openItem', desc: '', args: []);
  }

  /// `Show on Home`
  String get showOnHome {
    return Intl.message('Show on Home', name: 'showOnHome', desc: '', args: []);
  }

  /// `Home page refreshed`
  String get homeRefreshed {
    return Intl.message(
      'Home page refreshed',
      name: 'homeRefreshed',
      desc: '',
      args: [],
    );
  }

  /// `Edit rows`
  String get editRows {
    return Intl.message('Edit rows', name: 'editRows', desc: '', args: []);
  }

  /// `Refresh Home`
  String get refreshHome {
    return Intl.message(
      'Refresh Home',
      name: 'refreshHome',
      desc: '',
      args: [],
    );
  }

  /// `You're offline. Your downloads still play.`
  String get homeOffline {
    return Intl.message(
      'You\'re offline. Your downloads still play.',
      name: 'homeOffline',
      desc: '',
      args: [],
    );
  }

  /// `Last 30 days`
  String get last30Days {
    return Intl.message('Last 30 days', name: 'last30Days', desc: '', args: []);
  }

  /// `{name} and more`
  String artistAndMore(Object name) {
    return Intl.message(
      '$name and more',
      name: 'artistAndMore',
      desc: '',
      args: [name],
    );
  }

  /// `Jump back in`
  String get jumpBackIn {
    return Intl.message('Jump back in', name: 'jumpBackIn', desc: '', args: []);
  }

  /// `Resume at {time}`
  String resumeAt(Object time) {
    return Intl.message(
      'Resume at $time',
      name: 'resumeAt',
      desc: '',
      args: [time],
    );
  }

  /// `Song {index} of {count}`
  String songOfSongs(Object index, Object count) {
    return Intl.message(
      'Song $index of $count',
      name: 'songOfSongs',
      desc: '',
      args: [index, count],
    );
  }

  /// `Nothing here yet.`
  String get nothingHereYet {
    return Intl.message(
      'Nothing here yet.',
      name: 'nothingHereYet',
      desc: '',
      args: [],
    );
  }

  /// `Select library`
  String get selectLibraryTitle {
    return Intl.message(
      'Select library',
      name: 'selectLibraryTitle',
      desc: '',
      args: [],
    );
  }

  /// `This server has no music libraries.`
  String get noLibrariesFound {
    return Intl.message(
      'This server has no music libraries.',
      name: 'noLibrariesFound',
      desc: '',
      args: [],
    );
  }

  /// `Continue`
  String get continueLabel {
    return Intl.message('Continue', name: 'continueLabel', desc: '', args: []);
  }

  /// `Log out`
  String get logOut {
    return Intl.message('Log out', name: 'logOut', desc: '', args: []);
  }

  /// `This server’s certificate isn’t trusted`
  String get certificateTitle {
    return Intl.message(
      'This server’s certificate isn’t trusted',
      name: 'certificateTitle',
      desc: '',
      args: [],
    );
  }

  /// `{host} uses a certificate Rondo can’t verify. Trust it only if you set up this server yourself.`
  String certificateMessage(Object host) {
    return Intl.message(
      '$host uses a certificate Rondo can’t verify. Trust it only if you set up this server yourself.',
      name: 'certificateMessage',
      desc: '',
      args: [host],
    );
  }

  /// `Trust this certificate`
  String get trustCertificate {
    return Intl.message(
      'Trust this certificate',
      name: 'trustCertificate',
      desc: '',
      args: [],
    );
  }

  /// `Add server`
  String get addServer {
    return Intl.message('Add server', name: 'addServer', desc: '', args: []);
  }

  /// `Remember this server on this computer`
  String get rememberServer {
    return Intl.message(
      'Remember this server on this computer',
      name: 'rememberServer',
      desc: '',
      args: [],
    );
  }

  /// `Signing in…`
  String get signingIn {
    return Intl.message('Signing in…', name: 'signingIn', desc: '', args: []);
  }

  /// `Sign in`
  String get signInButton {
    return Intl.message('Sign in', name: 'signInButton', desc: '', args: []);
  }

  /// `Your Navidrome, Subsonic or OpenSubsonic library, on your desktop.`
  String get welcomeTagline {
    return Intl.message(
      'Your Navidrome, Subsonic or OpenSubsonic library, on your desktop.',
      name: 'welcomeTagline',
      desc: '',
      args: [],
    );
  }

  /// `Sign in again`
  String get signInAgain {
    return Intl.message(
      'Sign in again',
      name: 'signInAgain',
      desc: '',
      args: [],
    );
  }

  /// `Open`
  String get openServer {
    return Intl.message('Open', name: 'openServer', desc: '', args: []);
  }

  /// `Manage servers`
  String get manageServers {
    return Intl.message(
      'Manage servers',
      name: 'manageServers',
      desc: '',
      args: [],
    );
  }

  /// `Log out of {name}?`
  String logOutOf(Object name) {
    return Intl.message(
      'Log out of $name?',
      name: 'logOutOf',
      desc: '',
      args: [name],
    );
  }

  /// `You will be signed out of this server.`
  String get logOutMessage {
    return Intl.message(
      'You will be signed out of this server.',
      name: 'logOutMessage',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, one{Its downloaded song will be deleted from this computer.} other{Its {count} downloaded songs will be deleted from this computer.}}`
  String logOutDeletesDownloads(num count) {
    return Intl.plural(
      count,
      one: 'Its downloaded song will be deleted from this computer.',
      other: 'Its $count downloaded songs will be deleted from this computer.',
      name: 'logOutDeletesDownloads',
      desc: '',
      args: [count],
    );
  }

  /// `Album`
  String get album {
    return Intl.message('Album', name: 'album', desc: '', args: []);
  }

  /// `Genre`
  String get genre {
    return Intl.message('Genre', name: 'genre', desc: '', args: []);
  }

  /// `Title`
  String get title {
    return Intl.message('Title', name: 'title', desc: '', args: []);
  }

  /// `Remove from favourites`
  String get removeFromFavourites {
    return Intl.message(
      'Remove from favourites',
      name: 'removeFromFavourites',
      desc: '',
      args: [],
    );
  }

  /// `Add to favourites`
  String get addToFavourites {
    return Intl.message(
      'Add to favourites',
      name: 'addToFavourites',
      desc: '',
      args: [],
    );
  }

  /// `Updates as you play`
  String get updatesLive {
    return Intl.message(
      'Updates as you play',
      name: 'updatesLive',
      desc: '',
      args: [],
    );
  }

  /// `Updates daily`
  String get updatesDaily {
    return Intl.message(
      'Updates daily',
      name: 'updatesDaily',
      desc: '',
      args: [],
    );
  }

  /// `Updates weekly`
  String get updatesWeekly {
    return Intl.message(
      'Updates weekly',
      name: 'updatesWeekly',
      desc: '',
      args: [],
    );
  }

  /// `Updates when you ask`
  String get updatesByHand {
    return Intl.message(
      'Updates when you ask',
      name: 'updatesByHand',
      desc: '',
      args: [],
    );
  }

  /// `Smart playlists`
  String get smartPlaylists {
    return Intl.message(
      'Smart playlists',
      name: 'smartPlaylists',
      desc: '',
      args: [],
    );
  }

  /// `Play {name}`
  String playItem(Object name) {
    return Intl.message('Play $name', name: 'playItem', desc: '', args: [name]);
  }

  /// `Nothing downloaded here yet`
  String get nothingDownloadedHere {
    return Intl.message(
      'Nothing downloaded here yet',
      name: 'nothingDownloadedHere',
      desc: '',
      args: [],
    );
  }

  /// `You're offline, so only downloads are shown.`
  String get offlineBrowseMessage {
    return Intl.message(
      'You\'re offline, so only downloads are shown.',
      name: 'offlineBrowseMessage',
      desc: '',
      args: [],
    );
  }

  /// `Name`
  String get sortName {
    return Intl.message('Name', name: 'sortName', desc: '', args: []);
  }

  /// `Album artist`
  String get sortAlbumArtist {
    return Intl.message(
      'Album artist',
      name: 'sortAlbumArtist',
      desc: '',
      args: [],
    );
  }

  /// `Date added`
  String get sortDateAdded {
    return Intl.message(
      'Date added',
      name: 'sortDateAdded',
      desc: '',
      args: [],
    );
  }

  /// `Recently updated`
  String get sortRecentlyUpdated {
    return Intl.message(
      'Recently updated',
      name: 'sortRecentlyUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Date liked`
  String get sortDateLiked {
    return Intl.message(
      'Date liked',
      name: 'sortDateLiked',
      desc: '',
      args: [],
    );
  }

  /// `Random`
  String get sortRandom {
    return Intl.message('Random', name: 'sortRandom', desc: '', args: []);
  }

  /// `Rating`
  String get sortRating {
    return Intl.message('Rating', name: 'sortRating', desc: '', args: []);
  }

  /// `Sort by`
  String get sortBy {
    return Intl.message('Sort by', name: 'sortBy', desc: '', args: []);
  }

  /// `Order`
  String get order {
    return Intl.message('Order', name: 'order', desc: '', args: []);
  }

  /// `Ascending`
  String get ascending {
    return Intl.message('Ascending', name: 'ascending', desc: '', args: []);
  }

  /// `Descending`
  String get descending {
    return Intl.message('Descending', name: 'descending', desc: '', args: []);
  }

  /// `Downloaded`
  String get downloaded {
    return Intl.message('Downloaded', name: 'downloaded', desc: '', args: []);
  }

  /// `Tiles`
  String get tiles {
    return Intl.message('Tiles', name: 'tiles', desc: '', args: []);
  }

  /// `Cards`
  String get cards {
    return Intl.message('Cards', name: 'cards', desc: '', args: []);
  }

  /// `Rows`
  String get rows {
    return Intl.message('Rows', name: 'rows', desc: '', args: []);
  }

  /// `New`
  String get newLabel {
    return Intl.message('New', name: 'newLabel', desc: '', args: []);
  }

  /// `New playlist`
  String get newPlaylist {
    return Intl.message(
      'New playlist',
      name: 'newPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `All genres`
  String get allGenres {
    return Intl.message('All genres', name: 'allGenres', desc: '', args: []);
  }

  /// `Album artists`
  String get albumArtists {
    return Intl.message(
      'Album artists',
      name: 'albumArtists',
      desc: '',
      args: [],
    );
  }

  /// `All artists`
  String get allArtists {
    return Intl.message('All artists', name: 'allArtists', desc: '', args: []);
  }

  /// `Could not create the playlist`
  String get couldNotCreatePlaylist {
    return Intl.message(
      'Could not create the playlist',
      name: 'couldNotCreatePlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Create`
  String get create {
    return Intl.message('Create', name: 'create', desc: '', args: []);
  }

  /// `Playlist name`
  String get playlistName {
    return Intl.message(
      'Playlist name',
      name: 'playlistName',
      desc: '',
      args: [],
    );
  }

  /// `Others on the server can see it`
  String get publicPlaylist {
    return Intl.message(
      'Others on the server can see it',
      name: 'publicPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Jump to letter`
  String get jumpToLetter {
    return Intl.message(
      'Jump to letter',
      name: 'jumpToLetter',
      desc: '',
      args: [],
    );
  }

  /// `Jump to {letter}`
  String jumpTo(Object letter) {
    return Intl.message(
      'Jump to $letter',
      name: 'jumpTo',
      desc: '',
      args: [letter],
    );
  }

  /// `Playing next`
  String get playingNext {
    return Intl.message(
      'Playing next',
      name: 'playingNext',
      desc: '',
      args: [],
    );
  }

  /// `Added to queue`
  String get addedToQueue {
    return Intl.message(
      'Added to queue',
      name: 'addedToQueue',
      desc: '',
      args: [],
    );
  }

  /// `Could not add to the queue`
  String get couldNotQueue {
    return Intl.message(
      'Could not add to the queue',
      name: 'couldNotQueue',
      desc: '',
      args: [],
    );
  }

  /// `Added to {name}`
  String addedToPlaylist(Object name) {
    return Intl.message(
      'Added to $name',
      name: 'addedToPlaylist',
      desc: '',
      args: [name],
    );
  }

  /// `Could not add to the playlist`
  String get couldNotAddToPlaylist {
    return Intl.message(
      'Could not add to the playlist',
      name: 'couldNotAddToPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Could not add to favourites`
  String get couldNotFavourite {
    return Intl.message(
      'Could not add to favourites',
      name: 'couldNotFavourite',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 selected} other{{count} selected}}`
  String songsSelected(num count) {
    return Intl.plural(
      count,
      one: '1 selected',
      other: '$count selected',
      name: 'songsSelected',
      desc: '',
      args: [count],
    );
  }

  /// `Play next`
  String get playNext {
    return Intl.message('Play next', name: 'playNext', desc: '', args: []);
  }

  /// `Add to queue`
  String get addToQueue {
    return Intl.message('Add to queue', name: 'addToQueue', desc: '', args: []);
  }

  /// `Add to playlist`
  String get addToPlaylist {
    return Intl.message(
      'Add to playlist',
      name: 'addToPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Download`
  String get download {
    return Intl.message('Download', name: 'download', desc: '', args: []);
  }

  /// `Favourite`
  String get favourite {
    return Intl.message('Favourite', name: 'favourite', desc: '', args: []);
  }

  /// `Clear selection`
  String get clearSelection {
    return Intl.message(
      'Clear selection',
      name: 'clearSelection',
      desc: '',
      args: [],
    );
  }

  /// `Not available offline`
  String get notAvailableOffline {
    return Intl.message(
      'Not available offline',
      name: 'notAvailableOffline',
      desc: '',
      args: [],
    );
  }

  /// `About`
  String get about {
    return Intl.message('About', name: 'about', desc: '', args: []);
  }

  /// `Read more`
  String get readMore {
    return Intl.message('Read more', name: 'readMore', desc: '', args: []);
  }

  /// `Read less`
  String get readLess {
    return Intl.message('Read less', name: 'readLess', desc: '', args: []);
  }

  /// `See more`
  String get seeMore {
    return Intl.message('See more', name: 'seeMore', desc: '', args: []);
  }

  /// `See less`
  String get seeLess {
    return Intl.message('See less', name: 'seeLess', desc: '', args: []);
  }

  /// `{minutes} min`
  String minutesLength(Object minutes) {
    return Intl.message(
      '$minutes min',
      name: 'minutesLength',
      desc: '',
      args: [minutes],
    );
  }

  /// `{hours} h {minutes} min`
  String hoursLength(Object hours, Object minutes) {
    return Intl.message(
      '$hours h $minutes min',
      name: 'hoursLength',
      desc: '',
      args: [hours, minutes],
    );
  }

  /// `Resume · {name} {time}`
  String resumeSong(Object name, Object time) {
    return Intl.message(
      'Resume · $name $time',
      name: 'resumeSong',
      desc: '',
      args: [name, time],
    );
  }

  /// `More for this album`
  String get moreForAlbum {
    return Intl.message(
      'More for this album',
      name: 'moreForAlbum',
      desc: '',
      args: [],
    );
  }

  /// `More for this artist`
  String get moreForArtist {
    return Intl.message(
      'More for this artist',
      name: 'moreForArtist',
      desc: '',
      args: [],
    );
  }

  /// `More for this playlist`
  String get moreForPlaylist {
    return Intl.message(
      'More for this playlist',
      name: 'moreForPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Nothing to resume in “{name}”`
  String nothingToResume(Object name) {
    return Intl.message(
      'Nothing to resume in “$name”',
      name: 'nothingToResume',
      desc: '',
      args: [name],
    );
  }

  /// `You're offline and this album isn't downloaded.`
  String get albumNotDownloaded {
    return Intl.message(
      'You\'re offline and this album isn\'t downloaded.',
      name: 'albumNotDownloaded',
      desc: '',
      args: [],
    );
  }

  /// `Could not load this album.`
  String get couldNotLoadAlbum {
    return Intl.message(
      'Could not load this album.',
      name: 'couldNotLoadAlbum',
      desc: '',
      args: [],
    );
  }

  /// `No songs in this album`
  String get noSongsInAlbum {
    return Intl.message(
      'No songs in this album',
      name: 'noSongsInAlbum',
      desc: '',
      args: [],
    );
  }

  /// `Plays`
  String get plays {
    return Intl.message('Plays', name: 'plays', desc: '', args: []);
  }

  /// `Disc {number}`
  String discNumber(Object number) {
    return Intl.message(
      'Disc $number',
      name: 'discNumber',
      desc: '',
      args: [number],
    );
  }

  /// `Other`
  String get otherDisc {
    return Intl.message('Other', name: 'otherDisc', desc: '', args: []);
  }

  /// `Play disc`
  String get playDisc {
    return Intl.message('Play disc', name: 'playDisc', desc: '', args: []);
  }

  /// `More from {name}`
  String moreFrom(Object name) {
    return Intl.message(
      'More from $name',
      name: 'moreFrom',
      desc: '',
      args: [name],
    );
  }

  /// `You may also like`
  String get youMayAlsoLike {
    return Intl.message(
      'You may also like',
      name: 'youMayAlsoLike',
      desc: '',
      args: [],
    );
  }

  /// `Nothing to download`
  String get nothingToDownload {
    return Intl.message(
      'Nothing to download',
      name: 'nothingToDownload',
      desc: '',
      args: [],
    );
  }

  /// `Remove the download of "{name}"?`
  String removeDownloadOf(Object name) {
    return Intl.message(
      'Remove the download of "$name"?',
      name: 'removeDownloadOf',
      desc: '',
      args: [name],
    );
  }

  /// `Its songs will be deleted from this computer. You can download it again.`
  String get removeDownloadMessage {
    return Intl.message(
      'Its songs will be deleted from this computer. You can download it again.',
      name: 'removeDownloadMessage',
      desc: '',
      args: [],
    );
  }

  /// `Remove download`
  String get removeDownload {
    return Intl.message(
      'Remove download',
      name: 'removeDownload',
      desc: '',
      args: [],
    );
  }

  /// `Download removed`
  String get downloadRemoved {
    return Intl.message(
      'Download removed',
      name: 'downloadRemoved',
      desc: '',
      args: [],
    );
  }

  /// `Stop download`
  String get stopDownload {
    return Intl.message(
      'Stop download',
      name: 'stopDownload',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 album} other{{count} albums}}`
  String albumCount(num count) {
    return Intl.plural(
      count,
      one: '1 album',
      other: '$count albums',
      name: 'albumCount',
      desc: '',
      args: [count],
    );
  }

  /// `Appears on`
  String get appearsOn {
    return Intl.message('Appears on', name: 'appearsOn', desc: '', args: []);
  }

  /// `You're offline. This artist needs a connection.`
  String get artistOffline {
    return Intl.message(
      'You\'re offline. This artist needs a connection.',
      name: 'artistOffline',
      desc: '',
      args: [],
    );
  }

  /// `Start artist mix`
  String get startArtistMix {
    return Intl.message(
      'Start artist mix',
      name: 'startArtistMix',
      desc: '',
      args: [],
    );
  }

  /// `Start genre mix`
  String get startGenreMix {
    return Intl.message(
      'Start genre mix',
      name: 'startGenreMix',
      desc: '',
      args: [],
    );
  }

  /// `Pin to home`
  String get pinToHome {
    return Intl.message('Pin to home', name: 'pinToHome', desc: '', args: []);
  }

  /// `Unpin from home`
  String get unpinFromHome {
    return Intl.message(
      'Unpin from home',
      name: 'unpinFromHome',
      desc: '',
      args: [],
    );
  }

  /// `Popular`
  String get popular {
    return Intl.message('Popular', name: 'popular', desc: '', args: []);
  }

  /// `{count, plural, =1{1 play} other{{count} plays}}`
  String playCount(num count) {
    return Intl.plural(
      count,
      one: '1 play',
      other: '$count plays',
      name: 'playCount',
      desc: '',
      args: [count],
    );
  }

  /// `Artist`
  String get artist {
    return Intl.message('Artist', name: 'artist', desc: '', args: []);
  }

  /// `Newest release`
  String get newestRelease {
    return Intl.message(
      'Newest release',
      name: 'newestRelease',
      desc: '',
      args: [],
    );
  }

  /// `Playlist`
  String get playlist {
    return Intl.message('Playlist', name: 'playlist', desc: '', args: []);
  }

  /// `Couldn't refresh. Showing the last result.`
  String get couldNotRefreshSmart {
    return Intl.message(
      'Couldn\'t refresh. Showing the last result.',
      name: 'couldNotRefreshSmart',
      desc: '',
      args: [],
    );
  }

  /// `Nothing to play in “{name}”`
  String nothingToPlay(Object name) {
    return Intl.message(
      'Nothing to play in “$name”',
      name: 'nothingToPlay',
      desc: '',
      args: [name],
    );
  }

  /// `Could not start playing “{name}”`
  String couldNotPlay(Object name) {
    return Intl.message(
      'Could not start playing “$name”',
      name: 'couldNotPlay',
      desc: '',
      args: [name],
    );
  }

  /// `Search in this playlist`
  String get searchInPlaylist {
    return Intl.message(
      'Search in this playlist',
      name: 'searchInPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `No songs match`
  String get noSongsMatch {
    return Intl.message(
      'No songs match',
      name: 'noSongsMatch',
      desc: '',
      args: [],
    );
  }

  /// `No songs yet`
  String get noSongsYet {
    return Intl.message('No songs yet', name: 'noSongsYet', desc: '', args: []);
  }

  /// `Right-click a song or an album and choose Add to playlist.`
  String get emptyPlaylistHint {
    return Intl.message(
      'Right-click a song or an album and choose Add to playlist.',
      name: 'emptyPlaylistHint',
      desc: '',
      args: [],
    );
  }

  /// `“{name}” is not in your library`
  String songNotInLibrary(Object name) {
    return Intl.message(
      '“$name” is not in your library',
      name: 'songNotInLibrary',
      desc: '',
      args: [name],
    );
  }

  /// `Playlist order`
  String get playlistOrder {
    return Intl.message(
      'Playlist order',
      name: 'playlistOrder',
      desc: '',
      args: [],
    );
  }

  /// `Updates: {when}`
  String updatesEvery(Object when) {
    return Intl.message(
      'Updates: $when',
      name: 'updatesEvery',
      desc: '',
      args: [when],
    );
  }

  /// `Refresh now`
  String get refreshNow {
    return Intl.message('Refresh now', name: 'refreshNow', desc: '', args: []);
  }

  /// `These rules cover a large part of the library, so only part of it was checked.`
  String get smartTruncated {
    return Intl.message(
      'These rules cover a large part of the library, so only part of it was checked.',
      name: 'smartTruncated',
      desc: '',
      args: [],
    );
  }

  /// `You're offline. This genre needs a connection.`
  String get genreNeedsConnection {
    return Intl.message(
      'You\'re offline. This genre needs a connection.',
      name: 'genreNeedsConnection',
      desc: '',
      args: [],
    );
  }

  /// `Shuffle favourites`
  String get shuffleFavourites {
    return Intl.message(
      'Shuffle favourites',
      name: 'shuffleFavourites',
      desc: '',
      args: [],
    );
  }

  /// `None of your favourites are on this computer`
  String get noFavouritesHere {
    return Intl.message(
      'None of your favourites are on this computer',
      name: 'noFavouritesHere',
      desc: '',
      args: [],
    );
  }

  /// `Remove “{name}” from this computer?`
  String removeSavedOf(Object name) {
    return Intl.message(
      'Remove “$name” from this computer?',
      name: 'removeSavedOf',
      desc: '',
      args: [name],
    );
  }

  /// `You're offline. Favourites need a connection; liked songs you downloaded are in Downloads.`
  String get favouritesNeedConnection {
    return Intl.message(
      'You\'re offline. Favourites need a connection; liked songs you downloaded are in Downloads.',
      name: 'favouritesNeedConnection',
      desc: '',
      args: [],
    );
  }

  /// `No favourites yet`
  String get noFavouritesYet {
    return Intl.message(
      'No favourites yet',
      name: 'noFavouritesYet',
      desc: '',
      args: [],
    );
  }

  /// `Use the heart on an album, artist or song to keep it here.`
  String get noFavouritesMessage {
    return Intl.message(
      'Use the heart on an album, artist or song to keep it here.',
      name: 'noFavouritesMessage',
      desc: '',
      args: [],
    );
  }

  /// `Show all {count} songs`
  String showAllSongs(Object count) {
    return Intl.message(
      'Show all $count songs',
      name: 'showAllSongs',
      desc: '',
      args: [count],
    );
  }

  /// `Liked songs`
  String get likedSongs {
    return Intl.message('Liked songs', name: 'likedSongs', desc: '', args: []);
  }

  /// `Now playing`
  String get queueNowPlaying {
    return Intl.message(
      'Now playing',
      name: 'queueNowPlaying',
      desc: '',
      args: [],
    );
  }

  /// `Played`
  String get queuePlayed {
    return Intl.message('Played', name: 'queuePlayed', desc: '', args: []);
  }

  /// `Next from {name}`
  String queueNextFrom(Object name) {
    return Intl.message(
      'Next from $name',
      name: 'queueNextFrom',
      desc: '',
      args: [name],
    );
  }

  /// `Next up`
  String get queueUpNext {
    return Intl.message('Next up', name: 'queueUpNext', desc: '', args: []);
  }

  /// `Clear`
  String get clearUpcoming {
    return Intl.message('Clear', name: 'clearUpcoming', desc: '', args: []);
  }

  /// `Clear the songs after this one`
  String get clearUpcomingLabel {
    return Intl.message(
      'Clear the songs after this one',
      name: 'clearUpcomingLabel',
      desc: '',
      args: [],
    );
  }

  /// `Adds similar songs when the queue ends`
  String get infinitePlaybackHint {
    return Intl.message(
      'Adds similar songs when the queue ends',
      name: 'infinitePlaybackHint',
      desc: '',
      args: [],
    );
  }

  /// `Save as playlist`
  String get saveAsPlaylist {
    return Intl.message(
      'Save as playlist',
      name: 'saveAsPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Shuffle queue`
  String get shuffleQueue {
    return Intl.message(
      'Shuffle queue',
      name: 'shuffleQueue',
      desc: '',
      args: [],
    );
  }

  /// `The queue is empty`
  String get queueEmpty {
    return Intl.message(
      'The queue is empty',
      name: 'queueEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Play an album, a playlist or a song to start one.`
  String get queueEmptyMessage {
    return Intl.message(
      'Play an album, a playlist or a song to start one.',
      name: 'queueEmptyMessage',
      desc: '',
      args: [],
    );
  }

  /// `Move up`
  String get moveUp {
    return Intl.message('Move up', name: 'moveUp', desc: '', args: []);
  }

  /// `Move down`
  String get moveDown {
    return Intl.message('Move down', name: 'moveDown', desc: '', args: []);
  }

  /// `This action needs a connection`
  String get needsConnection {
    return Intl.message(
      'This action needs a connection',
      name: 'needsConnection',
      desc: '',
      args: [],
    );
  }

  /// `Synced`
  String get lyricsSynced {
    return Intl.message('Synced', name: 'lyricsSynced', desc: '', args: []);
  }

  /// `From your server`
  String get lyricsFromServer {
    return Intl.message(
      'From your server',
      name: 'lyricsFromServer',
      desc: '',
      args: [],
    );
  }

  /// `From LRCLIB`
  String get lyricsFromLrclib {
    return Intl.message(
      'From LRCLIB',
      name: 'lyricsFromLrclib',
      desc: '',
      args: [],
    );
  }

  /// `Saved with the download`
  String get lyricsFromDownload {
    return Intl.message(
      'Saved with the download',
      name: 'lyricsFromDownload',
      desc: '',
      args: [],
    );
  }

  /// `Text alignment: {alignment}`
  String lyricsAlignmentButton(Object alignment) {
    return Intl.message(
      'Text alignment: $alignment',
      name: 'lyricsAlignmentButton',
      desc: '',
      args: [alignment],
    );
  }

  /// `Left`
  String get alignLeft {
    return Intl.message('Left', name: 'alignLeft', desc: '', args: []);
  }

  /// `Centre`
  String get alignCentre {
    return Intl.message('Centre', name: 'alignCentre', desc: '', args: []);
  }

  /// `Right`
  String get alignRight {
    return Intl.message('Right', name: 'alignRight', desc: '', args: []);
  }

  /// `Smaller lyrics text`
  String get smallerLyrics {
    return Intl.message(
      'Smaller lyrics text',
      name: 'smallerLyrics',
      desc: '',
      args: [],
    );
  }

  /// `Larger lyrics text`
  String get largerLyrics {
    return Intl.message(
      'Larger lyrics text',
      name: 'largerLyrics',
      desc: '',
      args: [],
    );
  }

  /// `Format`
  String get infoFormat {
    return Intl.message('Format', name: 'infoFormat', desc: '', args: []);
  }

  /// `{format} · {bits}-bit`
  String infoBitDepth(Object format, Object bits) {
    return Intl.message(
      '$format · $bits-bit',
      name: 'infoBitDepth',
      desc: '',
      args: [format, bits],
    );
  }

  /// `Bitrate`
  String get infoBitrate {
    return Intl.message('Bitrate', name: 'infoBitrate', desc: '', args: []);
  }

  /// `Sample rate`
  String get infoSampleRate {
    return Intl.message(
      'Sample rate',
      name: 'infoSampleRate',
      desc: '',
      args: [],
    );
  }

  /// `ReplayGain`
  String get infoReplayGain {
    return Intl.message(
      'ReplayGain',
      name: 'infoReplayGain',
      desc: '',
      args: [],
    );
  }

  /// `{gain} dB track`
  String infoTrackGain(Object gain) {
    return Intl.message(
      '$gain dB track',
      name: 'infoTrackGain',
      desc: '',
      args: [gain],
    );
  }

  /// `{gain} dB album`
  String infoAlbumGain(Object gain) {
    return Intl.message(
      '$gain dB album',
      name: 'infoAlbumGain',
      desc: '',
      args: [gain],
    );
  }

  /// `Last played`
  String get infoLastPlayed {
    return Intl.message(
      'Last played',
      name: 'infoLastPlayed',
      desc: '',
      args: [],
    );
  }

  /// `Added`
  String get infoAdded {
    return Intl.message('Added', name: 'infoAdded', desc: '', args: []);
  }

  /// `Path`
  String get infoPath {
    return Intl.message('Path', name: 'infoPath', desc: '', args: []);
  }

  /// `Today, {time}`
  String todayAt(Object time) {
    return Intl.message(
      'Today, $time',
      name: 'todayAt',
      desc: '',
      args: [time],
    );
  }

  /// `Yesterday, {time}`
  String yesterdayAt(Object time) {
    return Intl.message(
      'Yesterday, $time',
      name: 'yesterdayAt',
      desc: '',
      args: [time],
    );
  }

  /// `Go to album`
  String get goToAlbum {
    return Intl.message('Go to album', name: 'goToAlbum', desc: '', args: []);
  }

  /// `Rate {count} of 5`
  String rateStars(Object count) {
    return Intl.message(
      'Rate $count of 5',
      name: 'rateStars',
      desc: '',
      args: [count],
    );
  }

  /// `Rating: {count} of 5`
  String ratingLabel(Object count) {
    return Intl.message(
      'Rating: $count of 5',
      name: 'ratingLabel',
      desc: '',
      args: [count],
    );
  }

  /// `Play a song to see its details here.`
  String get nothingPlayingInfo {
    return Intl.message(
      'Play a song to see its details here.',
      name: 'nothingPlayingInfo',
      desc: '',
      args: [],
    );
  }

  /// `Start`
  String get start {
    return Intl.message('Start', name: 'start', desc: '', args: []);
  }

  /// `Update`
  String get updateTimer {
    return Intl.message('Update', name: 'updateTimer', desc: '', args: []);
  }

  /// `5 minutes less`
  String get fiveMinutesLess {
    return Intl.message(
      '5 minutes less',
      name: 'fiveMinutesLess',
      desc: '',
      args: [],
    );
  }

  /// `5 minutes more`
  String get fiveMinutesMore {
    return Intl.message(
      '5 minutes more',
      name: 'fiveMinutesMore',
      desc: '',
      args: [],
    );
  }

  /// `One song less`
  String get oneSongLess {
    return Intl.message(
      'One song less',
      name: 'oneSongLess',
      desc: '',
      args: [],
    );
  }

  /// `One song more`
  String get oneSongMore {
    return Intl.message(
      'One song more',
      name: 'oneSongMore',
      desc: '',
      args: [],
    );
  }

  /// `15 minutes earlier`
  String get quarterEarlier {
    return Intl.message(
      '15 minutes earlier',
      name: 'quarterEarlier',
      desc: '',
      args: [],
    );
  }

  /// `15 minutes later`
  String get quarterLater {
    return Intl.message(
      '15 minutes later',
      name: 'quarterLater',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, one{1 song} other{{count} songs}}`
  String sleepSongs(int count) {
    return Intl.plural(
      count,
      one: '1 song',
      other: '$count songs',
      name: 'sleepSongs',
      desc: '',
      args: [count],
    );
  }

  /// `Or stop after`
  String get sleepStopAfter {
    return Intl.message(
      'Or stop after',
      name: 'sleepStopAfter',
      desc: '',
      args: [],
    );
  }

  /// `Or stop at`
  String get sleepStopAt {
    return Intl.message('Or stop at', name: 'sleepStopAt', desc: '', args: []);
  }

  /// `End of this song`
  String get sleepEndOfSong {
    return Intl.message(
      'End of this song',
      name: 'sleepEndOfSong',
      desc: '',
      args: [],
    );
  }

  /// `After {count} songs`
  String sleepAfterSongs(int count) {
    return Intl.message(
      'After $count songs',
      name: 'sleepAfterSongs',
      desc: '',
      args: [count],
    );
  }

  /// `Stops in {time}`
  String sleepStopsIn(Object time) {
    return Intl.message(
      'Stops in $time',
      name: 'sleepStopsIn',
      desc: '',
      args: [time],
    );
  }

  /// `Stops at {time}`
  String sleepStopsAt(Object time) {
    return Intl.message(
      'Stops at $time',
      name: 'sleepStopsAt',
      desc: '',
      args: [time],
    );
  }

  /// `{count, plural, one{Stops after this song} other{Stops after {count} songs}}`
  String sleepSongsLeft(int count) {
    return Intl.plural(
      count,
      one: 'Stops after this song',
      other: 'Stops after $count songs',
      name: 'sleepSongsLeft',
      desc: '',
      args: [count],
    );
  }

  /// `Sleep timer: {state}`
  String sleepTimerOn(Object state) {
    return Intl.message(
      'Sleep timer: $state',
      name: 'sleepTimerOn',
      desc: '',
      args: [state],
    );
  }

  /// `Leave stage view`
  String get leaveStageView {
    return Intl.message(
      'Leave stage view',
      name: 'leaveStageView',
      desc: '',
      args: [],
    );
  }

  /// `Mini player`
  String get miniPlayer {
    return Intl.message('Mini player', name: 'miniPlayer', desc: '', args: []);
  }

  /// `Playing from playlist`
  String get playingFromPlaylist {
    return Intl.message(
      'Playing from playlist',
      name: 'playingFromPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Playing from artist`
  String get playingFromArtist {
    return Intl.message(
      'Playing from artist',
      name: 'playingFromArtist',
      desc: '',
      args: [],
    );
  }

  /// `Playing from genre`
  String get playingFromGenre {
    return Intl.message(
      'Playing from genre',
      name: 'playingFromGenre',
      desc: '',
      args: [],
    );
  }

  /// `Playing from`
  String get playingFrom {
    return Intl.message(
      'Playing from',
      name: 'playingFrom',
      desc: '',
      args: [],
    );
  }

  /// `Hide queue`
  String get hideQueue {
    return Intl.message('Hide queue', name: 'hideQueue', desc: '', args: []);
  }

  /// `Add “{name}” to playlist`
  String addItemToPlaylist(String name) {
    return Intl.message(
      'Add “$name” to playlist',
      name: 'addItemToPlaylist',
      desc: '',
      args: [name],
    );
  }

  /// `{count, plural, =1{Add 1 song to playlist} other{Add {count} songs to playlist}}`
  String addSongsToPlaylist(int count) {
    return Intl.plural(
      count,
      one: 'Add 1 song to playlist',
      other: 'Add $count songs to playlist',
      name: 'addSongsToPlaylist',
      desc: '',
      args: [count],
    );
  }

  /// `Find a playlist`
  String get findPlaylist {
    return Intl.message(
      'Find a playlist',
      name: 'findPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Already has this song`
  String get alreadyHasSong {
    return Intl.message(
      'Already has this song',
      name: 'alreadyHasSong',
      desc: '',
      args: [],
    );
  }

  /// `Smart playlists fill themselves`
  String get smartPlaylistsFillThemselves {
    return Intl.message(
      'Smart playlists fill themselves',
      name: 'smartPlaylistsFillThemselves',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =0{Add to playlist} =1{Add to 1 playlist} other{Add to {count} playlists}}`
  String addToPlaylists(int count) {
    return Intl.plural(
      count,
      zero: 'Add to playlist',
      one: 'Add to 1 playlist',
      other: 'Add to $count playlists',
      name: 'addToPlaylists',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{Added to 1 playlist} other{Added to {count} playlists}}`
  String addedToPlaylists(int count) {
    return Intl.plural(
      count,
      one: 'Added to 1 playlist',
      other: 'Added to $count playlists',
      name: 'addedToPlaylists',
      desc: '',
      args: [count],
    );
  }

  /// `No playlist matches “{query}”`
  String noPlaylistMatches(String query) {
    return Intl.message(
      'No playlist matches “$query”',
      name: 'noPlaylistMatches',
      desc: '',
      args: [query],
    );
  }

  /// `Playlist cover`
  String get playlistCover {
    return Intl.message(
      'Playlist cover',
      name: 'playlistCover',
      desc: '',
      args: [],
    );
  }

  /// `Shape`
  String get coverShape {
    return Intl.message('Shape', name: 'coverShape', desc: '', args: []);
  }

  /// `Colours`
  String get coverColours {
    return Intl.message('Colours', name: 'coverColours', desc: '', args: []);
  }

  /// `Title`
  String get coverTitle {
    return Intl.message('Title', name: 'coverTitle', desc: '', args: []);
  }

  /// `Title position`
  String get coverTitlePosition {
    return Intl.message(
      'Title position',
      name: 'coverTitlePosition',
      desc: '',
      args: [],
    );
  }

  /// `Font size`
  String get coverFontSize {
    return Intl.message('Font size', name: 'coverFontSize', desc: '', args: []);
  }

  /// `Font`
  String get coverFont {
    return Intl.message('Font', name: 'coverFont', desc: '', args: []);
  }

  /// `Icon`
  String get coverIcon {
    return Intl.message('Icon', name: 'coverIcon', desc: '', args: []);
  }

  /// `None`
  String get coverNoIcon {
    return Intl.message('None', name: 'coverNoIcon', desc: '', args: []);
  }

  /// `Hidden`
  String get coverHidden {
    return Intl.message('Hidden', name: 'coverHidden', desc: '', args: []);
  }

  /// `Top`
  String get coverTop {
    return Intl.message('Top', name: 'coverTop', desc: '', args: []);
  }

  /// `Centre`
  String get coverCentre {
    return Intl.message('Centre', name: 'coverCentre', desc: '', args: []);
  }

  /// `Bottom`
  String get coverBottom {
    return Intl.message('Bottom', name: 'coverBottom', desc: '', args: []);
  }

  /// `Shuffle the shapes`
  String get coverShuffle {
    return Intl.message(
      'Shuffle the shapes',
      name: 'coverShuffle',
      desc: '',
      args: [],
    );
  }

  /// `Use original`
  String get coverUseOriginal {
    return Intl.message(
      'Use original',
      name: 'coverUseOriginal',
      desc: '',
      args: [],
    );
  }

  /// `From the artwork`
  String get coverFromArtwork {
    return Intl.message(
      'From the artwork',
      name: 'coverFromArtwork',
      desc: '',
      args: [],
    );
  }

  /// `Colours {number}`
  String coverColourOption(int number) {
    return Intl.message(
      'Colours $number',
      name: 'coverColourOption',
      desc: '',
      args: [number],
    );
  }

  /// `Could not save the cover`
  String get couldNotSaveCover {
    return Intl.message(
      'Could not save the cover',
      name: 'couldNotSaveCover',
      desc: '',
      args: [],
    );
  }

  /// `Orbs`
  String get shapeOrbs {
    return Intl.message('Orbs', name: 'shapeOrbs', desc: '', args: []);
  }

  /// `Arcs`
  String get shapeArcs {
    return Intl.message('Arcs', name: 'shapeArcs', desc: '', args: []);
  }

  /// `Stripes`
  String get shapeStripes {
    return Intl.message('Stripes', name: 'shapeStripes', desc: '', args: []);
  }

  /// `Blocks`
  String get shapeBlocks {
    return Intl.message('Blocks', name: 'shapeBlocks', desc: '', args: []);
  }

  /// `Rings`
  String get shapeRings {
    return Intl.message('Rings', name: 'shapeRings', desc: '', args: []);
  }

  /// `Waves`
  String get shapeWaves {
    return Intl.message('Waves', name: 'shapeWaves', desc: '', args: []);
  }

  /// `Peaks`
  String get shapePeaks {
    return Intl.message('Peaks', name: 'shapePeaks', desc: '', args: []);
  }

  /// `Dots`
  String get shapeDots {
    return Intl.message('Dots', name: 'shapeDots', desc: '', args: []);
  }

  /// `Sunburst`
  String get shapeSunburst {
    return Intl.message('Sunburst', name: 'shapeSunburst', desc: '', args: []);
  }

  /// `Zigzag`
  String get shapeZigzag {
    return Intl.message('Zigzag', name: 'shapeZigzag', desc: '', args: []);
  }

  /// `Edit cover`
  String get editCover {
    return Intl.message('Edit cover', name: 'editCover', desc: '', args: []);
  }

  /// `Remove from playlist`
  String get removeFromPlaylist {
    return Intl.message(
      'Remove from playlist',
      name: 'removeFromPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Removed from the playlist`
  String get removedFromPlaylist {
    return Intl.message(
      'Removed from the playlist',
      name: 'removedFromPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Could not remove the song from the playlist`
  String get couldNotRemoveFromPlaylist {
    return Intl.message(
      'Could not remove the song from the playlist',
      name: 'couldNotRemoveFromPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Could not save the new order`
  String get couldNotReorderPlaylist {
    return Intl.message(
      'Could not save the new order',
      name: 'couldNotReorderPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Shuffle downloads`
  String get shuffleDownloads {
    return Intl.message(
      'Shuffle downloads',
      name: 'shuffleDownloads',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 album} other{{count} albums}}`
  String downloadsCountAlbums(int count) {
    return Intl.plural(
      count,
      one: '1 album',
      other: '$count albums',
      name: 'downloadsCountAlbums',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 playlist} other{{count} playlists}}`
  String downloadsCountPlaylists(int count) {
    return Intl.plural(
      count,
      one: '1 playlist',
      other: '$count playlists',
      name: 'downloadsCountPlaylists',
      desc: '',
      args: [count],
    );
  }

  /// `follows your server`
  String get followsYourServer {
    return Intl.message(
      'follows your server',
      name: 'followsYourServer',
      desc: '',
      args: [],
    );
  }

  /// `Downloaded`
  String get downloadedLabel {
    return Intl.message(
      'Downloaded',
      name: 'downloadedLabel',
      desc: '',
      args: [],
    );
  }

  /// `Downloading {done} of {total}`
  String downloadingProgress(int done, int total) {
    return Intl.message(
      'Downloading $done of $total',
      name: 'downloadingProgress',
      desc: '',
      args: [done, total],
    );
  }

  /// `{count, plural, =1{Downloading 1 song} other{Downloading {count} songs}}`
  String downloadingSongs(int count) {
    return Intl.plural(
      count,
      one: 'Downloading 1 song',
      other: 'Downloading $count songs',
      name: 'downloadingSongs',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 more download waiting} other{{count} more downloads waiting}}`
  String moreDownloadsWaiting(int count) {
    return Intl.plural(
      count,
      one: '1 more download waiting',
      other: '$count more downloads waiting',
      name: 'moreDownloadsWaiting',
      desc: '',
      args: [count],
    );
  }

  /// `Paused`
  String get downloadsPaused {
    return Intl.message('Paused', name: 'downloadsPaused', desc: '', args: []);
  }

  /// `Pause all`
  String get pauseAll {
    return Intl.message('Pause all', name: 'pauseAll', desc: '', args: []);
  }

  /// `Resume`
  String get resumeAll {
    return Intl.message('Resume', name: 'resumeAll', desc: '', args: []);
  }

  /// `On this computer`
  String get onThisComputer {
    return Intl.message(
      'On this computer',
      name: 'onThisComputer',
      desc: '',
      args: [],
    );
  }

  /// `Open folder`
  String get openFolder {
    return Intl.message('Open folder', name: 'openFolder', desc: '', args: []);
  }

  /// `Change`
  String get changeFolder {
    return Intl.message('Change', name: 'changeFolder', desc: '', args: []);
  }

  /// `Choose a folder for downloads`
  String get chooseDownloadFolder {
    return Intl.message(
      'Choose a folder for downloads',
      name: 'chooseDownloadFolder',
      desc: '',
      args: [],
    );
  }

  /// `Move your downloads?`
  String get moveDownloadsTitle {
    return Intl.message(
      'Move your downloads?',
      name: 'moveDownloadsTitle',
      desc: '',
      args: [],
    );
  }

  /// `{size} moves to {path}. Playback of downloads waits until it's done.`
  String moveDownloadsMessage(String size, String path) {
    return Intl.message(
      '$size moves to $path. Playback of downloads waits until it\'s done.',
      name: 'moveDownloadsMessage',
      desc: '',
      args: [size, path],
    );
  }

  /// `Move`
  String get move {
    return Intl.message('Move', name: 'move', desc: '', args: []);
  }

  /// `Moving downloads…`
  String get movingDownloads {
    return Intl.message(
      'Moving downloads…',
      name: 'movingDownloads',
      desc: '',
      args: [],
    );
  }

  /// `Downloads moved to {path}`
  String downloadsMoved(String path) {
    return Intl.message(
      'Downloads moved to $path',
      name: 'downloadsMoved',
      desc: '',
      args: [path],
    );
  }

  /// `Could not move the downloads: {error}`
  String couldNotMoveDownloads(String error) {
    return Intl.message(
      'Could not move the downloads: $error',
      name: 'couldNotMoveDownloads',
      desc: '',
      args: [error],
    );
  }

  /// `That folder already has a Rondo folder with files in it. Choose another.`
  String get folderNotEmpty {
    return Intl.message(
      'That folder already has a Rondo folder with files in it. Choose another.',
      name: 'folderNotEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Choose a folder outside the current download folder.`
  String get folderNested {
    return Intl.message(
      'Choose a folder outside the current download folder.',
      name: 'folderNested',
      desc: '',
      args: [],
    );
  }

  /// `Wait for the downloads to finish, or cancel them, before moving the folder.`
  String get finishDownloadsFirst {
    return Intl.message(
      'Wait for the downloads to finish, or cancel them, before moving the folder.',
      name: 'finishDownloadsFirst',
      desc: '',
      args: [],
    );
  }

  /// `Could not open the folder`
  String get couldNotOpenFolder {
    return Intl.message(
      'Could not open the folder',
      name: 'couldNotOpenFolder',
      desc: '',
      args: [],
    );
  }

  /// `No downloads yet`
  String get noDownloadsYet {
    return Intl.message(
      'No downloads yet',
      name: 'noDownloadsYet',
      desc: '',
      args: [],
    );
  }

  /// `Download albums, playlists or songs from their menu to play them offline.`
  String get noDownloadsMessage {
    return Intl.message(
      'Download albums, playlists or songs from their menu to play them offline.',
      name: 'noDownloadsMessage',
      desc: '',
      args: [],
    );
  }

  /// `Offline mode is on`
  String get offlineModeOn {
    return Intl.message(
      'Offline mode is on',
      name: 'offlineModeOn',
      desc: '',
      args: [],
    );
  }

  /// `Streaming, downloads and caching are stopped. Only downloaded songs play.`
  String get offlineModeMessage {
    return Intl.message(
      'Streaming, downloads and caching are stopped. Only downloaded songs play.',
      name: 'offlineModeMessage',
      desc: '',
      args: [],
    );
  }

  /// `Go online`
  String get goOnline {
    return Intl.message('Go online', name: 'goOnline', desc: '', args: []);
  }

  /// `Showing what is on this computer`
  String get showingDownloads {
    return Intl.message(
      'Showing what is on this computer',
      name: 'showingDownloads',
      desc: '',
      args: [],
    );
  }

  /// `Downloaded playlists`
  String get downloadedPlaylists {
    return Intl.message(
      'Downloaded playlists',
      name: 'downloadedPlaylists',
      desc: '',
      args: [],
    );
  }

  /// `Downloaded albums`
  String get downloadedAlbums {
    return Intl.message(
      'Downloaded albums',
      name: 'downloadedAlbums',
      desc: '',
      args: [],
    );
  }

  /// `Downloaded songs`
  String get downloadedSongs {
    return Intl.message(
      'Downloaded songs',
      name: 'downloadedSongs',
      desc: '',
      args: [],
    );
  }

  /// `Remove download of {name}`
  String removeDownloadLabel(String name) {
    return Intl.message(
      'Remove download of $name',
      name: 'removeDownloadLabel',
      desc: '',
      args: [name],
    );
  }

  /// `Accounts`
  String get accounts {
    return Intl.message('Accounts', name: 'accounts', desc: '', args: []);
  }

  /// `Addresses`
  String get addresses {
    return Intl.message('Addresses', name: 'addresses', desc: '', args: []);
  }

  /// `Always`
  String get always {
    return Intl.message('Always', name: 'always', desc: '', args: []);
  }

  /// `App`
  String get app {
    return Intl.message('App', name: 'app', desc: '', args: []);
  }

  /// `App font`
  String get appFont {
    return Intl.message('App font', name: 'appFont', desc: '', args: []);
  }

  /// `Cache`
  String get cache {
    return Intl.message('Cache', name: 'cache', desc: '', args: []);
  }

  /// `Cache ahead`
  String get cacheAhead {
    return Intl.message('Cache ahead', name: 'cacheAhead', desc: '', args: []);
  }

  /// `Cache emptied`
  String get cacheEmptied {
    return Intl.message(
      'Cache emptied',
      name: 'cacheEmptied',
      desc: '',
      args: [],
    );
  }

  /// `Cache limit`
  String get cacheLimit {
    return Intl.message('Cache limit', name: 'cacheLimit', desc: '', args: []);
  }

  /// `Change`
  String get change {
    return Intl.message('Change', name: 'change', desc: '', args: []);
  }

  /// `Changelog`
  String get changelog {
    return Intl.message('Changelog', name: 'changelog', desc: '', args: []);
  }

  /// `Check`
  String get check {
    return Intl.message('Check', name: 'check', desc: '', args: []);
  }

  /// `Check for updates automatically`
  String get checkForUpdates {
    return Intl.message(
      'Check for updates automatically',
      name: 'checkForUpdates',
      desc: '',
      args: [],
    );
  }

  /// `Check now`
  String get checkNow {
    return Intl.message('Check now', name: 'checkNow', desc: '', args: []);
  }

  /// `Checking…`
  String get checking {
    return Intl.message('Checking…', name: 'checking', desc: '', args: []);
  }

  /// `Clear`
  String get clear {
    return Intl.message('Clear', name: 'clear', desc: '', args: []);
  }

  /// `Clear image cache`
  String get clearImageCache {
    return Intl.message(
      'Clear image cache',
      name: 'clearImageCache',
      desc: '',
      args: [],
    );
  }

  /// `Artwork is downloaded again from your server as you browse.`
  String get clearImageCacheMessage {
    return Intl.message(
      'Artwork is downloaded again from your server as you browse.',
      name: 'clearImageCacheMessage',
      desc: '',
      args: [],
    );
  }

  /// `Clear the image cache?`
  String get clearImageCacheQuestion {
    return Intl.message(
      'Clear the image cache?',
      name: 'clearImageCacheQuestion',
      desc: '',
      args: [],
    );
  }

  /// `Colour scheme`
  String get colourScheme {
    return Intl.message(
      'Colour scheme',
      name: 'colourScheme',
      desc: '',
      args: [],
    );
  }

  /// `Connect`
  String get connect {
    return Intl.message('Connect', name: 'connect', desc: '', args: []);
  }

  /// `Connected as {name}`
  String connectedAs(String name) {
    return Intl.message(
      'Connected as $name',
      name: 'connectedAs',
      desc: '',
      args: [name],
    );
  }

  /// `Content update interval`
  String get contentUpdateInterval {
    return Intl.message(
      'Content update interval',
      name: 'contentUpdateInterval',
      desc: '',
      args: [],
    );
  }

  /// `How often Home refreshes and downloaded playlists check your server`
  String get contentUpdateIntervalHint {
    return Intl.message(
      'How often Home refreshes and downloaded playlists check your server',
      name: 'contentUpdateIntervalHint',
      desc: '',
      args: [],
    );
  }

  /// `Could not reach GitHub. Try again later.`
  String get couldNotCheckForUpdates {
    return Intl.message(
      'Could not reach GitHub. Try again later.',
      name: 'couldNotCheckForUpdates',
      desc: '',
      args: [],
    );
  }

  /// `Could not read the Lidarr settings`
  String get couldNotReadLidarr {
    return Intl.message(
      'Could not read the Lidarr settings',
      name: 'couldNotReadLidarr',
      desc: '',
      args: [],
    );
  }

  /// `Could not save the log: {error}`
  String couldNotSaveLog(String error) {
    return Intl.message(
      'Could not save the log: $error',
      name: 'couldNotSaveLog',
      desc: '',
      args: [error],
    );
  }

  /// `Create a GitHub issue`
  String get createGithubIssue {
    return Intl.message(
      'Create a GitHub issue',
      name: 'createGithubIssue',
      desc: '',
      args: [],
    );
  }

  /// `Report a bug or request a feature`
  String get createGithubIssueHint {
    return Intl.message(
      'Report a bug or request a feature',
      name: 'createGithubIssueHint',
      desc: '',
      args: [],
    );
  }

  /// `{count} days`
  String daysCount(int count) {
    return Intl.message(
      '$count days',
      name: 'daysCount',
      desc: '',
      args: [count],
    );
  }

  /// `Default browse tab`
  String get defaultBrowseTab {
    return Intl.message(
      'Default browse tab',
      name: 'defaultBrowseTab',
      desc: '',
      args: [],
    );
  }

  /// `Default start page`
  String get defaultStartPage {
    return Intl.message(
      'Default start page',
      name: 'defaultStartPage',
      desc: '',
      args: [],
    );
  }

  /// `Disable auto-generated playlists`
  String get disableGeneratedPlaylists {
    return Intl.message(
      'Disable auto-generated playlists',
      name: 'disableGeneratedPlaylists',
      desc: '',
      args: [],
    );
  }

  /// `Disconnect`
  String get disconnect {
    return Intl.message('Disconnect', name: 'disconnect', desc: '', args: []);
  }

  /// `Discover`
  String get discover {
    return Intl.message('Discover', name: 'discover', desc: '', args: []);
  }

  /// `Discover music on {service}`
  String discoverMusicOn(String service) {
    return Intl.message(
      'Discover music on $service',
      name: 'discoverMusicOn',
      desc: '',
      args: [service],
    );
  }

  /// `Download location`
  String get downloadLocation {
    return Intl.message(
      'Download location',
      name: 'downloadLocation',
      desc: '',
      args: [],
    );
  }

  /// `Download quality`
  String get downloadQuality {
    return Intl.message(
      'Download quality',
      name: 'downloadQuality',
      desc: '',
      args: [],
    );
  }

  /// `Applies to new downloads only`
  String get downloadQualityHint {
    return Intl.message(
      'Applies to new downloads only',
      name: 'downloadQualityHint',
      desc: '',
      args: [],
    );
  }

  /// `Empty`
  String get empty {
    return Intl.message('Empty', name: 'empty', desc: '', args: []);
  }

  /// `Empty cache`
  String get emptyCache {
    return Intl.message('Empty cache', name: 'emptyCache', desc: '', args: []);
  }

  /// `Songs cached ahead for playback will be deleted.`
  String get emptyCacheMessage {
    return Intl.message(
      'Songs cached ahead for playback will be deleted.',
      name: 'emptyCacheMessage',
      desc: '',
      args: [],
    );
  }

  /// `Empty the cache?`
  String get emptyCacheQuestion {
    return Intl.message(
      'Empty the cache?',
      name: 'emptyCacheQuestion',
      desc: '',
      args: [],
    );
  }

  /// `Enable pins`
  String get enablePins {
    return Intl.message('Enable pins', name: 'enablePins', desc: '', args: []);
  }

  /// `Pinned items show in the sidebar and on Home`
  String get enablePinsHint {
    return Intl.message(
      'Pinned items show in the sidebar and on Home',
      name: 'enablePinsHint',
      desc: '',
      args: [],
    );
  }

  /// `Show fanart.tv backgrounds on artist pages`
  String get fanartBackgrounds {
    return Intl.message(
      'Show fanart.tv backgrounds on artist pages',
      name: 'fanartBackgrounds',
      desc: '',
      args: [],
    );
  }

  /// `fanart.tv keys`
  String get fanartKeys {
    return Intl.message(
      'fanart.tv keys',
      name: 'fanartKeys',
      desc: '',
      args: [],
    );
  }

  /// `Artist backgrounds need your own fanart.tv API key.`
  String get fanartNeedsKey {
    return Intl.message(
      'Artist backgrounds need your own fanart.tv API key.',
      name: 'fanartNeedsKey',
      desc: '',
      args: [],
    );
  }

  /// `Find missing lyrics on LRCLIB`
  String get findLyricsOnLrclib {
    return Intl.message(
      'Find missing lyrics on LRCLIB',
      name: 'findLyricsOnLrclib',
      desc: '',
      args: [],
    );
  }

  /// `When your server has no lyrics for a song, looks them up on lrclib.net, a free public lyrics library.`
  String get findLyricsOnLrclibHint {
    return Intl.message(
      'When your server has no lyrics for a song, looks them up on lrclib.net, a free public lyrics library.',
      name: 'findLyricsOnLrclibHint',
      desc: '',
      args: [],
    );
  }

  /// `A fork of JellyBox Player`
  String get forkOfJellyBox {
    return Intl.message(
      'A fork of JellyBox Player',
      name: 'forkOfJellyBox',
      desc: '',
      args: [],
    );
  }

  /// `Hide “Add to Lidarr”`
  String get hideAddToLidarr {
    return Intl.message(
      'Hide “Add to Lidarr”',
      name: 'hideAddToLidarr',
      desc: '',
      args: [],
    );
  }

  /// `Hide favourites`
  String get hideFavourites {
    return Intl.message(
      'Hide favourites',
      name: 'hideFavourites',
      desc: '',
      args: [],
    );
  }

  /// `Hide frequently played`
  String get hideFrequentlyPlayed {
    return Intl.message(
      'Hide frequently played',
      name: 'hideFrequentlyPlayed',
      desc: '',
      args: [],
    );
  }

  /// `Hide playlists`
  String get hidePlaylists {
    return Intl.message(
      'Hide playlists',
      name: 'hidePlaylists',
      desc: '',
      args: [],
    );
  }

  /// `Hide recent releases`
  String get hideRecentReleases {
    return Intl.message(
      'Hide recent releases',
      name: 'hideRecentReleases',
      desc: '',
      args: [],
    );
  }

  /// `Hide recently added`
  String get hideRecentlyAdded {
    return Intl.message(
      'Hide recently added',
      name: 'hideRecentlyAdded',
      desc: '',
      args: [],
    );
  }

  /// `Hide recently played`
  String get hideRecentlyPlayed {
    return Intl.message(
      'Hide recently played',
      name: 'hideRecentlyPlayed',
      desc: '',
      args: [],
    );
  }

  /// `Hide song ratings`
  String get hideSongRatings {
    return Intl.message(
      'Hide song ratings',
      name: 'hideSongRatings',
      desc: '',
      args: [],
    );
  }

  /// `Home`
  String get homeAddress {
    return Intl.message('Home', name: 'homeAddress', desc: '', args: []);
  }

  /// `Image cache cleared`
  String get imageCacheCleared {
    return Intl.message(
      'Image cache cleared',
      name: 'imageCacheCleared',
      desc: '',
      args: [],
    );
  }

  /// `In use`
  String get inUse {
    return Intl.message('In use', name: 'inUse', desc: '', args: []);
  }

  /// `{rate} kbps`
  String kbps(int rate) {
    return Intl.message('$rate kbps', name: 'kbps', desc: '', args: [rate]);
  }

  /// `Keep the screen on`
  String get keepScreenOn {
    return Intl.message(
      'Keep the screen on',
      name: 'keepScreenOn',
      desc: '',
      args: [],
    );
  }

  /// `Keyboard shortcuts`
  String get keyboardShortcuts {
    return Intl.message(
      'Keyboard shortcuts',
      name: 'keyboardShortcuts',
      desc: '',
      args: [],
    );
  }

  /// `Learn from my listening`
  String get learnFromListening {
    return Intl.message(
      'Learn from my listening',
      name: 'learnFromListening',
      desc: '',
      args: [],
    );
  }

  /// `Infinite playback and the daily playlists follow what you play, like and skip. Everything is worked out on this computer.`
  String get learnFromListeningHint {
    return Intl.message(
      'Infinite playback and the daily playlists follow what you play, like and skip. Everything is worked out on this computer.',
      name: 'learnFromListeningHint',
      desc: '',
      args: [],
    );
  }

  /// `Let Lidarr search for new additions`
  String get lidarrSearchOnAdd {
    return Intl.message(
      'Let Lidarr search for new additions',
      name: 'lidarrSearchOnAdd',
      desc: '',
      args: [],
    );
  }

  /// `Listening stats`
  String get listeningStats {
    return Intl.message(
      'Listening stats',
      name: 'listeningStats',
      desc: '',
      args: [],
    );
  }

  /// `Top artists, albums and songs from ListenBrainz`
  String get listeningStatsHint {
    return Intl.message(
      'Top artists, albums and songs from ListenBrainz',
      name: 'listeningStatsHint',
      desc: '',
      args: [],
    );
  }

  /// `Log out of all servers`
  String get logOutOfAllServers {
    return Intl.message(
      'Log out of all servers',
      name: 'logOutOfAllServers',
      desc: '',
      args: [],
    );
  }

  /// `Log out of all servers?`
  String get logOutOfAllServersQuestion {
    return Intl.message(
      'Log out of all servers?',
      name: 'logOutOfAllServersQuestion',
      desc: '',
      args: [],
    );
  }

  /// `Log out?`
  String get logOutQuestion {
    return Intl.message('Log out?', name: 'logOutQuestion', desc: '', args: []);
  }

  /// `Log saved`
  String get logSaved {
    return Intl.message('Log saved', name: 'logSaved', desc: '', args: []);
  }

  /// `Look`
  String get look {
    return Intl.message('Look', name: 'look', desc: '', args: []);
  }

  /// `Lyrics text alignment`
  String get lyricsAlignment {
    return Intl.message(
      'Lyrics text alignment',
      name: 'lyricsAlignment',
      desc: '',
      args: [],
    );
  }

  /// `Lyrics text size`
  String get lyricsTextSize {
    return Intl.message(
      'Lyrics text size',
      name: 'lyricsTextSize',
      desc: '',
      args: [],
    );
  }

  /// `Match button colours to the current track`
  String get matchButtonColours {
    return Intl.message(
      'Match button colours to the current track',
      name: 'matchButtonColours',
      desc: '',
      args: [],
    );
  }

  /// `Metadata profile`
  String get metadataProfile {
    return Intl.message(
      'Metadata profile',
      name: 'metadataProfile',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, one{{count} minute} other{{count} minutes}}`
  String minutesLong(int count) {
    return Intl.plural(
      count,
      one: '$count minute',
      other: '$count minutes',
      name: 'minutesLong',
      desc: '',
      args: [count],
    );
  }

  /// `{count} min`
  String minutesShort(int count) {
    return Intl.message(
      '$count min',
      name: 'minutesShort',
      desc: '',
      args: [count],
    );
  }

  /// `All albums`
  String get monitorAllAlbums {
    return Intl.message(
      'All albums',
      name: 'monitorAllAlbums',
      desc: '',
      args: [],
    );
  }

  /// `Future albums`
  String get monitorFutureAlbums {
    return Intl.message(
      'Future albums',
      name: 'monitorFutureAlbums',
      desc: '',
      args: [],
    );
  }

  /// `Nothing`
  String get monitorNothing {
    return Intl.message('Nothing', name: 'monitorNothing', desc: '', args: []);
  }

  /// `Navigation`
  String get navigation {
    return Intl.message('Navigation', name: 'navigation', desc: '', args: []);
  }

  /// `Network`
  String get network {
    return Intl.message('Network', name: 'network', desc: '', args: []);
  }

  /// `Never`
  String get never {
    return Intl.message('Never', name: 'never', desc: '', args: []);
  }

  /// `New artists monitor`
  String get newArtistsMonitor {
    return Intl.message(
      'New artists monitor',
      name: 'newArtistsMonitor',
      desc: '',
      args: [],
    );
  }

  /// `Not connected`
  String get notConnected {
    return Intl.message(
      'Not connected',
      name: 'notConnected',
      desc: '',
      args: [],
    );
  }

  /// `Off`
  String get off {
    return Intl.message('Off', name: 'off', desc: '', args: []);
  }

  /// `Open`
  String get open {
    return Intl.message('Open', name: 'open', desc: '', args: []);
  }

  /// `Per album`
  String get perAlbum {
    return Intl.message('Per album', name: 'perAlbum', desc: '', args: []);
  }

  /// `Per song`
  String get perSong {
    return Intl.message('Per song', name: 'perSong', desc: '', args: []);
  }

  /// `Pins`
  String get pins {
    return Intl.message('Pins', name: 'pins', desc: '', args: []);
  }

  /// `Pins longevity`
  String get pinsLongevity {
    return Intl.message(
      'Pins longevity',
      name: 'pinsLongevity',
      desc: '',
      args: [],
    );
  }

  /// `Auto expire pins to keep it always fresh`
  String get pinsLongevityHint {
    return Intl.message(
      'Auto expire pins to keep it always fresh',
      name: 'pinsLongevityHint',
      desc: '',
      args: [],
    );
  }

  /// `Play 30-second previews`
  String get playPreviews {
    return Intl.message(
      'Play 30-second previews',
      name: 'playPreviews',
      desc: '',
      args: [],
    );
  }

  /// `Previews stream from Deezer, which sees which track you preview.`
  String get playPreviewsHint {
    return Intl.message(
      'Previews stream from Deezer, which sees which track you preview.',
      name: 'playPreviewsHint',
      desc: '',
      args: [],
    );
  }

  /// `Playback`
  String get playback {
    return Intl.message('Playback', name: 'playback', desc: '', args: []);
  }

  /// `Original`
  String get qualityOriginal {
    return Intl.message(
      'Original',
      name: 'qualityOriginal',
      desc: '',
      args: [],
    );
  }

  /// `Quality profile`
  String get qualityProfile {
    return Intl.message(
      'Quality profile',
      name: 'qualityProfile',
      desc: '',
      args: [],
    );
  }

  /// `Queue cache`
  String get queueCache {
    return Intl.message('Queue cache', name: 'queueCache', desc: '', args: []);
  }

  /// `Reading the Lidarr settings…`
  String get readingLidarr {
    return Intl.message(
      'Reading the Lidarr settings…',
      name: 'readingLidarr',
      desc: '',
      args: [],
    );
  }

  /// `Albums ordered by release year, so new music stays visible when older albums are added.`
  String get recentReleasesHint {
    return Intl.message(
      'Albums ordered by release year, so new music stays visible when older albums are added.',
      name: 'recentReleasesHint',
      desc: '',
      args: [],
    );
  }

  /// `Refresh`
  String get refresh {
    return Intl.message('Refresh', name: 'refresh', desc: '', args: []);
  }

  /// `Remote`
  String get remoteAddress {
    return Intl.message('Remote', name: 'remoteAddress', desc: '', args: []);
  }

  /// `A second address for the same server, used when the home address does not answer`
  String get remoteAddressHint {
    return Intl.message(
      'A second address for the same server, used when the home address does not answer',
      name: 'remoteAddressHint',
      desc: '',
      args: [],
    );
  }

  /// `Remove keys`
  String get removeKeys {
    return Intl.message('Remove keys', name: 'removeKeys', desc: '', args: []);
  }

  /// `Remove remote address`
  String get removeRemoteAddress {
    return Intl.message(
      'Remove remote address',
      name: 'removeRemoteAddress',
      desc: '',
      args: [],
    );
  }

  /// `Root folder`
  String get rootFolder {
    return Intl.message('Root folder', name: 'rootFolder', desc: '', args: []);
  }

  /// `Save a copy`
  String get saveCopy {
    return Intl.message('Save a copy', name: 'saveCopy', desc: '', args: []);
  }

  /// `Scrobbling`
  String get scrobbling {
    return Intl.message('Scrobbling', name: 'scrobbling', desc: '', args: []);
  }

  /// `Send the app log`
  String get sendAppLog {
    return Intl.message(
      'Send the app log',
      name: 'sendAppLog',
      desc: '',
      args: [],
    );
  }

  /// `Playback, connections and errors from the last days. It contains your server addresses and song titles.`
  String get sendAppLogHint {
    return Intl.message(
      'Playback, connections and errors from the last days. It contains your server addresses and song titles.',
      name: 'sendAppLogHint',
      desc: '',
      args: [],
    );
  }

  /// `Back`
  String get shortcutBack {
    return Intl.message('Back', name: 'shortcutBack', desc: '', args: []);
  }

  /// `Forward`
  String get shortcutForward {
    return Intl.message('Forward', name: 'shortcutForward', desc: '', args: []);
  }

  /// `Jump to a section`
  String get shortcutJumpToSection {
    return Intl.message(
      'Jump to a section',
      name: 'shortcutJumpToSection',
      desc: '',
      args: [],
    );
  }

  /// `Next song`
  String get shortcutNext {
    return Intl.message('Next song', name: 'shortcutNext', desc: '', args: []);
  }

  /// `Play or pause`
  String get shortcutPlayPause {
    return Intl.message(
      'Play or pause',
      name: 'shortcutPlayPause',
      desc: '',
      args: [],
    );
  }

  /// `Previous song`
  String get shortcutPrevious {
    return Intl.message(
      'Previous song',
      name: 'shortcutPrevious',
      desc: '',
      args: [],
    );
  }

  /// `Search`
  String get shortcutSearch {
    return Intl.message('Search', name: 'shortcutSearch', desc: '', args: []);
  }

  /// `Volume down`
  String get shortcutVolumeDown {
    return Intl.message(
      'Volume down',
      name: 'shortcutVolumeDown',
      desc: '',
      args: [],
    );
  }

  /// `Volume up`
  String get shortcutVolumeUp {
    return Intl.message(
      'Volume up',
      name: 'shortcutVolumeUp',
      desc: '',
      args: [],
    );
  }

  /// `Media keys work when Rondo is in the background.`
  String get shortcutsNote {
    return Intl.message(
      'Media keys work when Rondo is in the background.',
      name: 'shortcutsNote',
      desc: '',
      args: [],
    );
  }

  /// `Media keys work when Rondo is in the background.`
  String get shortcutsNoteMac {
    return Intl.message(
      'Media keys work when Rondo is in the background.',
      name: 'shortcutsNoteMac',
      desc: '',
      args: [],
    );
  }

  /// `Show A–Z index on lists sorted by name`
  String get showLetterIndex {
    return Intl.message(
      'Show A–Z index on lists sorted by name',
      name: 'showLetterIndex',
      desc: '',
      args: [],
    );
  }

  /// `Show offline mode switch`
  String get showOfflineSwitch {
    return Intl.message(
      'Show offline mode switch',
      name: 'showOfflineSwitch',
      desc: '',
      args: [],
    );
  }

  /// `Adds a switch to the sidebar that stops all streaming, downloads and caching.`
  String get showOfflineSwitchHint {
    return Intl.message(
      'Adds a switch to the sidebar that stops all streaming, downloads and caching.',
      name: 'showOfflineSwitchHint',
      desc: '',
      args: [],
    );
  }

  /// `signed out`
  String get signedOut {
    return Intl.message('signed out', name: 'signedOut', desc: '', args: []);
  }

  /// `Source code`
  String get sourceCode {
    return Intl.message('Source code', name: 'sourceCode', desc: '', args: []);
  }

  /// `Songs above the limit are converted by your server. Changes apply from the next song.`
  String get streamQualityNote {
    return Intl.message(
      'Songs above the limit are converted by your server. Changes apply from the next song.',
      name: 'streamQualityNote',
      desc: '',
      args: [],
    );
  }

  /// `Streaming quality`
  String get streamingQuality {
    return Intl.message(
      'Streaming quality',
      name: 'streamingQuality',
      desc: '',
      args: [],
    );
  }

  /// `Questions, problems or ideas? Report as many details as you can.`
  String get supportNote {
    return Intl.message(
      'Questions, problems or ideas? Report as many details as you can.',
      name: 'supportNote',
      desc: '',
      args: [],
    );
  }

  /// `Sync`
  String get sync {
    return Intl.message('Sync', name: 'sync', desc: '', args: []);
  }

  /// `Tint album pages with cover art colours`
  String get tintAlbumPages {
    return Intl.message(
      'Tint album pages with cover art colours',
      name: 'tintAlbumPages',
      desc: '',
      args: [],
    );
  }

  /// `Rondo is up to date`
  String get upToDate {
    return Intl.message(
      'Rondo is up to date',
      name: 'upToDate',
      desc: '',
      args: [],
    );
  }

  /// `Rondo {version} is available`
  String updateAvailable(String version) {
    return Intl.message(
      'Rondo $version is available',
      name: 'updateAvailable',
      desc: '',
      args: [version],
    );
  }

  /// `Updates`
  String get updates {
    return Intl.message('Updates', name: 'updates', desc: '', args: []);
  }

  /// `Use your own keys`
  String get useYourOwnKeys {
    return Intl.message(
      'Use your own keys',
      name: 'useYourOwnKeys',
      desc: '',
      args: [],
    );
  }

  /// `{size} used`
  String usedSize(String size) {
    return Intl.message('$size used', name: 'usedSize', desc: '', args: [size]);
  }

  /// `Using your fanart.tv key`
  String get usingYourFanartKey {
    return Intl.message(
      'Using your fanart.tv key',
      name: 'usingYourFanartKey',
      desc: '',
      args: [],
    );
  }

  /// `Version {version}`
  String versionLabel(String version) {
    return Intl.message(
      'Version $version',
      name: 'versionLabel',
      desc: '',
      args: [version],
    );
  }

  /// `Volume normalization`
  String get volumeNormalization {
    return Intl.message(
      'Volume normalization',
      name: 'volumeNormalization',
      desc: '',
      args: [],
    );
  }

  /// `Uses the ReplayGain values your server reports. Per album keeps the differences inside an album. Not when casting.`
  String get volumeNormalizationHint {
    return Intl.message(
      'Uses the ReplayGain values your server reports. Per album keeps the differences inside an album. Not when casting.',
      name: 'volumeNormalizationHint',
      desc: '',
      args: [],
    );
  }

  /// `While charging`
  String get whileCharging {
    return Intl.message(
      'While charging',
      name: 'whileCharging',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get editButton {
    return Intl.message('Edit', name: 'editButton', desc: '', args: []);
  }

  /// `You will be signed out of every server.`
  String get logOutAllMessage {
    return Intl.message(
      'You will be signed out of every server.',
      name: 'logOutAllMessage',
      desc: '',
      args: [],
    );
  }

  /// `All time`
  String get allTime {
    return Intl.message('All time', name: 'allTime', desc: '', args: []);
  }

  /// `This week`
  String get thisWeek {
    return Intl.message('This week', name: 'thisWeek', desc: '', args: []);
  }

  /// `This month`
  String get thisMonth {
    return Intl.message('This month', name: 'thisMonth', desc: '', args: []);
  }

  /// `This year`
  String get thisYear {
    return Intl.message('This year', name: 'thisYear', desc: '', args: []);
  }

  /// `{count, plural, one{{count} artist} other{{count} artists}}`
  String artistsCount(int count) {
    return Intl.plural(
      count,
      one: '$count artist',
      other: '$count artists',
      name: 'artistsCount',
      desc: '',
      args: [count],
    );
  }

  /// `Busiest: {when}, {count} listens`
  String busiest(String when, String count) {
    return Intl.message(
      'Busiest: $when, $count listens',
      name: 'busiest',
      desc: '',
      args: [when, count],
    );
  }

  /// `By weekday and hour`
  String get byWeekdayAndHour {
    return Intl.message(
      'By weekday and hour',
      name: 'byWeekdayAndHour',
      desc: '',
      args: [],
    );
  }

  /// `{change} vs {period}`
  String changeVs(String change, String period) {
    return Intl.message(
      '$change vs $period',
      name: 'changeVs',
      desc: '',
      args: [change, period],
    );
  }

  /// `Connect ListenBrainz to see your stats`
  String get connectListenBrainzForStats {
    return Intl.message(
      'Connect ListenBrainz to see your stats',
      name: 'connectListenBrainzForStats',
      desc: '',
      args: [],
    );
  }

  /// `Rondo sends what you play to ListenBrainz, which counts your top artists, albums and songs.`
  String get connectListenBrainzForStatsMessage {
    return Intl.message(
      'Rondo sends what you play to ListenBrainz, which counts your top artists, albums and songs.',
      name: 'connectListenBrainzForStatsMessage',
      desc: '',
      args: [],
    );
  }

  /// `Could not load your stats`
  String get couldNotLoadStats {
    return Intl.message(
      'Could not load your stats',
      name: 'couldNotLoadStats',
      desc: '',
      args: [],
    );
  }

  /// `{count} days ago`
  String daysAgo(int count) {
    return Intl.message(
      '$count days ago',
      name: 'daysAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count} h ago`
  String hoursAgo(int count) {
    return Intl.message(
      '$count h ago',
      name: 'hoursAgo',
      desc: '',
      args: [count],
    );
  }

  /// `{count} min ago`
  String minutesAgo(int count) {
    return Intl.message(
      '$count min ago',
      name: 'minutesAgo',
      desc: '',
      args: [count],
    );
  }

  /// `just now`
  String get justNow {
    return Intl.message('just now', name: 'justNow', desc: '', args: []);
  }

  /// `yesterday`
  String get yesterday {
    return Intl.message('yesterday', name: 'yesterday', desc: '', args: []);
  }

  /// `last week`
  String get lastWeek {
    return Intl.message('last week', name: 'lastWeek', desc: '', args: []);
  }

  /// `{estimated} of {total} listens had no track length; each counts as a typical song.`
  String estimatedListens(String estimated, String total) {
    return Intl.message(
      '$estimated of $total listens had no track length; each counts as a typical song.',
      name: 'estimatedListens',
      desc: '',
      args: [estimated, total],
    );
  }

  /// `{count, plural, one{from 1 country} other{from {count} countries}}`
  String fromCountries(int count) {
    return Intl.plural(
      count,
      one: 'from 1 country',
      other: 'from $count countries',
      name: 'fromCountries',
      desc: '',
      args: [count],
    );
  }

  /// `Less`
  String get less {
    return Intl.message('Less', name: 'less', desc: '', args: []);
  }

  /// `More`
  String get more {
    return Intl.message('More', name: 'more', desc: '', args: []);
  }

  /// `ListenBrainz could not be reached. Try again later.`
  String get listenBrainzUnreachable {
    return Intl.message(
      'ListenBrainz could not be reached. Try again later.',
      name: 'listenBrainzUnreachable',
      desc: '',
      args: [],
    );
  }

  /// `Listening activity`
  String get listeningActivity {
    return Intl.message(
      'Listening activity',
      name: 'listeningActivity',
      desc: '',
      args: [],
    );
  }

  /// `Listens`
  String get listens {
    return Intl.message('Listens', name: 'listens', desc: '', args: []);
  }

  /// `{count, plural, one{{count} listen} other{{count} listens}}`
  String listensCount(int count) {
    return Intl.plural(
      count,
      one: '$count listen',
      other: '$count listens',
      name: 'listensCount',
      desc: '',
      args: [count],
    );
  }

  /// `Listens per day, {month}`
  String listensPerDayIn(String month) {
    return Intl.message(
      'Listens per day, $month',
      name: 'listensPerDayIn',
      desc: '',
      args: [month],
    );
  }

  /// `Listens per day, this week`
  String get listensPerDayThisWeek {
    return Intl.message(
      'Listens per day, this week',
      name: 'listensPerDayThisWeek',
      desc: '',
      args: [],
    );
  }

  /// `Listens per month, {year}`
  String listensPerMonthIn(String year) {
    return Intl.message(
      'Listens per month, $year',
      name: 'listensPerMonthIn',
      desc: '',
      args: [year],
    );
  }

  /// `Listens per year`
  String get listensPerYear {
    return Intl.message(
      'Listens per year',
      name: 'listensPerYear',
      desc: '',
      args: [],
    );
  }

  /// `No stats for this period yet`
  String get noStatsYet {
    return Intl.message(
      'No stats for this period yet',
      name: 'noStatsYet',
      desc: '',
      args: [],
    );
  }

  /// `ListenBrainz calculates stats about once a day. Check back tomorrow, or pick a longer period.`
  String get noStatsYetMessage {
    return Intl.message(
      'ListenBrainz calculates stats about once a day. Check back tomorrow, or pick a longer period.',
      name: 'noStatsYetMessage',
      desc: '',
      args: [],
    );
  }

  /// `None of these songs are in your library`
  String get noTopSongsInLibrary {
    return Intl.message(
      'None of these songs are in your library',
      name: 'noTopSongsInLibrary',
      desc: '',
      args: [],
    );
  }

  /// `Open ListenBrainz`
  String get openListenBrainz {
    return Intl.message(
      'Open ListenBrainz',
      name: 'openListenBrainz',
      desc: '',
      args: [],
    );
  }

  /// `Other`
  String get other {
    return Intl.message('Other', name: 'other', desc: '', args: []);
  }

  /// `Peak: {when}`
  String peak(String when) {
    return Intl.message('Peak: $when', name: 'peak', desc: '', args: [when]);
  }

  /// `Play all`
  String get playAll {
    return Intl.message('Play all', name: 'playAll', desc: '', args: []);
  }

  /// `Refresh stats`
  String get refreshStats {
    return Intl.message(
      'Refresh stats',
      name: 'refreshStats',
      desc: '',
      args: [],
    );
  }

  /// `Show all {count}`
  String showAllCount(int count) {
    return Intl.message(
      'Show all $count',
      name: 'showAllCount',
      desc: '',
      args: [count],
    );
  }

  /// `Show less`
  String get showLess {
    return Intl.message('Show less', name: 'showLess', desc: '', args: []);
  }

  /// `ListenBrainz updates these stats about once a day. Scrobbling is on in Settings › Integrations.`
  String get statsFooterConnected {
    return Intl.message(
      'ListenBrainz updates these stats about once a day. Scrobbling is on in Settings › Integrations.',
      name: 'statsFooterConnected',
      desc: '',
      args: [],
    );
  }

  /// `ListenBrainz updates these stats about once a day. Reconnect in Settings › Integrations to keep scrobbling.`
  String get statsFooterReconnect {
    return Intl.message(
      'ListenBrainz updates these stats about once a day. Reconnect in Settings › Integrations to keep scrobbling.',
      name: 'statsFooterReconnect',
      desc: '',
      args: [],
    );
  }

  /// `Top albums`
  String get topAlbums {
    return Intl.message('Top albums', name: 'topAlbums', desc: '', args: []);
  }

  /// `Top artists`
  String get topArtists {
    return Intl.message('Top artists', name: 'topArtists', desc: '', args: []);
  }

  /// `Top songs`
  String get topSongs {
    return Intl.message('Top songs', name: 'topSongs', desc: '', args: []);
  }

  /// `updated {ago}`
  String updatedAgo(String ago) {
    return Intl.message(
      'updated $ago',
      name: 'updatedAgo',
      desc: '',
      args: [ago],
    );
  }

  /// `When you listen`
  String get whenYouListen {
    return Intl.message(
      'When you listen',
      name: 'whenYouListen',
      desc: '',
      args: [],
    );
  }

  /// `Where your artists are from`
  String get whereArtistsAreFrom {
    return Intl.message(
      'Where your artists are from',
      name: 'whereArtistsAreFrom',
      desc: '',
      args: [],
    );
  }

  /// `You're offline`
  String get youAreOffline {
    return Intl.message(
      'You\'re offline',
      name: 'youAreOffline',
      desc: '',
      args: [],
    );
  }

  /// `System default`
  String get systemDefaultOutput {
    return Intl.message(
      'System default',
      name: 'systemDefaultOutput',
      desc: '',
      args: [],
    );
  }

  /// `This computer`
  String get thisComputer {
    return Intl.message(
      'This computer',
      name: 'thisComputer',
      desc: '',
      args: [],
    );
  }

  /// `{output} · change output`
  String outputAndChange(String output) {
    return Intl.message(
      '$output · change output',
      name: 'outputAndChange',
      desc: '',
      args: [output],
    );
  }

  /// `Change output`
  String get changeOutput {
    return Intl.message(
      'Change output',
      name: 'changeOutput',
      desc: '',
      args: [],
    );
  }

  /// `On your network`
  String get onYourNetwork {
    return Intl.message(
      'On your network',
      name: 'onYourNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Beta`
  String get beta {
    return Intl.message('Beta', name: 'beta', desc: '', args: []);
  }

  /// `No DLNA devices found on this network.`
  String get noDlnaDevices {
    return Intl.message(
      'No DLNA devices found on this network.',
      name: 'noDlnaDevices',
      desc: '',
      args: [],
    );
  }

  /// `Add {name} to the group`
  String addToGroup(String name) {
    return Intl.message(
      'Add $name to the group',
      name: 'addToGroup',
      desc: '',
      args: [name],
    );
  }

  /// `Remove {name} from the group`
  String removeFromGroup(String name) {
    return Intl.message(
      'Remove $name from the group',
      name: 'removeFromGroup',
      desc: '',
      args: [name],
    );
  }

  /// `DLNA · speaker group`
  String get dlnaSpeakerGroup {
    return Intl.message(
      'DLNA · speaker group',
      name: 'dlnaSpeakerGroup',
      desc: '',
      args: [],
    );
  }

  /// `Group volume`
  String get groupVolume {
    return Intl.message(
      'Group volume',
      name: 'groupVolume',
      desc: '',
      args: [],
    );
  }

  /// `Playing on {device}`
  String playingOn(String device) {
    return Intl.message(
      'Playing on $device',
      name: 'playingOn',
      desc: '',
      args: [device],
    );
  }

  /// `Show Rondo`
  String get showRondo {
    return Intl.message('Show Rondo', name: 'showRondo', desc: '', args: []);
  }

  /// `Quit Rondo`
  String get quitRondo {
    return Intl.message('Quit Rondo', name: 'quitRondo', desc: '', args: []);
  }

  /// `Open Rondo`
  String get openRondo {
    return Intl.message('Open Rondo', name: 'openRondo', desc: '', args: []);
  }

  /// `Keep mini player on top`
  String get keepMiniOnTop {
    return Intl.message(
      'Keep mini player on top',
      name: 'keepMiniOnTop',
      desc: '',
      args: [],
    );
  }

  /// `Window`
  String get window {
    return Intl.message('Window', name: 'window', desc: '', args: []);
  }

  /// `When I close the window`
  String get whenICloseTheWindow {
    return Intl.message(
      'When I close the window',
      name: 'whenICloseTheWindow',
      desc: '',
      args: [],
    );
  }

  /// `Keep playing in tray`
  String get keepPlayingInTray {
    return Intl.message(
      'Keep playing in tray',
      name: 'keepPlayingInTray',
      desc: '',
      args: [],
    );
  }

  /// `Quit`
  String get quitApp {
    return Intl.message('Quit', name: 'quitApp', desc: '', args: []);
  }

  /// `Open Rondo when I sign in to this computer`
  String get openAtLogin {
    return Intl.message(
      'Open Rondo when I sign in to this computer',
      name: 'openAtLogin',
      desc: '',
      args: [],
    );
  }

  /// `Start minimised`
  String get startMinimised {
    return Intl.message(
      'Start minimised',
      name: 'startMinimised',
      desc: '',
      args: [],
    );
  }

  /// `Opens in the tray, without the window`
  String get startMinimisedHint {
    return Intl.message(
      'Opens in the tray, without the window',
      name: 'startMinimisedHint',
      desc: '',
      args: [],
    );
  }

  /// `Title bar`
  String get titleBar {
    return Intl.message('Title bar', name: 'titleBar', desc: '', args: []);
  }

  /// `Linux only: use your desktop's own title bar`
  String get titleBarHint {
    return Intl.message(
      'Linux only: use your desktop\'s own title bar',
      name: 'titleBarHint',
      desc: '',
      args: [],
    );
  }

  /// `System`
  String get system {
    return Intl.message('System', name: 'system', desc: '', args: []);
  }

  /// `Show in system media controls`
  String get showInSystemMediaControls {
    return Intl.message(
      'Show in system media controls',
      name: 'showInSystemMediaControls',
      desc: '',
      args: [],
    );
  }

  /// `macOS Now Playing, Windows media overlay, Linux MPRIS. Media keys reach Rondo through them. Applies after a restart.`
  String get systemMediaControlsHint {
    return Intl.message(
      'macOS Now Playing, Windows media overlay, Linux MPRIS. Media keys reach Rondo through them. Applies after a restart.',
      name: 'systemMediaControlsHint',
      desc: '',
      args: [],
    );
  }

  /// `Notify when the song changes`
  String get notifySongChanges {
    return Intl.message(
      'Notify when the song changes',
      name: 'notifySongChanges',
      desc: '',
      args: [],
    );
  }

  /// `Closing quits Rondo while your desktop shows no tray icons.`
  String get noTrayHint {
    return Intl.message(
      'Closing quits Rondo while your desktop shows no tray icons.',
      name: 'noTrayHint',
      desc: '',
      args: [],
    );
  }

  /// `Version {version} is available`
  String versionIsAvailable(String version) {
    return Intl.message(
      'Version $version is available',
      name: 'versionIsAvailable',
      desc: '',
      args: [version],
    );
  }

  /// `No Cast or DLNA devices found on this network.`
  String get noCastOrDlnaDevices {
    return Intl.message(
      'No Cast or DLNA devices found on this network.',
      name: 'noCastOrDlnaDevices',
      desc: '',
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
  String get library {
    return Intl.message(
      'Library',
      name: 'library',
      desc: 'Section with all albums, artists, playlists, songs and genres.',
      args: [],
    );
  }

  /// `Journal`
  String get journal {
    return Intl.message(
      'Journal',
      name: 'journal',
      desc: 'Section with the listening history and statistics.',
      args: [],
    );
  }

  /// `Unpin`
  String get unpin {
    return Intl.message('Unpin', name: 'unpin', desc: '', args: []);
  }

  /// `Open`
  String get openPin {
    return Intl.message('Open', name: 'openPin', desc: '', args: []);
  }

  /// `Find an album, artist or playlist`
  String get findToPin {
    return Intl.message(
      'Find an album, artist or playlist',
      name: 'findToPin',
      desc: 'Hint of the search field in the Pin something dialog.',
      args: [],
    );
  }

  /// `Nothing found to pin.`
  String get nothingToPin {
    return Intl.message(
      'Nothing found to pin.',
      name: 'nothingToPin',
      desc: '',
      args: [],
    );
  }

  /// `Type a name to search your library.`
  String get typeToPin {
    return Intl.message(
      'Type a name to search your library.',
      name: 'typeToPin',
      desc: '',
      args: [],
    );
  }

  /// `Servers`
  String get servers {
    return Intl.message('Servers', name: 'servers', desc: '', args: []);
  }

  /// `Libraries on {name}`
  String librariesOn(Object name) {
    return Intl.message(
      'Libraries on $name',
      name: 'librariesOn',
      desc: 'Label above the libraries of a server.',
      args: [name],
    );
  }

  /// `Signed out`
  String get serverSignedOut {
    return Intl.message(
      'Signed out',
      name: 'serverSignedOut',
      desc: '',
      args: [],
    );
  }

  /// `Play only what’s on this computer`
  String get offlineSwitchHint {
    return Intl.message(
      'Play only what’s on this computer',
      name: 'offlineSwitchHint',
      desc: 'Second line of the Offline switch.',
      args: [],
    );
  }

  /// `Could not open “{name}”`
  String couldNotOpen(Object name) {
    return Intl.message(
      'Could not open “$name”',
      name: 'couldNotOpen',
      desc: 'Notice when an item\'s page can\'t be opened.',
      args: [name],
    );
  }

  /// `Drift`
  String get drift {
    return Intl.message('Drift', name: 'drift', desc: '', args: []);
  }

  /// `Music from all over your library`
  String get driftIdle {
    return Intl.message(
      'Music from all over your library',
      name: 'driftIdle',
      desc: '',
      args: [],
    );
  }

  /// `Press play and it starts.`
  String get driftIdleHint {
    return Intl.message(
      'Press play and it starts.',
      name: 'driftIdleHint',
      desc: '',
      args: [],
    );
  }

  /// `Could not start playing`
  String get couldNotStartDrift {
    return Intl.message(
      'Could not start playing',
      name: 'couldNotStartDrift',
      desc: '',
      args: [],
    );
  }

  /// `Where you left off`
  String get whereYouLeftOff {
    return Intl.message(
      'Where you left off',
      name: 'whereYouLeftOff',
      desc: '',
      args: [],
    );
  }

  /// `{place}, {time} left`
  String placeAndLeft(Object place, Object time) {
    return Intl.message(
      '$place, $time left',
      name: 'placeAndLeft',
      desc: '',
      args: [place, time],
    );
  }

  /// `Go on with {name}. {place}`
  String goOnWith(Object name, Object place) {
    return Intl.message(
      'Go on with $name. $place',
      name: 'goOnWith',
      desc: '',
      args: [name, place],
    );
  }

  /// `{hours} h {minutes} min`
  String hoursMinutes(Object hours, Object minutes) {
    return Intl.message(
      '$hours h $minutes min',
      name: 'hoursMinutes',
      desc: '',
      args: [hours, minutes],
    );
  }

  /// `{minutes} min`
  String minutesOnly(Object minutes) {
    return Intl.message(
      '$minutes min',
      name: 'minutesOnly',
      desc: '',
      args: [minutes],
    );
  }

  /// `Arrange Home`
  String get arrangeHome {
    return Intl.message(
      'Arrange Home',
      name: 'arrangeHome',
      desc: '',
      args: [],
    );
  }

  /// `Drag to change the order. Rows you turn off stay out of the way.`
  String get arrangeHomeHint {
    return Intl.message(
      'Drag to change the order. Rows you turn off stay out of the way.',
      name: 'arrangeHomeHint',
      desc: '',
      args: [],
    );
  }

  /// `Always first`
  String get alwaysFirst {
    return Intl.message(
      'Always first',
      name: 'alwaysFirst',
      desc: '',
      args: [],
    );
  }

  /// `The last two albums you didn’t finish`
  String get leftOffHint {
    return Intl.message(
      'The last two albums you didn’t finish',
      name: 'leftOffHint',
      desc: '',
      args: [],
    );
  }

  /// `Move {name}`
  String moveRow(Object name) {
    return Intl.message('Move $name', name: 'moveRow', desc: '', args: [name]);
  }

  /// `Put it back as it was`
  String get putHomeBack {
    return Intl.message(
      'Put it back as it was',
      name: 'putHomeBack',
      desc: '',
      args: [],
    );
  }

  /// `Show {name}`
  String showOnHomeLabel(Object name) {
    return Intl.message(
      'Show $name',
      name: 'showOnHomeLabel',
      desc: '',
      args: [name],
    );
  }

  /// `Released {date}`
  String releasedOn(Object date) {
    return Intl.message(
      'Released $date',
      name: 'releasedOn',
      desc: '',
      args: [date],
    );
  }

  /// `Empty playlist`
  String get emptyPlaylist {
    return Intl.message(
      'Empty playlist',
      name: 'emptyPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Playlist with rules`
  String get playlistWithRules {
    return Intl.message(
      'Playlist with rules',
      name: 'playlistWithRules',
      desc: '',
      args: [],
    );
  }

  /// `From the queue`
  String get fromTheQueue {
    return Intl.message(
      'From the queue',
      name: 'fromTheQueue',
      desc: '',
      args: [],
    );
  }

  /// `Covers`
  String get covers {
    return Intl.message('Covers', name: 'covers', desc: '', args: []);
  }

  /// `Keep themselves up to date`
  String get keepUpToDate {
    return Intl.message(
      'Keep themselves up to date',
      name: 'keepUpToDate',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 album} other{{number} albums}}`
  String countAlbums(num count, Object number) {
    return Intl.plural(
      count,
      one: '1 album',
      other: '$number albums',
      name: 'countAlbums',
      desc: '',
      args: [count, number],
    );
  }

  /// `{count, plural, =1{1 artist} other{{number} artists}}`
  String countArtists(num count, Object number) {
    return Intl.plural(
      count,
      one: '1 artist',
      other: '$number artists',
      name: 'countArtists',
      desc: '',
      args: [count, number],
    );
  }

  /// `{count, plural, =1{1 playlist} other{{number} playlists}}`
  String countPlaylists(num count, Object number) {
    return Intl.plural(
      count,
      one: '1 playlist',
      other: '$number playlists',
      name: 'countPlaylists',
      desc: '',
      args: [count, number],
    );
  }

  /// `{count, plural, =1{1 song} other{{number} songs}}`
  String countSongs(num count, Object number) {
    return Intl.plural(
      count,
      one: '1 song',
      other: '$number songs',
      name: 'countSongs',
      desc: '',
      args: [count, number],
    );
  }

  /// `{count, plural, =1{1 genre} other{{number} genres}}`
  String countGenres(num count, Object number) {
    return Intl.plural(
      count,
      one: '1 genre',
      other: '$number genres',
      name: 'countGenres',
      desc: '',
      args: [count, number],
    );
  }

  /// `Format`
  String get format {
    return Intl.message('Format', name: 'format', desc: '', args: []);
  }

  /// `Time`
  String get time {
    return Intl.message('Time', name: 'time', desc: '', args: []);
  }

  /// `Pin`
  String get pinToSidebar {
    return Intl.message('Pin', name: 'pinToSidebar', desc: '', args: []);
  }

  /// `Change the rules`
  String get changeTheRules {
    return Intl.message(
      'Change the rules',
      name: 'changeTheRules',
      desc: '',
      args: [],
    );
  }

  /// `My order`
  String get myOrder {
    return Intl.message('My order', name: 'myOrder', desc: '', args: []);
  }

  /// `{count, plural, =1{1 album in your library} other{{count} albums in your library}}`
  String albumsInLibrary(num count) {
    return Intl.plural(
      count,
      one: '1 album in your library',
      other: '$count albums in your library',
      name: 'albumsInLibrary',
      desc: '',
      args: [count],
    );
  }

  /// `Play the lot`
  String get playTheLot {
    return Intl.message('Play the lot', name: 'playTheLot', desc: '', args: []);
  }

  /// `Mix`
  String get mix {
    return Intl.message('Mix', name: 'mix', desc: '', args: []);
  }

  /// `You play these most`
  String get youPlayTheseMost {
    return Intl.message(
      'You play these most',
      name: 'youPlayTheseMost',
      desc: '',
      args: [],
    );
  }

  /// `Missing {count}`
  String missingCount(Object count) {
    return Intl.message(
      'Missing $count',
      name: 'missingCount',
      desc: '',
      args: [count],
    );
  }

  /// `playing now`
  String get playingNowLower {
    return Intl.message(
      'playing now',
      name: 'playingNowLower',
      desc: '',
      args: [],
    );
  }

  /// `Similar, in your library`
  String get similarInLibrary {
    return Intl.message(
      'Similar, in your library',
      name: 'similarInLibrary',
      desc: '',
      args: [],
    );
  }

  /// `Keep the download?`
  String get keepTheDownload {
    return Intl.message(
      'Keep the download?',
      name: 'keepTheDownload',
      desc: '',
      args: [],
    );
  }

  /// `Playlists that update every time change whenever you open them, so their download can't be kept up to date. Keep the songs of “{name}” that are on this computer now, or remove them.`
  String keepTheDownloadHint(Object name) {
    return Intl.message(
      'Playlists that update every time change whenever you open them, so their download can\'t be kept up to date. Keep the songs of “$name” that are on this computer now, or remove them.',
      name: 'keepTheDownloadHint',
      desc: '',
      args: [name],
    );
  }

  /// `Keep download`
  String get keepDownload {
    return Intl.message(
      'Keep download',
      name: 'keepDownload',
      desc: '',
      args: [],
    );
  }

  /// `A playlist in these rules already uses this one.`
  String get rulesUseThisPlaylist {
    return Intl.message(
      'A playlist in these rules already uses this one.',
      name: 'rulesUseThisPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Some rules are incomplete.`
  String get rulesIncomplete {
    return Intl.message(
      'Some rules are incomplete.',
      name: 'rulesIncomplete',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't save the playlist. Try again.`
  String get couldNotSaveRules {
    return Intl.message(
      'Couldn\'t save the playlist. Try again.',
      name: 'couldNotSaveRules',
      desc: '',
      args: [],
    );
  }

  /// `Start from`
  String get startFrom {
    return Intl.message('Start from', name: 'startFrom', desc: '', args: []);
  }

  /// `Rule`
  String get addRule {
    return Intl.message('Rule', name: 'addRule', desc: '', args: []);
  }

  /// `Group of rules`
  String get groupOfRules {
    return Intl.message(
      'Group of rules',
      name: 'groupOfRules',
      desc: '',
      args: [],
    );
  }

  /// `Highest first`
  String get highestFirst {
    return Intl.message(
      'Highest first',
      name: 'highestFirst',
      desc: '',
      args: [],
    );
  }

  /// `Lowest first`
  String get lowestFirst {
    return Intl.message(
      'Lowest first',
      name: 'lowestFirst',
      desc: '',
      args: [],
    );
  }

  /// `Direction`
  String get direction {
    return Intl.message('Direction', name: 'direction', desc: '', args: []);
  }

  /// `At most`
  String get atMost {
    return Intl.message('At most', name: 'atMost', desc: '', args: []);
  }

  /// `No limit`
  String get noLimit {
    return Intl.message('No limit', name: 'noLimit', desc: '', args: []);
  }

  /// `Songs from one artist`
  String get fromOneArtist {
    return Intl.message(
      'Songs from one artist',
      name: 'fromOneArtist',
      desc: '',
      args: [],
    );
  }

  /// `Add a rule to see which songs match.`
  String get addRuleToSee {
    return Intl.message(
      'Add a rule to see which songs match.',
      name: 'addRuleToSee',
      desc: '',
      args: [],
    );
  }

  /// `Finish the marked rules to see which songs match.`
  String get finishRulesToSee {
    return Intl.message(
      'Finish the marked rules to see which songs match.',
      name: 'finishRulesToSee',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 song matches now} other{{count} songs match now}}`
  String songsMatchNow(num count) {
    return Intl.plural(
      count,
      one: '1 song matches now',
      other: '$count songs match now',
      name: 'songsMatchNow',
      desc: '',
      args: [count],
    );
  }

  /// `At least {count} songs match now`
  String atLeastMatchNow(Object count) {
    return Intl.message(
      'At least $count songs match now',
      name: 'atLeastMatchNow',
      desc: '',
      args: [count],
    );
  }

  /// `{count} kept`
  String songsKept(Object count) {
    return Intl.message(
      '$count kept',
      name: 'songsKept',
      desc: '',
      args: [count],
    );
  }

  /// `Checking your library…`
  String get checkingLibrary {
    return Intl.message(
      'Checking your library…',
      name: 'checkingLibrary',
      desc: '',
      args: [],
    );
  }

  /// `Checked {count} songs…`
  String checkedSongs(Object count) {
    return Intl.message(
      'Checked $count songs…',
      name: 'checkedSongs',
      desc: '',
      args: [count],
    );
  }

  /// `Couldn't check the library. Try again later.`
  String get couldNotCheckLibrary {
    return Intl.message(
      'Couldn\'t check the library. Try again later.',
      name: 'couldNotCheckLibrary',
      desc: '',
      args: [],
    );
  }

  /// `Songs that match`
  String get songsThatMatch {
    return Intl.message(
      'Songs that match',
      name: 'songsThatMatch',
      desc: '',
      args: [],
    );
  }

  /// `all`
  String get matchAll {
    return Intl.message('all', name: 'matchAll', desc: '', args: []);
  }

  /// `any`
  String get matchAny {
    return Intl.message('any', name: 'matchAny', desc: '', args: []);
  }

  /// `of these`
  String get ofThese {
    return Intl.message('of these', name: 'ofThese', desc: '', args: []);
  }

  /// `Remove this group`
  String get removeGroup {
    return Intl.message(
      'Remove this group',
      name: 'removeGroup',
      desc: '',
      args: [],
    );
  }

  /// `Remove this rule`
  String get removeRule {
    return Intl.message(
      'Remove this rule',
      name: 'removeRule',
      desc: '',
      args: [],
    );
  }

  /// `What to look at`
  String get ruleField {
    return Intl.message(
      'What to look at',
      name: 'ruleField',
      desc: '',
      args: [],
    );
  }

  /// `How to compare`
  String get ruleTest {
    return Intl.message('How to compare', name: 'ruleTest', desc: '', args: []);
  }

  /// `Value for {field}`
  String valueFor(Object field) {
    return Intl.message(
      'Value for $field',
      name: 'valueFor',
      desc: '',
      args: [field],
    );
  }

  /// `and`
  String get and {
    return Intl.message('and', name: 'and', desc: '', args: []);
  }

  /// `{count, plural, =1{1 star} other{{count} stars}}`
  String starCount(num count) {
    return Intl.plural(
      count,
      one: '1 star',
      other: '$count stars',
      name: 'starCount',
      desc: '',
      args: [count],
    );
  }

  /// `times in the last`
  String get timesInTheLast {
    return Intl.message(
      'times in the last',
      name: 'timesInTheLast',
      desc: '',
      args: [],
    );
  }

  /// `Days, weeks or months`
  String get periodUnit {
    return Intl.message(
      'Days, weeks or months',
      name: 'periodUnit',
      desc: '',
      args: [],
    );
  }

  /// `Choose…`
  String get choose {
    return Intl.message('Choose…', name: 'choose', desc: '', args: []);
  }

  /// `Couldn't load the list.`
  String get couldNotLoadList {
    return Intl.message(
      'Couldn\'t load the list.',
      name: 'couldNotLoadList',
      desc: '',
      args: [],
    );
  }

  /// `This playlist has no songs yet.`
  String get playlistHasNoSongs {
    return Intl.message(
      'This playlist has no songs yet.',
      name: 'playlistHasNoSongs',
      desc: '',
      args: [],
    );
  }

  /// `min`
  String get minutesUnit {
    return Intl.message('min', name: 'minutesUnit', desc: '', args: []);
  }

  /// `Minutes`
  String get minutesWord {
    return Intl.message('Minutes', name: 'minutesWord', desc: '', args: []);
  }

  /// `Search`
  String get searchWord {
    return Intl.message('Search', name: 'searchWord', desc: '', args: []);
  }

  /// `Done`
  String get done {
    return Intl.message('Done', name: 'done', desc: '', args: []);
  }

  /// `Nothing found.`
  String get nothingFound {
    return Intl.message(
      'Nothing found.',
      name: 'nothingFound',
      desc: '',
      args: [],
    );
  }

  /// `Cover for {name}`
  String coverFor(Object name) {
    return Intl.message(
      'Cover for $name',
      name: 'coverFor',
      desc: '',
      args: [name],
    );
  }

  /// `Surprise me`
  String get surpriseMe {
    return Intl.message('Surprise me', name: 'surpriseMe', desc: '', args: []);
  }

  /// `Use the four covers`
  String get useTheFourCovers {
    return Intl.message(
      'Use the four covers',
      name: 'useTheFourCovers',
      desc: '',
      args: [],
    );
  }

  /// `Use this cover`
  String get useThisCover {
    return Intl.message(
      'Use this cover',
      name: 'useThisCover',
      desc: '',
      args: [],
    );
  }

  /// `Letters`
  String get coverLetters {
    return Intl.message('Letters', name: 'coverLetters', desc: '', args: []);
  }

  /// `Where it sits`
  String get whereItSits {
    return Intl.message(
      'Where it sits',
      name: 'whereItSits',
      desc: '',
      args: [],
    );
  }

  /// `Middle`
  String get coverMiddle {
    return Intl.message('Middle', name: 'coverMiddle', desc: '', args: []);
  }

  /// `No title`
  String get noTitle {
    return Intl.message('No title', name: 'noTitle', desc: '', args: []);
  }

  /// `{songs}, {time} left`
  String songsAndTimeLeft(Object songs, Object time) {
    return Intl.message(
      '$songs, $time left',
      name: 'songsAndTimeLeft',
      desc: '',
      args: [songs, time],
    );
  }

  /// `Follows the song`
  String get lyricsFollow {
    return Intl.message(
      'Follows the song',
      name: 'lyricsFollow',
      desc: '',
      args: [],
    );
  }

  /// `Undo`
  String get undo {
    return Intl.message('Undo', name: 'undo', desc: '', args: []);
  }

  /// `Follows the song, from your server`
  String get lyricsFollowServer {
    return Intl.message(
      'Follows the song, from your server',
      name: 'lyricsFollowServer',
      desc: '',
      args: [],
    );
  }

  /// `Follows the song, from LRCLIB`
  String get lyricsFollowLrclib {
    return Intl.message(
      'Follows the song, from LRCLIB',
      name: 'lyricsFollowLrclib',
      desc: '',
      args: [],
    );
  }

  /// `Follows the song, saved with the download`
  String get lyricsFollowDownload {
    return Intl.message(
      'Follows the song, saved with the download',
      name: 'lyricsFollowDownload',
      desc: '',
      args: [],
    );
  }

  /// `{bits} bit`
  String infoBits(Object bits) {
    return Intl.message('$bits bit', name: 'infoBits', desc: '', args: [bits]);
  }

  /// `Loudness`
  String get infoLoudness {
    return Intl.message('Loudness', name: 'infoLoudness', desc: '', args: []);
  }

  /// `Plays from`
  String get infoPlaysFrom {
    return Intl.message(
      'Plays from',
      name: 'infoPlaysFrom',
      desc: '',
      args: [],
    );
  }

  /// `This computer, saved copy`
  String get infoFromComputer {
    return Intl.message(
      'This computer, saved copy',
      name: 'infoFromComputer',
      desc: '',
      args: [],
    );
  }

  /// `Your server`
  String get infoFromServer {
    return Intl.message(
      'Your server',
      name: 'infoFromServer',
      desc: '',
      args: [],
    );
  }

  /// `On your server`
  String get infoOnServer {
    return Intl.message(
      'On your server',
      name: 'infoOnServer',
      desc: '',
      args: [],
    );
  }

  /// `Played`
  String get infoPlayed {
    return Intl.message('Played', name: 'infoPlayed', desc: '', args: []);
  }

  /// `{count, plural, =0{Never} =1{Once} other{{count} times}}`
  String timesPlayed(num count) {
    return Intl.plural(
      count,
      zero: 'Never',
      one: 'Once',
      other: '$count times',
      name: 'timesPlayed',
      desc: '',
      args: [count],
    );
  }

  /// `You hear the original.`
  String get hearOriginal {
    return Intl.message(
      'You hear the original.',
      name: 'hearOriginal',
      desc: '',
      args: [],
    );
  }

  /// `Rondo plays the file as it is.`
  String get hearOriginalHint {
    return Intl.message(
      'Rondo plays the file as it is.',
      name: 'hearOriginalHint',
      desc: '',
      args: [],
    );
  }

  /// `You hear {format}.`
  String hearConverted(Object format) {
    return Intl.message(
      'You hear $format.',
      name: 'hearConverted',
      desc: '',
      args: [format],
    );
  }

  /// `Your server converts the file before it sends it. Settings, Sound, chooses when.`
  String get hearConvertedHint {
    return Intl.message(
      'Your server converts the file before it sends it. Settings, Sound, chooses when.',
      name: 'hearConvertedHint',
      desc: '',
      args: [],
    );
  }

  /// `{format}, from this computer`
  String formatFromComputer(Object format) {
    return Intl.message(
      '$format, from this computer',
      name: 'formatFromComputer',
      desc: '',
      args: [format],
    );
  }

  /// `{format}, from your server`
  String formatFromServer(Object format) {
    return Intl.message(
      '$format, from your server',
      name: 'formatFromServer',
      desc: '',
      args: [format],
    );
  }

  /// `minutes`
  String get sleepMinutesUnit {
    return Intl.message(
      'minutes',
      name: 'sleepMinutesUnit',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{song} other{songs}}`
  String sleepSongsUnit(num count) {
    return Intl.plural(
      count,
      one: 'song',
      other: 'songs',
      name: 'sleepSongsUnit',
      desc: '',
      args: [count],
    );
  }

  /// `Stops at {time}`
  String sleepWillStopAt(Object time) {
    return Intl.message(
      'Stops at $time',
      name: 'sleepWillStopAt',
      desc: '',
      args: [time],
    );
  }

  /// `{time} from now`
  String sleepFromNow(Object time) {
    return Intl.message(
      '$time from now',
      name: 'sleepFromNow',
      desc: '',
      args: [time],
    );
  }

  /// `When this song ends`
  String get sleepWhenSongEnds {
    return Intl.message(
      'When this song ends',
      name: 'sleepWhenSongEnds',
      desc: '',
      args: [],
    );
  }

  /// `When the album ends`
  String get sleepWhenAlbumEnds {
    return Intl.message(
      'When the album ends',
      name: 'sleepWhenAlbumEnds',
      desc: '',
      args: [],
    );
  }

  /// `{time} left`
  String timeLeft(Object time) {
    return Intl.message('$time left', name: 'timeLeft', desc: '', args: [time]);
  }

  /// `Start timer`
  String get startTimer {
    return Intl.message('Start timer', name: 'startTimer', desc: '', args: []);
  }

  /// `Playing here`
  String get playingHere {
    return Intl.message(
      'Playing here',
      name: 'playingHere',
      desc: '',
      args: [],
    );
  }

  /// `Group`
  String get group {
    return Intl.message('Group', name: 'group', desc: '', args: []);
  }

  /// `Change the volume and speakers of this group`
  String get editGroup {
    return Intl.message(
      'Change the volume and speakers of this group',
      name: 'editGroup',
      desc: '',
      args: [],
    );
  }

  /// `New`
  String get newButton {
    return Intl.message('New', name: 'newButton', desc: '', args: []);
  }

  /// `Skip songs already there`
  String get skipSongsThere {
    return Intl.message(
      'Skip songs already there',
      name: 'skipSongsThere',
      desc: '',
      args: [],
    );
  }

  /// `{songs}, has {count} of these`
  String songsHasSome(Object songs, Object count) {
    return Intl.message(
      '$songs, has $count of these',
      name: 'songsHasSome',
      desc: '',
      args: [songs, count],
    );
  }

  /// `Save on this computer`
  String get saveOnComputer {
    return Intl.message(
      'Save on this computer',
      name: 'saveOnComputer',
      desc: '',
      args: [],
    );
  }

  /// `Remove from this computer`
  String get removeFromComputer {
    return Intl.message(
      'Remove from this computer',
      name: 'removeFromComputer',
      desc: '',
      args: [],
    );
  }

  /// `Pin`
  String get pin {
    return Intl.message('Pin', name: 'pin', desc: '', args: []);
  }

  /// `No playlists yet`
  String get noPlaylistsYet {
    return Intl.message(
      'No playlists yet',
      name: 'noPlaylistsYet',
      desc: '',
      args: [],
    );
  }

  /// `enough for {time}`
  String enoughFor(Object time) {
    return Intl.message(
      'enough for $time',
      name: 'enoughFor',
      desc: '',
      args: [time],
    );
  }

  /// `{count, plural, =1{1 hour} other{{count} hours}}`
  String hoursCount(num count) {
    return Intl.plural(
      count,
      one: '1 hour',
      other: '$count hours',
      name: 'hoursCount',
      desc: '',
      args: [count],
    );
  }

  /// `Last saved`
  String get lastSaved {
    return Intl.message('Last saved', name: 'lastSaved', desc: '', args: []);
  }

  /// `Size`
  String get size {
    return Intl.message('Size', name: 'size', desc: '', args: []);
  }

  /// `Kept by`
  String get keptBy {
    return Intl.message('Kept by', name: 'keptBy', desc: '', args: []);
  }

  /// `You`
  String get keptByYou {
    return Intl.message('You', name: 'keptByYou', desc: '', args: []);
  }

  /// `A playlist`
  String get keptByPlaylist {
    return Intl.message(
      'A playlist',
      name: 'keptByPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Saving {name}`
  String savingItem(Object name) {
    return Intl.message(
      'Saving $name',
      name: 'savingItem',
      desc: '',
      args: [name],
    );
  }

  /// `Song {song} of {total}`
  String savingProgress(Object song, Object total) {
    return Intl.message(
      'Song $song of $total',
      name: 'savingProgress',
      desc: '',
      args: [song, total],
    );
  }

  /// `Saving {count} songs`
  String savingSongs(Object count) {
    return Intl.message(
      'Saving $count songs',
      name: 'savingSongs',
      desc: '',
      args: [count],
    );
  }

  /// `Paused`
  String get savingPaused {
    return Intl.message('Paused', name: 'savingPaused', desc: '', args: []);
  }

  /// `Hide the songs`
  String get hideSongs {
    return Intl.message(
      'Hide the songs',
      name: 'hideSongs',
      desc: '',
      args: [],
    );
  }

  /// `Show the songs`
  String get showSongs {
    return Intl.message(
      'Show the songs',
      name: 'showSongs',
      desc: '',
      args: [],
    );
  }

  /// `Saved by you`
  String get savedByYou {
    return Intl.message('Saved by you', name: 'savedByYou', desc: '', args: []);
  }

  /// `From playlists`
  String get savedByPlaylists {
    return Intl.message(
      'From playlists',
      name: 'savedByPlaylists',
      desc: '',
      args: [],
    );
  }

  /// `Your server is away`
  String get serverAway {
    return Intl.message(
      'Your server is away',
      name: 'serverAway',
      desc: '',
      args: [],
    );
  }

  /// `Playing what’s on this computer. Changes you make wait here and go to your server later.`
  String get offlineExplained {
    return Intl.message(
      'Playing what’s on this computer. Changes you make wait here and go to your server later.',
      name: 'offlineExplained',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 change waiting} other{{count} changes waiting}}`
  String changesWaiting(num count) {
    return Intl.plural(
      count,
      one: '1 change waiting',
      other: '$count changes waiting',
      name: 'changesWaiting',
      desc: '',
      args: [count],
    );
  }

  /// `Albums on this computer`
  String get albumsOnComputer {
    return Intl.message(
      'Albums on this computer',
      name: 'albumsOnComputer',
      desc: '',
      args: [],
    );
  }

  /// `Playlists on this computer`
  String get playlistsOnComputer {
    return Intl.message(
      'Playlists on this computer',
      name: 'playlistsOnComputer',
      desc: '',
      args: [],
    );
  }

  /// `Title`
  String get columnTitle {
    return Intl.message('Title', name: 'columnTitle', desc: '', args: []);
  }

  /// `Sorted by {order}`
  String sortedBy(Object order) {
    return Intl.message(
      'Sorted by $order',
      name: 'sortedBy',
      desc: '',
      args: [order],
    );
  }

  /// `Searching…`
  String get searching {
    return Intl.message('Searching…', name: 'searching', desc: '', args: []);
  }

  /// `Searched before`
  String get searchedBefore {
    return Intl.message(
      'Searched before',
      name: 'searchedBefore',
      desc: '',
      args: [],
    );
  }

  /// `Enter shows everything that matches. The arrow keys pick a row.`
  String get searchKeysHint {
    return Intl.message(
      'Enter shows everything that matches. The arrow keys pick a row.',
      name: 'searchKeysHint',
      desc: '',
      args: [],
    );
  }

  /// `Enter`
  String get enterKey {
    return Intl.message('Enter', name: 'enterKey', desc: '', args: []);
  }

  /// `Year`
  String get yearLabel {
    return Intl.message('Year', name: 'yearLabel', desc: '', args: []);
  }

  /// `Remove {name}`
  String removeItem(Object name) {
    return Intl.message(
      'Remove $name',
      name: 'removeItem',
      desc: '',
      args: [name],
    );
  }

  /// `Songs I don’t own`
  String get songsIDontOwn {
    return Intl.message(
      'Songs I don’t own',
      name: 'songsIDontOwn',
      desc: '',
      args: [],
    );
  }

  /// `Get this album`
  String get getThisAlbum {
    return Intl.message(
      'Get this album',
      name: 'getThisAlbum',
      desc: '',
      args: [],
    );
  }

  /// `searching`
  String get searchingShort {
    return Intl.message(
      'searching',
      name: 'searchingShort',
      desc: '',
      args: [],
    );
  }

  /// `on the way`
  String get onTheWayShort {
    return Intl.message(
      'on the way',
      name: 'onTheWayShort',
      desc: '',
      args: [],
    );
  }

  /// `On the way`
  String get onTheWay {
    return Intl.message('On the way', name: 'onTheWay', desc: '', args: []);
  }

  /// `What Lidarr is fetching for your server`
  String get onTheWayExplained {
    return Intl.message(
      'What Lidarr is fetching for your server',
      name: 'onTheWayExplained',
      desc: '',
      args: [],
    );
  }

  /// `Open Lidarr`
  String get openLidarr {
    return Intl.message('Open Lidarr', name: 'openLidarr', desc: '', args: []);
  }

  /// `Open in Lidarr`
  String get openInLidarr {
    return Intl.message(
      'Open in Lidarr',
      name: 'openInLidarr',
      desc: '',
      args: [],
    );
  }

  /// `Lidarr doesn’t answer`
  String get lidarrUnreachable {
    return Intl.message(
      'Lidarr doesn’t answer',
      name: 'lidarrUnreachable',
      desc: '',
      args: [],
    );
  }

  /// `Lidarr isn’t connected`
  String get lidarrNotConnected {
    return Intl.message(
      'Lidarr isn’t connected',
      name: 'lidarrNotConnected',
      desc: '',
      args: [],
    );
  }

  /// `Nothing on the way`
  String get nothingOnTheWay {
    return Intl.message(
      'Nothing on the way',
      name: 'nothingOnTheWay',
      desc: '',
      args: [],
    );
  }

  /// `Albums you get through Lidarr show here until they are on your server.`
  String get nothingOnTheWayMessage {
    return Intl.message(
      'Albums you get through Lidarr show here until they are on your server.',
      name: 'nothingOnTheWayMessage',
      desc: '',
      args: [],
    );
  }

  /// `Looking for a copy`
  String get lookingForCopy {
    return Intl.message(
      'Looking for a copy',
      name: 'lookingForCopy',
      desc: '',
      args: [],
    );
  }

  /// `Waiting to download`
  String get waitingToDownload {
    return Intl.message(
      'Waiting to download',
      name: 'waitingToDownload',
      desc: '',
      args: [],
    );
  }

  /// `Downloading`
  String get downloadingNow {
    return Intl.message(
      'Downloading',
      name: 'downloadingNow',
      desc: '',
      args: [],
    );
  }

  /// `Downloading, about {count} min left`
  String downloadingMinutesLeft(Object count) {
    return Intl.message(
      'Downloading, about $count min left',
      name: 'downloadingMinutesLeft',
      desc: '',
      args: [count],
    );
  }

  /// `Downloading, about {count} h left`
  String downloadingHoursLeft(Object count) {
    return Intl.message(
      'Downloading, about $count h left',
      name: 'downloadingHoursLeft',
      desc: '',
      args: [count],
    );
  }

  /// `Paused`
  String get downloadPaused {
    return Intl.message('Paused', name: 'downloadPaused', desc: '', args: []);
  }

  /// `Adding it to your server`
  String get addingToServer {
    return Intl.message(
      'Adding it to your server',
      name: 'addingToServer',
      desc: '',
      args: [],
    );
  }

  /// `Lidarr needs your help with this one`
  String get lidarrNeedsYou {
    return Intl.message(
      'Lidarr needs your help with this one',
      name: 'lidarrNeedsYou',
      desc: '',
      args: [],
    );
  }

  /// `Lidarr looks for {name} again`
  String lidarrLooksAgain(Object name) {
    return Intl.message(
      'Lidarr looks for $name again',
      name: 'lidarrLooksAgain',
      desc: '',
      args: [name],
    );
  }

  /// `Search again`
  String get searchAgain {
    return Intl.message(
      'Search again',
      name: 'searchAgain',
      desc: '',
      args: [],
    );
  }

  /// `Get {name}`
  String getItem(Object name) {
    return Intl.message('Get $name', name: 'getItem', desc: '', args: [name]);
  }

  /// `Send to Lidarr`
  String get sendToLidarr {
    return Intl.message(
      'Send to Lidarr',
      name: 'sendToLidarr',
      desc: '',
      args: [],
    );
  }

  /// `Lidarr found {count} versions. Pick the one you want.`
  String lidarrFoundVersions(Object count) {
    return Intl.message(
      'Lidarr found $count versions. Pick the one you want.',
      name: 'lidarrFoundVersions',
      desc: '',
      args: [count],
    );
  }

  /// `Lidarr found it.`
  String get lidarrFoundOne {
    return Intl.message(
      'Lidarr found it.',
      name: 'lidarrFoundOne',
      desc: '',
      args: [],
    );
  }

  /// `Get their new albums too`
  String get getNewAlbumsToo {
    return Intl.message(
      'Get their new albums too',
      name: 'getNewAlbumsToo',
      desc: '',
      args: [],
    );
  }

  /// `Lidarr will watch {artist} from now on`
  String lidarrWatches(Object artist) {
    return Intl.message(
      'Lidarr will watch $artist from now on',
      name: 'lidarrWatches',
      desc: '',
      args: [artist],
    );
  }

  /// `Goes to {folder} on your server`
  String lidarrGoesTo(Object folder) {
    return Intl.message(
      'Goes to $folder on your server',
      name: 'lidarrGoesTo',
      desc: '',
      args: [folder],
    );
  }

  /// `Quality`
  String get quality {
    return Intl.message('Quality', name: 'quality', desc: '', args: []);
  }

  /// `Songs play in full through Octo`
  String get playsThroughOcto {
    return Intl.message(
      'Songs play in full through Octo',
      name: 'playsThroughOcto',
      desc: '',
      args: [],
    );
  }

  /// `Time`
  String get timeLabel {
    return Intl.message('Time', name: 'timeLabel', desc: '', args: []);
  }

  /// `Offline`
  String get offlineLabel {
    return Intl.message('Offline', name: 'offlineLabel', desc: '', args: []);
  }

  /// `Sound`
  String get settingsSound {
    return Intl.message('Sound', name: 'settingsSound', desc: '', args: []);
  }

  /// `Quality and storage`
  String get settingsQuality {
    return Intl.message(
      'Quality and storage',
      name: 'settingsQuality',
      desc: '',
      args: [],
    );
  }

  /// `Connections`
  String get settingsConnections {
    return Intl.message(
      'Connections',
      name: 'settingsConnections',
      desc: '',
      args: [],
    );
  }

  /// `Automatic`
  String get automaticOutput {
    return Intl.message(
      'Automatic',
      name: 'automaticOutput',
      desc: '',
      args: [],
    );
  }

  /// `Play through`
  String get playThrough {
    return Intl.message(
      'Play through',
      name: 'playThrough',
      desc: '',
      args: [],
    );
  }

  /// `Rondo remembers it for this computer`
  String get playThroughHint {
    return Intl.message(
      'Rondo remembers it for this computer',
      name: 'playThroughHint',
      desc: '',
      args: [],
    );
  }

  /// `Even out the volume`
  String get evenOutVolume {
    return Intl.message(
      'Even out the volume',
      name: 'evenOutVolume',
      desc: '',
      args: [],
    );
  }

  /// `Per album keeps quiet songs quiet inside an album`
  String get evenOutVolumeHint {
    return Intl.message(
      'Per album keeps quiet songs quiet inside an album',
      name: 'evenOutVolumeHint',
      desc: '',
      args: [],
    );
  }

  /// `Full window player`
  String get fullWindowPlayer {
    return Intl.message(
      'Full window player',
      name: 'fullWindowPlayer',
      desc: '',
      args: [],
    );
  }

  /// `Colour from the cover`
  String get colourFromCover {
    return Intl.message(
      'Colour from the cover',
      name: 'colourFromCover',
      desc: '',
      args: [],
    );
  }

  /// `Behind album and artist pages, and in the full window`
  String get colourFromCoverHint {
    return Intl.message(
      'Behind album and artist pages, and in the full window',
      name: 'colourFromCoverHint',
      desc: '',
      args: [],
    );
  }

  /// `Start on`
  String get startOn {
    return Intl.message('Start on', name: 'startOn', desc: '', args: []);
  }

  /// `Open the library on`
  String get openLibraryOn {
    return Intl.message(
      'Open the library on',
      name: 'openLibraryOn',
      desc: '',
      args: [],
    );
  }

  /// `Storage`
  String get storage {
    return Intl.message('Storage', name: 'storage', desc: '', args: []);
  }

  /// `Saved songs`
  String get savedSongs {
    return Intl.message('Saved songs', name: 'savedSongs', desc: '', args: []);
  }

  /// `The next songs`
  String get nextSongsShort {
    return Intl.message(
      'The next songs',
      name: 'nextSongsShort',
      desc: '',
      args: [],
    );
  }

  /// `Get the next songs ready`
  String get nextSongsReady {
    return Intl.message(
      'Get the next songs ready',
      name: 'nextSongsReady',
      desc: '',
      args: [],
    );
  }

  /// `So a dropped connection doesn’t matter. Uses up to this much space.`
  String get nextSongsReadyHint {
    return Intl.message(
      'So a dropped connection doesn’t matter. Uses up to this much space.',
      name: 'nextSongsReadyHint',
      desc: '',
      args: [],
    );
  }

  /// `Continue on another device`
  String get continueElsewhere {
    return Intl.message(
      'Continue on another device',
      name: 'continueElsewhere',
      desc: '',
      args: [],
    );
  }

  /// `Saves what you play on your server. Rondo on your other devices offers to go on from there.`
  String get continueElsewhereHint {
    return Intl.message(
      'Saves what you play on your server. Rondo on your other devices offers to go on from there.',
      name: 'continueElsewhereHint',
      desc: '',
      args: [],
    );
  }

  /// `Keep likes when files are replaced`
  String get keepLikes {
    return Intl.message(
      'Keep likes when files are replaced',
      name: 'keepLikes',
      desc: '',
      args: [],
    );
  }

  /// `When a better file takes the place of a song on your server, the new one gets your like.`
  String get keepLikesHint {
    return Intl.message(
      'When a better file takes the place of a song on your server, the new one gets your like.',
      name: 'keepLikesHint',
      desc: '',
      args: [],
    );
  }

  /// `signed in as {name}`
  String signedInAs(Object name) {
    return Intl.message(
      'signed in as $name',
      name: 'signedInAs',
      desc: '',
      args: [name],
    );
  }

  /// `At home`
  String get atHome {
    return Intl.message('At home', name: 'atHome', desc: '', args: []);
  }

  /// `Away from home`
  String get awayFromHome {
    return Intl.message(
      'Away from home',
      name: 'awayFromHome',
      desc: '',
      args: [],
    );
  }

  /// `Other servers`
  String get otherServers {
    return Intl.message(
      'Other servers',
      name: 'otherServers',
      desc: '',
      args: [],
    );
  }

  /// `Rondo for desktop`
  String get rondoForDesktop {
    return Intl.message(
      'Rondo for desktop',
      name: 'rondoForDesktop',
      desc: '',
      args: [],
    );
  }

  /// `Version {version}, build {build}`
  String versionBuild(Object version, Object build) {
    return Intl.message(
      'Version $version, build $build',
      name: 'versionBuild',
      desc: '',
      args: [version, build],
    );
  }

  /// `You have the newest one`
  String get newestVersion {
    return Intl.message(
      'You have the newest one',
      name: 'newestVersion',
      desc: '',
      args: [],
    );
  }

  /// `Tell me about new versions`
  String get tellAboutVersions {
    return Intl.message(
      'Tell me about new versions',
      name: 'tellAboutVersions',
      desc: '',
      args: [],
    );
  }

  /// `Asks GitHub once a day`
  String get tellAboutVersionsHint {
    return Intl.message(
      'Asks GitHub once a day',
      name: 'tellAboutVersionsHint',
      desc: '',
      args: [],
    );
  }

  /// `What changed in each version`
  String get whatChanged {
    return Intl.message(
      'What changed in each version',
      name: 'whatChanged',
      desc: '',
      args: [],
    );
  }

  /// `Licences`
  String get licences {
    return Intl.message('Licences', name: 'licences', desc: '', args: []);
  }

  /// `If something’s wrong`
  String get ifSomethingIsWrong {
    return Intl.message(
      'If something’s wrong',
      name: 'ifSomethingIsWrong',
      desc: '',
      args: [],
    );
  }

  /// `The app’s log`
  String get appLog {
    return Intl.message('The app’s log', name: 'appLog', desc: '', args: []);
  }

  /// `It contains song titles and server addresses`
  String get appLogHint {
    return Intl.message(
      'It contains song titles and server addresses',
      name: 'appLogHint',
      desc: '',
      args: [],
    );
  }

  /// `Tell us on GitHub`
  String get tellUsOnGithub {
    return Intl.message(
      'Tell us on GitHub',
      name: 'tellUsOnGithub',
      desc: '',
      args: [],
    );
  }

  /// `Report a bug or ask for something`
  String get tellUsOnGithubHint {
    return Intl.message(
      'Report a bug or ask for something',
      name: 'tellUsOnGithubHint',
      desc: '',
      args: [],
    );
  }

  /// `New issue`
  String get newIssue {
    return Intl.message('New issue', name: 'newIssue', desc: '', args: []);
  }

  /// `Manage`
  String get manage {
    return Intl.message('Manage', name: 'manage', desc: '', args: []);
  }

  /// `Connected`
  String get connected {
    return Intl.message('Connected', name: 'connected', desc: '', args: []);
  }

  /// `{count} on the way`
  String countOnTheWay(Object count) {
    return Intl.message(
      '$count on the way',
      name: 'countOnTheWay',
      desc: '',
      args: [count],
    );
  }

  /// `Counts what you play`
  String get countsWhatYouPlay {
    return Intl.message(
      'Counts what you play',
      name: 'countsWhatYouPlay',
      desc: '',
      args: [],
    );
  }

  /// `Plays what you don’t own`
  String get octoHint {
    return Intl.message(
      'Plays what you don’t own',
      name: 'octoHint',
      desc: '',
      args: [],
    );
  }

  /// `Gets albums for your server`
  String get lidarrHint {
    return Intl.message(
      'Gets albums for your server',
      name: 'lidarrHint',
      desc: '',
      args: [],
    );
  }

  /// `Pictures of artists`
  String get picturesOfArtists {
    return Intl.message(
      'Pictures of artists',
      name: 'picturesOfArtists',
      desc: '',
      args: [],
    );
  }

  /// `Outside your library`
  String get outsideYourLibrary {
    return Intl.message(
      'Outside your library',
      name: 'outsideYourLibrary',
      desc: '',
      args: [],
    );
  }

  /// `Look beyond my library`
  String get lookBeyondLibrary {
    return Intl.message(
      'Look beyond my library',
      name: 'lookBeyondLibrary',
      desc: '',
      args: [],
    );
  }

  /// `Searches {source} for music you don’t own`
  String lookBeyondLibraryHint(Object source) {
    return Intl.message(
      'Searches $source for music you don’t own',
      name: 'lookBeyondLibraryHint',
      desc: '',
      args: [source],
    );
  }

  /// `Offer to get albums`
  String get offerToGetAlbums {
    return Intl.message(
      'Offer to get albums',
      name: 'offerToGetAlbums',
      desc: '',
      args: [],
    );
  }

  /// `A button on music you don’t own, once Lidarr is connected`
  String get offerToGetAlbumsHint {
    return Intl.message(
      'A button on music you don’t own, once Lidarr is connected',
      name: 'offerToGetAlbumsHint',
      desc: '',
      args: [],
    );
  }

  /// `All optional. Rondo works fully without any of them.`
  String get connectionsIntro {
    return Intl.message(
      'All optional. Rondo works fully without any of them.',
      name: 'connectionsIntro',
      desc: '',
      args: [],
    );
  }

  /// `Search settings`
  String get searchSettings {
    return Intl.message(
      'Search settings',
      name: 'searchSettings',
      desc: '',
      args: [],
    );
  }

  /// `Nothing in Settings about “{query}”.`
  String noSettingsFound(Object query) {
    return Intl.message(
      'Nothing in Settings about “$query”.',
      name: 'noSettingsFound',
      desc: '',
      args: [query],
    );
  }

  /// `Type your server’s address`
  String get serverAddressRequired {
    return Intl.message(
      'Type your server’s address',
      name: 'serverAddressRequired',
      desc: '',
      args: [],
    );
  }

  /// `Type your name`
  String get nameRequired {
    return Intl.message(
      'Type your name',
      name: 'nameRequired',
      desc: '',
      args: [],
    );
  }

  /// `Where is your music?`
  String get whereIsYourMusic {
    return Intl.message(
      'Where is your music?',
      name: 'whereIsYourMusic',
      desc: '',
      args: [],
    );
  }

  /// `Rondo plays from your own server: Navidrome, Gonic, or anything that speaks Subsonic.`
  String get whereIsYourMusicHint {
    return Intl.message(
      'Rondo plays from your own server: Navidrome, Gonic, or anything that speaks Subsonic.',
      name: 'whereIsYourMusicHint',
      desc: '',
      args: [],
    );
  }

  /// `Found on your network`
  String get foundOnYourNetwork {
    return Intl.message(
      'Found on your network',
      name: 'foundOnYourNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Use this`
  String get useThisServer {
    return Intl.message('Use this', name: 'useThisServer', desc: '', args: []);
  }

  /// `Its address`
  String get itsAddress {
    return Intl.message('Its address', name: 'itsAddress', desc: '', args: []);
  }

  /// `Or type its address`
  String get orTypeItsAddress {
    return Intl.message(
      'Or type its address',
      name: 'orTypeItsAddress',
      desc: '',
      args: [],
    );
  }

  /// `Looking…`
  String get lookingForServer {
    return Intl.message(
      'Looking…',
      name: 'lookingForServer',
      desc: '',
      args: [],
    );
  }

  /// `Next`
  String get next {
    return Intl.message('Next', name: 'next', desc: '', args: []);
  }

  /// `Back`
  String get back {
    return Intl.message('Back', name: 'back', desc: '', args: []);
  }

  /// `Name`
  String get nameLabel {
    return Intl.message('Name', name: 'nameLabel', desc: '', args: []);
  }

  /// `{server} at {address}. Same name and password as on the server.`
  String signInAt(Object server, Object address) {
    return Intl.message(
      '$server at $address. Same name and password as on the server.',
      name: 'signInAt',
      desc: '',
      args: [server, address],
    );
  }

  /// `Your server`
  String get yourServer {
    return Intl.message('Your server', name: 'yourServer', desc: '', args: []);
  }

  /// `Stay signed in on this computer`
  String get staySignedIn {
    return Intl.message(
      'Stay signed in on this computer',
      name: 'staySignedIn',
      desc: '',
      args: [],
    );
  }

  /// `Kept in the system’s own password store`
  String get staySignedInHint {
    return Intl.message(
      'Kept in the system’s own password store',
      name: 'staySignedInHint',
      desc: '',
      args: [],
    );
  }

  /// `Which music?`
  String get whichMusic {
    return Intl.message('Which music?', name: 'whichMusic', desc: '', args: []);
  }

  /// `Pick one. You can switch any time.`
  String get whichMusicHint {
    return Intl.message(
      'Pick one. You can switch any time.',
      name: 'whichMusicHint',
      desc: '',
      args: [],
    );
  }

  /// `Start listening`
  String get startListening {
    return Intl.message(
      'Start listening',
      name: 'startListening',
      desc: '',
      args: [],
    );
  }

  /// `Keep it`
  String get keepIt {
    return Intl.message('Keep it', name: 'keepIt', desc: '', args: []);
  }

  /// `Stay`
  String get stay {
    return Intl.message('Stay', name: 'stay', desc: '', args: []);
  }

  /// `Go to your library`
  String get goToYourLibrary {
    return Intl.message(
      'Go to your library',
      name: 'goToYourLibrary',
      desc: '',
      args: [],
    );
  }

  /// `Letters`
  String get letters {
    return Intl.message('Letters', name: 'letters', desc: '', args: []);
  }

  /// `Learn from what I play`
  String get learnFromWhatIPlay {
    return Intl.message(
      'Learn from what I play',
      name: 'learnFromWhatIPlay',
      desc: '',
      args: [],
    );
  }

  /// `Stays on this computer. Used for infinite playback and the daily playlists.`
  String get learnFromWhatIPlayHint {
    return Intl.message(
      'Stays on this computer. Used for infinite playback and the daily playlists.',
      name: 'learnFromWhatIPlayHint',
      desc: '',
      args: [],
    );
  }

  /// `Alignment`
  String get alignment {
    return Intl.message('Alignment', name: 'alignment', desc: '', args: []);
  }

  /// `Size`
  String get textSize {
    return Intl.message('Size', name: 'textSize', desc: '', args: []);
  }

  /// `Find missing lyrics`
  String get findMissingLyrics {
    return Intl.message(
      'Find missing lyrics',
      name: 'findMissingLyrics',
      desc: '',
      args: [],
    );
  }

  /// `Asks LRCLIB`
  String get findMissingLyricsHint {
    return Intl.message(
      'Asks LRCLIB',
      name: 'findMissingLyricsHint',
      desc: '',
      args: [],
    );
  }

  /// `Keep it in`
  String get keepItIn {
    return Intl.message('Keep it in', name: 'keepItIn', desc: '', args: []);
  }

  /// `They load again as you browse`
  String get coversLoadAgain {
    return Intl.message(
      'They load again as you browse',
      name: 'coversLoadAgain',
      desc: '',
      args: [],
    );
  }

  /// `Address at home`
  String get addressAtHome {
    return Intl.message(
      'Address at home',
      name: 'addressAtHome',
      desc: '',
      args: [],
    );
  }

  /// `Address away`
  String get addressAway {
    return Intl.message(
      'Address away',
      name: 'addressAway',
      desc: '',
      args: [],
    );
  }

  /// `Calm`
  String get driftCalm {
    return Intl.message('Calm', name: 'driftCalm', desc: '', args: []);
  }

  /// `Loud`
  String get driftLoud {
    return Intl.message('Loud', name: 'driftLoud', desc: '', args: []);
  }

  /// `Forgotten`
  String get driftForgotten {
    return Intl.message(
      'Forgotten',
      name: 'driftForgotten',
      desc: '',
      args: [],
    );
  }

  /// `Never played`
  String get driftNeverPlayed {
    return Intl.message(
      'Never played',
      name: 'driftNeverPlayed',
      desc: '',
      args: [],
    );
  }

  /// `Everything`
  String get driftEverything {
    return Intl.message(
      'Everything',
      name: 'driftEverything',
      desc: '',
      args: [],
    );
  }

  /// `A song`
  String get driftASong {
    return Intl.message('A song', name: 'driftASong', desc: '', args: []);
  }

  /// `An artist`
  String get driftAnArtist {
    return Intl.message('An artist', name: 'driftAnArtist', desc: '', args: []);
  }

  /// `No songs for this yet`
  String get driftNothing {
    return Intl.message(
      'No songs for this yet',
      name: 'driftNothing',
      desc: '',
      args: [],
    );
  }

  /// `Your library isn’t ready yet. Try again in a moment.`
  String get driftUnavailable {
    return Intl.message(
      'Your library isn’t ready yet. Try again in a moment.',
      name: 'driftUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Usual`
  String get driftUsual {
    return Intl.message('Usual', name: 'driftUsual', desc: '', args: []);
  }

  /// `Nothing called “{query}”`
  String driftNotFound(Object query) {
    return Intl.message(
      'Nothing called “$query”',
      name: 'driftNotFound',
      desc: '',
      args: [query],
    );
  }

  /// `More like this`
  String get driftMoreLike {
    return Intl.message(
      'More like this',
      name: 'driftMoreLike',
      desc: '',
      args: [],
    );
  }

  /// `Drift stays close to “{title}”`
  String driftMoreLikeDone(Object title) {
    return Intl.message(
      'Drift stays close to “$title”',
      name: 'driftMoreLikeDone',
      desc: '',
      args: [title],
    );
  }

  /// `Less {name} today`
  String driftLess(Object name) {
    return Intl.message(
      'Less $name today',
      name: 'driftLess',
      desc: '',
      args: [name],
    );
  }

  /// `Less {name} until tomorrow morning`
  String driftLessDone(Object name) {
    return Intl.message(
      'Less $name until tomorrow morning',
      name: 'driftLessDone',
      desc: '',
      args: [name],
    );
  }

  /// `Never play this song in Drift`
  String get driftNever {
    return Intl.message(
      'Never play this song in Drift',
      name: 'driftNever',
      desc: '',
      args: [],
    );
  }

  /// `“{title}” won’t play in Drift`
  String driftNeverDone(Object title) {
    return Intl.message(
      '“$title” won’t play in Drift',
      name: 'driftNeverDone',
      desc: '',
      args: [title],
    );
  }

  /// `It sounds like {name}`
  String driftWhySound(Object name) {
    return Intl.message(
      'It sounds like $name',
      name: 'driftWhySound',
      desc: '',
      args: [name],
    );
  }

  /// `You’ve played it close to {name}`
  String driftWhyTogether(Object name) {
    return Intl.message(
      'You’ve played it close to $name',
      name: 'driftWhyTogether',
      desc: '',
      args: [name],
    );
  }

  /// `You play {name} along with {other}`
  String driftWhyArtistTogether(Object name, Object other) {
    return Intl.message(
      'You play $name along with $other',
      name: 'driftWhyArtistTogether',
      desc: '',
      args: [name, other],
    );
  }

  /// `{name} is like {other}`
  String driftWhySimilarArtist(Object name, Object other) {
    return Intl.message(
      '$name is like $other',
      name: 'driftWhySimilarArtist',
      desc: '',
      args: [name, other],
    );
  }

  /// `Same artist as {name}`
  String driftWhySameArtist(Object name) {
    return Intl.message(
      'Same artist as $name',
      name: 'driftWhySameArtist',
      desc: '',
      args: [name],
    );
  }

  /// `{genre}, like {name}`
  String driftWhyGenre(Object genre, Object name) {
    return Intl.message(
      '$genre, like $name',
      name: 'driftWhyGenre',
      desc: '',
      args: [genre, name],
    );
  }

  /// `It’s in your favourites`
  String get driftWhyLoved {
    return Intl.message(
      'It’s in your favourites',
      name: 'driftWhyLoved',
      desc: '',
      args: [],
    );
  }

  /// `You’ve played it {count} times`
  String driftWhyPlayed(Object count) {
    return Intl.message(
      'You’ve played it $count times',
      name: 'driftWhyPlayed',
      desc: '',
      args: [count],
    );
  }

  /// `You rarely skip {name}`
  String driftWhyRarelySkipped(Object name) {
    return Intl.message(
      'You rarely skip $name',
      name: 'driftWhyRarelySkipped',
      desc: '',
      args: [name],
    );
  }

  /// `You often play {name}`
  String driftWhyArtistPlayed(Object name) {
    return Intl.message(
      'You often play $name',
      name: 'driftWhyArtistPlayed',
      desc: '',
      args: [name],
    );
  }

  /// `It sounds like much of what you like`
  String get driftWhySoundTaste {
    return Intl.message(
      'It sounds like much of what you like',
      name: 'driftWhySoundTaste',
      desc: '',
      args: [],
    );
  }

  /// `You haven’t played it since {month}`
  String driftWhyNotSince(Object month) {
    return Intl.message(
      'You haven’t played it since $month',
      name: 'driftWhyNotSince',
      desc: '',
      args: [month],
    );
  }

  /// `New to you`
  String get driftWhyNeverPlayed {
    return Intl.message(
      'New to you',
      name: 'driftWhyNeverPlayed',
      desc: '',
      args: [],
    );
  }

  /// `One of your calmer songs`
  String get driftWhyCalm {
    return Intl.message(
      'One of your calmer songs',
      name: 'driftWhyCalm',
      desc: '',
      args: [],
    );
  }

  /// `One of your louder songs`
  String get driftWhyLoud {
    return Intl.message(
      'One of your louder songs',
      name: 'driftWhyLoud',
      desc: '',
      args: [],
    );
  }

  /// `You started from this song`
  String get driftWhyStart {
    return Intl.message(
      'You started from this song',
      name: 'driftWhyStart',
      desc: '',
      args: [],
    );
  }

  /// `Back to normal tomorrow morning.`
  String get driftTuneResets {
    return Intl.message(
      'Back to normal tomorrow morning.',
      name: 'driftTuneResets',
      desc: '',
      args: [],
    );
  }

  /// `How it feels`
  String get howItFeels {
    return Intl.message('How it feels', name: 'howItFeels', desc: '', args: []);
  }

  /// `What I know`
  String get whatIKnow {
    return Intl.message('What I know', name: 'whatIKnow', desc: '', args: []);
  }

  /// `New to me`
  String get newToMe {
    return Intl.message('New to me', name: 'newToMe', desc: '', args: []);
  }

  /// `Only saved songs`
  String get onlyOnThisComputer {
    return Intl.message(
      'Only saved songs',
      name: 'onlyOnThisComputer',
      desc: '',
      args: [],
    );
  }

  /// `What is on this computer`
  String get onlyOnThisComputerHint {
    return Intl.message(
      'What is on this computer',
      name: 'onlyOnThisComputerHint',
      desc: '',
      args: [],
    );
  }

  /// `Coming up`
  String get comingUp {
    return Intl.message('Coming up', name: 'comingUp', desc: '', args: []);
  }

  /// `Why it’s here`
  String get whyItsHere {
    return Intl.message(
      'Why it’s here',
      name: 'whyItsHere',
      desc: '',
      args: [],
    );
  }

  /// `Choosing songs…`
  String get driftChoosing {
    return Intl.message(
      'Choosing songs…',
      name: 'driftChoosing',
      desc: '',
      args: [],
    );
  }

  /// `Drift isn’t playing. Start it, and the next songs show here, each with its reason.`
  String get driftNotOn {
    return Intl.message(
      'Drift isn’t playing. Start it, and the next songs show here, each with its reason.',
      name: 'driftNotOn',
      desc: '',
      args: [],
    );
  }

  /// `You queued it`
  String get youQueuedIt {
    return Intl.message(
      'You queued it',
      name: 'youQueuedIt',
      desc: '',
      args: [],
    );
  }

  /// `Tune Drift`
  String get tuneDrift {
    return Intl.message('Tune Drift', name: 'tuneDrift', desc: '', args: []);
  }

  /// `Tune`
  String get tune {
    return Intl.message('Tune', name: 'tune', desc: '', args: []);
  }

  /// `Find an artist`
  String get findAnArtist {
    return Intl.message(
      'Find an artist',
      name: 'findAnArtist',
      desc: '',
      args: [],
    );
  }

  /// `Find a song`
  String get findASong {
    return Intl.message('Find a song', name: 'findASong', desc: '', args: []);
  }

  /// `Remove {name}`
  String removeName(Object name) {
    return Intl.message(
      'Remove $name',
      name: 'removeName',
      desc: '',
      args: [name],
    );
  }

  /// `Drift from this song`
  String get driftFromThisSong {
    return Intl.message(
      'Drift from this song',
      name: 'driftFromThisSong',
      desc: '',
      args: [],
    );
  }

  /// `Drift from this artist`
  String get driftFromThisArtist {
    return Intl.message(
      'Drift from this artist',
      name: 'driftFromThisArtist',
      desc: '',
      args: [],
    );
  }

  /// `Day`
  String get spanDay {
    return Intl.message('Day', name: 'spanDay', desc: '', args: []);
  }

  /// `Week`
  String get spanWeek {
    return Intl.message('Week', name: 'spanWeek', desc: '', args: []);
  }

  /// `Month`
  String get spanMonth {
    return Intl.message('Month', name: 'spanMonth', desc: '', args: []);
  }

  /// `Year`
  String get spanYear {
    return Intl.message('Year', name: 'spanYear', desc: '', args: []);
  }

  /// `Day before`
  String get dayBefore {
    return Intl.message('Day before', name: 'dayBefore', desc: '', args: []);
  }

  /// `Day after`
  String get dayAfter {
    return Intl.message('Day after', name: 'dayAfter', desc: '', args: []);
  }

  /// `Week before`
  String get weekBefore {
    return Intl.message('Week before', name: 'weekBefore', desc: '', args: []);
  }

  /// `Week after`
  String get weekAfter {
    return Intl.message('Week after', name: 'weekAfter', desc: '', args: []);
  }

  /// `Month before`
  String get monthBefore {
    return Intl.message(
      'Month before',
      name: 'monthBefore',
      desc: '',
      args: [],
    );
  }

  /// `Month after`
  String get monthAfter {
    return Intl.message('Month after', name: 'monthAfter', desc: '', args: []);
  }

  /// `{hours} h {minutes}`
  String hoursPadded(Object hours, Object minutes) {
    return Intl.message(
      '$hours h $minutes',
      name: 'hoursPadded',
      desc: '',
      args: [hours, minutes],
    );
  }

  /// `{hours} h`
  String hoursOnly(Object hours) {
    return Intl.message('$hours h', name: 'hoursOnly', desc: '', args: [hours]);
  }

  /// `{albums}, {songs}`
  String albumsAndSongs(Object albums, Object songs) {
    return Intl.message(
      '$albums, $songs',
      name: 'albumsAndSongs',
      desc: '',
      args: [albums, songs],
    );
  }

  /// `The last seven days`
  String get lastSevenDays {
    return Intl.message(
      'The last seven days',
      name: 'lastSevenDays',
      desc: '',
      args: [],
    );
  }

  /// `Listening through the day on a 24 hour ring, {time} in all`
  String dayRingLabel(Object time) {
    return Intl.message(
      'Listening through the day on a 24 hour ring, $time in all',
      name: 'dayRingLabel',
      desc: '',
      args: [time],
    );
  }

  /// `{time} of listening, longer where you played more`
  String spanRingLabel(Object time) {
    return Intl.message(
      '$time of listening, longer where you played more',
      name: 'spanRingLabel',
      desc: '',
      args: [time],
    );
  }

  /// `{day}, {time}`
  String dayBarLabel(Object day, Object time) {
    return Intl.message(
      '$day, $time',
      name: 'dayBarLabel',
      desc: '',
      args: [day, time],
    );
  }

  /// `On now`
  String get onNow {
    return Intl.message('On now', name: 'onNow', desc: '', args: []);
  }

  /// `First thing you played`
  String get firstThingPlayed {
    return Intl.message(
      'First thing you played',
      name: 'firstThingPlayed',
      desc: '',
      args: [],
    );
  }

  /// `Start to finish`
  String get startToFinish {
    return Intl.message(
      'Start to finish',
      name: 'startToFinish',
      desc: '',
      args: [],
    );
  }

  /// `{count} of {total} songs`
  String someOfSongs(Object count, Object total) {
    return Intl.message(
      '$count of $total songs',
      name: 'someOfSongs',
      desc: '',
      args: [count, total],
    );
  }

  /// `From ListenBrainz`
  String get fromListenBrainz {
    return Intl.message(
      'From ListenBrainz',
      name: 'fromListenBrainz',
      desc: '',
      args: [],
    );
  }

  /// `Each colour comes from the album you played. The journal stays on this computer. What you play on your phone comes in through ListenBrainz.`
  String get journalNote {
    return Intl.message(
      'Each colour comes from the album you played. The journal stays on this computer. What you play on your phone comes in through ListenBrainz.',
      name: 'journalNote',
      desc: '',
      args: [],
    );
  }

  /// `Each month takes its colour from the album you played most.`
  String get monthColours {
    return Intl.message(
      'Each month takes its colour from the album you played most.',
      name: 'monthColours',
      desc: '',
      args: [],
    );
  }

  /// `Counted since {date}.`
  String countedSince(Object date) {
    return Intl.message(
      'Counted since $date.',
      name: 'countedSince',
      desc: '',
      args: [date],
    );
  }

  /// `Nothing played`
  String get nothingPlayedThen {
    return Intl.message(
      'Nothing played',
      name: 'nothingPlayedThen',
      desc: '',
      args: [],
    );
  }

  /// `Songs you listen to on this computer show up here.`
  String get nothingPlayedThenText {
    return Intl.message(
      'Songs you listen to on this computer show up here.',
      name: 'nothingPlayedThenText',
      desc: '',
      args: [],
    );
  }

  /// `listened`
  String get listened {
    return Intl.message('listened', name: 'listened', desc: '', args: []);
  }

  /// `Came back most`
  String get cameBackMost {
    return Intl.message(
      'Came back most',
      name: 'cameBackMost',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{Played through once} other{Played through {count} times}}`
  String playedThroughTimes(num count) {
    return Intl.plural(
      count,
      one: 'Played through once',
      other: 'Played through $count times',
      name: 'playedThroughTimes',
      desc: '',
      args: [count],
    );
  }

  /// `Always in the evening`
  String get alwaysInTheEvening {
    return Intl.message(
      'Always in the evening',
      name: 'alwaysInTheEvening',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{1 play} other{{count} plays}} of {song}`
  String playsOfSong(num count, Object song) {
    return Intl.message(
      '${Intl.plural(count, one: '1 play', other: '$count plays')} of $song',
      name: 'playsOfSong',
      desc: '',
      args: [count, song],
    );
  }

  /// `{count, plural, =1{1 play} other{{count} plays}}`
  String playsShort(num count) {
    return Intl.plural(
      count,
      one: '1 play',
      other: '$count plays',
      name: 'playsShort',
      desc: '',
      args: [count],
    );
  }

  /// `Still unopened`
  String get stillUnopened {
    return Intl.message(
      'Still unopened',
      name: 'stillUnopened',
      desc: '',
      args: [],
    );
  }

  /// `Hear them`
  String get hearThem {
    return Intl.message('Hear them', name: 'hearThem', desc: '', args: []);
  }

  /// `Counts from ListenBrainz and this computer, {songs} in all.`
  String journalCounts(Object songs) {
    return Intl.message(
      'Counts from ListenBrainz and this computer, $songs in all.',
      name: 'journalCounts',
      desc: '',
      args: [songs],
    );
  }

  /// `Counts from this computer, {songs} in all.`
  String journalCountsHere(Object songs) {
    return Intl.message(
      'Counts from this computer, $songs in all.',
      name: 'journalCountsHere',
      desc: '',
      args: [songs],
    );
  }

  /// `Share as a picture`
  String get shareAsPicture {
    return Intl.message(
      'Share as a picture',
      name: 'shareAsPicture',
      desc: '',
      args: [],
    );
  }

  /// `Picture saved`
  String get pictureSaved {
    return Intl.message(
      'Picture saved',
      name: 'pictureSaved',
      desc: '',
      args: [],
    );
  }

  /// `Couldn’t save the picture`
  String get couldNotSavePicture {
    return Intl.message(
      'Couldn’t save the picture',
      name: 'couldNotSavePicture',
      desc: '',
      args: [],
    );
  }

  /// `Your {year}`
  String yourYear(Object year) {
    return Intl.message('Your $year', name: 'yourYear', desc: '', args: [year]);
  }

  /// `Listening by hour and weekday`
  String get heatmapLabel {
    return Intl.message(
      'Listening by hour and weekday',
      name: 'heatmapLabel',
      desc: '',
      args: [],
    );
  }

  /// `Connect ListenBrainz`
  String get connectListenBrainz {
    return Intl.message(
      'Connect ListenBrainz',
      name: 'connectListenBrainz',
      desc: '',
      args: [],
    );
  }

  /// `Pack for a trip`
  String get packForTrip {
    return Intl.message(
      'Pack for a trip',
      name: 'packForTrip',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{hour away} other{hours away}}`
  String hoursAwayLabel(num count) {
    return Intl.plural(
      count,
      one: 'hour away',
      other: 'hours away',
      name: 'hoursAwayLabel',
      desc: '',
      args: [count],
    );
  }

  /// `Hours away`
  String get hoursAwaySlider {
    return Intl.message(
      'Hours away',
      name: 'hoursAwaySlider',
      desc: '',
      args: [],
    );
  }

  /// `Train`
  String get tripTrain {
    return Intl.message('Train', name: 'tripTrain', desc: '', args: []);
  }

  /// `Flight`
  String get tripFlight {
    return Intl.message('Flight', name: 'tripFlight', desc: '', args: []);
  }

  /// `Weekend`
  String get tripWeekend {
    return Intl.message('Weekend', name: 'tripWeekend', desc: '', args: []);
  }

  /// `Longer`
  String get tripLonger {
    return Intl.message('Longer', name: 'tripLonger', desc: '', args: []);
  }

  /// `Albums I’m in the middle of`
  String get packMiddle {
    return Intl.message(
      'Albums I’m in the middle of',
      name: 'packMiddle',
      desc: '',
      args: [],
    );
  }

  /// `Things that are due back`
  String get packDue {
    return Intl.message(
      'Things that are due back',
      name: 'packDue',
      desc: '',
      args: [],
    );
  }

  /// `Something I’ve never played`
  String get packNew {
    return Intl.message(
      'Something I’ve never played',
      name: 'packNew',
      desc: '',
      args: [],
    );
  }

  /// `Remove it all when I’m home`
  String get packRemove {
    return Intl.message(
      'Remove it all when I’m home',
      name: 'packRemove',
      desc: '',
      args: [],
    );
  }

  /// `Only what the trip brought, once this computer is back at your server`
  String get packRemoveHint {
    return Intl.message(
      'Only what the trip brought, once this computer is back at your server',
      name: 'packRemoveHint',
      desc: '',
      args: [],
    );
  }

  /// `Pack it`
  String get packIt {
    return Intl.message('Pack it', name: 'packIt', desc: '', args: []);
  }

  /// `Choosing…`
  String get packReading {
    return Intl.message('Choosing…', name: 'packReading', desc: '', args: []);
  }

  /// `Nothing to pack`
  String get packNothing {
    return Intl.message(
      'Nothing to pack',
      name: 'packNothing',
      desc: '',
      args: [],
    );
  }

  /// `Everything that fits is already here. Switch on more above.`
  String get packNothingText {
    return Intl.message(
      'Everything that fits is already here. Switch on more above.',
      name: 'packNothingText',
      desc: '',
      args: [],
    );
  }

  /// `No library to choose from yet.`
  String get packNothingChosen {
    return Intl.message(
      'No library to choose from yet.',
      name: 'packNothingChosen',
      desc: '',
      args: [],
    );
  }

  /// `{size}, {free} free on this disk`
  String packSize(Object size, Object free) {
    return Intl.message(
      '$size, $free free on this disk',
      name: 'packSize',
      desc: '',
      args: [size, free],
    );
  }

  /// `{size} needed, only {free} free on this disk`
  String packNoRoom(Object size, Object free) {
    return Intl.message(
      '$size needed, only $free free on this disk',
      name: 'packNoRoom',
      desc: '',
      args: [size, free],
    );
  }

  /// `Lasts {time}`
  String packShort(Object time) {
    return Intl.message(
      'Lasts $time',
      name: 'packShort',
      desc: '',
      args: [time],
    );
  }

  /// `Packed for your trip`
  String get packedForTrip {
    return Intl.message(
      'Packed for your trip',
      name: 'packedForTrip',
      desc: '',
      args: [],
    );
  }

  /// `Packing for your trip, {done} of {total}`
  String packingForTrip(Object done, Object total) {
    return Intl.message(
      'Packing for your trip, $done of $total',
      name: 'packingForTrip',
      desc: '',
      args: [done, total],
    );
  }

  /// `they go when you’re home again`
  String get tripGoes {
    return Intl.message(
      'they go when you’re home again',
      name: 'tripGoes',
      desc: '',
      args: [],
    );
  }

  /// `they stay until you remove them`
  String get tripStays {
    return Intl.message(
      'they stay until you remove them',
      name: 'tripStays',
      desc: '',
      args: [],
    );
  }

  /// `Keep it all`
  String get keepTrip {
    return Intl.message('Keep it all', name: 'keepTrip', desc: '', args: []);
  }

  /// `Remove it all`
  String get removeTrip {
    return Intl.message(
      'Remove it all',
      name: 'removeTrip',
      desc: '',
      args: [],
    );
  }

  /// `Remove what you packed?`
  String get removeTripTitle {
    return Intl.message(
      'Remove what you packed?',
      name: 'removeTripTitle',
      desc: '',
      args: [],
    );
  }

  /// `{albums} go from this computer. What was here before the trip stays.`
  String removeTripMessage(Object albums) {
    return Intl.message(
      '$albums go from this computer. What was here before the trip stays.',
      name: 'removeTripMessage',
      desc: '',
      args: [albums],
    );
  }

  /// `Welcome home. {albums} from your trip removed`
  String homeAgain(Object albums) {
    return Intl.message(
      'Welcome home. $albums from your trip removed',
      name: 'homeAgain',
      desc: '',
      args: [albums],
    );
  }

  /// `Your trip`
  String get forTrip {
    return Intl.message('Your trip', name: 'forTrip', desc: '', args: []);
  }

  /// `and {count} more`
  String andMore(Object count) {
    return Intl.message(
      'and $count more',
      name: 'andMore',
      desc: '',
      args: [count],
    );
  }

  /// `Size of everything`
  String get sizeOfEverything {
    return Intl.message(
      'Size of everything',
      name: 'sizeOfEverything',
      desc: '',
      args: [],
    );
  }

  /// `Ctrl + and Ctrl − work too`
  String get sizeKeys {
    return Intl.message(
      'Ctrl + and Ctrl − work too',
      name: 'sizeKeys',
      desc: '',
      args: [],
    );
  }

  /// `⌘ + and ⌘ − work too`
  String get sizeKeysMac {
    return Intl.message(
      '⌘ + and ⌘ − work too',
      name: 'sizeKeysMac',
      desc: '',
      args: [],
    );
  }

  /// `Make the window larger to see this size`
  String get sizeNeedsWindow {
    return Intl.message(
      'Make the window larger to see this size',
      name: 'sizeNeedsWindow',
      desc: '',
      args: [],
    );
  }

  /// `Rows`
  String get rowHeight {
    return Intl.message('Rows', name: 'rowHeight', desc: '', args: []);
  }

  /// `Compact fits a third more songs on screen`
  String get compactRowsHint {
    return Intl.message(
      'Compact fits a third more songs on screen',
      name: 'compactRowsHint',
      desc: '',
      args: [],
    );
  }

  /// `Comfortable`
  String get comfortable {
    return Intl.message('Comfortable', name: 'comfortable', desc: '', args: []);
  }

  /// `Compact`
  String get compact {
    return Intl.message('Compact', name: 'compact', desc: '', args: []);
  }

  /// `Everything larger`
  String get shortcutLarger {
    return Intl.message(
      'Everything larger',
      name: 'shortcutLarger',
      desc: '',
      args: [],
    );
  }

  /// `Everything smaller`
  String get shortcutSmaller {
    return Intl.message(
      'Everything smaller',
      name: 'shortcutSmaller',
      desc: '',
      args: [],
    );
  }

  /// `Usual size`
  String get shortcutUsualSize {
    return Intl.message(
      'Usual size',
      name: 'shortcutUsualSize',
      desc: '',
      args: [],
    );
  }

  /// `Privacy`
  String get privacy {
    return Intl.message('Privacy', name: 'privacy', desc: '', args: []);
  }

  /// `Every address Rondo talks to from this computer. Nothing is counted or sent to the makers of Rondo.`
  String get privacyIntro {
    return Intl.message(
      'Every address Rondo talks to from this computer. Nothing is counted or sent to the makers of Rondo.',
      name: 'privacyIntro',
      desc: '',
      args: [],
    );
  }

  /// `Speakers and TVs on your network are only spoken to when you play on them.`
  String get privacyNearby {
    return Intl.message(
      'Speakers and TVs on your network are only spoken to when you play on them.',
      name: 'privacyNearby',
      desc: '',
      args: [],
    );
  }

  /// `Needed`
  String get needed {
    return Intl.message('Needed', name: 'needed', desc: '', args: []);
  }

  /// `Now`
  String get contactNow {
    return Intl.message('Now', name: 'contactNow', desc: '', args: []);
  }

  /// `{count, plural, =1{1 minute ago} other{{count} minutes ago}}`
  String contactMinutes(num count) {
    return Intl.plural(
      count,
      one: '1 minute ago',
      other: '$count minutes ago',
      name: 'contactMinutes',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 hour ago} other{{count} hours ago}}`
  String contactHours(num count) {
    return Intl.plural(
      count,
      one: '1 hour ago',
      other: '$count hours ago',
      name: 'contactHours',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{1 day ago} other{{count} days ago}}`
  String contactDays(num count) {
    return Intl.plural(
      count,
      one: '1 day ago',
      other: '$count days ago',
      name: 'contactDays',
      desc: '',
      args: [count],
    );
  }

  /// `Yesterday`
  String get contactYesterday {
    return Intl.message(
      'Yesterday',
      name: 'contactYesterday',
      desc: '',
      args: [],
    );
  }

  /// `Your server. Music, covers, playlists.`
  String get talkServer {
    return Intl.message(
      'Your server. Music, covers, playlists.',
      name: 'talkServer',
      desc: '',
      args: [],
    );
  }

  /// `Songs you don’t own`
  String get talkOcto {
    return Intl.message(
      'Songs you don’t own',
      name: 'talkOcto',
      desc: '',
      args: [],
    );
  }

  /// `What you play`
  String get talkPlays {
    return Intl.message('What you play', name: 'talkPlays', desc: '', args: []);
  }

  /// `Albums you ask for`
  String get talkLidarr {
    return Intl.message(
      'Albums you ask for',
      name: 'talkLidarr',
      desc: '',
      args: [],
    );
  }

  /// `Artist and title, to find lyrics`
  String get talkLyrics {
    return Intl.message(
      'Artist and title, to find lyrics',
      name: 'talkLyrics',
      desc: '',
      args: [],
    );
  }

  /// `What you search for outside your library`
  String get talkSearch {
    return Intl.message(
      'What you search for outside your library',
      name: 'talkSearch',
      desc: '',
      args: [],
    );
  }

  /// `Covers and previews from outside your library`
  String get talkDeezerFiles {
    return Intl.message(
      'Covers and previews from outside your library',
      name: 'talkDeezerFiles',
      desc: '',
      args: [],
    );
  }

  /// `Artist and album names`
  String get talkNames {
    return Intl.message(
      'Artist and album names',
      name: 'talkNames',
      desc: '',
      args: [],
    );
  }

  /// `Covers for albums that have none`
  String get talkCovers {
    return Intl.message(
      'Covers for albums that have none',
      name: 'talkCovers',
      desc: '',
      args: [],
    );
  }

  /// `Pictures of artists`
  String get talkPictures {
    return Intl.message(
      'Pictures of artists',
      name: 'talkPictures',
      desc: '',
      args: [],
    );
  }

  /// `Asks once a day for a new version`
  String get talkVersion {
    return Intl.message(
      'Asks once a day for a new version',
      name: 'talkVersion',
      desc: '',
      args: [],
    );
  }

  /// `Keep a journal`
  String get keepJournal {
    return Intl.message(
      'Keep a journal',
      name: 'keepJournal',
      desc: '',
      args: [],
    );
  }

  /// `On this computer only`
  String get onThisComputerOnly {
    return Intl.message(
      'On this computer only',
      name: 'onThisComputerOnly',
      desc: '',
      args: [],
    );
  }

  /// `Forget everything I’ve played here`
  String get forgetPlays {
    return Intl.message(
      'Forget everything I’ve played here',
      name: 'forgetPlays',
      desc: '',
      args: [],
    );
  }

  /// `Counts on your server stay`
  String get forgetPlaysHint {
    return Intl.message(
      'Counts on your server stay',
      name: 'forgetPlaysHint',
      desc: '',
      args: [],
    );
  }

  /// `Forget`
  String get forget {
    return Intl.message('Forget', name: 'forget', desc: '', args: []);
  }

  /// `Forget everything you’ve played here?`
  String get forgetPlaysQuestion {
    return Intl.message(
      'Forget everything you’ve played here?',
      name: 'forgetPlaysQuestion',
      desc: '',
      args: [],
    );
  }

  /// `Your journal, your year and the places where you left off are deleted from this computer. This can’t be undone.`
  String get forgetPlaysMessage {
    return Intl.message(
      'Your journal, your year and the places where you left off are deleted from this computer. This can’t be undone.',
      name: 'forgetPlaysMessage',
      desc: '',
      args: [],
    );
  }

  /// `Couldn’t forget it. Try again.`
  String get forgetFailed {
    return Intl.message(
      'Couldn’t forget it. Try again.',
      name: 'forgetFailed',
      desc: '',
      args: [],
    );
  }

  /// `Forgotten`
  String get playsForgotten {
    return Intl.message(
      'Forgotten',
      name: 'playsForgotten',
      desc: '',
      args: [],
    );
  }

  /// `Library check-up`
  String get checkUp {
    return Intl.message(
      'Library check-up',
      name: 'checkUp',
      desc: '',
      args: [],
    );
  }

  /// `In good shape`
  String get inGoodShape {
    return Intl.message(
      'In good shape',
      name: 'inGoodShape',
      desc: '',
      args: [],
    );
  }

  /// `Some work to do`
  String get someWorkToDo {
    return Intl.message(
      'Some work to do',
      name: 'someWorkToDo',
      desc: '',
      args: [],
    );
  }

  /// `Everything is in order`
  String get allInOrder {
    return Intl.message(
      'Everything is in order',
      name: 'allInOrder',
      desc: '',
      args: [],
    );
  }

  /// `{good} of {total} albums have everything they need.`
  String albumsHaveAll(Object good, Object total) {
    return Intl.message(
      '$good of $total albums have everything they need.',
      name: 'albumsHaveAll',
      desc: '',
      args: [good, total],
    );
  }

  /// `Albums without a cover`
  String get withoutCover {
    return Intl.message(
      'Albums without a cover',
      name: 'withoutCover',
      desc: '',
      args: [],
    );
  }

  /// `Pick one from MusicBrainz`
  String get withoutCoverText {
    return Intl.message(
      'Pick one from MusicBrainz',
      name: 'withoutCoverText',
      desc: '',
      args: [],
    );
  }

  /// `Looking at covers, {done} of {total}`
  String coversLooked(Object done, Object total) {
    return Intl.message(
      'Looking at covers, $done of $total',
      name: 'coversLooked',
      desc: '',
      args: [done, total],
    );
  }

  /// `Low quality`
  String get lowQuality {
    return Intl.message('Low quality', name: 'lowQuality', desc: '', args: []);
  }

  /// `Under 192 kbps`
  String get lowQualityText {
    return Intl.message(
      'Under 192 kbps',
      name: 'lowQualityText',
      desc: '',
      args: [],
    );
  }

  /// `Gaps in the numbering`
  String get numberGaps {
    return Intl.message(
      'Gaps in the numbering',
      name: 'numberGaps',
      desc: '',
      args: [],
    );
  }

  /// `A song seems to be missing`
  String get numberGapsText {
    return Intl.message(
      'A song seems to be missing',
      name: 'numberGapsText',
      desc: '',
      args: [],
    );
  }

  /// `Same album twice`
  String get sameAlbumTwice {
    return Intl.message(
      'Same album twice',
      name: 'sameAlbumTwice',
      desc: '',
      args: [],
    );
  }

  /// `Two copies next to each other`
  String get sameAlbumTwiceText {
    return Intl.message(
      'Two copies next to each other',
      name: 'sameAlbumTwiceText',
      desc: '',
      args: [],
    );
  }

  /// `{first} and {second} next to each other`
  String formatsNextToEachOther(Object first, Object second) {
    return Intl.message(
      '$first and $second next to each other',
      name: 'formatsNextToEachOther',
      desc: '',
      args: [first, second],
    );
  }

  /// `No year or genre`
  String get noYearOrGenre {
    return Intl.message(
      'No year or genre',
      name: 'noYearOrGenre',
      desc: '',
      args: [],
    );
  }

  /// `They get lost in sorting`
  String get noYearOrGenreText {
    return Intl.message(
      'They get lost in sorting',
      name: 'noYearOrGenreText',
      desc: '',
      args: [],
    );
  }

  /// `Rondo hasn’t read your library yet`
  String get checkUpNoLibrary {
    return Intl.message(
      'Rondo hasn’t read your library yet',
      name: 'checkUpNoLibrary',
      desc: '',
      args: [],
    );
  }

  /// `It needs your server for that once.`
  String get checkUpNoLibraryText {
    return Intl.message(
      'It needs your server for that once.',
      name: 'checkUpNoLibraryText',
      desc: '',
      args: [],
    );
  }

  /// `Skip`
  String get skipCover {
    return Intl.message('Skip', name: 'skipCover', desc: '', args: []);
  }

  /// `MusicBrainz has none for it`
  String get noCoverFound {
    return Intl.message(
      'MusicBrainz has none for it',
      name: 'noCoverFound',
      desc: '',
      args: [],
    );
  }

  /// `Couldn’t look now`
  String get coverSearchFailed {
    return Intl.message(
      'Couldn’t look now',
      name: 'coverSearchFailed',
      desc: '',
      args: [],
    );
  }

  /// `{name} has a cover now`
  String coverChosen(Object name) {
    return Intl.message(
      '$name has a cover now',
      name: 'coverChosen',
      desc: '',
      args: [name],
    );
  }

  /// `That cover couldn’t be fetched`
  String get coverNotSaved {
    return Intl.message(
      'That cover couldn’t be fetched',
      name: 'coverNotSaved',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{Number {numbers} is missing} other{Numbers {numbers} are missing}}`
  String songsMissing(num count, Object numbers) {
    return Intl.plural(
      count,
      one: 'Number $numbers is missing',
      other: 'Numbers $numbers are missing',
      name: 'songsMissing',
      desc: '',
      args: [count, numbers],
    );
  }

  /// `{songs} at {rate} kbps`
  String songsLow(Object songs, Object rate) {
    return Intl.message(
      '$songs at $rate kbps',
      name: 'songsLow',
      desc: '',
      args: [songs, rate],
    );
  }

  /// `No year`
  String get noYear {
    return Intl.message('No year', name: 'noYear', desc: '', args: []);
  }

  /// `No genre`
  String get noGenre {
    return Intl.message('No genre', name: 'noGenre', desc: '', args: []);
  }

  /// `No year, no genre`
  String get noYearNoGenre {
    return Intl.message(
      'No year, no genre',
      name: 'noYearNoGenre',
      desc: '',
      args: [],
    );
  }

  /// `Nothing left here`
  String get nothingLeftHere {
    return Intl.message(
      'Nothing left here',
      name: 'nothingLeftHere',
      desc: '',
      args: [],
    );
  }

  /// `Rondo only points these out. You change the files on your server.`
  String get onlyPointsOut {
    return Intl.message(
      'Rondo only points these out. You change the files on your server.',
      name: 'onlyPointsOut',
      desc: '',
      args: [],
    );
  }

  /// `Save the list as a text file`
  String get saveListAsText {
    return Intl.message(
      'Save the list as a text file',
      name: 'saveListAsText',
      desc: '',
      args: [],
    );
  }

  /// `The list is saved`
  String get listSaved {
    return Intl.message(
      'The list is saved',
      name: 'listSaved',
      desc: '',
      args: [],
    );
  }

  /// `The list couldn’t be saved`
  String get listNotSaved {
    return Intl.message(
      'The list couldn’t be saved',
      name: 'listNotSaved',
      desc: '',
      args: [],
    );
  }

  /// `Pick the right one. It shows in Rondo on this computer; your files stay untouched.`
  String get pickCoverText {
    return Intl.message(
      'Pick the right one. It shows in Rondo on this computer; your files stay untouched.',
      name: 'pickCoverText',
      desc: '',
      args: [],
    );
  }

  /// `Find a cover`
  String get findCover {
    return Intl.message('Find a cover', name: 'findCover', desc: '', args: []);
  }

  /// `Rondo read this as`
  String get readThisAs {
    return Intl.message(
      'Rondo read this as',
      name: 'readThisAs',
      desc: '',
      args: [],
    );
  }

  /// `Search for “{query}” instead`
  String searchWordsInstead(Object query) {
    return Intl.message(
      'Search for “$query” instead',
      name: 'searchWordsInstead',
      desc: '',
      args: [query],
    );
  }

  /// `No songs fit`
  String get noSongsFit {
    return Intl.message('No songs fit', name: 'noSongsFit', desc: '', args: []);
  }

  /// `Take something off to see more.`
  String get takeOffToSeeMore {
    return Intl.message(
      'Take something off to see more.',
      name: 'takeOffToSeeMore',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, =1{Play 1 song} other{Play {count} songs}}`
  String playSongsCount(num count) {
    return Intl.plural(
      count,
      one: 'Play 1 song',
      other: 'Play $count songs',
      name: 'playSongsCount',
      desc: '',
      args: [count],
    );
  }

  /// `Keep as playlist`
  String get keepAsPlaylist {
    return Intl.message(
      'Keep as playlist',
      name: 'keepAsPlaylist',
      desc: '',
      args: [],
    );
  }

  /// `none`
  String get chipNone {
    return Intl.message('none', name: 'chipNone', desc: '', args: []);
  }

  /// `over {value}`
  String chipOver(Object value) {
    return Intl.message(
      'over $value',
      name: 'chipOver',
      desc: '',
      args: [value],
    );
  }

  /// `under {value}`
  String chipUnder(Object value) {
    return Intl.message(
      'under $value',
      name: 'chipUnder',
      desc: '',
      args: [value],
    );
  }

  /// `in the last {value}`
  String chipInLast(Object value) {
    return Intl.message(
      'in the last $value',
      name: 'chipInLast',
      desc: '',
      args: [value],
    );
  }

  /// `not in the last {value}`
  String chipNotInLast(Object value) {
    return Intl.message(
      'not in the last $value',
      name: 'chipNotInLast',
      desc: '',
      args: [value],
    );
  }

  /// `{low} to {high}`
  String rangeOf(Object low, Object high) {
    return Intl.message(
      '$low to $high',
      name: 'rangeOf',
      desc: '',
      args: [low, high],
    );
  }

  /// `{count, plural, =1{1 star} other{{count} stars}}`
  String valueStars(num count) {
    return Intl.plural(
      count,
      one: '1 star',
      other: '$count stars',
      name: 'valueStars',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{day} other{{count} days}}`
  String periodDays(num count) {
    return Intl.plural(
      count,
      one: 'day',
      other: '$count days',
      name: 'periodDays',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{week} other{{count} weeks}}`
  String periodWeeks(num count) {
    return Intl.plural(
      count,
      one: 'week',
      other: '$count weeks',
      name: 'periodWeeks',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, =1{month} other{{count} months}}`
  String periodMonths(num count) {
    return Intl.plural(
      count,
      one: 'month',
      other: '$count months',
      name: 'periodMonths',
      desc: '',
      args: [count],
    );
  }

  /// `{list} or {last}`
  String ruleListOr(Object list, Object last) {
    return Intl.message(
      '$list or $last',
      name: 'ruleListOr',
      desc: '',
      args: [list, last],
    );
  }

  /// `{field}: {value}`
  String chipOf(Object field, Object value) {
    return Intl.message(
      '$field: $value',
      name: 'chipOf',
      desc: '',
      args: [field, value],
    );
  }

  /// `“{line}”`
  String lyricLine(Object line) {
    return Intl.message('“$line”', name: 'lyricLine', desc: '', args: [line]);
  }

  /// `“{line}” at {time}`
  String lyricLineAt(Object line, Object time) {
    return Intl.message(
      '“$line” at $time',
      name: 'lyricLineAt',
      desc: '',
      args: [line, time],
    );
  }

  /// `No saved lyrics have these words`
  String get noLyricsFound {
    return Intl.message(
      'No saved lyrics have these words',
      name: 'noLyricsFound',
      desc: '',
      args: [],
    );
  }

  /// `Searches the lyrics of the songs saved on this computer.`
  String get lyricsSearchHint {
    return Intl.message(
      'Searches the lyrics of the songs saved on this computer.',
      name: 'lyricsSearchHint',
      desc: '',
      args: [],
    );
  }

  /// `Did you mean “{name}”?`
  String didYouMean(Object name) {
    return Intl.message(
      'Did you mean “$name”?',
      name: 'didYouMean',
      desc: '',
      args: [name],
    );
  }

  /// `In the lyrics`
  String get inTheLyrics {
    return Intl.message(
      'In the lyrics',
      name: 'inTheLyrics',
      desc: '',
      args: [],
    );
  }

  /// `yes`
  String get chipYes {
    return Intl.message('yes', name: 'chipYes', desc: '', args: []);
  }

  /// `no`
  String get chipNo {
    return Intl.message('no', name: 'chipNo', desc: '', args: []);
  }

  /// `Music that goes with {name}`
  String driftIdleFrom(Object name) {
    return Intl.message(
      'Music that goes with $name',
      name: 'driftIdleFrom',
      desc: '',
      args: [name],
    );
  }

  /// `Continue from {device}`
  String continueFrom(Object device) {
    return Intl.message(
      'Continue from $device',
      name: 'continueFrom',
      desc: '',
      args: [device],
    );
  }

  /// `{count, plural, one{A liked song was replaced on the server. The new file has your like.} other{{count} liked songs were replaced on the server. The new files have your likes.}}`
  String likesMoved(int count) {
    return Intl.plural(
      count,
      one:
          'A liked song was replaced on the server. The new file has your like.',
      other:
          '$count liked songs were replaced on the server. The new files have your likes.',
      name: 'likesMoved',
      desc: '',
      args: [count],
    );
  }

  /// `Could not save this on the server`
  String get couldNotSaveOnServer {
    return Intl.message(
      'Could not save this on the server',
      name: 'couldNotSaveOnServer',
      desc: '',
      args: [],
    );
  }

  /// `Show only my songs`
  String get showOnlyMySongs {
    return Intl.message(
      'Show only my songs',
      name: 'showOnlyMySongs',
      desc: '',
      args: [],
    );
  }

  /// `Show full album`
  String get showFullAlbum {
    return Intl.message(
      'Show full album',
      name: 'showFullAlbum',
      desc: '',
      args: [],
    );
  }

  /// `Download missing songs to server`
  String get downloadMissingToServer {
    return Intl.message(
      'Download missing songs to server',
      name: 'downloadMissingToServer',
      desc: '',
      args: [],
    );
  }

  /// `Looking up the full album…`
  String get lookingUpFullAlbum {
    return Intl.message(
      'Looking up the full album…',
      name: 'lookingUpFullAlbum',
      desc: '',
      args: [],
    );
  }

  /// `Could not find this album on MusicBrainz or Deezer.`
  String get fullAlbumNotFound {
    return Intl.message(
      'Could not find this album on MusicBrainz or Deezer.',
      name: 'fullAlbumNotFound',
      desc: '',
      args: [],
    );
  }

  /// `You have all {count} songs ({source}).`
  String haveAllSongs(Object count, Object source) {
    return Intl.message(
      'You have all $count songs ($source).',
      name: 'haveAllSongs',
      desc: '',
      args: [count, source],
    );
  }

  /// `{have} of {count} songs in your library ({source}).`
  String haveSomeSongs(Object have, Object count, Object source) {
    return Intl.message(
      '$have of $count songs in your library ($source).',
      name: 'haveSomeSongs',
      desc: '',
      args: [have, count, source],
    );
  }

  /// `Also in your library`
  String get alsoInYourLibrary {
    return Intl.message(
      'Also in your library',
      name: 'alsoInYourLibrary',
      desc: '',
      args: [],
    );
  }

  /// `Could not change the playlist`
  String get couldNotChangePlaylist {
    return Intl.message(
      'Could not change the playlist',
      name: 'couldNotChangePlaylist',
      desc: '',
      args: [],
    );
  }

  /// `Single`
  String get releaseSingle {
    return Intl.message('Single', name: 'releaseSingle', desc: '', args: []);
  }

  /// `EP`
  String get releaseEp {
    return Intl.message('EP', name: 'releaseEp', desc: '', args: []);
  }

  /// `Live album`
  String get releaseLive {
    return Intl.message('Live album', name: 'releaseLive', desc: '', args: []);
  }

  /// `in your library`
  String get inYourLibraryNote {
    return Intl.message(
      'in your library',
      name: 'inYourLibraryNote',
      desc: '',
      args: [],
    );
  }

  /// `Drag to resize`
  String get dragToResize {
    return Intl.message(
      'Drag to resize',
      name: 'dragToResize',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, one{Download 1 new song} other{Download {count} new songs}}`
  String downloadNewSongs(int count) {
    return Intl.plural(
      count,
      one: 'Download 1 new song',
      other: 'Download $count new songs',
      name: 'downloadNewSongs',
      desc: '',
      args: [count],
    );
  }

  /// `Tracks missing from your library stream on demand, from {url}`
  String octoReadyFrom(Object url) {
    return Intl.message(
      'Tracks missing from your library stream on demand, from $url',
      name: 'octoReadyFrom',
      desc: '',
      args: [url],
    );
  }

  /// `Nothing in your library matches “{query}”.`
  String nothingOwnedMatches(Object query) {
    return Intl.message(
      'Nothing in your library matches “$query”.',
      name: 'nothingOwnedMatches',
      desc: '',
      args: [query],
    );
  }

  /// `Search`
  String get searchResults {
    return Intl.message('Search', name: 'searchResults', desc: '', args: []);
  }

  /// `“{title}” is not in your library`
  String isNotInYourLibrary(Object title) {
    return Intl.message(
      '“$title” is not in your library',
      name: 'isNotInYourLibrary',
      desc: '',
      args: [title],
    );
  }

  /// `Nothing kept yet`
  String get nothingKeptYet {
    return Intl.message(
      'Nothing kept yet',
      name: 'nothingKeptYet',
      desc: '',
      args: [],
    );
  }

  /// `{used} of {limit}`
  String usedOf(Object used, Object limit) {
    return Intl.message(
      '$used of $limit',
      name: 'usedOf',
      desc: '',
      args: [used, limit],
    );
  }

  /// `{count, plural, one{1 song} other{{count} songs}} kept, {queued} in this queue`
  String cachedInQueue(int count, int queued) {
    return Intl.message(
      '${Intl.plural(count, one: '1 song', other: '$count songs')} kept, $queued in this queue',
      name: 'cachedInQueue',
      desc: '',
      args: [count, queued],
    );
  }

  /// `Getting the next songs ready is off. Turn it on in Quality and storage.`
  String get queueCacheOff {
    return Intl.message(
      'Getting the next songs ready is off. Turn it on in Quality and storage.',
      name: 'queueCacheOff',
      desc: '',
      args: [],
    );
  }

  /// `file missing`
  String get fileMissing {
    return Intl.message(
      'file missing',
      name: 'fileMissing',
      desc: '',
      args: [],
    );
  }

  /// `In the queue`
  String get inTheQueue {
    return Intl.message('In the queue', name: 'inTheQueue', desc: '', args: []);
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
