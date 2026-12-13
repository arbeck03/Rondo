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

  static String m0(name) => "Add “${name}” to playlist";

  static String m1(count) =>
      "${Intl.plural(count, one: 'Add 1 song to playlist', other: 'Add ${count} songs to playlist')}";

  static String m2(count) =>
      "${Intl.plural(count, zero: 'Add to playlist', one: 'Add to 1 playlist', other: 'Add to ${count} playlists')}";

  static String m3(name) => "Added to ${name}";

  static String m4(count) =>
      "${Intl.plural(count, one: 'Added to 1 playlist', other: 'Added to ${count} playlists')}";

  static String m5(count) =>
      "${Intl.plural(count, one: '1 album', other: '${count} albums')}";

  static String m6(name) => "${name} and more";

  static String m7(count) =>
      "${Intl.plural(count, one: '${count} artist', other: '${count} artists')}";

  static String m8(when, count) => "Busiest: ${when}, ${count} listens";

  static String m9(fans, source) => "${fans} fans on ${source}";

  static String m10(host) =>
      "${host} uses a certificate Rondo can’t verify. Trust it only if you set up this server yourself.";

  static String m11(change, period) => "${change} vs ${period}";

  static String m12(name) => "Connected as ${name}";

  static String m13(error) => "Could not move the downloads: ${error}";

  static String m14(name) => "Could not start playing \"${name}\"";

  static String m15(error) => "Could not save the log: ${error}";

  static String m16(number) => "Colours ${number}";

  static String m17(count) => "${count} days ago";

  static String m18(count) => "${count} days";

  static String m19(number) => "Disc ${number}";

  static String m20(service) => "Discover music on ${service}";

  static String m21(done, total) => "Downloading ${done} of ${total}";

  static String m22(count) =>
      "${Intl.plural(count, one: 'Downloading 1 song', other: 'Downloading ${count} songs')}";

  static String m23(count) =>
      "${Intl.plural(count, one: '1 album', other: '${count} albums')}";

  static String m24(count) =>
      "${Intl.plural(count, one: '1 playlist', other: '${count} playlists')}";

  static String m25(path) => "Downloads moved to ${path}";

  static String m26(name) => "Drag to reorder ${name}";

  static String m27(estimated, total) =>
      "${estimated} of ${total} listens had no track length; each counts as a typical song.";

  static String m28(count) =>
      "${Intl.plural(count, one: 'from 1 country', other: 'from ${count} countries')}";

  static String m29(count) => "${count} h ago";

  static String m30(hours, minutes) => "${hours} h ${minutes} min";

  static String m31(gain) => "${gain} dB album";

  static String m32(format, bits) => "${format} · ${bits}-bit";

  static String m33(gain) => "${gain} dB track";

  static String m34(letter) => "Jump to ${letter}";

  static String m35(rate) => "${rate} kbps";

  static String m36(name) => "Added “${name}” to Lidarr";

  static String m37(name) => "“${name}” is already in Lidarr";

  static String m38(title) => "Lidarr could not find “${title}”.";

  static String m39(title) => "Lidarr added “${title}”";

  static String m40(title, percent) => "Lidarr adds “${title}” at ${percent}%";

  static String m41(title) => "Looking up “${title}” in Lidarr…";

  static String m42(title) => "Lidarr monitors “${title}”";

  static String m43(quality) => "Quality: ${quality}";

  static String m44(folder) => "Root folder: ${folder}";

  static String m45(title) => "Lidarr has “${title}” but does not monitor it";

  static String m46(count) =>
      "${Intl.plural(count, one: '${count} listen', other: '${count} listens')}";

  static String m47(month) => "Listens per day, ${month}";

  static String m48(year) => "Listens per month, ${year}";

  static String m49(count) =>
      "${Intl.plural(count, one: 'Its downloaded song will be deleted from this computer.', other: 'Its ${count} downloaded songs will be deleted from this computer.')}";

  static String m50(name) => "Log out of ${name}?";

  static String m51(alignment) => "Text alignment: ${alignment}";

  static String m52(count) => "${count} min ago";

  static String m53(minutes) => "${minutes} min";

  static String m54(count) =>
      "${Intl.plural(count, one: '${count} minute', other: '${count} minutes')}";

  static String m55(count) => "${count} min";

  static String m56(count) =>
      "${Intl.plural(count, one: '1 more download waiting', other: '${count} more downloads waiting')}";

  static String m57(name) => "More from ${name}";

  static String m58(size, path) =>
      "${size} moves to ${path}. Playback of downloads waits until it\'s done.";

  static String m59(query) => "No playlist matches “${query}”";

  static String m60(name) => "Nothing to play in \"${name}\"";

  static String m61(name) => "Nothing to resume in \"${name}\"";

  static String m62(source) => "Open on ${source}";

  static String m63(name) => "Options for ${name}";

  static String m64(when) => "Peak: ${when}";

  static String m65(count) =>
      "${Intl.plural(count, one: '1 play', other: '${count} plays')}";

  static String m66(name) => "Play ${name}";

  static String m67(source) => "30-second previews from ${source}";

  static String m68(name) => "Next from ${name}";

  static String m69(count) => "Rate ${count} of 5";

  static String m70(count) => "Rating: ${count} of 5";

  static String m71(name) => "Remove download of ${name}";

  static String m72(name) => "Remove the download of \"${name}\"?";

  static String m73(query) => "Results for “${query}”";

  static String m74(time) => "Resume at ${time}";

  static String m75(name) => "Resume ${name}";

  static String m76(name, time) => "Resume · ${name} ${time}";

  static String m77(count, query) =>
      "${Intl.plural(count, one: '${count} more song matches “${query}” without filters.', other: '${count} more songs match “${query}” without filters.')}";

  static String m78(query) => "${query} Mix";

  static String m79(count) => "${count} songs from your search";

  static String m80(count) =>
      "${Intl.plural(count, one: '${count} result', other: '${count} results')}";

  static String m81(server) => "${server} server found";

  static String m82(count) => "Show all ${count}";

  static String m83(count) => "Show all ${count} songs";

  static String m84(count) => "After ${count} songs";

  static String m85(count) => "${count} min";

  static String m86(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m87(count) =>
      "${Intl.plural(count, one: 'Stops after this song', other: 'Stops after ${count} songs')}";

  static String m88(time) => "Stops at ${time}";

  static String m89(time) => "Stops in ${time}";

  static String m90(state) => "Sleep timer: ${state}";

  static String m91(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m92(index, count) => "Song ${index} of ${count}";

  static String m93(count) =>
      "${Intl.plural(count, one: '1 selected', other: '${count} selected')}";

  static String m94(time) => "Today, ${time}";

  static String m95(index, count) => "Track ${index} of ${count}";

  static String m96(version) => "Rondo ${version} is available";

  static String m97(ago) => "updated ${ago}";

  static String m98(when) => "Updates: ${when}";

  static String m99(size) => "${size} used";

  static String m100(version) => "Version ${version}";

  static String m101(time) => "Yesterday, ${time}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "accounts": MessageLookupByLibrary.simpleMessage("Accounts"),
    "add": MessageLookupByLibrary.simpleMessage("Add"),
    "addFavourite": MessageLookupByLibrary.simpleMessage("Add to favourites"),
    "addItemToPlaylist": m0,
    "addServer": MessageLookupByLibrary.simpleMessage("Add server"),
    "addSongsToPlaylist": m1,
    "addToFavourites": MessageLookupByLibrary.simpleMessage(
      "Add to favourites",
    ),
    "addToLidarr": MessageLookupByLibrary.simpleMessage("Add to Lidarr"),
    "addToPlaylist": MessageLookupByLibrary.simpleMessage("Add to playlist"),
    "addToPlaylists": m2,
    "addToQueue": MessageLookupByLibrary.simpleMessage("Add to queue"),
    "addedToPlaylist": m3,
    "addedToPlaylists": m4,
    "addedToQueue": MessageLookupByLibrary.simpleMessage("Added to queue"),
    "addresses": MessageLookupByLibrary.simpleMessage("Addresses"),
    "album": MessageLookupByLibrary.simpleMessage("Album"),
    "albumArtists": MessageLookupByLibrary.simpleMessage("Album artists"),
    "albumCount": m5,
    "albumNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "You\'re offline and this album isn\'t downloaded.",
    ),
    "albums": MessageLookupByLibrary.simpleMessage("Albums"),
    "albumsYouDontHave": MessageLookupByLibrary.simpleMessage(
      "Albums you don\'t have",
    ),
    "alignCentre": MessageLookupByLibrary.simpleMessage("Centre"),
    "alignLeft": MessageLookupByLibrary.simpleMessage("Left"),
    "alignRight": MessageLookupByLibrary.simpleMessage("Right"),
    "allArtists": MessageLookupByLibrary.simpleMessage("All artists"),
    "allGenres": MessageLookupByLibrary.simpleMessage("All genres"),
    "allLabel": MessageLookupByLibrary.simpleMessage("All"),
    "allTime": MessageLookupByLibrary.simpleMessage("All time"),
    "alreadyHasSong": MessageLookupByLibrary.simpleMessage(
      "Already has this song",
    ),
    "always": MessageLookupByLibrary.simpleMessage("Always"),
    "anyLabel": MessageLookupByLibrary.simpleMessage("Any"),
    "app": MessageLookupByLibrary.simpleMessage("App"),
    "appFont": MessageLookupByLibrary.simpleMessage("App font"),
    "appearsOn": MessageLookupByLibrary.simpleMessage("Appears on"),
    "artist": MessageLookupByLibrary.simpleMessage("Artist"),
    "artistAndMore": m6,
    "artistOffline": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. This artist needs a connection.",
    ),
    "artists": MessageLookupByLibrary.simpleMessage("Artists"),
    "artistsCount": m7,
    "artistsYouDontTrack": MessageLookupByLibrary.simpleMessage(
      "Artists you don\'t track",
    ),
    "ascending": MessageLookupByLibrary.simpleMessage("Ascending"),
    "busiest": m8,
    "byWeekdayAndHour": MessageLookupByLibrary.simpleMessage(
      "By weekday and hour",
    ),
    "cache": MessageLookupByLibrary.simpleMessage("Cache"),
    "cacheAhead": MessageLookupByLibrary.simpleMessage("Cache ahead"),
    "cacheEmptied": MessageLookupByLibrary.simpleMessage("Cache emptied"),
    "cacheLimit": MessageLookupByLibrary.simpleMessage("Cache limit"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cards": MessageLookupByLibrary.simpleMessage("Cards"),
    "catalogueCouldNotLoad": MessageLookupByLibrary.simpleMessage(
      "Could not load this artist.",
    ),
    "catalogueCouldNotLoadAlbum": MessageLookupByLibrary.simpleMessage(
      "Could not load this album.",
    ),
    "catalogueFans": m9,
    "catalogueNoPreview": MessageLookupByLibrary.simpleMessage(
      "Previews are off",
    ),
    "catalogueNotInLibrary": MessageLookupByLibrary.simpleMessage(
      "Not in your library",
    ),
    "certificateMessage": m10,
    "certificateTitle": MessageLookupByLibrary.simpleMessage(
      "This server’s certificate isn’t trusted",
    ),
    "change": MessageLookupByLibrary.simpleMessage("Change"),
    "changeFolder": MessageLookupByLibrary.simpleMessage("Change"),
    "changeVs": m11,
    "changelog": MessageLookupByLibrary.simpleMessage("Changelog"),
    "check": MessageLookupByLibrary.simpleMessage("Check"),
    "checkForUpdates": MessageLookupByLibrary.simpleMessage(
      "Check for updates automatically",
    ),
    "checkNow": MessageLookupByLibrary.simpleMessage("Check now"),
    "checking": MessageLookupByLibrary.simpleMessage("Checking…"),
    "chooseDownloadFolder": MessageLookupByLibrary.simpleMessage(
      "Choose a folder for downloads",
    ),
    "clear": MessageLookupByLibrary.simpleMessage("Clear"),
    "clearAll": MessageLookupByLibrary.simpleMessage("Clear all"),
    "clearImageCache": MessageLookupByLibrary.simpleMessage(
      "Clear image cache",
    ),
    "clearImageCacheMessage": MessageLookupByLibrary.simpleMessage(
      "Artwork is downloaded again from your server as you browse.",
    ),
    "clearImageCacheQuestion": MessageLookupByLibrary.simpleMessage(
      "Clear the image cache?",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Clear search"),
    "clearSelection": MessageLookupByLibrary.simpleMessage("Clear selection"),
    "clearUpcoming": MessageLookupByLibrary.simpleMessage("Clear"),
    "clearUpcomingLabel": MessageLookupByLibrary.simpleMessage(
      "Clear the songs after this one",
    ),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closePanel": MessageLookupByLibrary.simpleMessage("Close panel"),
    "closePlayer": MessageLookupByLibrary.simpleMessage("Close player"),
    "colourScheme": MessageLookupByLibrary.simpleMessage("Colour scheme"),
    "compilations": MessageLookupByLibrary.simpleMessage("Compilations"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "connect": MessageLookupByLibrary.simpleMessage("Connect"),
    "connectListenBrainzForStats": MessageLookupByLibrary.simpleMessage(
      "Connect ListenBrainz to see your stats",
    ),
    "connectListenBrainzForStatsMessage": MessageLookupByLibrary.simpleMessage(
      "Rondo sends what you play to ListenBrainz, which counts your top artists, albums and songs.",
    ),
    "connectedAs": m12,
    "contentUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Content update interval",
    ),
    "contentUpdateIntervalHint": MessageLookupByLibrary.simpleMessage(
      "How often Home refreshes and downloaded playlists check your server",
    ),
    "continueLabel": MessageLookupByLibrary.simpleMessage("Continue"),
    "couldNotAddToPlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not add to the playlist",
    ),
    "couldNotCheckForUpdates": MessageLookupByLibrary.simpleMessage(
      "Could not reach GitHub. Try again later.",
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
    "couldNotLoadStats": MessageLookupByLibrary.simpleMessage(
      "Could not load your stats",
    ),
    "couldNotMoveDownloads": m13,
    "couldNotOpenFolder": MessageLookupByLibrary.simpleMessage(
      "Could not open the folder",
    ),
    "couldNotPlay": m14,
    "couldNotQueue": MessageLookupByLibrary.simpleMessage(
      "Could not add to the queue",
    ),
    "couldNotReadLidarr": MessageLookupByLibrary.simpleMessage(
      "Could not read the Lidarr settings",
    ),
    "couldNotRefreshSmart": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t refresh. Showing the last result.",
    ),
    "couldNotRemoveFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not remove the song from the playlist",
    ),
    "couldNotReorderPlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not save the new order",
    ),
    "couldNotSaveCover": MessageLookupByLibrary.simpleMessage(
      "Could not save the cover",
    ),
    "couldNotSaveLog": m15,
    "coverBottom": MessageLookupByLibrary.simpleMessage("Bottom"),
    "coverCentre": MessageLookupByLibrary.simpleMessage("Centre"),
    "coverColourOption": m16,
    "coverColours": MessageLookupByLibrary.simpleMessage("Colours"),
    "coverFont": MessageLookupByLibrary.simpleMessage("Font"),
    "coverFontSize": MessageLookupByLibrary.simpleMessage("Font size"),
    "coverFromArtwork": MessageLookupByLibrary.simpleMessage(
      "From the artwork",
    ),
    "coverHidden": MessageLookupByLibrary.simpleMessage("Hidden"),
    "coverIcon": MessageLookupByLibrary.simpleMessage("Icon"),
    "coverNoIcon": MessageLookupByLibrary.simpleMessage("None"),
    "coverShape": MessageLookupByLibrary.simpleMessage("Shape"),
    "coverShuffle": MessageLookupByLibrary.simpleMessage("Shuffle the shapes"),
    "coverTitle": MessageLookupByLibrary.simpleMessage("Title"),
    "coverTitlePosition": MessageLookupByLibrary.simpleMessage(
      "Title position",
    ),
    "coverTop": MessageLookupByLibrary.simpleMessage("Top"),
    "coverUseOriginal": MessageLookupByLibrary.simpleMessage("Use original"),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "createGithubIssue": MessageLookupByLibrary.simpleMessage(
      "Create a GitHub issue",
    ),
    "createGithubIssueHint": MessageLookupByLibrary.simpleMessage(
      "Report a bug or request a feature",
    ),
    "daysAgo": m17,
    "daysCount": m18,
    "defaultBrowseTab": MessageLookupByLibrary.simpleMessage(
      "Default browse tab",
    ),
    "defaultStartPage": MessageLookupByLibrary.simpleMessage(
      "Default start page",
    ),
    "descending": MessageLookupByLibrary.simpleMessage("Descending"),
    "disableGeneratedPlaylists": MessageLookupByLibrary.simpleMessage(
      "Disable auto-generated playlists",
    ),
    "discNumber": m19,
    "disconnect": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "discover": MessageLookupByLibrary.simpleMessage("Discover"),
    "discoverMusicOn": m20,
    "download": MessageLookupByLibrary.simpleMessage("Download"),
    "downloadLocation": MessageLookupByLibrary.simpleMessage(
      "Download location",
    ),
    "downloadQuality": MessageLookupByLibrary.simpleMessage("Download quality"),
    "downloadQualityHint": MessageLookupByLibrary.simpleMessage(
      "Applies to new downloads only",
    ),
    "downloadRemoved": MessageLookupByLibrary.simpleMessage("Download removed"),
    "downloaded": MessageLookupByLibrary.simpleMessage("Downloaded"),
    "downloadedAlbums": MessageLookupByLibrary.simpleMessage(
      "Downloaded albums",
    ),
    "downloadedLabel": MessageLookupByLibrary.simpleMessage("Downloaded"),
    "downloadedPlaylists": MessageLookupByLibrary.simpleMessage(
      "Downloaded playlists",
    ),
    "downloadedSongs": MessageLookupByLibrary.simpleMessage("Downloaded songs"),
    "downloadingProgress": m21,
    "downloadingSongs": m22,
    "downloadsCountAlbums": m23,
    "downloadsCountPlaylists": m24,
    "downloadsMoved": m25,
    "downloadsPaused": MessageLookupByLibrary.simpleMessage("Paused"),
    "dragToReorder": m26,
    "edit": MessageLookupByLibrary.simpleMessage("Edit the search"),
    "editButton": MessageLookupByLibrary.simpleMessage("Edit"),
    "editCover": MessageLookupByLibrary.simpleMessage("Edit cover"),
    "editRows": MessageLookupByLibrary.simpleMessage("Edit rows"),
    "empty": MessageLookupByLibrary.simpleMessage("Empty"),
    "emptyCache": MessageLookupByLibrary.simpleMessage("Empty cache"),
    "emptyCacheMessage": MessageLookupByLibrary.simpleMessage(
      "Songs cached ahead for playback will be deleted.",
    ),
    "emptyCacheQuestion": MessageLookupByLibrary.simpleMessage(
      "Empty the cache?",
    ),
    "enablePins": MessageLookupByLibrary.simpleMessage("Enable pins"),
    "enablePinsHint": MessageLookupByLibrary.simpleMessage(
      "Pinned items show in the sidebar and on Home",
    ),
    "enterServerAddress": MessageLookupByLibrary.simpleMessage(
      "Enter a server address",
    ),
    "eps": MessageLookupByLibrary.simpleMessage("EPs"),
    "estimatedListens": m27,
    "fanartBackgrounds": MessageLookupByLibrary.simpleMessage(
      "Show fanart.tv backgrounds on artist pages",
    ),
    "fanartKeys": MessageLookupByLibrary.simpleMessage("fanart.tv keys"),
    "fanartNeedsKey": MessageLookupByLibrary.simpleMessage(
      "Artist backgrounds need your own fanart.tv API key.",
    ),
    "favourite": MessageLookupByLibrary.simpleMessage("Favourite"),
    "favourites": MessageLookupByLibrary.simpleMessage("Favourites"),
    "favouritesNeedConnection": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. Favourites need a connection; liked songs you downloaded are in Downloads.",
    ),
    "findLyricsOnLrclib": MessageLookupByLibrary.simpleMessage(
      "Find missing lyrics on LRCLIB",
    ),
    "findLyricsOnLrclibHint": MessageLookupByLibrary.simpleMessage(
      "When your server has no lyrics for a song, looks them up on lrclib.net, a free public lyrics library.",
    ),
    "findPlaylist": MessageLookupByLibrary.simpleMessage("Find a playlist"),
    "finishDownloadsFirst": MessageLookupByLibrary.simpleMessage(
      "Wait for the downloads to finish, or cancel them, before moving the folder.",
    ),
    "fiveMinutesLess": MessageLookupByLibrary.simpleMessage("5 minutes less"),
    "fiveMinutesMore": MessageLookupByLibrary.simpleMessage("5 minutes more"),
    "folderNested": MessageLookupByLibrary.simpleMessage(
      "Choose a folder outside the current download folder.",
    ),
    "folderNotEmpty": MessageLookupByLibrary.simpleMessage(
      "That folder already has a Rondo folder with files in it. Choose another.",
    ),
    "followsYourServer": MessageLookupByLibrary.simpleMessage(
      "follows your server",
    ),
    "forkOfJellyBox": MessageLookupByLibrary.simpleMessage(
      "A fork of JellyBox Player",
    ),
    "frequentlyPlayed": MessageLookupByLibrary.simpleMessage(
      "Frequently played",
    ),
    "fromCountries": m28,
    "genre": MessageLookupByLibrary.simpleMessage("Genre"),
    "genreNeedsConnection": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. This genre needs a connection.",
    ),
    "genres": MessageLookupByLibrary.simpleMessage("Genres"),
    "goBack": MessageLookupByLibrary.simpleMessage("Back"),
    "goForward": MessageLookupByLibrary.simpleMessage("Forward"),
    "goOffline": MessageLookupByLibrary.simpleMessage("Go offline"),
    "goOnline": MessageLookupByLibrary.simpleMessage("Go online"),
    "goToAlbum": MessageLookupByLibrary.simpleMessage("Go to album"),
    "hideAddToLidarr": MessageLookupByLibrary.simpleMessage(
      "Hide “Add to Lidarr”",
    ),
    "hideFavourites": MessageLookupByLibrary.simpleMessage("Hide favourites"),
    "hideFrequentlyPlayed": MessageLookupByLibrary.simpleMessage(
      "Hide frequently played",
    ),
    "hideLyrics": MessageLookupByLibrary.simpleMessage("Hide lyrics"),
    "hidePlaylists": MessageLookupByLibrary.simpleMessage("Hide playlists"),
    "hideQueue": MessageLookupByLibrary.simpleMessage("Hide queue"),
    "hideRecentReleases": MessageLookupByLibrary.simpleMessage(
      "Hide recent releases",
    ),
    "hideRecentlyAdded": MessageLookupByLibrary.simpleMessage(
      "Hide recently added",
    ),
    "hideRecentlyPlayed": MessageLookupByLibrary.simpleMessage(
      "Hide recently played",
    ),
    "hideSongRatings": MessageLookupByLibrary.simpleMessage(
      "Hide song ratings",
    ),
    "homeAddress": MessageLookupByLibrary.simpleMessage("Home"),
    "homeOffline": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. Your downloads still play.",
    ),
    "homeRefreshed": MessageLookupByLibrary.simpleMessage(
      "Home page refreshed",
    ),
    "hoursAgo": m29,
    "hoursLength": m30,
    "imageCacheCleared": MessageLookupByLibrary.simpleMessage(
      "Image cache cleared",
    ),
    "inUse": MessageLookupByLibrary.simpleMessage("In use"),
    "infinitePlayback": MessageLookupByLibrary.simpleMessage(
      "Infinite playback",
    ),
    "infinitePlaybackHint": MessageLookupByLibrary.simpleMessage(
      "Adds similar songs when the queue ends",
    ),
    "infoAdded": MessageLookupByLibrary.simpleMessage("Added"),
    "infoAlbumGain": m31,
    "infoBitDepth": m32,
    "infoBitrate": MessageLookupByLibrary.simpleMessage("Bitrate"),
    "infoFormat": MessageLookupByLibrary.simpleMessage("Format"),
    "infoLastPlayed": MessageLookupByLibrary.simpleMessage("Last played"),
    "infoPath": MessageLookupByLibrary.simpleMessage("Path"),
    "infoReplayGain": MessageLookupByLibrary.simpleMessage("ReplayGain"),
    "infoSampleRate": MessageLookupByLibrary.simpleMessage("Sample rate"),
    "infoTrackGain": m33,
    "jumpBackIn": MessageLookupByLibrary.simpleMessage("Jump back in"),
    "jumpTo": m34,
    "jumpToLetter": MessageLookupByLibrary.simpleMessage("Jump to letter"),
    "justNow": MessageLookupByLibrary.simpleMessage("just now"),
    "kbps": m35,
    "keepScreenOn": MessageLookupByLibrary.simpleMessage("Keep the screen on"),
    "keyboardShortcuts": MessageLookupByLibrary.simpleMessage(
      "Keyboard shortcuts",
    ),
    "largerLyrics": MessageLookupByLibrary.simpleMessage("Larger lyrics text"),
    "last30Days": MessageLookupByLibrary.simpleMessage("Last 30 days"),
    "lastWeek": MessageLookupByLibrary.simpleMessage("last week"),
    "learnFromListening": MessageLookupByLibrary.simpleMessage(
      "Learn from my listening",
    ),
    "learnFromListeningHint": MessageLookupByLibrary.simpleMessage(
      "Infinite playback and the daily playlists follow what you play, like and skip. Everything is worked out on this computer.",
    ),
    "leaveOfflineMode": MessageLookupByLibrary.simpleMessage(
      "Leave offline mode",
    ),
    "leaveStageView": MessageLookupByLibrary.simpleMessage("Leave stage view"),
    "less": MessageLookupByLibrary.simpleMessage("Less"),
    "letterIndex": MessageLookupByLibrary.simpleMessage("A to Z index"),
    "lidarrAdded": m36,
    "lidarrAllAlbums": MessageLookupByLibrary.simpleMessage(
      "All albums will be monitored",
    ),
    "lidarrAlreadyAdded": m37,
    "lidarrChooseRootFolder": MessageLookupByLibrary.simpleMessage(
      "Choose a root folder for Lidarr in Settings first.",
    ),
    "lidarrConnectFirst": MessageLookupByLibrary.simpleMessage(
      "Connect your Lidarr server in Settings › Integrations.",
    ),
    "lidarrCouldNotFind": m38,
    "lidarrCouldNotReadFolders": MessageLookupByLibrary.simpleMessage(
      "Could not read the Lidarr root folders.",
    ),
    "lidarrDownloaded": m39,
    "lidarrDownloading": m40,
    "lidarrLookingUp": m41,
    "lidarrMonitor": MessageLookupByLibrary.simpleMessage("Monitor"),
    "lidarrMonitorArtist": MessageLookupByLibrary.simpleMessage(
      "Monitor artist",
    ),
    "lidarrMonitorArtistHint": MessageLookupByLibrary.simpleMessage(
      "Lidarr will also monitor the artist for new releases",
    ),
    "lidarrMonitors": m42,
    "lidarrOnlyThisAlbum": MessageLookupByLibrary.simpleMessage(
      "Only this album will be monitored",
    ),
    "lidarrPick": MessageLookupByLibrary.simpleMessage(
      "Lidarr found these, pick the right one:",
    ),
    "lidarrQuality": m43,
    "lidarrReadingSettings": MessageLookupByLibrary.simpleMessage(
      "Reading Lidarr settings…",
    ),
    "lidarrRootFolder": m44,
    "lidarrSearchOnAdd": MessageLookupByLibrary.simpleMessage(
      "Let Lidarr search for new additions",
    ),
    "lidarrUnmonitored": m45,
    "lidarrWillAdd": MessageLookupByLibrary.simpleMessage("Lidarr will add:"),
    "likedSongs": MessageLookupByLibrary.simpleMessage("Liked songs"),
    "listenBrainzUnreachable": MessageLookupByLibrary.simpleMessage(
      "ListenBrainz could not be reached. Try again later.",
    ),
    "listeningActivity": MessageLookupByLibrary.simpleMessage(
      "Listening activity",
    ),
    "listeningStats": MessageLookupByLibrary.simpleMessage("Listening stats"),
    "listeningStatsHint": MessageLookupByLibrary.simpleMessage(
      "Top artists, albums and songs from ListenBrainz",
    ),
    "listens": MessageLookupByLibrary.simpleMessage("Listens"),
    "listensCount": m46,
    "listensPerDayIn": m47,
    "listensPerDayThisWeek": MessageLookupByLibrary.simpleMessage(
      "Listens per day, this week",
    ),
    "listensPerMonthIn": m48,
    "listensPerYear": MessageLookupByLibrary.simpleMessage("Listens per year"),
    "liveReleases": MessageLookupByLibrary.simpleMessage("Live"),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "logOut": MessageLookupByLibrary.simpleMessage("Log out"),
    "logOutAllMessage": MessageLookupByLibrary.simpleMessage(
      "You will be signed out of every server.",
    ),
    "logOutDeletesDownloads": m49,
    "logOutMessage": MessageLookupByLibrary.simpleMessage(
      "You will be signed out of this server.",
    ),
    "logOutOf": m50,
    "logOutOfAllServers": MessageLookupByLibrary.simpleMessage(
      "Log out of all servers",
    ),
    "logOutOfAllServersQuestion": MessageLookupByLibrary.simpleMessage(
      "Log out of all servers?",
    ),
    "logOutQuestion": MessageLookupByLibrary.simpleMessage("Log out?"),
    "logSaved": MessageLookupByLibrary.simpleMessage("Log saved"),
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "logout": MessageLookupByLibrary.simpleMessage("Logout"),
    "look": MessageLookupByLibrary.simpleMessage("Look"),
    "lookingForLyrics": MessageLookupByLibrary.simpleMessage(
      "Looking for lyrics",
    ),
    "lossless": MessageLookupByLibrary.simpleMessage("Lossless"),
    "lyrics": MessageLookupByLibrary.simpleMessage("Lyrics"),
    "lyricsAlignment": MessageLookupByLibrary.simpleMessage(
      "Lyrics text alignment",
    ),
    "lyricsAlignmentButton": m51,
    "lyricsFromDownload": MessageLookupByLibrary.simpleMessage(
      "Saved with the download",
    ),
    "lyricsFromLrclib": MessageLookupByLibrary.simpleMessage("From LRCLIB"),
    "lyricsFromServer": MessageLookupByLibrary.simpleMessage(
      "From your server",
    ),
    "lyricsSynced": MessageLookupByLibrary.simpleMessage("Synced"),
    "lyricsTextSize": MessageLookupByLibrary.simpleMessage("Lyrics text size"),
    "madeForYou": MessageLookupByLibrary.simpleMessage("Made for you"),
    "manageServers": MessageLookupByLibrary.simpleMessage("Manage servers"),
    "matchButtonColours": MessageLookupByLibrary.simpleMessage(
      "Match button colours to the current track",
    ),
    "maximiseWindow": MessageLookupByLibrary.simpleMessage("Maximise"),
    "metadataProfile": MessageLookupByLibrary.simpleMessage("Metadata profile"),
    "miniPlayer": MessageLookupByLibrary.simpleMessage("Mini player"),
    "minimiseWindow": MessageLookupByLibrary.simpleMessage("Minimise"),
    "minutesAgo": m52,
    "minutesLength": m53,
    "minutesLong": m54,
    "minutesShort": m55,
    "monitorAllAlbums": MessageLookupByLibrary.simpleMessage("All albums"),
    "monitorFutureAlbums": MessageLookupByLibrary.simpleMessage(
      "Future albums",
    ),
    "monitorNothing": MessageLookupByLibrary.simpleMessage("Nothing"),
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "moreDownloadsWaiting": m56,
    "moreForAlbum": MessageLookupByLibrary.simpleMessage("More for this album"),
    "moreForArtist": MessageLookupByLibrary.simpleMessage(
      "More for this artist",
    ),
    "moreForPlaylist": MessageLookupByLibrary.simpleMessage(
      "More for this playlist",
    ),
    "moreFrom": m57,
    "moreLabel": MessageLookupByLibrary.simpleMessage("More"),
    "moreOptions": MessageLookupByLibrary.simpleMessage("More options"),
    "move": MessageLookupByLibrary.simpleMessage("Move"),
    "moveDown": MessageLookupByLibrary.simpleMessage("Move down"),
    "moveDownloadsMessage": m58,
    "moveDownloadsTitle": MessageLookupByLibrary.simpleMessage(
      "Move your downloads?",
    ),
    "moveUp": MessageLookupByLibrary.simpleMessage("Move up"),
    "movingDownloads": MessageLookupByLibrary.simpleMessage(
      "Moving downloads…",
    ),
    "mute": MessageLookupByLibrary.simpleMessage("Mute"),
    "navigation": MessageLookupByLibrary.simpleMessage("Navigation"),
    "needsConnection": MessageLookupByLibrary.simpleMessage(
      "This action needs a connection",
    ),
    "network": MessageLookupByLibrary.simpleMessage("Network"),
    "never": MessageLookupByLibrary.simpleMessage("Never"),
    "newArtistsMonitor": MessageLookupByLibrary.simpleMessage(
      "New artists monitor",
    ),
    "newLabel": MessageLookupByLibrary.simpleMessage("New"),
    "newPlaylist": MessageLookupByLibrary.simpleMessage("New playlist"),
    "newestRelease": MessageLookupByLibrary.simpleMessage("Newest release"),
    "nextTrack": MessageLookupByLibrary.simpleMessage("Next track"),
    "noDownloadsMessage": MessageLookupByLibrary.simpleMessage(
      "Download albums, playlists or songs from their menu to play them offline.",
    ),
    "noDownloadsYet": MessageLookupByLibrary.simpleMessage("No downloads yet"),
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
    "noPlaylistMatches": m59,
    "noServer": MessageLookupByLibrary.simpleMessage("No server"),
    "noSongsInAlbum": MessageLookupByLibrary.simpleMessage(
      "No songs in this album",
    ),
    "noSongsMatch": MessageLookupByLibrary.simpleMessage("No songs match"),
    "noSongsYet": MessageLookupByLibrary.simpleMessage("No songs yet"),
    "noStatsYet": MessageLookupByLibrary.simpleMessage(
      "No stats for this period yet",
    ),
    "noStatsYetMessage": MessageLookupByLibrary.simpleMessage(
      "ListenBrainz calculates stats about once a day. Check back tomorrow, or pick a longer period.",
    ),
    "noTopSongsInLibrary": MessageLookupByLibrary.simpleMessage(
      "None of these songs are in your library",
    ),
    "notAvailableOffline": MessageLookupByLibrary.simpleMessage(
      "Not available offline",
    ),
    "notBuiltYet": MessageLookupByLibrary.simpleMessage(
      "This page is built in a later milestone.",
    ),
    "notConnected": MessageLookupByLibrary.simpleMessage("Not connected"),
    "notInYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Not in your library",
    ),
    "notSignedIn": MessageLookupByLibrary.simpleMessage("Not signed in"),
    "nothingDownloadedHere": MessageLookupByLibrary.simpleMessage(
      "Nothing downloaded here yet",
    ),
    "nothingHereYet": MessageLookupByLibrary.simpleMessage("Nothing here yet."),
    "nothingPlaying": MessageLookupByLibrary.simpleMessage("Nothing playing"),
    "nothingPlayingInfo": MessageLookupByLibrary.simpleMessage(
      "Play a song to see its details here.",
    ),
    "nothingToDownload": MessageLookupByLibrary.simpleMessage(
      "Nothing to download",
    ),
    "nothingToPlay": m60,
    "nothingToResume": m61,
    "nowPanel": MessageLookupByLibrary.simpleMessage("Now panel"),
    "off": MessageLookupByLibrary.simpleMessage("Off"),
    "offlineBrowseMessage": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so only downloads are shown.",
    ),
    "offlineLibraries": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so your libraries can\'t be loaded.",
    ),
    "offlineMode": MessageLookupByLibrary.simpleMessage("Offline mode"),
    "offlineModeMessage": MessageLookupByLibrary.simpleMessage(
      "Streaming, downloads and caching are stopped. Only downloaded songs play.",
    ),
    "offlineModeOn": MessageLookupByLibrary.simpleMessage("Offline mode is on"),
    "older": MessageLookupByLibrary.simpleMessage("Older"),
    "onThisComputer": MessageLookupByLibrary.simpleMessage("On this computer"),
    "oneSongLess": MessageLookupByLibrary.simpleMessage("One song less"),
    "oneSongMore": MessageLookupByLibrary.simpleMessage("One song more"),
    "open": MessageLookupByLibrary.simpleMessage("Open"),
    "openAlbum": MessageLookupByLibrary.simpleMessage("Open album"),
    "openFolder": MessageLookupByLibrary.simpleMessage("Open folder"),
    "openItem": MessageLookupByLibrary.simpleMessage("Open"),
    "openListenBrainz": MessageLookupByLibrary.simpleMessage(
      "Open ListenBrainz",
    ),
    "openOn": m62,
    "openPlayer": MessageLookupByLibrary.simpleMessage("Open player"),
    "openServer": MessageLookupByLibrary.simpleMessage("Open"),
    "optionsFor": m63,
    "orStopAfter": MessageLookupByLibrary.simpleMessage("Or stop after"),
    "orStopAt": MessageLookupByLibrary.simpleMessage("Or stop at"),
    "order": MessageLookupByLibrary.simpleMessage("Order"),
    "other": MessageLookupByLibrary.simpleMessage("Other"),
    "otherDisc": MessageLookupByLibrary.simpleMessage("Other"),
    "otherReleases": MessageLookupByLibrary.simpleMessage("Other releases"),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "pause": MessageLookupByLibrary.simpleMessage("Pause"),
    "pauseAll": MessageLookupByLibrary.simpleMessage("Pause all"),
    "peak": m64,
    "perAlbum": MessageLookupByLibrary.simpleMessage("Per album"),
    "perSong": MessageLookupByLibrary.simpleMessage("Per song"),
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
    "pins": MessageLookupByLibrary.simpleMessage("Pins"),
    "pinsLongevity": MessageLookupByLibrary.simpleMessage("Pins longevity"),
    "pinsLongevityHint": MessageLookupByLibrary.simpleMessage(
      "Auto expire pins to keep it always fresh",
    ),
    "play": MessageLookupByLibrary.simpleMessage("Play"),
    "playAll": MessageLookupByLibrary.simpleMessage("Play all"),
    "playCount": m65,
    "playDisc": MessageLookupByLibrary.simpleMessage("Play disc"),
    "playItem": m66,
    "playNext": MessageLookupByLibrary.simpleMessage("Play next"),
    "playOn": MessageLookupByLibrary.simpleMessage("Play on"),
    "playOnDevice": MessageLookupByLibrary.simpleMessage(
      "Play on another device",
    ),
    "playPreview": MessageLookupByLibrary.simpleMessage("Play preview"),
    "playPreviews": MessageLookupByLibrary.simpleMessage(
      "Play 30-second previews",
    ),
    "playPreviewsHint": MessageLookupByLibrary.simpleMessage(
      "Previews stream from Deezer, which sees which track you preview.",
    ),
    "playback": MessageLookupByLibrary.simpleMessage("Playback"),
    "playbackPosition": MessageLookupByLibrary.simpleMessage("Position"),
    "playingFrom": MessageLookupByLibrary.simpleMessage("Playing from"),
    "playingFromAlbum": MessageLookupByLibrary.simpleMessage(
      "Playing from album",
    ),
    "playingFromArtist": MessageLookupByLibrary.simpleMessage(
      "Playing from artist",
    ),
    "playingFromGenre": MessageLookupByLibrary.simpleMessage(
      "Playing from genre",
    ),
    "playingFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Playing from playlist",
    ),
    "playingNext": MessageLookupByLibrary.simpleMessage("Playing next"),
    "playlist": MessageLookupByLibrary.simpleMessage("Playlist"),
    "playlistCover": MessageLookupByLibrary.simpleMessage("Playlist cover"),
    "playlistName": MessageLookupByLibrary.simpleMessage("Playlist name"),
    "playlistOrder": MessageLookupByLibrary.simpleMessage("Playlist order"),
    "playlists": MessageLookupByLibrary.simpleMessage("Playlists"),
    "plays": MessageLookupByLibrary.simpleMessage("Plays"),
    "popular": MessageLookupByLibrary.simpleMessage("Popular"),
    "previewsFrom": m67,
    "previousTrack": MessageLookupByLibrary.simpleMessage("Previous track"),
    "publicPlaylist": MessageLookupByLibrary.simpleMessage(
      "Others on the server can see it",
    ),
    "qualityOriginal": MessageLookupByLibrary.simpleMessage("Original"),
    "qualityProfile": MessageLookupByLibrary.simpleMessage("Quality profile"),
    "quarterEarlier": MessageLookupByLibrary.simpleMessage(
      "15 minutes earlier",
    ),
    "quarterLater": MessageLookupByLibrary.simpleMessage("15 minutes later"),
    "queue": MessageLookupByLibrary.simpleMessage("Queue"),
    "queueCache": MessageLookupByLibrary.simpleMessage("Queue cache"),
    "queueEmpty": MessageLookupByLibrary.simpleMessage("The queue is empty"),
    "queueEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Play an album, a playlist or a song to start one.",
    ),
    "queueNextFrom": m68,
    "queueNowPlaying": MessageLookupByLibrary.simpleMessage("Now playing"),
    "queuePlayed": MessageLookupByLibrary.simpleMessage("Played"),
    "queueUpNext": MessageLookupByLibrary.simpleMessage("Next up"),
    "quickConnect": MessageLookupByLibrary.simpleMessage("Quick Connect"),
    "rateStars": m69,
    "ratingLabel": m70,
    "readLess": MessageLookupByLibrary.simpleMessage("Read less"),
    "readMore": MessageLookupByLibrary.simpleMessage("Read more"),
    "readingLidarr": MessageLookupByLibrary.simpleMessage(
      "Reading the Lidarr settings…",
    ),
    "recentReleases": MessageLookupByLibrary.simpleMessage("Recent releases"),
    "recentReleasesHint": MessageLookupByLibrary.simpleMessage(
      "Albums ordered by release year, so new music stays visible when older albums are added.",
    ),
    "recentSearches": MessageLookupByLibrary.simpleMessage("Recent searches"),
    "recentlyAdded": MessageLookupByLibrary.simpleMessage("Recently added"),
    "recentlyOpened": MessageLookupByLibrary.simpleMessage("Recently opened"),
    "recentlyPlayed": MessageLookupByLibrary.simpleMessage("Recently played"),
    "refresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "refreshHome": MessageLookupByLibrary.simpleMessage("Refresh Home"),
    "refreshNow": MessageLookupByLibrary.simpleMessage("Refresh now"),
    "refreshStats": MessageLookupByLibrary.simpleMessage("Refresh stats"),
    "released": MessageLookupByLibrary.simpleMessage("Released"),
    "rememberServer": MessageLookupByLibrary.simpleMessage(
      "Remember this server on this computer",
    ),
    "remoteAddress": MessageLookupByLibrary.simpleMessage("Remote"),
    "remoteAddressHint": MessageLookupByLibrary.simpleMessage(
      "A second address for the same server, used when the home address does not answer",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Remove"),
    "removeDownload": MessageLookupByLibrary.simpleMessage("Remove download"),
    "removeDownloadLabel": m71,
    "removeDownloadMessage": MessageLookupByLibrary.simpleMessage(
      "Its songs will be deleted from this computer. You can download it again.",
    ),
    "removeDownloadOf": m72,
    "removeFavourite": MessageLookupByLibrary.simpleMessage(
      "Remove from favourites",
    ),
    "removeFromFavourites": MessageLookupByLibrary.simpleMessage(
      "Remove from favourites",
    ),
    "removeFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Remove from playlist",
    ),
    "removeFromQueue": MessageLookupByLibrary.simpleMessage(
      "Remove from queue",
    ),
    "removeKeys": MessageLookupByLibrary.simpleMessage("Remove keys"),
    "removeRemoteAddress": MessageLookupByLibrary.simpleMessage(
      "Remove remote address",
    ),
    "removedFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Removed from the playlist",
    ),
    "repeat": MessageLookupByLibrary.simpleMessage("Repeat"),
    "resetFilters": MessageLookupByLibrary.simpleMessage("Reset filters"),
    "restoreWindow": MessageLookupByLibrary.simpleMessage("Restore"),
    "resultsFor": m73,
    "resumeAll": MessageLookupByLibrary.simpleMessage("Resume"),
    "resumeAt": m74,
    "resumeItem": m75,
    "resumeSong": m76,
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "rootFolder": MessageLookupByLibrary.simpleMessage("Root folder"),
    "rows": MessageLookupByLibrary.simpleMessage("Rows"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveAsPlaylist": MessageLookupByLibrary.simpleMessage("Save as playlist"),
    "saveCopy": MessageLookupByLibrary.simpleMessage("Save a copy"),
    "saved": MessageLookupByLibrary.simpleMessage("Saved"),
    "scanAgain": MessageLookupByLibrary.simpleMessage("Scan again"),
    "scrobbling": MessageLookupByLibrary.simpleMessage("Scrobbling"),
    "searchCheckConnection": MessageLookupByLibrary.simpleMessage(
      "Check the connection and try again.",
    ),
    "searchFailed": MessageLookupByLibrary.simpleMessage("Search failed"),
    "searchHiddenSongs": m77,
    "searchHistoryMessage": MessageLookupByLibrary.simpleMessage(
      "Playlists, albums, artists and songs.",
    ),
    "searchHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Search everything",
    ),
    "searchInPlaylist": MessageLookupByLibrary.simpleMessage(
      "Search in this playlist",
    ),
    "searchMixName": m78,
    "searchMixSubtitle": m79,
    "searchMove": MessageLookupByLibrary.simpleMessage("move"),
    "searchNothingFound": MessageLookupByLibrary.simpleMessage("Nothing found"),
    "searchNothingMatchesFilters": MessageLookupByLibrary.simpleMessage(
      "Nothing matches these filters",
    ),
    "searchOffline": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so search needs a connection.",
    ),
    "searchOnlyIn": MessageLookupByLibrary.simpleMessage("Search only in"),
    "searchOpen": MessageLookupByLibrary.simpleMessage("open"),
    "searchPlaceholder": MessageLookupByLibrary.simpleMessage(
      "Search albums, artists, songs, playlists",
    ),
    "searchResultsCount": m80,
    "searchTryAnother": MessageLookupByLibrary.simpleMessage(
      "Try another spelling, or a shorter word.",
    ),
    "searchTurnFilterOff": MessageLookupByLibrary.simpleMessage(
      "Turn a filter off to see more.",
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
    "sendAppLog": MessageLookupByLibrary.simpleMessage("Send the app log"),
    "sendAppLogHint": MessageLookupByLibrary.simpleMessage(
      "Playback, connections and errors from the last days. It contains your server addresses and song titles.",
    ),
    "serverFound": m81,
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
    "shapeArcs": MessageLookupByLibrary.simpleMessage("Arcs"),
    "shapeBlocks": MessageLookupByLibrary.simpleMessage("Blocks"),
    "shapeDots": MessageLookupByLibrary.simpleMessage("Dots"),
    "shapeOrbs": MessageLookupByLibrary.simpleMessage("Orbs"),
    "shapePeaks": MessageLookupByLibrary.simpleMessage("Peaks"),
    "shapeRings": MessageLookupByLibrary.simpleMessage("Rings"),
    "shapeStripes": MessageLookupByLibrary.simpleMessage("Stripes"),
    "shapeSunburst": MessageLookupByLibrary.simpleMessage("Sunburst"),
    "shapeWaves": MessageLookupByLibrary.simpleMessage("Waves"),
    "shapeZigzag": MessageLookupByLibrary.simpleMessage("Zigzag"),
    "shortcutBack": MessageLookupByLibrary.simpleMessage("Back"),
    "shortcutForward": MessageLookupByLibrary.simpleMessage("Forward"),
    "shortcutJumpToSection": MessageLookupByLibrary.simpleMessage(
      "Jump to a section",
    ),
    "shortcutNext": MessageLookupByLibrary.simpleMessage("Next song"),
    "shortcutPlayPause": MessageLookupByLibrary.simpleMessage("Play or pause"),
    "shortcutPrevious": MessageLookupByLibrary.simpleMessage("Previous song"),
    "shortcutSearch": MessageLookupByLibrary.simpleMessage("Search"),
    "shortcutVolumeDown": MessageLookupByLibrary.simpleMessage("Volume down"),
    "shortcutVolumeUp": MessageLookupByLibrary.simpleMessage("Volume up"),
    "shortcutsNote": MessageLookupByLibrary.simpleMessage(
      "Ctrl stands in for ⌘ here. Media keys work when Rondo is in the background.",
    ),
    "shortcutsNoteMac": MessageLookupByLibrary.simpleMessage(
      "Media keys work when Rondo is in the background.",
    ),
    "showAll": MessageLookupByLibrary.simpleMessage("Show all"),
    "showAllCount": m82,
    "showAllSongs": m83,
    "showLess": MessageLookupByLibrary.simpleMessage("Show less"),
    "showLetterIndex": MessageLookupByLibrary.simpleMessage(
      "Show A–Z index on lists sorted by name",
    ),
    "showOfflineSwitch": MessageLookupByLibrary.simpleMessage(
      "Show offline mode switch",
    ),
    "showOfflineSwitchHint": MessageLookupByLibrary.simpleMessage(
      "Adds a switch to the sidebar that stops all streaming, downloads and caching.",
    ),
    "showOnHome": MessageLookupByLibrary.simpleMessage("Show on Home"),
    "showOnly": MessageLookupByLibrary.simpleMessage("Show only"),
    "showingDownloads": MessageLookupByLibrary.simpleMessage(
      "Showing what is on this computer",
    ),
    "shuffle": MessageLookupByLibrary.simpleMessage("Shuffle"),
    "shuffleDownloads": MessageLookupByLibrary.simpleMessage(
      "Shuffle downloads",
    ),
    "shuffleFavourites": MessageLookupByLibrary.simpleMessage(
      "Shuffle favourites",
    ),
    "shuffleQueue": MessageLookupByLibrary.simpleMessage("Shuffle queue"),
    "signIn": MessageLookupByLibrary.simpleMessage("Sign In"),
    "signInAgain": MessageLookupByLibrary.simpleMessage("Sign in again"),
    "signInButton": MessageLookupByLibrary.simpleMessage("Sign in"),
    "signInSubtitle": MessageLookupByLibrary.simpleMessage(
      "Navidrome, Subsonic or OpenSubsonic",
    ),
    "signInToRondo": MessageLookupByLibrary.simpleMessage("Sign in to Rondo"),
    "signedOut": MessageLookupByLibrary.simpleMessage("signed out"),
    "signingIn": MessageLookupByLibrary.simpleMessage("Signing in…"),
    "singles": MessageLookupByLibrary.simpleMessage("Singles"),
    "sleep": MessageLookupByLibrary.simpleMessage("Sleep"),
    "sleepAfterSongs": m84,
    "sleepClock": MessageLookupByLibrary.simpleMessage("Clock"),
    "sleepEndOfSong": MessageLookupByLibrary.simpleMessage("End of this song"),
    "sleepMinutes": m85,
    "sleepSongs": m86,
    "sleepSongsLeft": m87,
    "sleepStopAfter": MessageLookupByLibrary.simpleMessage("Or stop after"),
    "sleepStopAt": MessageLookupByLibrary.simpleMessage("Or stop at"),
    "sleepStopsAt": m88,
    "sleepStopsIn": m89,
    "sleepTime": MessageLookupByLibrary.simpleMessage("Time"),
    "sleepTimer": MessageLookupByLibrary.simpleMessage("Sleep timer"),
    "sleepTimerOn": m90,
    "sleepTracks": MessageLookupByLibrary.simpleMessage("Tracks"),
    "smallerLyrics": MessageLookupByLibrary.simpleMessage(
      "Smaller lyrics text",
    ),
    "smartPlaylists": MessageLookupByLibrary.simpleMessage("Smart playlists"),
    "smartPlaylistsFillThemselves": MessageLookupByLibrary.simpleMessage(
      "Smart playlists fill themselves",
    ),
    "smartTruncated": MessageLookupByLibrary.simpleMessage(
      "These rules cover a large part of the library, so only part of it was checked.",
    ),
    "song": MessageLookupByLibrary.simpleMessage("Song"),
    "songCount": m91,
    "songInfo": MessageLookupByLibrary.simpleMessage("Info"),
    "songOfSongs": m92,
    "songOptions": MessageLookupByLibrary.simpleMessage("Song options"),
    "songs": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsSelected": m93,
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
    "sourceCode": MessageLookupByLibrary.simpleMessage("Source code"),
    "stageView": MessageLookupByLibrary.simpleMessage("Stage view"),
    "start": MessageLookupByLibrary.simpleMessage("Start"),
    "startArtistMix": MessageLookupByLibrary.simpleMessage("Start artist mix"),
    "startGenreMix": MessageLookupByLibrary.simpleMessage("Start genre mix"),
    "stats": MessageLookupByLibrary.simpleMessage("Stats"),
    "statsFooterConnected": MessageLookupByLibrary.simpleMessage(
      "ListenBrainz updates these stats about once a day. Scrobbling is on in Settings › Integrations.",
    ),
    "statsFooterReconnect": MessageLookupByLibrary.simpleMessage(
      "ListenBrainz updates these stats about once a day. Reconnect in Settings › Integrations to keep scrobbling.",
    ),
    "stopDownload": MessageLookupByLibrary.simpleMessage("Stop download"),
    "stopIn": MessageLookupByLibrary.simpleMessage("Stop in"),
    "stopPreview": MessageLookupByLibrary.simpleMessage("Stop preview"),
    "stopTimer": MessageLookupByLibrary.simpleMessage("Stop timer"),
    "streamQualityNote": MessageLookupByLibrary.simpleMessage(
      "Songs above the limit are converted by your server. Changes apply from the next song.",
    ),
    "streamingQuality": MessageLookupByLibrary.simpleMessage(
      "Streaming quality",
    ),
    "supportNote": MessageLookupByLibrary.simpleMessage(
      "Questions, problems or ideas? Report as many details as you can.",
    ),
    "switchServer": MessageLookupByLibrary.simpleMessage("Switch server"),
    "sync": MessageLookupByLibrary.simpleMessage("Sync"),
    "tabBrowse": MessageLookupByLibrary.simpleMessage("Browse"),
    "tabDownloads": MessageLookupByLibrary.simpleMessage("Downloads"),
    "tabHome": MessageLookupByLibrary.simpleMessage("Home"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("Settings"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("This month"),
    "thisWeek": MessageLookupByLibrary.simpleMessage("This week"),
    "thisYear": MessageLookupByLibrary.simpleMessage("This year"),
    "tiles": MessageLookupByLibrary.simpleMessage("Tiles"),
    "tintAlbumPages": MessageLookupByLibrary.simpleMessage(
      "Tint album pages with cover art colours",
    ),
    "title": MessageLookupByLibrary.simpleMessage("Title"),
    "todayAt": m94,
    "topAlbums": MessageLookupByLibrary.simpleMessage("Top albums"),
    "topArtists": MessageLookupByLibrary.simpleMessage("Top artists"),
    "topSongs": MessageLookupByLibrary.simpleMessage("Top songs"),
    "trackOfCount": m95,
    "trustCertificate": MessageLookupByLibrary.simpleMessage(
      "Trust this certificate",
    ),
    "typeLabel": MessageLookupByLibrary.simpleMessage("Type"),
    "unmute": MessageLookupByLibrary.simpleMessage("Unmute"),
    "unpinFromHome": MessageLookupByLibrary.simpleMessage("Unpin from home"),
    "upToDate": MessageLookupByLibrary.simpleMessage("Rondo is up to date"),
    "updateAvailable": m96,
    "updateTimer": MessageLookupByLibrary.simpleMessage("Update"),
    "updatedAgo": m97,
    "updates": MessageLookupByLibrary.simpleMessage("Updates"),
    "updatesByHand": MessageLookupByLibrary.simpleMessage(
      "Updates when you ask",
    ),
    "updatesDaily": MessageLookupByLibrary.simpleMessage("Updates daily"),
    "updatesEvery": m98,
    "updatesLive": MessageLookupByLibrary.simpleMessage("Updates as you play"),
    "updatesWeekly": MessageLookupByLibrary.simpleMessage("Updates weekly"),
    "useYourOwnKeys": MessageLookupByLibrary.simpleMessage("Use your own keys"),
    "usedSize": m99,
    "usingYourFanartKey": MessageLookupByLibrary.simpleMessage(
      "Using your fanart.tv key",
    ),
    "versionLabel": m100,
    "volume": MessageLookupByLibrary.simpleMessage("Volume"),
    "volumeNormalization": MessageLookupByLibrary.simpleMessage(
      "Volume normalization",
    ),
    "volumeNormalizationHint": MessageLookupByLibrary.simpleMessage(
      "Uses the ReplayGain values your server reports. Per album keeps the differences inside an album. Not when casting.",
    ),
    "welcomeTagline": MessageLookupByLibrary.simpleMessage(
      "Your Navidrome, Subsonic or OpenSubsonic library, on your desktop.",
    ),
    "whenYouListen": MessageLookupByLibrary.simpleMessage("When you listen"),
    "whereArtistsAreFrom": MessageLookupByLibrary.simpleMessage(
      "Where your artists are from",
    ),
    "whileCharging": MessageLookupByLibrary.simpleMessage("While charging"),
    "yesterday": MessageLookupByLibrary.simpleMessage("yesterday"),
    "yesterdayAt": m101,
    "youAreOffline": MessageLookupByLibrary.simpleMessage("You\'re offline"),
    "youMayAlsoLike": MessageLookupByLibrary.simpleMessage("You may also like"),
  };
}
