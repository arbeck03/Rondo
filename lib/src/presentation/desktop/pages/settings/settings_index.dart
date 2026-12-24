import 'package:flutter/foundation.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';

/// Something Settings search can find.
@immutable
class SettingsEntry {
  const SettingsEntry(this.section, this.title, [this.words = '']);

  final DeskSettingsSection section;
  final String title;

  /// Other words that find it: its explanation, or what people call it.
  final String words;
}

/// Every setting, for the search field.
List<SettingsEntry> settingsIndex(S s) {
  List<SettingsEntry> of(
    DeskSettingsSection section,
    Map<String, String> entries,
  ) => [
    for (final MapEntry(key: title, value: words) in entries.entries)
      SettingsEntry(section, title, words),
  ];
  return [
    ...of(DeskSettingsSection.servers, {
      s.addressAtHome: 'url',
      s.addressAway: 'url remote',
      s.library: '',
      s.addServer: 'account',
      s.logOut: 'account',
      'Octo': s.octoHint,
    }),
    ...of(DeskSettingsSection.sound, {
      s.playThrough: s.playThroughHint,
      s.evenOutVolume: 'normalization replaygain loudness',
      s.infinitePlayback: s.infinitePlaybackHint,
      s.learnFromWhatIPlay: s.learnFromListeningHint,
      s.lyricsAlignment: s.lyrics,
      s.lyricsTextSize: s.lyrics,
      s.findMissingLyrics: 'lrclib',
      s.keepScreenOn: s.fullWindowPlayer,
    }),
    ...of(DeskSettingsSection.quality, {
      s.streamingQuality: 'bitrate kbps',
      s.savedSongs: 'download bitrate kbps',
      s.nextSongsReady: 'cache',
      s.showOfflineSwitch: s.showOfflineSwitchHint,
      s.keepItIn: 'folder download storage',
      s.nextSongsShort: 'cache storage empty',
      s.covers: 'image cache storage',
      s.contentUpdateInterval: s.sync,
      s.continueElsewhere: s.sync,
      s.keepLikes: s.sync,
      s.refreshNow: s.sync,
    }),
    ...of(DeskSettingsSection.look, {
      s.colourScheme: 'theme dark light',
      s.letters: 'font',
      s.sizeOfEverything: 'zoom scale larger smaller',
      s.rowHeight: s.compactRowsHint,
      s.colourFromCover: s.colourFromCoverHint,
      s.matchButtonColours: '',
      s.hideSongRatings: 'stars',
      s.startOn: 'page',
      s.openLibraryOn: 'tab',
      s.showLetterIndex: '',
    }),
    ...of(DeskSettingsSection.home, {
      s.arrangeHome: 'rows order',
      s.drift: '',
      s.whereYouLeftOff: '',
      s.enablePins: s.enablePinsHint,
    }),
    ...of(DeskSettingsSection.connections, {
      'ListenBrainz': s.countsWhatYouPlay,
      'Last.fm': s.countsWhatYouPlay,
      'Lidarr': s.lidarrHint,
      'fanart.tv': s.picturesOfArtists,
      s.lookBeyondLibrary: 'deezer catalogue',
      s.playPreviews: s.playPreviewsHint,
      s.offerToGetAlbums: 'lidarr',
    }),
    ...of(DeskSettingsSection.desktop, {
      s.whenICloseTheWindow: s.keepPlayingInTray,
      s.openAtLogin: '',
      s.startMinimised: s.startMinimisedHint,
      s.titleBar: 'window',
      s.keepMiniOnTop: '',
      s.showInSystemMediaControls: s.systemMediaControlsHint,
      s.notifySongChanges: 'notification',
      s.keyboardShortcuts: 'keys',
    }),
    ...of(DeskSettingsSection.privacy, {
      s.privacy: 'address network internet track',
      s.keepJournal: 'history plays',
      s.forgetPlays: 'history delete clear',
    }),
    ...of(DeskSettingsSection.checkUp, {
      s.checkUp: 'health tags quality missing double',
      s.withoutCover: s.checkUp,
      s.lowQuality: s.checkUp,
      s.sameAlbumTwice: 'duplicate',
    }),
    ...of(DeskSettingsSection.about, {
      s.checkForUpdates: 'version update',
      s.whatChanged: s.changelog,
      s.sourceCode: 'github',
      s.licences: '',
      s.appLog: s.appLogHint,
      s.tellUsOnGithub: 'bug issue support',
      s.queueCache: '',
    }),
  ];
}

/// The settings whose title, words or page hold every word of [query];
/// titles first.
List<SettingsEntry> findSettings(S s, String query) {
  final words = query.toLowerCase().split(RegExp(r'\s+'))
    ..removeWhere((word) => word.isEmpty);
  if (words.isEmpty) return const [];
  bool holds(String text) => words.every(text.toLowerCase().contains);
  final index = settingsIndex(s);
  final byTitle = [
    for (final entry in index)
      if (holds(entry.title)) entry,
  ];
  return [
    ...byTitle,
    for (final entry in index)
      if (!byTitle.contains(entry) &&
          holds('${entry.title} ${entry.words} ${entry.section.label(s)}'))
        entry,
  ];
}
