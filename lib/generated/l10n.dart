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
