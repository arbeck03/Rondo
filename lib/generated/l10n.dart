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

  /// `Search albums, artists, songs, playlists`
  String get searchPlaceholder {
    return Intl.message(
      'Search albums, artists, songs, playlists',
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

  /// `Stage view`
  String get stageView {
    return Intl.message(
      'Stage view',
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

  /// `Pin albums, artists or playlists from their menu.`
  String get pinnedEmpty {
    return Intl.message(
      'Pin albums, artists or playlists from their menu.',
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

  /// `Nothing to resume in "{name}"`
  String nothingToResume(Object name) {
    return Intl.message(
      'Nothing to resume in "$name"',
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

  /// `Nothing to play in "{name}"`
  String nothingToPlay(Object name) {
    return Intl.message(
      'Nothing to play in "$name"',
      name: 'nothingToPlay',
      desc: '',
      args: [name],
    );
  }

  /// `Could not start playing "{name}"`
  String couldNotPlay(Object name) {
    return Intl.message(
      'Could not start playing "$name"',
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
