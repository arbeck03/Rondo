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

  static String m2(name) => "Add ${name} to the group";

  static String m3(count) =>
      "${Intl.plural(count, zero: 'Add to playlist', one: 'Add to 1 playlist', other: 'Add to ${count} playlists')}";

  static String m4(name) => "Added to ${name}";

  static String m5(count) =>
      "${Intl.plural(count, one: 'Added to 1 playlist', other: 'Added to ${count} playlists')}";

  static String m6(count) =>
      "${Intl.plural(count, one: '1 album', other: '${count} albums')}";

  static String m7(count) =>
      "${Intl.plural(count, one: '1 album in your library', other: '${count} albums in your library')}";

  static String m8(name) => "${name} and more";

  static String m9(count) =>
      "${Intl.plural(count, one: '${count} artist', other: '${count} artists')}";

  static String m10(count) => "At least ${count} songs match now";

  static String m11(when, count) => "Busiest: ${when}, ${count} listens";

  static String m12(fans, source) => "${fans} fans on ${source}";

  static String m13(host) =>
      "${host} uses a certificate Rondo can’t verify. Trust it only if you set up this server yourself.";

  static String m14(change, period) => "${change} vs ${period}";

  static String m15(count) =>
      "${Intl.plural(count, one: '1 change waiting', other: '${count} changes waiting')}";

  static String m16(count) => "Checked ${count} songs…";

  static String m17(name) => "Connected as ${name}";

  static String m18(error) => "Could not move the downloads: ${error}";

  static String m19(name) => "Could not open “${name}”";

  static String m20(name) => "Could not start playing \"${name}\"";

  static String m21(error) => "Could not save the log: ${error}";

  static String m22(count, number) =>
      "${Intl.plural(count, one: '1 album', other: '${number} albums')}";

  static String m23(count, number) =>
      "${Intl.plural(count, one: '1 artist', other: '${number} artists')}";

  static String m24(count, number) =>
      "${Intl.plural(count, one: '1 genre', other: '${number} genres')}";

  static String m25(count) => "${count} on the way";

  static String m26(count, number) =>
      "${Intl.plural(count, one: '1 playlist', other: '${number} playlists')}";

  static String m27(count, number) =>
      "${Intl.plural(count, one: '1 song', other: '${number} songs')}";

  static String m28(number) => "Colours ${number}";

  static String m29(name) => "Cover for ${name}";

  static String m30(count) => "${count} days ago";

  static String m31(count) => "${count} days";

  static String m32(number) => "Disc ${number}";

  static String m33(service) => "Discover music on ${service}";

  static String m34(count) => "Downloading, about ${count} h left";

  static String m35(count) => "Downloading, about ${count} min left";

  static String m36(done, total) => "Downloading ${done} of ${total}";

  static String m37(count) =>
      "${Intl.plural(count, one: 'Downloading 1 song', other: 'Downloading ${count} songs')}";

  static String m38(count) =>
      "${Intl.plural(count, one: '1 album', other: '${count} albums')}";

  static String m39(count) =>
      "${Intl.plural(count, one: '1 playlist', other: '${count} playlists')}";

  static String m40(path) => "Downloads moved to ${path}";

  static String m41(name) => "Drag to reorder ${name}";

  static String m42(name) => "Less ${name} today";

  static String m43(name) => "Less ${name} until tomorrow morning";

  static String m44(title) => "Drift stays close to “${title}”";

  static String m45(title) => "“${title}” won’t play in Drift";

  static String m46(query) => "Nothing called “${query}”";

  static String m47(name) => "You often play ${name}";

  static String m48(name, other) => "You play ${name} along with ${other}";

  static String m49(genre, name) => "${genre}, like ${name}";

  static String m50(month) => "You haven’t played it since ${month}";

  static String m51(count) => "You’ve played it ${count} times";

  static String m52(name) => "You rarely skip ${name}";

  static String m53(name) => "Same artist as ${name}";

  static String m54(name, other) => "${name} is like ${other}";

  static String m55(name) => "It sounds like ${name}";

  static String m56(name) => "You’ve played it close to ${name}";

  static String m57(time) => "enough for ${time}";

  static String m58(estimated, total) =>
      "${estimated} of ${total} listens had no track length; each counts as a typical song.";

  static String m59(format) => "${format}, from this computer";

  static String m60(format) => "${format}, from your server";

  static String m61(count) =>
      "${Intl.plural(count, one: 'from 1 country', other: 'from ${count} countries')}";

  static String m62(name) => "Get ${name}";

  static String m63(name, place) => "Go on with ${name}. ${place}";

  static String m64(format) => "You hear ${format}.";

  static String m65(count) => "${count} h ago";

  static String m66(count) =>
      "${Intl.plural(count, one: '1 hour', other: '${count} hours')}";

  static String m67(hours, minutes) => "${hours} h ${minutes} min";

  static String m68(hours, minutes) => "${hours} h ${minutes} min";

  static String m69(gain) => "${gain} dB album";

  static String m70(format, bits) => "${format} · ${bits}-bit";

  static String m71(bits) => "${bits} bit";

  static String m72(gain) => "${gain} dB track";

  static String m73(letter) => "Jump to ${letter}";

  static String m74(rate) => "${rate} kbps";

  static String m75(name) =>
      "Playlists that update every time change whenever you open them, so their download can\'t be kept up to date. Keep the songs of \"${name}\" that are on this computer now, or remove them.";

  static String m76(name) => "Libraries on ${name}";

  static String m77(name) => "Added “${name}” to Lidarr";

  static String m78(name) => "“${name}” is already in Lidarr";

  static String m79(title) => "Lidarr could not find “${title}”.";

  static String m80(title) => "Lidarr added “${title}”";

  static String m81(title, percent) => "Lidarr adds “${title}” at ${percent}%";

  static String m82(count) =>
      "Lidarr found ${count} versions. Pick the one you want.";

  static String m83(folder) => "Goes to ${folder} on your server";

  static String m84(title) => "Looking up “${title}” in Lidarr…";

  static String m85(name) => "Lidarr looks for ${name} again";

  static String m86(title) => "Lidarr monitors “${title}”";

  static String m87(quality) => "Quality: ${quality}";

  static String m88(folder) => "Root folder: ${folder}";

  static String m89(title) => "Lidarr has “${title}” but does not monitor it";

  static String m90(artist) => "Lidarr will watch ${artist} from now on";

  static String m91(count) =>
      "${Intl.plural(count, one: '${count} listen', other: '${count} listens')}";

  static String m92(month) => "Listens per day, ${month}";

  static String m93(year) => "Listens per month, ${year}";

  static String m94(count) =>
      "${Intl.plural(count, one: 'Its downloaded song will be deleted from this computer.', other: 'Its ${count} downloaded songs will be deleted from this computer.')}";

  static String m95(name) => "Log out of ${name}?";

  static String m96(source) => "Searches ${source} for music you don’t own";

  static String m97(alignment) => "Text alignment: ${alignment}";

  static String m98(source) => "Follows the song, ${source}";

  static String m99(count) => "${count} min ago";

  static String m100(minutes) => "${minutes} min";

  static String m101(count) =>
      "${Intl.plural(count, one: '${count} minute', other: '${count} minutes')}";

  static String m102(minutes) => "${minutes} min";

  static String m103(count) => "${count} min";

  static String m104(count) => "Missing ${count}";

  static String m105(count) =>
      "${Intl.plural(count, one: '1 more download waiting', other: '${count} more downloads waiting')}";

  static String m106(name) => "More from ${name}";

  static String m107(size, path) =>
      "${size} moves to ${path}. Playback of downloads waits until it\'s done.";

  static String m108(name) => "Move ${name}";

  static String m109(query) => "No playlist matches “${query}”";

  static String m110(query) => "Nothing in Settings about “${query}”.";

  static String m111(name) => "Nothing to play in \"${name}\"";

  static String m112(name) => "Nothing to resume in \"${name}\"";

  static String m113(source) => "Open on ${source}";

  static String m114(name) => "Options for ${name}";

  static String m115(output) => "${output} · change output";

  static String m116(when) => "Peak: ${when}";

  static String m117(place, time) => "${place}, ${time} left";

  static String m118(count) =>
      "${Intl.plural(count, one: '1 play', other: '${count} plays')}";

  static String m119(name) => "Play ${name}";

  static String m120(device) => "Playing on ${device}";

  static String m121(source) => "30-second previews from ${source}";

  static String m122(name) => "Next from ${name}";

  static String m123(count) => "Rate ${count} of 5";

  static String m124(count) => "Rating: ${count} of 5";

  static String m125(date) => "Released ${date}";

  static String m126(name) => "Remove download of ${name}";

  static String m127(name) => "Remove the download of \"${name}\"?";

  static String m128(name) => "Remove ${name} from the group";

  static String m129(name) => "Remove ${name}";

  static String m130(name) => "Remove ${name}";

  static String m131(query) => "Results for “${query}”";

  static String m132(time) => "Resume at ${time}";

  static String m133(name) => "Resume ${name}";

  static String m134(name, time) => "Resume · ${name} ${time}";

  static String m135(name) => "Saving ${name}";

  static String m136(song, total) => "Song ${song} of ${total}.";

  static String m137(count) => "Saving ${count} songs";

  static String m138(count, query) =>
      "${Intl.plural(count, one: '${count} more song matches “${query}” without filters.', other: '${count} more songs match “${query}” without filters.')}";

  static String m139(query) => "${query} Mix";

  static String m140(count) => "${count} songs from your search";

  static String m141(count) =>
      "${Intl.plural(count, one: '${count} result', other: '${count} results')}";

  static String m142(server) => "${server} server found";

  static String m143(count) => "Show all ${count}";

  static String m144(count) => "Show all ${count} songs";

  static String m145(name) => "Show ${name}";

  static String m146(server, address) =>
      "${server} at ${address}. Same name and password as on the server.";

  static String m147(name) => "signed in as ${name}";

  static String m148(count) => "After ${count} songs";

  static String m149(time) => "${time} from now";

  static String m150(count) => "${count} min";

  static String m151(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m152(count) =>
      "${Intl.plural(count, one: 'Stops after this song', other: 'Stops after ${count} songs')}";

  static String m153(count) =>
      "${Intl.plural(count, one: 'song', other: 'songs')}";

  static String m154(time) => "Stops at ${time}";

  static String m155(time) => "Stops in ${time}";

  static String m156(state) => "Sleep timer: ${state}";

  static String m157(time) => "Stops at ${time}";

  static String m158(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m159(index, count) => "Song ${index} of ${count}";

  static String m160(songs, time) => "${songs}, ${time} left";

  static String m161(songs, count) => "${songs}, has ${count} of these";

  static String m162(count) => "${count} kept";

  static String m163(count) =>
      "${Intl.plural(count, one: '1 song matches now', other: '${count} songs match now')}";

  static String m164(count) =>
      "${Intl.plural(count, one: '1 selected', other: '${count} selected')}";

  static String m165(order) => "Sorted by ${order}";

  static String m166(count) =>
      "${Intl.plural(count, one: '1 star', other: '${count} stars')}";

  static String m167(time) => "${time} left";

  static String m168(count) =>
      "${Intl.plural(count, zero: 'Never', one: 'Once', other: '${count} times')}";

  static String m169(time) => "Today, ${time}";

  static String m170(index, count) => "Track ${index} of ${count}";

  static String m171(version) => "Rondo ${version} is available";

  static String m172(ago) => "updated ${ago}";

  static String m173(when) => "Updates: ${when}";

  static String m174(size) => "${size} used";

  static String m175(field) => "Value for ${field}";

  static String m176(version, build) => "Version ${version}, build ${build}";

  static String m177(version) => "Version ${version} is available";

  static String m178(version) => "Version ${version}";

  static String m179(time) => "Yesterday, ${time}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "accounts": MessageLookupByLibrary.simpleMessage("Accounts"),
    "add": MessageLookupByLibrary.simpleMessage("Add"),
    "addFavourite": MessageLookupByLibrary.simpleMessage("Add to favourites"),
    "addItemToPlaylist": m0,
    "addRule": MessageLookupByLibrary.simpleMessage("Rule"),
    "addRuleToSee": MessageLookupByLibrary.simpleMessage(
      "Add a rule to see which songs match.",
    ),
    "addServer": MessageLookupByLibrary.simpleMessage("Add server"),
    "addSongsToPlaylist": m1,
    "addToFavourites": MessageLookupByLibrary.simpleMessage(
      "Add to favourites",
    ),
    "addToGroup": m2,
    "addToLidarr": MessageLookupByLibrary.simpleMessage("Add to Lidarr"),
    "addToPlaylist": MessageLookupByLibrary.simpleMessage("Add to playlist"),
    "addToPlaylists": m3,
    "addToQueue": MessageLookupByLibrary.simpleMessage("Add to queue"),
    "addedToPlaylist": m4,
    "addedToPlaylists": m5,
    "addedToQueue": MessageLookupByLibrary.simpleMessage("Added to queue"),
    "addingToServer": MessageLookupByLibrary.simpleMessage(
      "Adding it to your server",
    ),
    "addressAtHome": MessageLookupByLibrary.simpleMessage("Address at home"),
    "addressAway": MessageLookupByLibrary.simpleMessage("Address away"),
    "addresses": MessageLookupByLibrary.simpleMessage("Addresses"),
    "album": MessageLookupByLibrary.simpleMessage("Album"),
    "albumArtists": MessageLookupByLibrary.simpleMessage("Album artists"),
    "albumCount": m6,
    "albumNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "You\'re offline and this album isn\'t downloaded.",
    ),
    "albums": MessageLookupByLibrary.simpleMessage("Albums"),
    "albumsInLibrary": m7,
    "albumsOnComputer": MessageLookupByLibrary.simpleMessage(
      "Albums on this computer",
    ),
    "albumsYouDontHave": MessageLookupByLibrary.simpleMessage(
      "Albums you don\'t have",
    ),
    "alignCentre": MessageLookupByLibrary.simpleMessage("Centre"),
    "alignLeft": MessageLookupByLibrary.simpleMessage("Left"),
    "alignRight": MessageLookupByLibrary.simpleMessage("Right"),
    "alignment": MessageLookupByLibrary.simpleMessage("Alignment"),
    "allArtists": MessageLookupByLibrary.simpleMessage("All artists"),
    "allGenres": MessageLookupByLibrary.simpleMessage("All genres"),
    "allLabel": MessageLookupByLibrary.simpleMessage("All"),
    "allTime": MessageLookupByLibrary.simpleMessage("All time"),
    "alreadyHasSong": MessageLookupByLibrary.simpleMessage(
      "Already has this song",
    ),
    "always": MessageLookupByLibrary.simpleMessage("Always"),
    "alwaysFirst": MessageLookupByLibrary.simpleMessage("Always first"),
    "and": MessageLookupByLibrary.simpleMessage("and"),
    "anyLabel": MessageLookupByLibrary.simpleMessage("Any"),
    "app": MessageLookupByLibrary.simpleMessage("App"),
    "appFont": MessageLookupByLibrary.simpleMessage("App font"),
    "appLog": MessageLookupByLibrary.simpleMessage("The app’s log"),
    "appLogHint": MessageLookupByLibrary.simpleMessage(
      "It contains song titles and server addresses",
    ),
    "appearsOn": MessageLookupByLibrary.simpleMessage("Appears on"),
    "arrangeHome": MessageLookupByLibrary.simpleMessage("Arrange Home"),
    "arrangeHomeHint": MessageLookupByLibrary.simpleMessage(
      "Drag to change the order. Rows you turn off stay out of the way.",
    ),
    "artist": MessageLookupByLibrary.simpleMessage("Artist"),
    "artistAndMore": m8,
    "artistOffline": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. This artist needs a connection.",
    ),
    "artists": MessageLookupByLibrary.simpleMessage("Artists"),
    "artistsCount": m9,
    "artistsYouDontTrack": MessageLookupByLibrary.simpleMessage(
      "Artists you don\'t track",
    ),
    "ascending": MessageLookupByLibrary.simpleMessage("Ascending"),
    "atHome": MessageLookupByLibrary.simpleMessage("At home"),
    "atLeastMatchNow": m10,
    "atMost": MessageLookupByLibrary.simpleMessage("At most"),
    "automaticOutput": MessageLookupByLibrary.simpleMessage("Automatic"),
    "awayFromHome": MessageLookupByLibrary.simpleMessage("Away from home"),
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "beta": MessageLookupByLibrary.simpleMessage("Beta"),
    "busiest": m11,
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
    "catalogueFans": m12,
    "catalogueNoPreview": MessageLookupByLibrary.simpleMessage(
      "Previews are off",
    ),
    "catalogueNotInLibrary": MessageLookupByLibrary.simpleMessage(
      "Not in your library",
    ),
    "certificateMessage": m13,
    "certificateTitle": MessageLookupByLibrary.simpleMessage(
      "This server’s certificate isn’t trusted",
    ),
    "change": MessageLookupByLibrary.simpleMessage("Change"),
    "changeFolder": MessageLookupByLibrary.simpleMessage("Change"),
    "changeOutput": MessageLookupByLibrary.simpleMessage("Change output"),
    "changeTheRules": MessageLookupByLibrary.simpleMessage("Change the rules"),
    "changeVs": m14,
    "changelog": MessageLookupByLibrary.simpleMessage("Changelog"),
    "changesWaiting": m15,
    "check": MessageLookupByLibrary.simpleMessage("Check"),
    "checkForUpdates": MessageLookupByLibrary.simpleMessage(
      "Check for updates automatically",
    ),
    "checkNow": MessageLookupByLibrary.simpleMessage("Check now"),
    "checkedSongs": m16,
    "checking": MessageLookupByLibrary.simpleMessage("Checking…"),
    "checkingLibrary": MessageLookupByLibrary.simpleMessage(
      "Checking your library…",
    ),
    "choose": MessageLookupByLibrary.simpleMessage("Choose…"),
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
    "colourFromCover": MessageLookupByLibrary.simpleMessage(
      "Colour from the cover",
    ),
    "colourFromCoverHint": MessageLookupByLibrary.simpleMessage(
      "Behind album and artist pages, and in the full window",
    ),
    "colourScheme": MessageLookupByLibrary.simpleMessage("Colour scheme"),
    "columnTitle": MessageLookupByLibrary.simpleMessage("Title"),
    "comingUp": MessageLookupByLibrary.simpleMessage("Coming up"),
    "compilations": MessageLookupByLibrary.simpleMessage("Compilations"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "connect": MessageLookupByLibrary.simpleMessage("Connect"),
    "connectListenBrainzForStats": MessageLookupByLibrary.simpleMessage(
      "Connect ListenBrainz to see your stats",
    ),
    "connectListenBrainzForStatsMessage": MessageLookupByLibrary.simpleMessage(
      "Rondo sends what you play to ListenBrainz, which counts your top artists, albums and songs.",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("Connected"),
    "connectedAs": m17,
    "connectionsIntro": MessageLookupByLibrary.simpleMessage(
      "All optional. Rondo works fully without any of them.",
    ),
    "contentUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Content update interval",
    ),
    "contentUpdateIntervalHint": MessageLookupByLibrary.simpleMessage(
      "How often Home refreshes and downloaded playlists check your server",
    ),
    "continueElsewhere": MessageLookupByLibrary.simpleMessage(
      "Continue on another device",
    ),
    "continueElsewhereHint": MessageLookupByLibrary.simpleMessage(
      "Saves what you play on your server. Rondo on your other devices offers to go on from there.",
    ),
    "continueLabel": MessageLookupByLibrary.simpleMessage("Continue"),
    "couldNotAddToPlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not add to the playlist",
    ),
    "couldNotCheckForUpdates": MessageLookupByLibrary.simpleMessage(
      "Could not reach GitHub. Try again later.",
    ),
    "couldNotCheckLibrary": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t check the library. Try again later.",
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
    "couldNotLoadList": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load the list.",
    ),
    "couldNotLoadLyrics": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load lyrics",
    ),
    "couldNotLoadStats": MessageLookupByLibrary.simpleMessage(
      "Could not load your stats",
    ),
    "couldNotMoveDownloads": m18,
    "couldNotOpen": m19,
    "couldNotOpenFolder": MessageLookupByLibrary.simpleMessage(
      "Could not open the folder",
    ),
    "couldNotPlay": m20,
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
    "couldNotSaveLog": m21,
    "couldNotSaveRules": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t save the playlist. Try again.",
    ),
    "couldNotStartDrift": MessageLookupByLibrary.simpleMessage(
      "Could not start playing",
    ),
    "countAlbums": m22,
    "countArtists": m23,
    "countGenres": m24,
    "countOnTheWay": m25,
    "countPlaylists": m26,
    "countSongs": m27,
    "countsWhatYouPlay": MessageLookupByLibrary.simpleMessage(
      "Counts what you play",
    ),
    "coverBottom": MessageLookupByLibrary.simpleMessage("Bottom"),
    "coverCentre": MessageLookupByLibrary.simpleMessage("Centre"),
    "coverColourOption": m28,
    "coverColours": MessageLookupByLibrary.simpleMessage("Colours"),
    "coverFont": MessageLookupByLibrary.simpleMessage("Font"),
    "coverFontSize": MessageLookupByLibrary.simpleMessage("Font size"),
    "coverFor": m29,
    "coverFromArtwork": MessageLookupByLibrary.simpleMessage(
      "From the artwork",
    ),
    "coverHidden": MessageLookupByLibrary.simpleMessage("Hidden"),
    "coverIcon": MessageLookupByLibrary.simpleMessage("Icon"),
    "coverLetters": MessageLookupByLibrary.simpleMessage("Letters"),
    "coverMiddle": MessageLookupByLibrary.simpleMessage("Middle"),
    "coverNoIcon": MessageLookupByLibrary.simpleMessage("None"),
    "coverShape": MessageLookupByLibrary.simpleMessage("Shape"),
    "coverShuffle": MessageLookupByLibrary.simpleMessage("Shuffle the shapes"),
    "coverTitle": MessageLookupByLibrary.simpleMessage("Title"),
    "coverTitlePosition": MessageLookupByLibrary.simpleMessage(
      "Title position",
    ),
    "coverTop": MessageLookupByLibrary.simpleMessage("Top"),
    "coverUseOriginal": MessageLookupByLibrary.simpleMessage("Use original"),
    "covers": MessageLookupByLibrary.simpleMessage("Covers"),
    "coversLoadAgain": MessageLookupByLibrary.simpleMessage(
      "They load again as you browse",
    ),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "createGithubIssue": MessageLookupByLibrary.simpleMessage(
      "Create a GitHub issue",
    ),
    "createGithubIssueHint": MessageLookupByLibrary.simpleMessage(
      "Report a bug or request a feature",
    ),
    "daysAgo": m30,
    "daysCount": m31,
    "defaultBrowseTab": MessageLookupByLibrary.simpleMessage(
      "Default browse tab",
    ),
    "defaultStartPage": MessageLookupByLibrary.simpleMessage(
      "Default start page",
    ),
    "descending": MessageLookupByLibrary.simpleMessage("Descending"),
    "direction": MessageLookupByLibrary.simpleMessage("Direction"),
    "disableGeneratedPlaylists": MessageLookupByLibrary.simpleMessage(
      "Disable auto-generated playlists",
    ),
    "discNumber": m32,
    "disconnect": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "discover": MessageLookupByLibrary.simpleMessage("Discover"),
    "discoverMusicOn": m33,
    "dlnaSpeakerGroup": MessageLookupByLibrary.simpleMessage(
      "DLNA · speaker group",
    ),
    "done": MessageLookupByLibrary.simpleMessage("Done"),
    "download": MessageLookupByLibrary.simpleMessage("Download"),
    "downloadLocation": MessageLookupByLibrary.simpleMessage(
      "Download location",
    ),
    "downloadPaused": MessageLookupByLibrary.simpleMessage("Paused"),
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
    "downloadingHoursLeft": m34,
    "downloadingMinutesLeft": m35,
    "downloadingNow": MessageLookupByLibrary.simpleMessage("Downloading"),
    "downloadingProgress": m36,
    "downloadingSongs": m37,
    "downloadsCountAlbums": m38,
    "downloadsCountPlaylists": m39,
    "downloadsMoved": m40,
    "downloadsPaused": MessageLookupByLibrary.simpleMessage("Paused"),
    "dragToReorder": m41,
    "drift": MessageLookupByLibrary.simpleMessage("Drift"),
    "driftASong": MessageLookupByLibrary.simpleMessage("A song"),
    "driftAnArtist": MessageLookupByLibrary.simpleMessage("An artist"),
    "driftCalm": MessageLookupByLibrary.simpleMessage("Calm"),
    "driftChoosing": MessageLookupByLibrary.simpleMessage("Choosing songs…"),
    "driftEverything": MessageLookupByLibrary.simpleMessage("Everything"),
    "driftForgotten": MessageLookupByLibrary.simpleMessage("Forgotten"),
    "driftFromThisArtist": MessageLookupByLibrary.simpleMessage(
      "Drift from this artist",
    ),
    "driftFromThisSong": MessageLookupByLibrary.simpleMessage(
      "Drift from this song",
    ),
    "driftIdle": MessageLookupByLibrary.simpleMessage(
      "Music from all over your library",
    ),
    "driftIdleHint": MessageLookupByLibrary.simpleMessage(
      "Press play and it starts.",
    ),
    "driftLess": m42,
    "driftLessDone": m43,
    "driftLoud": MessageLookupByLibrary.simpleMessage("Loud"),
    "driftMoreLike": MessageLookupByLibrary.simpleMessage("More like this"),
    "driftMoreLikeDone": m44,
    "driftNever": MessageLookupByLibrary.simpleMessage(
      "Never play this song in Drift",
    ),
    "driftNeverDone": m45,
    "driftNeverPlayed": MessageLookupByLibrary.simpleMessage("Never played"),
    "driftNotFound": m46,
    "driftNotOn": MessageLookupByLibrary.simpleMessage(
      "Drift isn’t playing. Start it, and the next songs show here, each with its reason.",
    ),
    "driftNothing": MessageLookupByLibrary.simpleMessage(
      "No songs for this yet",
    ),
    "driftTuneResets": MessageLookupByLibrary.simpleMessage(
      "Back to normal tomorrow morning.",
    ),
    "driftUnavailable": MessageLookupByLibrary.simpleMessage(
      "Your library isn’t ready yet. Try again in a moment.",
    ),
    "driftUsual": MessageLookupByLibrary.simpleMessage("Usual"),
    "driftWhyArtistPlayed": m47,
    "driftWhyArtistTogether": m48,
    "driftWhyCalm": MessageLookupByLibrary.simpleMessage(
      "One of your calmer songs",
    ),
    "driftWhyGenre": m49,
    "driftWhyLoud": MessageLookupByLibrary.simpleMessage(
      "One of your louder songs",
    ),
    "driftWhyLoved": MessageLookupByLibrary.simpleMessage(
      "It’s in your favourites",
    ),
    "driftWhyNeverPlayed": MessageLookupByLibrary.simpleMessage("New to you"),
    "driftWhyNotSince": m50,
    "driftWhyPlayed": m51,
    "driftWhyRarelySkipped": m52,
    "driftWhySameArtist": m53,
    "driftWhySimilarArtist": m54,
    "driftWhySound": m55,
    "driftWhySoundTaste": MessageLookupByLibrary.simpleMessage(
      "It sounds like much of what you like",
    ),
    "driftWhyStart": MessageLookupByLibrary.simpleMessage(
      "You started from this song",
    ),
    "driftWhyTogether": m56,
    "edit": MessageLookupByLibrary.simpleMessage("Edit the search"),
    "editButton": MessageLookupByLibrary.simpleMessage("Edit"),
    "editCover": MessageLookupByLibrary.simpleMessage("Edit cover"),
    "editGroup": MessageLookupByLibrary.simpleMessage(
      "Change the volume and speakers of this group",
    ),
    "editRows": MessageLookupByLibrary.simpleMessage("Edit rows"),
    "empty": MessageLookupByLibrary.simpleMessage("Empty"),
    "emptyCache": MessageLookupByLibrary.simpleMessage("Empty cache"),
    "emptyCacheMessage": MessageLookupByLibrary.simpleMessage(
      "Songs cached ahead for playback will be deleted.",
    ),
    "emptyCacheQuestion": MessageLookupByLibrary.simpleMessage(
      "Empty the cache?",
    ),
    "emptyPlaylist": MessageLookupByLibrary.simpleMessage("Empty playlist"),
    "enablePins": MessageLookupByLibrary.simpleMessage("Enable pins"),
    "enablePinsHint": MessageLookupByLibrary.simpleMessage(
      "Pinned items show in the sidebar and on Home",
    ),
    "enoughFor": m57,
    "enterKey": MessageLookupByLibrary.simpleMessage("Enter"),
    "enterServerAddress": MessageLookupByLibrary.simpleMessage(
      "Enter a server address",
    ),
    "eps": MessageLookupByLibrary.simpleMessage("EPs"),
    "estimatedListens": m58,
    "evenOutVolume": MessageLookupByLibrary.simpleMessage(
      "Even out the volume",
    ),
    "evenOutVolumeHint": MessageLookupByLibrary.simpleMessage(
      "Per album keeps quiet songs quiet inside an album",
    ),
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
    "findASong": MessageLookupByLibrary.simpleMessage("Find a song"),
    "findAnArtist": MessageLookupByLibrary.simpleMessage("Find an artist"),
    "findLyricsOnLrclib": MessageLookupByLibrary.simpleMessage(
      "Find missing lyrics on LRCLIB",
    ),
    "findLyricsOnLrclibHint": MessageLookupByLibrary.simpleMessage(
      "When your server has no lyrics for a song, looks them up on lrclib.net, a free public lyrics library.",
    ),
    "findMissingLyrics": MessageLookupByLibrary.simpleMessage(
      "Find missing lyrics",
    ),
    "findMissingLyricsHint": MessageLookupByLibrary.simpleMessage(
      "Asks LRCLIB",
    ),
    "findPlaylist": MessageLookupByLibrary.simpleMessage("Find a playlist"),
    "findToPin": MessageLookupByLibrary.simpleMessage(
      "Find an album, artist or playlist",
    ),
    "finishDownloadsFirst": MessageLookupByLibrary.simpleMessage(
      "Wait for the downloads to finish, or cancel them, before moving the folder.",
    ),
    "finishRulesToSee": MessageLookupByLibrary.simpleMessage(
      "Finish the marked rules to see which songs match.",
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
    "format": MessageLookupByLibrary.simpleMessage("Format"),
    "formatFromComputer": m59,
    "formatFromServer": m60,
    "foundOnYourNetwork": MessageLookupByLibrary.simpleMessage(
      "Found on your network",
    ),
    "frequentlyPlayed": MessageLookupByLibrary.simpleMessage(
      "Frequently played",
    ),
    "fromCountries": m61,
    "fromOneArtist": MessageLookupByLibrary.simpleMessage(
      "Songs from one artist",
    ),
    "fromTheQueue": MessageLookupByLibrary.simpleMessage("From the queue"),
    "fullWindowPlayer": MessageLookupByLibrary.simpleMessage(
      "Full window player",
    ),
    "genre": MessageLookupByLibrary.simpleMessage("Genre"),
    "genreNeedsConnection": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. This genre needs a connection.",
    ),
    "genres": MessageLookupByLibrary.simpleMessage("Genres"),
    "getItem": m62,
    "getNewAlbumsToo": MessageLookupByLibrary.simpleMessage(
      "Get their new albums too",
    ),
    "getThisAlbum": MessageLookupByLibrary.simpleMessage("Get this album"),
    "goBack": MessageLookupByLibrary.simpleMessage("Back"),
    "goForward": MessageLookupByLibrary.simpleMessage("Forward"),
    "goOffline": MessageLookupByLibrary.simpleMessage("Go offline"),
    "goOnWith": m63,
    "goOnline": MessageLookupByLibrary.simpleMessage("Go online"),
    "goToAlbum": MessageLookupByLibrary.simpleMessage("Go to album"),
    "goToYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Go to your library",
    ),
    "group": MessageLookupByLibrary.simpleMessage("Group"),
    "groupOfRules": MessageLookupByLibrary.simpleMessage("Group of rules"),
    "groupVolume": MessageLookupByLibrary.simpleMessage("Group volume"),
    "hearConverted": m64,
    "hearConvertedHint": MessageLookupByLibrary.simpleMessage(
      "Your server converts the file before it sends it. Settings, Sound, chooses when.",
    ),
    "hearOriginal": MessageLookupByLibrary.simpleMessage(
      "You hear the original.",
    ),
    "hearOriginalHint": MessageLookupByLibrary.simpleMessage(
      "Rondo plays the file as it is, without converting it.",
    ),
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
    "hideSongs": MessageLookupByLibrary.simpleMessage("Hide the songs"),
    "highestFirst": MessageLookupByLibrary.simpleMessage("Highest first"),
    "homeAddress": MessageLookupByLibrary.simpleMessage("Home"),
    "homeOffline": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. Your downloads still play.",
    ),
    "homeRefreshed": MessageLookupByLibrary.simpleMessage(
      "Home page refreshed",
    ),
    "hoursAgo": m65,
    "hoursCount": m66,
    "hoursLength": m67,
    "hoursMinutes": m68,
    "howItFeels": MessageLookupByLibrary.simpleMessage("How it feels"),
    "ifSomethingIsWrong": MessageLookupByLibrary.simpleMessage(
      "If something’s wrong",
    ),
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
    "infoAlbumGain": m69,
    "infoBitDepth": m70,
    "infoBitrate": MessageLookupByLibrary.simpleMessage("Bitrate"),
    "infoBits": m71,
    "infoFormat": MessageLookupByLibrary.simpleMessage("Format"),
    "infoFromComputer": MessageLookupByLibrary.simpleMessage(
      "This computer, saved copy",
    ),
    "infoFromServer": MessageLookupByLibrary.simpleMessage("Your server"),
    "infoLastPlayed": MessageLookupByLibrary.simpleMessage("Last played"),
    "infoLoudness": MessageLookupByLibrary.simpleMessage("Loudness"),
    "infoOnServer": MessageLookupByLibrary.simpleMessage("On your server"),
    "infoPath": MessageLookupByLibrary.simpleMessage("Path"),
    "infoPlayed": MessageLookupByLibrary.simpleMessage("Played"),
    "infoPlaysFrom": MessageLookupByLibrary.simpleMessage("Plays from"),
    "infoReplayGain": MessageLookupByLibrary.simpleMessage("ReplayGain"),
    "infoSampleRate": MessageLookupByLibrary.simpleMessage("Sample rate"),
    "infoTrackGain": m72,
    "itsAddress": MessageLookupByLibrary.simpleMessage("Its address"),
    "journal": MessageLookupByLibrary.simpleMessage("Journal"),
    "jumpBackIn": MessageLookupByLibrary.simpleMessage("Jump back in"),
    "jumpTo": m73,
    "jumpToLetter": MessageLookupByLibrary.simpleMessage("Jump to letter"),
    "justNow": MessageLookupByLibrary.simpleMessage("just now"),
    "kbps": m74,
    "keepDownload": MessageLookupByLibrary.simpleMessage("Keep download"),
    "keepIt": MessageLookupByLibrary.simpleMessage("Keep it"),
    "keepItIn": MessageLookupByLibrary.simpleMessage("Keep it in"),
    "keepLikes": MessageLookupByLibrary.simpleMessage(
      "Keep likes when files are replaced",
    ),
    "keepLikesHint": MessageLookupByLibrary.simpleMessage(
      "When a better file takes the place of a song on your server, the new one gets your like.",
    ),
    "keepMiniOnTop": MessageLookupByLibrary.simpleMessage(
      "Keep mini player on top",
    ),
    "keepPlayingInTray": MessageLookupByLibrary.simpleMessage(
      "Keep playing in tray",
    ),
    "keepScreenOn": MessageLookupByLibrary.simpleMessage("Keep the screen on"),
    "keepTheDownload": MessageLookupByLibrary.simpleMessage(
      "Keep the download?",
    ),
    "keepTheDownloadHint": m75,
    "keepUpToDate": MessageLookupByLibrary.simpleMessage(
      "Keep themselves up to date",
    ),
    "keptBy": MessageLookupByLibrary.simpleMessage("Kept by"),
    "keptByPlaylist": MessageLookupByLibrary.simpleMessage("A playlist"),
    "keptByYou": MessageLookupByLibrary.simpleMessage("You"),
    "keyboardShortcuts": MessageLookupByLibrary.simpleMessage(
      "Keyboard shortcuts",
    ),
    "largerLyrics": MessageLookupByLibrary.simpleMessage("Larger lyrics text"),
    "last30Days": MessageLookupByLibrary.simpleMessage("Last 30 days"),
    "lastSaved": MessageLookupByLibrary.simpleMessage("Last saved"),
    "lastWeek": MessageLookupByLibrary.simpleMessage("last week"),
    "learnFromListening": MessageLookupByLibrary.simpleMessage(
      "Learn from my listening",
    ),
    "learnFromListeningHint": MessageLookupByLibrary.simpleMessage(
      "Infinite playback and the daily playlists follow what you play, like and skip. Everything is worked out on this computer.",
    ),
    "learnFromWhatIPlay": MessageLookupByLibrary.simpleMessage(
      "Learn from what I play",
    ),
    "learnFromWhatIPlayHint": MessageLookupByLibrary.simpleMessage(
      "Stays on this computer. Used for infinite playback and the daily playlists.",
    ),
    "leaveOfflineMode": MessageLookupByLibrary.simpleMessage(
      "Leave offline mode",
    ),
    "leaveStageView": MessageLookupByLibrary.simpleMessage("Leave stage view"),
    "leftOffHint": MessageLookupByLibrary.simpleMessage(
      "The last two albums you didn’t finish",
    ),
    "less": MessageLookupByLibrary.simpleMessage("Less"),
    "letterIndex": MessageLookupByLibrary.simpleMessage("A to Z index"),
    "letters": MessageLookupByLibrary.simpleMessage("Letters"),
    "librariesOn": m76,
    "library": MessageLookupByLibrary.simpleMessage("Library"),
    "licences": MessageLookupByLibrary.simpleMessage("Licences"),
    "lidarrAdded": m77,
    "lidarrAllAlbums": MessageLookupByLibrary.simpleMessage(
      "All albums will be monitored",
    ),
    "lidarrAlreadyAdded": m78,
    "lidarrChooseRootFolder": MessageLookupByLibrary.simpleMessage(
      "Choose a root folder for Lidarr in Settings first.",
    ),
    "lidarrConnectFirst": MessageLookupByLibrary.simpleMessage(
      "Connect your Lidarr server in Settings › Integrations.",
    ),
    "lidarrCouldNotFind": m79,
    "lidarrCouldNotReadFolders": MessageLookupByLibrary.simpleMessage(
      "Could not read the Lidarr root folders.",
    ),
    "lidarrDownloaded": m80,
    "lidarrDownloading": m81,
    "lidarrFoundOne": MessageLookupByLibrary.simpleMessage("Lidarr found it."),
    "lidarrFoundVersions": m82,
    "lidarrGoesTo": m83,
    "lidarrHint": MessageLookupByLibrary.simpleMessage(
      "Gets albums for your server",
    ),
    "lidarrLookingUp": m84,
    "lidarrLooksAgain": m85,
    "lidarrMonitor": MessageLookupByLibrary.simpleMessage("Monitor"),
    "lidarrMonitorArtist": MessageLookupByLibrary.simpleMessage(
      "Monitor artist",
    ),
    "lidarrMonitorArtistHint": MessageLookupByLibrary.simpleMessage(
      "Lidarr will also monitor the artist for new releases",
    ),
    "lidarrMonitors": m86,
    "lidarrNeedsYou": MessageLookupByLibrary.simpleMessage(
      "Lidarr needs your help with this one",
    ),
    "lidarrNotConnected": MessageLookupByLibrary.simpleMessage(
      "Lidarr isn’t connected",
    ),
    "lidarrOnlyThisAlbum": MessageLookupByLibrary.simpleMessage(
      "Only this album will be monitored",
    ),
    "lidarrPick": MessageLookupByLibrary.simpleMessage(
      "Lidarr found these, pick the right one:",
    ),
    "lidarrQuality": m87,
    "lidarrReadingSettings": MessageLookupByLibrary.simpleMessage(
      "Reading Lidarr settings…",
    ),
    "lidarrRootFolder": m88,
    "lidarrSearchOnAdd": MessageLookupByLibrary.simpleMessage(
      "Let Lidarr search for new additions",
    ),
    "lidarrUnmonitored": m89,
    "lidarrUnreachable": MessageLookupByLibrary.simpleMessage(
      "Lidarr doesn’t answer",
    ),
    "lidarrWatches": m90,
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
    "listensCount": m91,
    "listensPerDayIn": m92,
    "listensPerDayThisWeek": MessageLookupByLibrary.simpleMessage(
      "Listens per day, this week",
    ),
    "listensPerMonthIn": m93,
    "listensPerYear": MessageLookupByLibrary.simpleMessage("Listens per year"),
    "liveReleases": MessageLookupByLibrary.simpleMessage("Live"),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "logOut": MessageLookupByLibrary.simpleMessage("Log out"),
    "logOutAllMessage": MessageLookupByLibrary.simpleMessage(
      "You will be signed out of every server.",
    ),
    "logOutDeletesDownloads": m94,
    "logOutMessage": MessageLookupByLibrary.simpleMessage(
      "You will be signed out of this server.",
    ),
    "logOutOf": m95,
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
    "lookBeyondLibrary": MessageLookupByLibrary.simpleMessage(
      "Look beyond my library",
    ),
    "lookBeyondLibraryHint": m96,
    "lookingForCopy": MessageLookupByLibrary.simpleMessage(
      "Looking for a copy",
    ),
    "lookingForLyrics": MessageLookupByLibrary.simpleMessage(
      "Looking for lyrics",
    ),
    "lookingForServer": MessageLookupByLibrary.simpleMessage("Looking…"),
    "lossless": MessageLookupByLibrary.simpleMessage("Lossless"),
    "lowestFirst": MessageLookupByLibrary.simpleMessage("Lowest first"),
    "lyrics": MessageLookupByLibrary.simpleMessage("Lyrics"),
    "lyricsAlignment": MessageLookupByLibrary.simpleMessage(
      "Lyrics text alignment",
    ),
    "lyricsAlignmentButton": m97,
    "lyricsFollow": MessageLookupByLibrary.simpleMessage("Follows the song"),
    "lyricsFollowFrom": m98,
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
    "manage": MessageLookupByLibrary.simpleMessage("Manage"),
    "manageServers": MessageLookupByLibrary.simpleMessage("Manage servers"),
    "matchAll": MessageLookupByLibrary.simpleMessage("all"),
    "matchAny": MessageLookupByLibrary.simpleMessage("any"),
    "matchButtonColours": MessageLookupByLibrary.simpleMessage(
      "Match button colours to the current track",
    ),
    "maximiseWindow": MessageLookupByLibrary.simpleMessage("Maximise"),
    "metadataProfile": MessageLookupByLibrary.simpleMessage("Metadata profile"),
    "miniPlayer": MessageLookupByLibrary.simpleMessage("Mini player"),
    "minimiseWindow": MessageLookupByLibrary.simpleMessage("Minimise"),
    "minutesAgo": m99,
    "minutesLength": m100,
    "minutesLong": m101,
    "minutesOnly": m102,
    "minutesShort": m103,
    "minutesUnit": MessageLookupByLibrary.simpleMessage("min"),
    "minutesWord": MessageLookupByLibrary.simpleMessage("Minutes"),
    "missingCount": m104,
    "mix": MessageLookupByLibrary.simpleMessage("Mix"),
    "monitorAllAlbums": MessageLookupByLibrary.simpleMessage("All albums"),
    "monitorFutureAlbums": MessageLookupByLibrary.simpleMessage(
      "Future albums",
    ),
    "monitorNothing": MessageLookupByLibrary.simpleMessage("Nothing"),
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "moreDownloadsWaiting": m105,
    "moreForAlbum": MessageLookupByLibrary.simpleMessage("More for this album"),
    "moreForArtist": MessageLookupByLibrary.simpleMessage(
      "More for this artist",
    ),
    "moreForPlaylist": MessageLookupByLibrary.simpleMessage(
      "More for this playlist",
    ),
    "moreFrom": m106,
    "moreLabel": MessageLookupByLibrary.simpleMessage("More"),
    "moreOptions": MessageLookupByLibrary.simpleMessage("More options"),
    "move": MessageLookupByLibrary.simpleMessage("Move"),
    "moveDown": MessageLookupByLibrary.simpleMessage("Move down"),
    "moveDownloadsMessage": m107,
    "moveDownloadsTitle": MessageLookupByLibrary.simpleMessage(
      "Move your downloads?",
    ),
    "moveRow": m108,
    "moveUp": MessageLookupByLibrary.simpleMessage("Move up"),
    "movingDownloads": MessageLookupByLibrary.simpleMessage(
      "Moving downloads…",
    ),
    "mute": MessageLookupByLibrary.simpleMessage("Mute"),
    "myOrder": MessageLookupByLibrary.simpleMessage("My order"),
    "nameLabel": MessageLookupByLibrary.simpleMessage("Name"),
    "nameRequired": MessageLookupByLibrary.simpleMessage("Type your name"),
    "navigation": MessageLookupByLibrary.simpleMessage("Navigation"),
    "needsConnection": MessageLookupByLibrary.simpleMessage(
      "This action needs a connection",
    ),
    "network": MessageLookupByLibrary.simpleMessage("Network"),
    "never": MessageLookupByLibrary.simpleMessage("Never"),
    "newArtistsMonitor": MessageLookupByLibrary.simpleMessage(
      "New artists monitor",
    ),
    "newButton": MessageLookupByLibrary.simpleMessage("New"),
    "newIssue": MessageLookupByLibrary.simpleMessage("New issue"),
    "newLabel": MessageLookupByLibrary.simpleMessage("New"),
    "newPlaylist": MessageLookupByLibrary.simpleMessage("New playlist"),
    "newToMe": MessageLookupByLibrary.simpleMessage("New to me"),
    "newestRelease": MessageLookupByLibrary.simpleMessage("Newest release"),
    "newestVersion": MessageLookupByLibrary.simpleMessage(
      "You have the newest one",
    ),
    "next": MessageLookupByLibrary.simpleMessage("Next"),
    "nextSongsReady": MessageLookupByLibrary.simpleMessage(
      "Get the next songs ready",
    ),
    "nextSongsReadyHint": MessageLookupByLibrary.simpleMessage(
      "So a dropped connection doesn’t matter. Uses up to this much space.",
    ),
    "nextSongsShort": MessageLookupByLibrary.simpleMessage("The next songs"),
    "nextTrack": MessageLookupByLibrary.simpleMessage("Next track"),
    "noCastOrDlnaDevices": MessageLookupByLibrary.simpleMessage(
      "No Cast or DLNA devices found on this network.",
    ),
    "noDlnaDevices": MessageLookupByLibrary.simpleMessage(
      "No DLNA devices found on this network.",
    ),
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
    "noLimit": MessageLookupByLibrary.simpleMessage("No limit"),
    "noLyrics": MessageLookupByLibrary.simpleMessage(
      "No lyrics for this track",
    ),
    "noPlaylistMatches": m109,
    "noPlaylistsYet": MessageLookupByLibrary.simpleMessage("No playlists yet"),
    "noServer": MessageLookupByLibrary.simpleMessage("No server"),
    "noSettingsFound": m110,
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
    "noTitle": MessageLookupByLibrary.simpleMessage("No title"),
    "noTopSongsInLibrary": MessageLookupByLibrary.simpleMessage(
      "None of these songs are in your library",
    ),
    "noTrayHint": MessageLookupByLibrary.simpleMessage(
      "Closing quits Rondo while your desktop shows no tray icons.",
    ),
    "notAvailableOffline": MessageLookupByLibrary.simpleMessage(
      "Not available offline",
    ),
    "notBuiltYet": MessageLookupByLibrary.simpleMessage(
      "This page is built in a later milestone.",
    ),
    "notConnected": MessageLookupByLibrary.simpleMessage("Not connected"),
    "notInLibrary": MessageLookupByLibrary.simpleMessage("Not in library"),
    "notInLibraryHint": MessageLookupByLibrary.simpleMessage(
      "This item is not hosted in your Navidrome library. It streams on demand.",
    ),
    "notInYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Not in your library",
    ),
    "notSignedIn": MessageLookupByLibrary.simpleMessage("Not signed in"),
    "nothingDownloadedHere": MessageLookupByLibrary.simpleMessage(
      "Nothing downloaded here yet",
    ),
    "nothingFound": MessageLookupByLibrary.simpleMessage("Nothing found."),
    "nothingHereYet": MessageLookupByLibrary.simpleMessage("Nothing here yet."),
    "nothingOnTheWay": MessageLookupByLibrary.simpleMessage(
      "Nothing on the way",
    ),
    "nothingOnTheWayMessage": MessageLookupByLibrary.simpleMessage(
      "Albums you get through Lidarr show here until they are on your server.",
    ),
    "nothingPlaying": MessageLookupByLibrary.simpleMessage("Nothing playing"),
    "nothingPlayingInfo": MessageLookupByLibrary.simpleMessage(
      "Play a song to see its details here.",
    ),
    "nothingToDownload": MessageLookupByLibrary.simpleMessage(
      "Nothing to download",
    ),
    "nothingToPin": MessageLookupByLibrary.simpleMessage(
      "Nothing found to pin.",
    ),
    "nothingToPlay": m111,
    "nothingToResume": m112,
    "notifySongChanges": MessageLookupByLibrary.simpleMessage(
      "Notify when the song changes",
    ),
    "nowPanel": MessageLookupByLibrary.simpleMessage("Now panel"),
    "octoHint": MessageLookupByLibrary.simpleMessage(
      "Plays what you don’t own",
    ),
    "ofThese": MessageLookupByLibrary.simpleMessage("of these"),
    "off": MessageLookupByLibrary.simpleMessage("Off"),
    "offerToGetAlbums": MessageLookupByLibrary.simpleMessage(
      "Offer to get albums",
    ),
    "offerToGetAlbumsHint": MessageLookupByLibrary.simpleMessage(
      "A button on music you don’t own, once Lidarr is connected",
    ),
    "offlineBrowseMessage": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so only downloads are shown.",
    ),
    "offlineExplained": MessageLookupByLibrary.simpleMessage(
      "Playing what’s on this computer. Changes you make wait here and go to your server later.",
    ),
    "offlineLabel": MessageLookupByLibrary.simpleMessage("Offline"),
    "offlineLibraries": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so your libraries can\'t be loaded.",
    ),
    "offlineMode": MessageLookupByLibrary.simpleMessage("Offline mode"),
    "offlineModeMessage": MessageLookupByLibrary.simpleMessage(
      "Streaming, downloads and caching are stopped. Only downloaded songs play.",
    ),
    "offlineModeOn": MessageLookupByLibrary.simpleMessage("Offline mode is on"),
    "offlineSwitchHint": MessageLookupByLibrary.simpleMessage(
      "Play only what’s on this computer",
    ),
    "older": MessageLookupByLibrary.simpleMessage("Older"),
    "onTheWay": MessageLookupByLibrary.simpleMessage("On the way"),
    "onTheWayExplained": MessageLookupByLibrary.simpleMessage(
      "What Lidarr is fetching for your server",
    ),
    "onTheWayShort": MessageLookupByLibrary.simpleMessage("on the way"),
    "onThisComputer": MessageLookupByLibrary.simpleMessage("On this computer"),
    "onYourNetwork": MessageLookupByLibrary.simpleMessage("On your network"),
    "oneSongLess": MessageLookupByLibrary.simpleMessage("One song less"),
    "oneSongMore": MessageLookupByLibrary.simpleMessage("One song more"),
    "onlyOnThisComputer": MessageLookupByLibrary.simpleMessage(
      "Only saved songs",
    ),
    "onlyOnThisComputerHint": MessageLookupByLibrary.simpleMessage(
      "What is on this computer",
    ),
    "open": MessageLookupByLibrary.simpleMessage("Open"),
    "openAlbum": MessageLookupByLibrary.simpleMessage("Open album"),
    "openAtLogin": MessageLookupByLibrary.simpleMessage(
      "Open Rondo when I sign in to this computer",
    ),
    "openFolder": MessageLookupByLibrary.simpleMessage("Open folder"),
    "openInLidarr": MessageLookupByLibrary.simpleMessage("Open in Lidarr"),
    "openItem": MessageLookupByLibrary.simpleMessage("Open"),
    "openLibraryOn": MessageLookupByLibrary.simpleMessage(
      "Open the library on",
    ),
    "openLidarr": MessageLookupByLibrary.simpleMessage("Open Lidarr"),
    "openListenBrainz": MessageLookupByLibrary.simpleMessage(
      "Open ListenBrainz",
    ),
    "openOn": m113,
    "openPin": MessageLookupByLibrary.simpleMessage("Open"),
    "openPlayer": MessageLookupByLibrary.simpleMessage("Open player"),
    "openRondo": MessageLookupByLibrary.simpleMessage("Open Rondo"),
    "openServer": MessageLookupByLibrary.simpleMessage("Open"),
    "optionsFor": m114,
    "orStopAfter": MessageLookupByLibrary.simpleMessage("Or stop after"),
    "orStopAt": MessageLookupByLibrary.simpleMessage("Or stop at"),
    "orTypeItsAddress": MessageLookupByLibrary.simpleMessage(
      "Or type its address",
    ),
    "order": MessageLookupByLibrary.simpleMessage("Order"),
    "other": MessageLookupByLibrary.simpleMessage("Other"),
    "otherDisc": MessageLookupByLibrary.simpleMessage("Other"),
    "otherReleases": MessageLookupByLibrary.simpleMessage("Other releases"),
    "otherServers": MessageLookupByLibrary.simpleMessage("Other servers"),
    "outputAndChange": m115,
    "outsideYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Outside your library",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "pause": MessageLookupByLibrary.simpleMessage("Pause"),
    "pauseAll": MessageLookupByLibrary.simpleMessage("Pause all"),
    "peak": m116,
    "perAlbum": MessageLookupByLibrary.simpleMessage("Per album"),
    "perSong": MessageLookupByLibrary.simpleMessage("Per song"),
    "periodUnit": MessageLookupByLibrary.simpleMessage("Days, weeks or months"),
    "pickYourColors": MessageLookupByLibrary.simpleMessage("Pick your colors"),
    "picturesOfArtists": MessageLookupByLibrary.simpleMessage(
      "Pictures of artists",
    ),
    "pin": MessageLookupByLibrary.simpleMessage("Pin"),
    "pinSomething": MessageLookupByLibrary.simpleMessage("Pin something"),
    "pinToHome": MessageLookupByLibrary.simpleMessage("Pin to home"),
    "pinToSidebar": MessageLookupByLibrary.simpleMessage("Pin"),
    "pinned": MessageLookupByLibrary.simpleMessage("Pinned"),
    "pinnedAlbum": MessageLookupByLibrary.simpleMessage("Album"),
    "pinnedArtist": MessageLookupByLibrary.simpleMessage("Artist"),
    "pinnedEmpty": MessageLookupByLibrary.simpleMessage(
      "Pin albums, artists or playlists here or from their menu.",
    ),
    "pinnedGenre": MessageLookupByLibrary.simpleMessage("Genre"),
    "pinnedPlaylist": MessageLookupByLibrary.simpleMessage("Playlist"),
    "pins": MessageLookupByLibrary.simpleMessage("Pins"),
    "pinsLongevity": MessageLookupByLibrary.simpleMessage("Pins longevity"),
    "pinsLongevityHint": MessageLookupByLibrary.simpleMessage(
      "Auto expire pins to keep it always fresh",
    ),
    "placeAndLeft": m117,
    "play": MessageLookupByLibrary.simpleMessage("Play"),
    "playAll": MessageLookupByLibrary.simpleMessage("Play all"),
    "playCount": m118,
    "playDisc": MessageLookupByLibrary.simpleMessage("Play disc"),
    "playItem": m119,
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
    "playTheLot": MessageLookupByLibrary.simpleMessage("Play the lot"),
    "playThrough": MessageLookupByLibrary.simpleMessage("Play through"),
    "playThroughHint": MessageLookupByLibrary.simpleMessage(
      "Rondo remembers it for this computer",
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
    "playingHere": MessageLookupByLibrary.simpleMessage("Playing here"),
    "playingNext": MessageLookupByLibrary.simpleMessage("Playing next"),
    "playingNowLower": MessageLookupByLibrary.simpleMessage("playing now"),
    "playingOn": m120,
    "playlist": MessageLookupByLibrary.simpleMessage("Playlist"),
    "playlistCover": MessageLookupByLibrary.simpleMessage("Playlist cover"),
    "playlistHasNoSongs": MessageLookupByLibrary.simpleMessage(
      "This playlist has no songs yet.",
    ),
    "playlistName": MessageLookupByLibrary.simpleMessage("Playlist name"),
    "playlistOrder": MessageLookupByLibrary.simpleMessage("Playlist order"),
    "playlistWithRules": MessageLookupByLibrary.simpleMessage(
      "Playlist with rules",
    ),
    "playlists": MessageLookupByLibrary.simpleMessage("Playlists"),
    "playlistsOnComputer": MessageLookupByLibrary.simpleMessage(
      "Playlists on this computer",
    ),
    "plays": MessageLookupByLibrary.simpleMessage("Plays"),
    "playsThroughOcto": MessageLookupByLibrary.simpleMessage(
      "Songs play in full through Octo",
    ),
    "popular": MessageLookupByLibrary.simpleMessage("Popular"),
    "previewsFrom": m121,
    "previousTrack": MessageLookupByLibrary.simpleMessage("Previous track"),
    "publicPlaylist": MessageLookupByLibrary.simpleMessage(
      "Others on the server can see it",
    ),
    "putHomeBack": MessageLookupByLibrary.simpleMessage(
      "Put it back as it was",
    ),
    "quality": MessageLookupByLibrary.simpleMessage("Quality"),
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
    "queueNextFrom": m122,
    "queueNowPlaying": MessageLookupByLibrary.simpleMessage("Now playing"),
    "queuePlayed": MessageLookupByLibrary.simpleMessage("Played"),
    "queueUpNext": MessageLookupByLibrary.simpleMessage("Next up"),
    "quickConnect": MessageLookupByLibrary.simpleMessage("Quick Connect"),
    "quitApp": MessageLookupByLibrary.simpleMessage("Quit"),
    "quitRondo": MessageLookupByLibrary.simpleMessage("Quit Rondo"),
    "rateStars": m123,
    "ratingLabel": m124,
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
    "releasedOn": m125,
    "rememberServer": MessageLookupByLibrary.simpleMessage(
      "Remember this server on this computer",
    ),
    "remoteAddress": MessageLookupByLibrary.simpleMessage("Remote"),
    "remoteAddressHint": MessageLookupByLibrary.simpleMessage(
      "A second address for the same server, used when the home address does not answer",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Remove"),
    "removeDownload": MessageLookupByLibrary.simpleMessage("Remove download"),
    "removeDownloadLabel": m126,
    "removeDownloadMessage": MessageLookupByLibrary.simpleMessage(
      "Its songs will be deleted from this computer. You can download it again.",
    ),
    "removeDownloadOf": m127,
    "removeFavourite": MessageLookupByLibrary.simpleMessage(
      "Remove from favourites",
    ),
    "removeFromComputer": MessageLookupByLibrary.simpleMessage(
      "Remove from this computer",
    ),
    "removeFromFavourites": MessageLookupByLibrary.simpleMessage(
      "Remove from favourites",
    ),
    "removeFromGroup": m128,
    "removeFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Remove from playlist",
    ),
    "removeFromQueue": MessageLookupByLibrary.simpleMessage(
      "Remove from queue",
    ),
    "removeGroup": MessageLookupByLibrary.simpleMessage("Remove this group"),
    "removeItem": m129,
    "removeKeys": MessageLookupByLibrary.simpleMessage("Remove keys"),
    "removeName": m130,
    "removeRemoteAddress": MessageLookupByLibrary.simpleMessage(
      "Remove remote address",
    ),
    "removeRule": MessageLookupByLibrary.simpleMessage("Remove this rule"),
    "removedFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Removed from the playlist",
    ),
    "repeat": MessageLookupByLibrary.simpleMessage("Repeat"),
    "resetFilters": MessageLookupByLibrary.simpleMessage("Reset filters"),
    "restoreWindow": MessageLookupByLibrary.simpleMessage("Restore"),
    "resultsFor": m131,
    "resumeAll": MessageLookupByLibrary.simpleMessage("Resume"),
    "resumeAt": m132,
    "resumeItem": m133,
    "resumeSong": m134,
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "rondoForDesktop": MessageLookupByLibrary.simpleMessage(
      "Rondo for desktop",
    ),
    "rootFolder": MessageLookupByLibrary.simpleMessage("Root folder"),
    "rows": MessageLookupByLibrary.simpleMessage("Rows"),
    "ruleField": MessageLookupByLibrary.simpleMessage("What to look at"),
    "ruleTest": MessageLookupByLibrary.simpleMessage("How to compare"),
    "rulesIncomplete": MessageLookupByLibrary.simpleMessage(
      "Some rules are incomplete.",
    ),
    "rulesUseThisPlaylist": MessageLookupByLibrary.simpleMessage(
      "A playlist in these rules already uses this one.",
    ),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveAsPlaylist": MessageLookupByLibrary.simpleMessage("Save as playlist"),
    "saveCopy": MessageLookupByLibrary.simpleMessage("Save a copy"),
    "saveOnComputer": MessageLookupByLibrary.simpleMessage(
      "Save on this computer",
    ),
    "saved": MessageLookupByLibrary.simpleMessage("Saved"),
    "savedByPlaylists": MessageLookupByLibrary.simpleMessage("From playlists"),
    "savedByYou": MessageLookupByLibrary.simpleMessage("Saved by you"),
    "savedSongs": MessageLookupByLibrary.simpleMessage("Saved songs"),
    "savingItem": m135,
    "savingPaused": MessageLookupByLibrary.simpleMessage("Paused"),
    "savingProgress": m136,
    "savingSongs": m137,
    "scanAgain": MessageLookupByLibrary.simpleMessage("Scan again"),
    "scrobbling": MessageLookupByLibrary.simpleMessage("Scrobbling"),
    "searchAgain": MessageLookupByLibrary.simpleMessage("Search again"),
    "searchCheckConnection": MessageLookupByLibrary.simpleMessage(
      "Check the connection and try again.",
    ),
    "searchFailed": MessageLookupByLibrary.simpleMessage("Search failed"),
    "searchHiddenSongs": m138,
    "searchHistoryMessage": MessageLookupByLibrary.simpleMessage(
      "Playlists, albums, artists and songs.",
    ),
    "searchHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "Search everything",
    ),
    "searchInPlaylist": MessageLookupByLibrary.simpleMessage(
      "Search in this playlist",
    ),
    "searchKeysHint": MessageLookupByLibrary.simpleMessage(
      "Enter shows everything that matches. The arrow keys pick a row.",
    ),
    "searchMixName": m139,
    "searchMixSubtitle": m140,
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
      "Songs, albums, artists",
    ),
    "searchResultsCount": m141,
    "searchSettings": MessageLookupByLibrary.simpleMessage("Search settings"),
    "searchTryAnother": MessageLookupByLibrary.simpleMessage(
      "Try another spelling, or a shorter word.",
    ),
    "searchTurnFilterOff": MessageLookupByLibrary.simpleMessage(
      "Turn a filter off to see more.",
    ),
    "searchWord": MessageLookupByLibrary.simpleMessage("Search"),
    "searchedBefore": MessageLookupByLibrary.simpleMessage("Searched before"),
    "searching": MessageLookupByLibrary.simpleMessage("Searching…"),
    "searchingShort": MessageLookupByLibrary.simpleMessage("searching"),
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
    "sendToLidarr": MessageLookupByLibrary.simpleMessage("Send to Lidarr"),
    "serverAddressRequired": MessageLookupByLibrary.simpleMessage(
      "Type your server’s address",
    ),
    "serverAway": MessageLookupByLibrary.simpleMessage("Your server is away"),
    "serverFound": m142,
    "serverSignedOut": MessageLookupByLibrary.simpleMessage("Signed out"),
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
    "servers": MessageLookupByLibrary.simpleMessage("Servers"),
    "settingsAbout": MessageLookupByLibrary.simpleMessage("About"),
    "settingsConnection": MessageLookupByLibrary.simpleMessage("Connection"),
    "settingsConnections": MessageLookupByLibrary.simpleMessage("Connections"),
    "settingsDesktop": MessageLookupByLibrary.simpleMessage("Desktop"),
    "settingsHome": MessageLookupByLibrary.simpleMessage("Home"),
    "settingsIntegrations": MessageLookupByLibrary.simpleMessage(
      "Integrations",
    ),
    "settingsInterface": MessageLookupByLibrary.simpleMessage("Interface"),
    "settingsPlayer": MessageLookupByLibrary.simpleMessage("Player"),
    "settingsQuality": MessageLookupByLibrary.simpleMessage(
      "Quality and storage",
    ),
    "settingsServers": MessageLookupByLibrary.simpleMessage("Servers"),
    "settingsSound": MessageLookupByLibrary.simpleMessage("Sound"),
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
    "showAllCount": m143,
    "showAllSongs": m144,
    "showInSystemMediaControls": MessageLookupByLibrary.simpleMessage(
      "Show in system media controls",
    ),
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
    "showOnHomeLabel": m145,
    "showOnly": MessageLookupByLibrary.simpleMessage("Show only"),
    "showRondo": MessageLookupByLibrary.simpleMessage("Show Rondo"),
    "showSongs": MessageLookupByLibrary.simpleMessage("Show the songs"),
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
    "signInAt": m146,
    "signInButton": MessageLookupByLibrary.simpleMessage("Sign in"),
    "signInSubtitle": MessageLookupByLibrary.simpleMessage(
      "Navidrome, Subsonic or OpenSubsonic",
    ),
    "signInToRondo": MessageLookupByLibrary.simpleMessage("Sign in to Rondo"),
    "signedInAs": m147,
    "signedOut": MessageLookupByLibrary.simpleMessage("signed out"),
    "signingIn": MessageLookupByLibrary.simpleMessage("Signing in…"),
    "similarInLibrary": MessageLookupByLibrary.simpleMessage(
      "Similar, in your library",
    ),
    "singles": MessageLookupByLibrary.simpleMessage("Singles"),
    "size": MessageLookupByLibrary.simpleMessage("Size"),
    "skipSongsThere": MessageLookupByLibrary.simpleMessage(
      "Skip songs already there",
    ),
    "sleep": MessageLookupByLibrary.simpleMessage("Sleep"),
    "sleepAfterSongs": m148,
    "sleepClock": MessageLookupByLibrary.simpleMessage("Clock"),
    "sleepEndOfSong": MessageLookupByLibrary.simpleMessage("End of this song"),
    "sleepFromNow": m149,
    "sleepMinutes": m150,
    "sleepMinutesUnit": MessageLookupByLibrary.simpleMessage("minutes"),
    "sleepSongs": m151,
    "sleepSongsLeft": m152,
    "sleepSongsUnit": m153,
    "sleepStopAfter": MessageLookupByLibrary.simpleMessage("Or stop after"),
    "sleepStopAt": MessageLookupByLibrary.simpleMessage("Or stop at"),
    "sleepStopsAt": m154,
    "sleepStopsIn": m155,
    "sleepTime": MessageLookupByLibrary.simpleMessage("Time"),
    "sleepTimer": MessageLookupByLibrary.simpleMessage("Sleep timer"),
    "sleepTimerOn": m156,
    "sleepTracks": MessageLookupByLibrary.simpleMessage("Tracks"),
    "sleepWhenAlbumEnds": MessageLookupByLibrary.simpleMessage(
      "When the album ends",
    ),
    "sleepWhenSongEnds": MessageLookupByLibrary.simpleMessage(
      "When this song ends",
    ),
    "sleepWillStopAt": m157,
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
    "songCount": m158,
    "songInfo": MessageLookupByLibrary.simpleMessage("Info"),
    "songOfSongs": m159,
    "songOptions": MessageLookupByLibrary.simpleMessage("Song options"),
    "songs": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsAndTimeLeft": m160,
    "songsHasSome": m161,
    "songsIDontOwn": MessageLookupByLibrary.simpleMessage("Songs I don’t own"),
    "songsKept": m162,
    "songsMatchNow": m163,
    "songsSelected": m164,
    "songsThatMatch": MessageLookupByLibrary.simpleMessage("Songs that match"),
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
    "sortedBy": m165,
    "sourceCode": MessageLookupByLibrary.simpleMessage("Source code"),
    "stageView": MessageLookupByLibrary.simpleMessage("Full window player"),
    "starCount": m166,
    "start": MessageLookupByLibrary.simpleMessage("Start"),
    "startArtistMix": MessageLookupByLibrary.simpleMessage("Start artist mix"),
    "startFrom": MessageLookupByLibrary.simpleMessage("Start from"),
    "startGenreMix": MessageLookupByLibrary.simpleMessage("Start genre mix"),
    "startListening": MessageLookupByLibrary.simpleMessage("Start listening"),
    "startMinimised": MessageLookupByLibrary.simpleMessage("Start minimised"),
    "startMinimisedHint": MessageLookupByLibrary.simpleMessage(
      "Opens in the tray, without the window",
    ),
    "startOn": MessageLookupByLibrary.simpleMessage("Start on"),
    "startTimer": MessageLookupByLibrary.simpleMessage("Start timer"),
    "stats": MessageLookupByLibrary.simpleMessage("Stats"),
    "statsFooterConnected": MessageLookupByLibrary.simpleMessage(
      "ListenBrainz updates these stats about once a day. Scrobbling is on in Settings › Integrations.",
    ),
    "statsFooterReconnect": MessageLookupByLibrary.simpleMessage(
      "ListenBrainz updates these stats about once a day. Reconnect in Settings › Integrations to keep scrobbling.",
    ),
    "stay": MessageLookupByLibrary.simpleMessage("Stay"),
    "staySignedIn": MessageLookupByLibrary.simpleMessage(
      "Stay signed in on this computer",
    ),
    "staySignedInHint": MessageLookupByLibrary.simpleMessage(
      "Kept in the system’s own password store",
    ),
    "stopDownload": MessageLookupByLibrary.simpleMessage("Stop download"),
    "stopIn": MessageLookupByLibrary.simpleMessage("Stop in"),
    "stopPreview": MessageLookupByLibrary.simpleMessage("Stop preview"),
    "stopTimer": MessageLookupByLibrary.simpleMessage("Stop timer"),
    "storage": MessageLookupByLibrary.simpleMessage("Storage"),
    "streamQualityNote": MessageLookupByLibrary.simpleMessage(
      "Songs above the limit are converted by your server. Changes apply from the next song.",
    ),
    "streamingQuality": MessageLookupByLibrary.simpleMessage(
      "Streaming quality",
    ),
    "supportNote": MessageLookupByLibrary.simpleMessage(
      "Questions, problems or ideas? Report as many details as you can.",
    ),
    "surpriseMe": MessageLookupByLibrary.simpleMessage("Surprise me"),
    "switchServer": MessageLookupByLibrary.simpleMessage("Switch server"),
    "sync": MessageLookupByLibrary.simpleMessage("Sync"),
    "system": MessageLookupByLibrary.simpleMessage("System"),
    "systemDefaultOutput": MessageLookupByLibrary.simpleMessage(
      "System default",
    ),
    "systemMediaControlsHint": MessageLookupByLibrary.simpleMessage(
      "macOS Now Playing, Windows media overlay, Linux MPRIS. Media keys reach Rondo through them. Applies after a restart.",
    ),
    "tabBrowse": MessageLookupByLibrary.simpleMessage("Browse"),
    "tabDownloads": MessageLookupByLibrary.simpleMessage("Downloads"),
    "tabHome": MessageLookupByLibrary.simpleMessage("Home"),
    "tabSettings": MessageLookupByLibrary.simpleMessage("Settings"),
    "tellAboutVersions": MessageLookupByLibrary.simpleMessage(
      "Tell me about new versions",
    ),
    "tellAboutVersionsHint": MessageLookupByLibrary.simpleMessage(
      "Asks GitHub once a day",
    ),
    "tellUsOnGithub": MessageLookupByLibrary.simpleMessage("Tell us on GitHub"),
    "tellUsOnGithubHint": MessageLookupByLibrary.simpleMessage(
      "Report a bug or ask for something",
    ),
    "textSize": MessageLookupByLibrary.simpleMessage("Size"),
    "thisComputer": MessageLookupByLibrary.simpleMessage("This computer"),
    "thisMonth": MessageLookupByLibrary.simpleMessage("This month"),
    "thisWeek": MessageLookupByLibrary.simpleMessage("This week"),
    "thisYear": MessageLookupByLibrary.simpleMessage("This year"),
    "tiles": MessageLookupByLibrary.simpleMessage("Tiles"),
    "time": MessageLookupByLibrary.simpleMessage("Time"),
    "timeLabel": MessageLookupByLibrary.simpleMessage("Time"),
    "timeLeft": m167,
    "timesInTheLast": MessageLookupByLibrary.simpleMessage("times in the last"),
    "timesPlayed": m168,
    "tintAlbumPages": MessageLookupByLibrary.simpleMessage(
      "Tint album pages with cover art colours",
    ),
    "title": MessageLookupByLibrary.simpleMessage("Title"),
    "titleBar": MessageLookupByLibrary.simpleMessage("Title bar"),
    "titleBarHint": MessageLookupByLibrary.simpleMessage(
      "Linux only: use your desktop\'s own title bar",
    ),
    "todayAt": m169,
    "topAlbums": MessageLookupByLibrary.simpleMessage("Top albums"),
    "topArtists": MessageLookupByLibrary.simpleMessage("Top artists"),
    "topSongs": MessageLookupByLibrary.simpleMessage("Top songs"),
    "trackOfCount": m170,
    "trustCertificate": MessageLookupByLibrary.simpleMessage(
      "Trust this certificate",
    ),
    "tune": MessageLookupByLibrary.simpleMessage("Tune"),
    "tuneDrift": MessageLookupByLibrary.simpleMessage("Tune Drift"),
    "typeLabel": MessageLookupByLibrary.simpleMessage("Type"),
    "typeToPin": MessageLookupByLibrary.simpleMessage(
      "Type a name to search your library.",
    ),
    "unmute": MessageLookupByLibrary.simpleMessage("Unmute"),
    "unpin": MessageLookupByLibrary.simpleMessage("Unpin"),
    "unpinFromHome": MessageLookupByLibrary.simpleMessage("Unpin from home"),
    "upToDate": MessageLookupByLibrary.simpleMessage("Rondo is up to date"),
    "updateAvailable": m171,
    "updateTimer": MessageLookupByLibrary.simpleMessage("Update"),
    "updatedAgo": m172,
    "updates": MessageLookupByLibrary.simpleMessage("Updates"),
    "updatesByHand": MessageLookupByLibrary.simpleMessage(
      "Updates when you ask",
    ),
    "updatesDaily": MessageLookupByLibrary.simpleMessage("Updates daily"),
    "updatesEvery": m173,
    "updatesLive": MessageLookupByLibrary.simpleMessage("Updates as you play"),
    "updatesWeekly": MessageLookupByLibrary.simpleMessage("Updates weekly"),
    "useTheFourCovers": MessageLookupByLibrary.simpleMessage(
      "Use the four covers",
    ),
    "useThisCover": MessageLookupByLibrary.simpleMessage("Use this cover"),
    "useThisServer": MessageLookupByLibrary.simpleMessage("Use this"),
    "useYourOwnKeys": MessageLookupByLibrary.simpleMessage("Use your own keys"),
    "usedSize": m174,
    "usingYourFanartKey": MessageLookupByLibrary.simpleMessage(
      "Using your fanart.tv key",
    ),
    "valueFor": m175,
    "versionBuild": m176,
    "versionIsAvailable": m177,
    "versionLabel": m178,
    "volume": MessageLookupByLibrary.simpleMessage("Volume"),
    "volumeNormalization": MessageLookupByLibrary.simpleMessage(
      "Volume normalization",
    ),
    "volumeNormalizationHint": MessageLookupByLibrary.simpleMessage(
      "Uses the ReplayGain values your server reports. Per album keeps the differences inside an album. Not when casting.",
    ),
    "waitingToDownload": MessageLookupByLibrary.simpleMessage(
      "Waiting to download",
    ),
    "welcomeTagline": MessageLookupByLibrary.simpleMessage(
      "Your Navidrome, Subsonic or OpenSubsonic library, on your desktop.",
    ),
    "whatChanged": MessageLookupByLibrary.simpleMessage(
      "What changed in each version",
    ),
    "whatIKnow": MessageLookupByLibrary.simpleMessage("What I know"),
    "whenICloseTheWindow": MessageLookupByLibrary.simpleMessage(
      "When I close the window",
    ),
    "whenYouListen": MessageLookupByLibrary.simpleMessage("When you listen"),
    "whereArtistsAreFrom": MessageLookupByLibrary.simpleMessage(
      "Where your artists are from",
    ),
    "whereIsYourMusic": MessageLookupByLibrary.simpleMessage(
      "Where is your music?",
    ),
    "whereIsYourMusicHint": MessageLookupByLibrary.simpleMessage(
      "Rondo plays from your own server: Navidrome, Gonic, or anything that speaks Subsonic.",
    ),
    "whereItSits": MessageLookupByLibrary.simpleMessage("Where it sits"),
    "whereYouLeftOff": MessageLookupByLibrary.simpleMessage(
      "Where you left off",
    ),
    "whichMusic": MessageLookupByLibrary.simpleMessage("Which music?"),
    "whichMusicHint": MessageLookupByLibrary.simpleMessage(
      "Pick one. You can switch any time.",
    ),
    "whileCharging": MessageLookupByLibrary.simpleMessage("While charging"),
    "whyItsHere": MessageLookupByLibrary.simpleMessage("Why it’s here"),
    "window": MessageLookupByLibrary.simpleMessage("Window"),
    "yearLabel": MessageLookupByLibrary.simpleMessage("Year"),
    "yesterday": MessageLookupByLibrary.simpleMessage("yesterday"),
    "yesterdayAt": m179,
    "youAreOffline": MessageLookupByLibrary.simpleMessage("You\'re offline"),
    "youMayAlsoLike": MessageLookupByLibrary.simpleMessage("You may also like"),
    "youPlayTheseMost": MessageLookupByLibrary.simpleMessage(
      "You play these most",
    ),
    "youQueuedIt": MessageLookupByLibrary.simpleMessage("You queued it"),
    "yourServer": MessageLookupByLibrary.simpleMessage("Your server"),
  };
}
