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

  static String m7(albums, songs) => "${albums}, ${songs}";

  static String m8(good, total) =>
      "${good} of ${total} albums have everything they need.";

  static String m9(count) =>
      "${Intl.plural(count, one: '1 album in your library', other: '${count} albums in your library')}";

  static String m10(count) => "and ${count} more";

  static String m11(name) => "${name} and more";

  static String m12(count) =>
      "${Intl.plural(count, one: '${count} artist', other: '${count} artists')}";

  static String m13(count) => "At least ${count} songs match now";

  static String m14(when, count) => "Busiest: ${when}, ${count} listens";

  static String m15(count, queued) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')} kept, ${queued} in this queue";

  static String m16(fans, source) => "${fans} fans on ${source}";

  static String m17(host) =>
      "${host} uses a certificate Rondo can’t verify. Trust it only if you set up this server yourself.";

  static String m18(change, period) => "${change} vs ${period}";

  static String m19(count) =>
      "${Intl.plural(count, one: '1 change waiting', other: '${count} changes waiting')}";

  static String m20(count) => "Checked ${count} songs…";

  static String m21(value) => "in the last ${value}";

  static String m22(value) => "not in the last ${value}";

  static String m23(field, value) => "${field}: ${value}";

  static String m24(value) => "over ${value}";

  static String m25(value) => "under ${value}";

  static String m26(name) => "Connected as ${name}";

  static String m27(count) =>
      "${Intl.plural(count, one: '1 day ago', other: '${count} days ago')}";

  static String m28(count) =>
      "${Intl.plural(count, one: '1 hour ago', other: '${count} hours ago')}";

  static String m29(count) =>
      "${Intl.plural(count, one: '1 minute ago', other: '${count} minutes ago')}";

  static String m30(device) => "Continue from ${device}";

  static String m31(error) => "Could not move the downloads: ${error}";

  static String m32(name) => "Could not open “${name}”";

  static String m33(name) => "Could not start playing “${name}”";

  static String m34(error) => "Could not save the log: ${error}";

  static String m35(count, number) =>
      "${Intl.plural(count, one: '1 album', other: '${number} albums')}";

  static String m36(count, number) =>
      "${Intl.plural(count, one: '1 artist', other: '${number} artists')}";

  static String m37(count, number) =>
      "${Intl.plural(count, one: '1 genre', other: '${number} genres')}";

  static String m38(count) => "${count} on the way";

  static String m39(count, number) =>
      "${Intl.plural(count, one: '1 playlist', other: '${number} playlists')}";

  static String m40(count, number) =>
      "${Intl.plural(count, one: '1 song', other: '${number} songs')}";

  static String m41(date) => "Counted since ${date}.";

  static String m42(name) => "${name} has a cover now";

  static String m43(number) => "Colours ${number}";

  static String m44(name) => "Cover for ${name}";

  static String m45(done, total) => "Looking at covers, ${done} of ${total}";

  static String m46(day, time) => "${day}, ${time}";

  static String m47(time) =>
      "Listening through the day on a 24 hour ring, ${time} in all";

  static String m48(count) => "${count} days ago";

  static String m49(count) => "${count} days";

  static String m50(name) => "Did you mean “${name}”?";

  static String m51(number) => "Disc ${number}";

  static String m52(service) => "Discover music on ${service}";

  static String m53(count) =>
      "${Intl.plural(count, one: 'Download 1 new song', other: 'Download ${count} new songs')}";

  static String m54(count) => "Downloading, about ${count} h left";

  static String m55(count) => "Downloading, about ${count} min left";

  static String m56(done, total) => "Downloading ${done} of ${total}";

  static String m57(count) =>
      "${Intl.plural(count, one: 'Downloading 1 song', other: 'Downloading ${count} songs')}";

  static String m58(count) =>
      "${Intl.plural(count, one: '1 album', other: '${count} albums')}";

  static String m59(count) =>
      "${Intl.plural(count, one: '1 playlist', other: '${count} playlists')}";

  static String m60(path) => "Downloads moved to ${path}";

  static String m61(name) => "Drag to reorder ${name}";

  static String m62(name) => "Music that goes with ${name}";

  static String m63(name) => "Less ${name} today";

  static String m64(name) => "Less ${name} until tomorrow morning";

  static String m65(title) => "Drift stays close to “${title}”";

  static String m66(title) => "“${title}” won’t play in Drift";

  static String m67(query) => "Nothing called “${query}”";

  static String m68(name) => "You often play ${name}";

  static String m69(name, other) => "You play ${name} along with ${other}";

  static String m70(genre, name) => "${genre}, like ${name}";

  static String m71(month) => "You haven’t played it since ${month}";

  static String m72(count) => "You’ve played it ${count} times";

  static String m73(name) => "You rarely skip ${name}";

  static String m74(name) => "Same artist as ${name}";

  static String m75(name, other) => "${name} is like ${other}";

  static String m76(name) => "It sounds like ${name}";

  static String m77(name) => "You’ve played it close to ${name}";

  static String m78(time) => "enough for ${time}";

  static String m79(estimated, total) =>
      "${estimated} of ${total} listens had no track length; each counts as a typical song.";

  static String m80(format) => "${format}, from this computer";

  static String m81(format) => "${format}, from your server";

  static String m82(first, second) =>
      "${first} and ${second} next to each other";

  static String m83(count) =>
      "${Intl.plural(count, one: 'from 1 country', other: 'from ${count} countries')}";

  static String m84(name) => "Get ${name}";

  static String m85(name, place) => "Go on with ${name}. ${place}";

  static String m86(count, source) =>
      "You have all ${count} songs (${source}).";

  static String m87(have, count, source) =>
      "${have} of ${count} songs in your library (${source}).";

  static String m88(format) => "You hear ${format}.";

  static String m89(albums) => "Welcome home. ${albums} from your trip removed";

  static String m90(count) => "${count} h ago";

  static String m91(count) =>
      "${Intl.plural(count, one: 'hour away', other: 'hours away')}";

  static String m92(count) =>
      "${Intl.plural(count, one: '1 hour', other: '${count} hours')}";

  static String m93(hours, minutes) => "${hours} h ${minutes} min";

  static String m94(hours, minutes) => "${hours} h ${minutes} min";

  static String m95(hours) => "${hours} h";

  static String m96(hours, minutes) => "${hours} h ${minutes}";

  static String m97(gain) => "${gain} dB album";

  static String m98(format, bits) => "${format} · ${bits}-bit";

  static String m99(bits) => "${bits} bit";

  static String m100(gain) => "${gain} dB track";

  static String m101(title) => "“${title}” is not in your library";

  static String m102(songs) =>
      "Counts from ListenBrainz and this computer, ${songs} in all.";

  static String m103(songs) => "Counts from this computer, ${songs} in all.";

  static String m104(letter) => "Jump to ${letter}";

  static String m105(rate) => "${rate} kbps";

  static String m106(name) =>
      "Playlists that update every time change whenever you open them, so their download can\'t be kept up to date. Keep the songs of “${name}” that are on this computer now, or remove them.";

  static String m107(name) => "Libraries on ${name}";

  static String m108(name) => "Added “${name}” to Lidarr";

  static String m109(name) => "“${name}” is already in Lidarr";

  static String m110(title) => "Lidarr could not find “${title}”.";

  static String m111(title) => "Lidarr added “${title}”";

  static String m112(title, percent) => "Lidarr adds “${title}” at ${percent}%";

  static String m113(count) =>
      "Lidarr found ${count} versions. Pick the one you want.";

  static String m114(folder) => "Goes to ${folder} on your server";

  static String m115(title) => "Looking up “${title}” in Lidarr…";

  static String m116(name) => "Lidarr looks for ${name} again";

  static String m117(title) => "Lidarr monitors “${title}”";

  static String m118(quality) => "Quality: ${quality}";

  static String m119(folder) => "Root folder: ${folder}";

  static String m120(title) => "Lidarr has “${title}” but does not monitor it";

  static String m121(artist) => "Lidarr will watch ${artist} from now on";

  static String m122(count) =>
      "${Intl.plural(count, one: 'A liked song was replaced on the server. The new file has your like.', other: '${count} liked songs were replaced on the server. The new files have your likes.')}";

  static String m123(count) =>
      "${Intl.plural(count, one: '${count} listen', other: '${count} listens')}";

  static String m124(month) => "Listens per day, ${month}";

  static String m125(year) => "Listens per month, ${year}";

  static String m126(count) =>
      "${Intl.plural(count, one: 'Its downloaded song will be deleted from this computer.', other: 'Its ${count} downloaded songs will be deleted from this computer.')}";

  static String m127(name) => "Log out of ${name}?";

  static String m128(source) => "Searches ${source} for music you don’t own";

  static String m129(line) => "“${line}”";

  static String m130(line, time) => "“${line}” at ${time}";

  static String m131(alignment) => "Text alignment: ${alignment}";

  static String m132(count) => "${count} min ago";

  static String m133(minutes) => "${minutes} min";

  static String m134(count) =>
      "${Intl.plural(count, one: '${count} minute', other: '${count} minutes')}";

  static String m135(minutes) => "${minutes} min";

  static String m136(count) => "${count} min";

  static String m137(count) => "Missing ${count}";

  static String m138(count) =>
      "${Intl.plural(count, one: '1 more download waiting', other: '${count} more downloads waiting')}";

  static String m139(name) => "More from ${name}";

  static String m140(size, path) =>
      "${size} moves to ${path}. Playback of downloads waits until it\'s done.";

  static String m141(name) => "Move ${name}";

  static String m142(query) => "No playlist matches “${query}”";

  static String m143(query) => "Nothing in Settings about “${query}”.";

  static String m144(query) => "Nothing in your library matches “${query}”.";

  static String m145(query) => "Nothing on this computer matches “${query}”";

  static String m146(name) => "Nothing to play in “${name}”";

  static String m147(name) => "Nothing to resume in “${name}”";

  static String m148(url) =>
      "Tracks missing from your library stream on demand, from ${url}";

  static String m149(source) => "Open on ${source}";

  static String m150(name) => "Options for ${name}";

  static String m151(output) => "${output} · change output";

  static String m152(size, free) =>
      "${size} needed, only ${free} free on this disk";

  static String m153(time) => "Lasts ${time}";

  static String m154(size, free) => "${size}, ${free} free on this disk";

  static String m155(done, total) =>
      "Packing for your trip, ${done} of ${total}";

  static String m156(when) => "Peak: ${when}";

  static String m157(count) =>
      "${Intl.plural(count, one: 'day', other: '${count} days')}";

  static String m158(count) =>
      "${Intl.plural(count, one: 'month', other: '${count} months')}";

  static String m159(count) =>
      "${Intl.plural(count, one: 'week', other: '${count} weeks')}";

  static String m160(place, time) => "${place}, ${time} left";

  static String m161(count) =>
      "${Intl.plural(count, one: '1 play', other: '${count} plays')}";

  static String m162(name) => "Play ${name}";

  static String m163(count) =>
      "${Intl.plural(count, one: 'Play 1 song', other: 'Play ${count} songs')}";

  static String m164(count) =>
      "${Intl.plural(count, one: 'Played through once', other: 'Played through ${count} times')}";

  static String m165(device) => "Playing on ${device}";

  static String m166(count, song) =>
      "${Intl.plural(count, one: '1 play', other: '${count} plays')} of ${song}";

  static String m167(count) =>
      "${Intl.plural(count, one: '1 play', other: '${count} plays')}";

  static String m168(source) => "30-second previews from ${source}";

  static String m169(name) => "Next from ${name}";

  static String m170(low, high) => "${low} to ${high}";

  static String m171(count) => "Rate ${count} of 5";

  static String m172(count) => "Rating: ${count} of 5";

  static String m173(date) => "Released ${date}";

  static String m174(name) => "Remove download of ${name}";

  static String m175(name) => "Remove the download of \"${name}\"?";

  static String m176(name) => "Remove ${name} from the group";

  static String m177(name) => "Remove ${name}";

  static String m178(name) => "Remove ${name}";

  static String m179(name) => "Remove “${name}” from this computer?";

  static String m180(albums) =>
      "${albums} go from this computer. What was here before the trip stays.";

  static String m181(query) => "Results for “${query}”";

  static String m182(time) => "Resume at ${time}";

  static String m183(name) => "Resume ${name}";

  static String m184(name, time) => "Resume · ${name} ${time}";

  static String m185(list, last) => "${list} or ${last}";

  static String m186(name) => "Saving ${name}";

  static String m187(song, total) => "Song ${song} of ${total}";

  static String m188(count) => "Saving ${count} songs";

  static String m189(count, query) =>
      "${Intl.plural(count, one: '${count} more song matches “${query}” without filters.', other: '${count} more songs match “${query}” without filters.')}";

  static String m190(query) => "${query} Mix";

  static String m191(count) => "${count} songs from your search";

  static String m192(count) =>
      "${Intl.plural(count, one: '${count} result', other: '${count} results')}";

  static String m193(query) => "Search for “${query}” instead";

  static String m194(server) => "${server} server found";

  static String m195(count) => "Show all ${count}";

  static String m196(count) => "Show all ${count} songs";

  static String m197(name) => "Show ${name}";

  static String m198(server, address) =>
      "${server} at ${address}. Same name and password as on the server.";

  static String m199(name) => "signed in as ${name}";

  static String m200(count) => "After ${count} songs";

  static String m201(time) => "${time} from now";

  static String m202(count) => "${count} min";

  static String m203(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m204(count) =>
      "${Intl.plural(count, one: 'Stops after this song', other: 'Stops after ${count} songs')}";

  static String m205(count) =>
      "${Intl.plural(count, one: 'song', other: 'songs')}";

  static String m206(time) => "Stops at ${time}";

  static String m207(time) => "Stops in ${time}";

  static String m208(state) => "Sleep timer: ${state}";

  static String m209(time) => "Stops at ${time}";

  static String m210(count, total) => "${count} of ${total} songs";

  static String m211(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m212(name) => "“${name}” is not in your library";

  static String m213(index, count) => "Song ${index} of ${count}";

  static String m214(songs, time) => "${songs}, ${time} left";

  static String m215(songs, count) => "${songs}, has ${count} of these";

  static String m216(count) => "${count} kept";

  static String m217(songs, rate) => "${songs} at ${rate} kbps";

  static String m218(count) =>
      "${Intl.plural(count, one: '1 song matches now', other: '${count} songs match now')}";

  static String m219(count, numbers) =>
      "${Intl.plural(count, one: 'Number ${numbers} is missing', other: 'Numbers ${numbers} are missing')}";

  static String m220(count) =>
      "${Intl.plural(count, one: '1 selected', other: '${count} selected')}";

  static String m221(order) => "Sorted by ${order}";

  static String m222(time) =>
      "${time} of listening, longer where you played more";

  static String m223(count) =>
      "${Intl.plural(count, one: '1 star', other: '${count} stars')}";

  static String m224(time) => "${time} left";

  static String m225(count) =>
      "${Intl.plural(count, zero: 'Never', one: 'Once', other: '${count} times')}";

  static String m226(time) => "Today, ${time}";

  static String m227(index, count) => "Track ${index} of ${count}";

  static String m228(version) => "Rondo ${version} is available";

  static String m229(ago) => "updated ${ago}";

  static String m230(when) => "Updates: ${when}";

  static String m231(used, limit) => "${used} of ${limit}";

  static String m232(size) => "${size} used";

  static String m233(field) => "Value for ${field}";

  static String m234(count) =>
      "${Intl.plural(count, one: '1 star', other: '${count} stars')}";

  static String m235(version, build) => "Version ${version}, build ${build}";

  static String m236(version) => "Version ${version} is available";

  static String m237(version) => "Version ${version}";

  static String m238(time) => "Yesterday, ${time}";

  static String m239(year) => "Your ${year}";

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
    "albumsAndSongs": m7,
    "albumsHaveAll": m8,
    "albumsInLibrary": m9,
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
    "allInOrder": MessageLookupByLibrary.simpleMessage(
      "Everything is in order",
    ),
    "allLabel": MessageLookupByLibrary.simpleMessage("All"),
    "allTime": MessageLookupByLibrary.simpleMessage("All time"),
    "alreadyHasSong": MessageLookupByLibrary.simpleMessage(
      "Already has this song",
    ),
    "alsoInYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Also in your library",
    ),
    "always": MessageLookupByLibrary.simpleMessage("Always"),
    "alwaysFirst": MessageLookupByLibrary.simpleMessage("Always first"),
    "alwaysInTheEvening": MessageLookupByLibrary.simpleMessage(
      "Always in the evening",
    ),
    "and": MessageLookupByLibrary.simpleMessage("and"),
    "andMore": m10,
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
    "artistAndMore": m11,
    "artistOffline": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. This artist needs a connection.",
    ),
    "artists": MessageLookupByLibrary.simpleMessage("Artists"),
    "artistsCount": m12,
    "artistsYouDontTrack": MessageLookupByLibrary.simpleMessage(
      "Artists you don\'t track",
    ),
    "ascending": MessageLookupByLibrary.simpleMessage("Ascending"),
    "atHome": MessageLookupByLibrary.simpleMessage("At home"),
    "atLeastMatchNow": m13,
    "atMost": MessageLookupByLibrary.simpleMessage("At most"),
    "automaticOutput": MessageLookupByLibrary.simpleMessage("Automatic"),
    "awayFromHome": MessageLookupByLibrary.simpleMessage("Away from home"),
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "beta": MessageLookupByLibrary.simpleMessage("Beta"),
    "busiest": m14,
    "byWeekdayAndHour": MessageLookupByLibrary.simpleMessage(
      "By weekday and hour",
    ),
    "cache": MessageLookupByLibrary.simpleMessage("Cache"),
    "cacheAhead": MessageLookupByLibrary.simpleMessage("Cache ahead"),
    "cacheEmptied": MessageLookupByLibrary.simpleMessage("Cache emptied"),
    "cacheLimit": MessageLookupByLibrary.simpleMessage("Cache limit"),
    "cachedInQueue": m15,
    "cameBackMost": MessageLookupByLibrary.simpleMessage("Came back most"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cards": MessageLookupByLibrary.simpleMessage("Cards"),
    "catalogueCouldNotLoad": MessageLookupByLibrary.simpleMessage(
      "Could not load this artist.",
    ),
    "catalogueCouldNotLoadAlbum": MessageLookupByLibrary.simpleMessage(
      "Could not load this album.",
    ),
    "catalogueFans": m16,
    "catalogueNoPreview": MessageLookupByLibrary.simpleMessage(
      "Previews are off",
    ),
    "catalogueNotInLibrary": MessageLookupByLibrary.simpleMessage(
      "Not in your library",
    ),
    "certificateMessage": m17,
    "certificateTitle": MessageLookupByLibrary.simpleMessage(
      "This server’s certificate isn’t trusted",
    ),
    "change": MessageLookupByLibrary.simpleMessage("Change"),
    "changeFolder": MessageLookupByLibrary.simpleMessage("Change"),
    "changeOutput": MessageLookupByLibrary.simpleMessage("Change output"),
    "changeTheRules": MessageLookupByLibrary.simpleMessage("Change the rules"),
    "changeVs": m18,
    "changelog": MessageLookupByLibrary.simpleMessage("Changelog"),
    "changesWaiting": m19,
    "check": MessageLookupByLibrary.simpleMessage("Check"),
    "checkForUpdates": MessageLookupByLibrary.simpleMessage(
      "Check for updates automatically",
    ),
    "checkNow": MessageLookupByLibrary.simpleMessage("Check now"),
    "checkUp": MessageLookupByLibrary.simpleMessage("Library check-up"),
    "checkUpNoLibrary": MessageLookupByLibrary.simpleMessage(
      "Rondo hasn’t read your library yet",
    ),
    "checkUpNoLibraryText": MessageLookupByLibrary.simpleMessage(
      "It needs your server for that once.",
    ),
    "checkedSongs": m20,
    "checking": MessageLookupByLibrary.simpleMessage("Checking…"),
    "checkingLibrary": MessageLookupByLibrary.simpleMessage(
      "Checking your library…",
    ),
    "chipInLast": m21,
    "chipNo": MessageLookupByLibrary.simpleMessage("no"),
    "chipNone": MessageLookupByLibrary.simpleMessage("none"),
    "chipNotInLast": m22,
    "chipOf": m23,
    "chipOver": m24,
    "chipUnder": m25,
    "chipYes": MessageLookupByLibrary.simpleMessage("yes"),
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
    "comfortable": MessageLookupByLibrary.simpleMessage("Comfortable"),
    "comingUp": MessageLookupByLibrary.simpleMessage("Coming up"),
    "compact": MessageLookupByLibrary.simpleMessage("Compact"),
    "compactRowsHint": MessageLookupByLibrary.simpleMessage(
      "Compact fits a third more songs on screen",
    ),
    "compilations": MessageLookupByLibrary.simpleMessage("Compilations"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "connect": MessageLookupByLibrary.simpleMessage("Connect"),
    "connectListenBrainz": MessageLookupByLibrary.simpleMessage(
      "Connect ListenBrainz",
    ),
    "connectListenBrainzForStats": MessageLookupByLibrary.simpleMessage(
      "Connect ListenBrainz to see your stats",
    ),
    "connectListenBrainzForStatsMessage": MessageLookupByLibrary.simpleMessage(
      "Rondo sends what you play to ListenBrainz, which counts your top artists, albums and songs.",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("Connected"),
    "connectedAs": m26,
    "connectionsIntro": MessageLookupByLibrary.simpleMessage(
      "All optional. Rondo works fully without any of them.",
    ),
    "contactDays": m27,
    "contactHours": m28,
    "contactMinutes": m29,
    "contactNow": MessageLookupByLibrary.simpleMessage("Now"),
    "contactYesterday": MessageLookupByLibrary.simpleMessage("Yesterday"),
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
    "continueFrom": m30,
    "continueLabel": MessageLookupByLibrary.simpleMessage("Continue"),
    "couldNotAddToPlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not add to the playlist",
    ),
    "couldNotChangePlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not change the playlist",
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
    "couldNotMoveDownloads": m31,
    "couldNotOpen": m32,
    "couldNotOpenFolder": MessageLookupByLibrary.simpleMessage(
      "Could not open the folder",
    ),
    "couldNotPlay": m33,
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
    "couldNotSaveLog": m34,
    "couldNotSaveOnServer": MessageLookupByLibrary.simpleMessage(
      "Could not save this on the server",
    ),
    "couldNotSavePicture": MessageLookupByLibrary.simpleMessage(
      "Couldn’t save the picture",
    ),
    "couldNotSaveRules": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t save the playlist. Try again.",
    ),
    "couldNotStartDrift": MessageLookupByLibrary.simpleMessage(
      "Could not start playing",
    ),
    "countAlbums": m35,
    "countArtists": m36,
    "countGenres": m37,
    "countOnTheWay": m38,
    "countPlaylists": m39,
    "countSongs": m40,
    "countedSince": m41,
    "countsWhatYouPlay": MessageLookupByLibrary.simpleMessage(
      "Counts what you play",
    ),
    "coverBottom": MessageLookupByLibrary.simpleMessage("Bottom"),
    "coverCentre": MessageLookupByLibrary.simpleMessage("Centre"),
    "coverChosen": m42,
    "coverColourOption": m43,
    "coverColours": MessageLookupByLibrary.simpleMessage("Colours"),
    "coverFont": MessageLookupByLibrary.simpleMessage("Font"),
    "coverFontSize": MessageLookupByLibrary.simpleMessage("Font size"),
    "coverFor": m44,
    "coverFromArtwork": MessageLookupByLibrary.simpleMessage(
      "From the artwork",
    ),
    "coverHidden": MessageLookupByLibrary.simpleMessage("Hidden"),
    "coverIcon": MessageLookupByLibrary.simpleMessage("Icon"),
    "coverLetters": MessageLookupByLibrary.simpleMessage("Letters"),
    "coverMiddle": MessageLookupByLibrary.simpleMessage("Middle"),
    "coverNoIcon": MessageLookupByLibrary.simpleMessage("None"),
    "coverNotSaved": MessageLookupByLibrary.simpleMessage(
      "That cover couldn’t be fetched",
    ),
    "coverSearchFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn’t look now",
    ),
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
    "coversLooked": m45,
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "createGithubIssue": MessageLookupByLibrary.simpleMessage(
      "Create a GitHub issue",
    ),
    "createGithubIssueHint": MessageLookupByLibrary.simpleMessage(
      "Report a bug or request a feature",
    ),
    "dayAfter": MessageLookupByLibrary.simpleMessage("Day after"),
    "dayBarLabel": m46,
    "dayBefore": MessageLookupByLibrary.simpleMessage("Day before"),
    "dayRingLabel": m47,
    "daysAgo": m48,
    "daysCount": m49,
    "defaultBrowseTab": MessageLookupByLibrary.simpleMessage(
      "Default browse tab",
    ),
    "defaultStartPage": MessageLookupByLibrary.simpleMessage(
      "Default start page",
    ),
    "descending": MessageLookupByLibrary.simpleMessage("Descending"),
    "didYouMean": m50,
    "direction": MessageLookupByLibrary.simpleMessage("Direction"),
    "disableGeneratedPlaylists": MessageLookupByLibrary.simpleMessage(
      "Disable auto-generated playlists",
    ),
    "discNumber": m51,
    "disconnect": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "discover": MessageLookupByLibrary.simpleMessage("Discover"),
    "discoverMusicOn": m52,
    "dlnaSpeakerGroup": MessageLookupByLibrary.simpleMessage(
      "DLNA · speaker group",
    ),
    "done": MessageLookupByLibrary.simpleMessage("Done"),
    "download": MessageLookupByLibrary.simpleMessage("Download"),
    "downloadLocation": MessageLookupByLibrary.simpleMessage(
      "Download location",
    ),
    "downloadMissingToServer": MessageLookupByLibrary.simpleMessage(
      "Download missing songs to server",
    ),
    "downloadNewSongs": m53,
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
    "downloadingHoursLeft": m54,
    "downloadingMinutesLeft": m55,
    "downloadingNow": MessageLookupByLibrary.simpleMessage("Downloading"),
    "downloadingProgress": m56,
    "downloadingSongs": m57,
    "downloadsCountAlbums": m58,
    "downloadsCountPlaylists": m59,
    "downloadsMoved": m60,
    "downloadsPaused": MessageLookupByLibrary.simpleMessage("Paused"),
    "dragToReorder": m61,
    "dragToResize": MessageLookupByLibrary.simpleMessage("Drag to resize"),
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
    "driftIdleFrom": m62,
    "driftIdleHint": MessageLookupByLibrary.simpleMessage(
      "Press play and it starts.",
    ),
    "driftLess": m63,
    "driftLessDone": m64,
    "driftLoud": MessageLookupByLibrary.simpleMessage("Loud"),
    "driftMoreLike": MessageLookupByLibrary.simpleMessage("More like this"),
    "driftMoreLikeDone": m65,
    "driftNever": MessageLookupByLibrary.simpleMessage(
      "Never play this song in Drift",
    ),
    "driftNeverDone": m66,
    "driftNeverPlayed": MessageLookupByLibrary.simpleMessage("Never played"),
    "driftNotFound": m67,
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
    "driftWhyArtistPlayed": m68,
    "driftWhyArtistTogether": m69,
    "driftWhyCalm": MessageLookupByLibrary.simpleMessage(
      "One of your calmer songs",
    ),
    "driftWhyGenre": m70,
    "driftWhyLoud": MessageLookupByLibrary.simpleMessage(
      "One of your louder songs",
    ),
    "driftWhyLoved": MessageLookupByLibrary.simpleMessage(
      "It’s in your favourites",
    ),
    "driftWhyNeverPlayed": MessageLookupByLibrary.simpleMessage("New to you"),
    "driftWhyNotSince": m71,
    "driftWhyPlayed": m72,
    "driftWhyRarelySkipped": m73,
    "driftWhySameArtist": m74,
    "driftWhySimilarArtist": m75,
    "driftWhySound": m76,
    "driftWhySoundTaste": MessageLookupByLibrary.simpleMessage(
      "It sounds like much of what you like",
    ),
    "driftWhyStart": MessageLookupByLibrary.simpleMessage(
      "You started from this song",
    ),
    "driftWhyTogether": m77,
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
    "emptyPlaylistHint": MessageLookupByLibrary.simpleMessage(
      "Right-click a song or an album and choose Add to playlist.",
    ),
    "enablePins": MessageLookupByLibrary.simpleMessage("Enable pins"),
    "enablePinsHint": MessageLookupByLibrary.simpleMessage(
      "Pinned items show in the sidebar and on Home",
    ),
    "enoughFor": m78,
    "enterKey": MessageLookupByLibrary.simpleMessage("Enter"),
    "enterServerAddress": MessageLookupByLibrary.simpleMessage(
      "Enter a server address",
    ),
    "eps": MessageLookupByLibrary.simpleMessage("EPs"),
    "estimatedListens": m79,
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
    "fileMissing": MessageLookupByLibrary.simpleMessage("file missing"),
    "findASong": MessageLookupByLibrary.simpleMessage("Find a song"),
    "findAnArtist": MessageLookupByLibrary.simpleMessage("Find an artist"),
    "findCover": MessageLookupByLibrary.simpleMessage("Find a cover"),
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
    "firstThingPlayed": MessageLookupByLibrary.simpleMessage(
      "First thing you played",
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
    "forTrip": MessageLookupByLibrary.simpleMessage("Your trip"),
    "forget": MessageLookupByLibrary.simpleMessage("Forget"),
    "forgetFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn’t forget it. Try again.",
    ),
    "forgetPlays": MessageLookupByLibrary.simpleMessage(
      "Forget everything I’ve played here",
    ),
    "forgetPlaysHint": MessageLookupByLibrary.simpleMessage(
      "Counts on your server stay",
    ),
    "forgetPlaysMessage": MessageLookupByLibrary.simpleMessage(
      "Your journal, your year and the places where you left off are deleted from this computer. This can’t be undone.",
    ),
    "forgetPlaysQuestion": MessageLookupByLibrary.simpleMessage(
      "Forget everything you’ve played here?",
    ),
    "forkOfJellyBox": MessageLookupByLibrary.simpleMessage(
      "A fork of JellyBox Player",
    ),
    "format": MessageLookupByLibrary.simpleMessage("Format"),
    "formatFromComputer": m80,
    "formatFromServer": m81,
    "formatsNextToEachOther": m82,
    "foundOnYourNetwork": MessageLookupByLibrary.simpleMessage(
      "Found on your network",
    ),
    "frequentlyPlayed": MessageLookupByLibrary.simpleMessage(
      "Frequently played",
    ),
    "fromCountries": m83,
    "fromListenBrainz": MessageLookupByLibrary.simpleMessage(
      "From ListenBrainz",
    ),
    "fromOneArtist": MessageLookupByLibrary.simpleMessage(
      "Songs from one artist",
    ),
    "fromTheQueue": MessageLookupByLibrary.simpleMessage("From the queue"),
    "fullAlbumNotFound": MessageLookupByLibrary.simpleMessage(
      "Could not find this album on MusicBrainz or Deezer.",
    ),
    "fullWindowPlayer": MessageLookupByLibrary.simpleMessage(
      "Full window player",
    ),
    "genre": MessageLookupByLibrary.simpleMessage("Genre"),
    "genreNeedsConnection": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. This genre needs a connection.",
    ),
    "genres": MessageLookupByLibrary.simpleMessage("Genres"),
    "getItem": m84,
    "getNewAlbumsToo": MessageLookupByLibrary.simpleMessage(
      "Get their new albums too",
    ),
    "getThisAlbum": MessageLookupByLibrary.simpleMessage("Get this album"),
    "goBack": MessageLookupByLibrary.simpleMessage("Back"),
    "goForward": MessageLookupByLibrary.simpleMessage("Forward"),
    "goOffline": MessageLookupByLibrary.simpleMessage("Go offline"),
    "goOnWith": m85,
    "goOnline": MessageLookupByLibrary.simpleMessage("Go online"),
    "goToAlbum": MessageLookupByLibrary.simpleMessage("Go to album"),
    "goToYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Go to your library",
    ),
    "group": MessageLookupByLibrary.simpleMessage("Group"),
    "groupOfRules": MessageLookupByLibrary.simpleMessage("Group of rules"),
    "groupVolume": MessageLookupByLibrary.simpleMessage("Group volume"),
    "haveAllSongs": m86,
    "haveSomeSongs": m87,
    "hearConverted": m88,
    "hearConvertedHint": MessageLookupByLibrary.simpleMessage(
      "Your server converts the file before it sends it. Settings, Sound, chooses when.",
    ),
    "hearOriginal": MessageLookupByLibrary.simpleMessage(
      "You hear the original.",
    ),
    "hearOriginalHint": MessageLookupByLibrary.simpleMessage(
      "Rondo plays the file as it is.",
    ),
    "hearThem": MessageLookupByLibrary.simpleMessage("Hear them"),
    "heatmapLabel": MessageLookupByLibrary.simpleMessage(
      "Listening by hour and weekday",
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
    "homeAgain": m89,
    "homeOffline": MessageLookupByLibrary.simpleMessage(
      "You\'re offline. Your downloads still play.",
    ),
    "homeRefreshed": MessageLookupByLibrary.simpleMessage(
      "Home page refreshed",
    ),
    "hoursAgo": m90,
    "hoursAwayLabel": m91,
    "hoursAwaySlider": MessageLookupByLibrary.simpleMessage("Hours away"),
    "hoursCount": m92,
    "hoursLength": m93,
    "hoursMinutes": m94,
    "hoursOnly": m95,
    "hoursPadded": m96,
    "howItFeels": MessageLookupByLibrary.simpleMessage("How it feels"),
    "ifSomethingIsWrong": MessageLookupByLibrary.simpleMessage(
      "If something’s wrong",
    ),
    "imageCacheCleared": MessageLookupByLibrary.simpleMessage(
      "Image cache cleared",
    ),
    "inGoodShape": MessageLookupByLibrary.simpleMessage("In good shape"),
    "inTheLyrics": MessageLookupByLibrary.simpleMessage("In the lyrics"),
    "inTheQueue": MessageLookupByLibrary.simpleMessage("In the queue"),
    "inUse": MessageLookupByLibrary.simpleMessage("In use"),
    "inYourLibraryNote": MessageLookupByLibrary.simpleMessage(
      "in your library",
    ),
    "infinitePlayback": MessageLookupByLibrary.simpleMessage(
      "Infinite playback",
    ),
    "infinitePlaybackHint": MessageLookupByLibrary.simpleMessage(
      "Adds similar songs when the queue ends",
    ),
    "infoAdded": MessageLookupByLibrary.simpleMessage("Added"),
    "infoAlbumGain": m97,
    "infoBitDepth": m98,
    "infoBitrate": MessageLookupByLibrary.simpleMessage("Bitrate"),
    "infoBits": m99,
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
    "infoTrackGain": m100,
    "isNotInYourLibrary": m101,
    "itsAddress": MessageLookupByLibrary.simpleMessage("Its address"),
    "journal": MessageLookupByLibrary.simpleMessage("Journal"),
    "journalCounts": m102,
    "journalCountsHere": m103,
    "journalNote": MessageLookupByLibrary.simpleMessage(
      "Each colour comes from the album you played. The journal stays on this computer. What you play on your phone comes in through ListenBrainz.",
    ),
    "jumpBackIn": MessageLookupByLibrary.simpleMessage("Jump back in"),
    "jumpTo": m104,
    "jumpToLetter": MessageLookupByLibrary.simpleMessage("Jump to letter"),
    "justNow": MessageLookupByLibrary.simpleMessage("just now"),
    "kbps": m105,
    "keepAsPlaylist": MessageLookupByLibrary.simpleMessage("Keep as playlist"),
    "keepDownload": MessageLookupByLibrary.simpleMessage("Keep download"),
    "keepIt": MessageLookupByLibrary.simpleMessage("Keep it"),
    "keepItIn": MessageLookupByLibrary.simpleMessage("Keep it in"),
    "keepJournal": MessageLookupByLibrary.simpleMessage("Keep a journal"),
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
    "keepTheDownloadHint": m106,
    "keepTrip": MessageLookupByLibrary.simpleMessage("Keep it all"),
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
    "lastSevenDays": MessageLookupByLibrary.simpleMessage(
      "The last seven days",
    ),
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
    "librariesOn": m107,
    "library": MessageLookupByLibrary.simpleMessage("Library"),
    "licences": MessageLookupByLibrary.simpleMessage("Licences"),
    "lidarrAdded": m108,
    "lidarrAllAlbums": MessageLookupByLibrary.simpleMessage(
      "All albums will be monitored",
    ),
    "lidarrAlreadyAdded": m109,
    "lidarrChooseRootFolder": MessageLookupByLibrary.simpleMessage(
      "Choose a root folder for Lidarr in Settings first.",
    ),
    "lidarrConnectFirst": MessageLookupByLibrary.simpleMessage(
      "Connect your Lidarr server in Settings › Integrations.",
    ),
    "lidarrCouldNotFind": m110,
    "lidarrCouldNotReadFolders": MessageLookupByLibrary.simpleMessage(
      "Could not read the Lidarr root folders.",
    ),
    "lidarrDownloaded": m111,
    "lidarrDownloading": m112,
    "lidarrFoundOne": MessageLookupByLibrary.simpleMessage("Lidarr found it."),
    "lidarrFoundVersions": m113,
    "lidarrGoesTo": m114,
    "lidarrHint": MessageLookupByLibrary.simpleMessage(
      "Gets albums for your server",
    ),
    "lidarrLookingUp": m115,
    "lidarrLooksAgain": m116,
    "lidarrMonitor": MessageLookupByLibrary.simpleMessage("Monitor"),
    "lidarrMonitorArtist": MessageLookupByLibrary.simpleMessage(
      "Monitor artist",
    ),
    "lidarrMonitorArtistHint": MessageLookupByLibrary.simpleMessage(
      "Lidarr will also monitor the artist for new releases",
    ),
    "lidarrMonitors": m117,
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
    "lidarrQuality": m118,
    "lidarrReadingSettings": MessageLookupByLibrary.simpleMessage(
      "Reading Lidarr settings…",
    ),
    "lidarrRootFolder": m119,
    "lidarrSearchOnAdd": MessageLookupByLibrary.simpleMessage(
      "Let Lidarr search for new additions",
    ),
    "lidarrUnmonitored": m120,
    "lidarrUnreachable": MessageLookupByLibrary.simpleMessage(
      "Lidarr doesn’t answer",
    ),
    "lidarrWatches": m121,
    "lidarrWillAdd": MessageLookupByLibrary.simpleMessage("Lidarr will add:"),
    "likedSongs": MessageLookupByLibrary.simpleMessage("Liked songs"),
    "likesMoved": m122,
    "listNotSaved": MessageLookupByLibrary.simpleMessage(
      "The list couldn’t be saved",
    ),
    "listSaved": MessageLookupByLibrary.simpleMessage("The list is saved"),
    "listenBrainzUnreachable": MessageLookupByLibrary.simpleMessage(
      "ListenBrainz could not be reached. Try again later.",
    ),
    "listened": MessageLookupByLibrary.simpleMessage("listened"),
    "listeningActivity": MessageLookupByLibrary.simpleMessage(
      "Listening activity",
    ),
    "listeningStats": MessageLookupByLibrary.simpleMessage("Listening stats"),
    "listeningStatsHint": MessageLookupByLibrary.simpleMessage(
      "Top artists, albums and songs from ListenBrainz",
    ),
    "listens": MessageLookupByLibrary.simpleMessage("Listens"),
    "listensCount": m123,
    "listensPerDayIn": m124,
    "listensPerDayThisWeek": MessageLookupByLibrary.simpleMessage(
      "Listens per day, this week",
    ),
    "listensPerMonthIn": m125,
    "listensPerYear": MessageLookupByLibrary.simpleMessage("Listens per year"),
    "liveReleases": MessageLookupByLibrary.simpleMessage("Live"),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "logOut": MessageLookupByLibrary.simpleMessage("Log out"),
    "logOutAllMessage": MessageLookupByLibrary.simpleMessage(
      "You will be signed out of every server.",
    ),
    "logOutDeletesDownloads": m126,
    "logOutMessage": MessageLookupByLibrary.simpleMessage(
      "You will be signed out of this server.",
    ),
    "logOutOf": m127,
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
    "lookBeyondLibraryHint": m128,
    "lookingForCopy": MessageLookupByLibrary.simpleMessage(
      "Looking for a copy",
    ),
    "lookingForLyrics": MessageLookupByLibrary.simpleMessage(
      "Looking for lyrics",
    ),
    "lookingForServer": MessageLookupByLibrary.simpleMessage("Looking…"),
    "lookingUpFullAlbum": MessageLookupByLibrary.simpleMessage(
      "Looking up the full album…",
    ),
    "lossless": MessageLookupByLibrary.simpleMessage("Lossless"),
    "lowQuality": MessageLookupByLibrary.simpleMessage("Low quality"),
    "lowQualityText": MessageLookupByLibrary.simpleMessage("Under 192 kbps"),
    "lowestFirst": MessageLookupByLibrary.simpleMessage("Lowest first"),
    "lyricLine": m129,
    "lyricLineAt": m130,
    "lyrics": MessageLookupByLibrary.simpleMessage("Lyrics"),
    "lyricsAlignment": MessageLookupByLibrary.simpleMessage(
      "Lyrics text alignment",
    ),
    "lyricsAlignmentButton": m131,
    "lyricsFollow": MessageLookupByLibrary.simpleMessage("Follows the song"),
    "lyricsFollowDownload": MessageLookupByLibrary.simpleMessage(
      "Follows the song, saved with the download",
    ),
    "lyricsFollowLrclib": MessageLookupByLibrary.simpleMessage(
      "Follows the song, from LRCLIB",
    ),
    "lyricsFollowServer": MessageLookupByLibrary.simpleMessage(
      "Follows the song, from your server",
    ),
    "lyricsFromDownload": MessageLookupByLibrary.simpleMessage(
      "Saved with the download",
    ),
    "lyricsFromLrclib": MessageLookupByLibrary.simpleMessage("From LRCLIB"),
    "lyricsFromServer": MessageLookupByLibrary.simpleMessage(
      "From your server",
    ),
    "lyricsSearchHint": MessageLookupByLibrary.simpleMessage(
      "Searches the lyrics of the songs saved on this computer.",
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
    "minutesAgo": m132,
    "minutesLength": m133,
    "minutesLong": m134,
    "minutesOnly": m135,
    "minutesShort": m136,
    "minutesUnit": MessageLookupByLibrary.simpleMessage("min"),
    "minutesWord": MessageLookupByLibrary.simpleMessage("Minutes"),
    "missingCount": m137,
    "mix": MessageLookupByLibrary.simpleMessage("Mix"),
    "monitorAllAlbums": MessageLookupByLibrary.simpleMessage("All albums"),
    "monitorFutureAlbums": MessageLookupByLibrary.simpleMessage(
      "Future albums",
    ),
    "monitorNothing": MessageLookupByLibrary.simpleMessage("Nothing"),
    "monthAfter": MessageLookupByLibrary.simpleMessage("Month after"),
    "monthBefore": MessageLookupByLibrary.simpleMessage("Month before"),
    "monthColours": MessageLookupByLibrary.simpleMessage(
      "Each month takes its colour from the album you played most.",
    ),
    "more": MessageLookupByLibrary.simpleMessage("More"),
    "moreDownloadsWaiting": m138,
    "moreForAlbum": MessageLookupByLibrary.simpleMessage("More for this album"),
    "moreForArtist": MessageLookupByLibrary.simpleMessage(
      "More for this artist",
    ),
    "moreForPlaylist": MessageLookupByLibrary.simpleMessage(
      "More for this playlist",
    ),
    "moreFrom": m139,
    "moreLabel": MessageLookupByLibrary.simpleMessage("More"),
    "moreOptions": MessageLookupByLibrary.simpleMessage("More options"),
    "move": MessageLookupByLibrary.simpleMessage("Move"),
    "moveDown": MessageLookupByLibrary.simpleMessage("Move down"),
    "moveDownloadsMessage": m140,
    "moveDownloadsTitle": MessageLookupByLibrary.simpleMessage(
      "Move your downloads?",
    ),
    "moveRow": m141,
    "moveUp": MessageLookupByLibrary.simpleMessage("Move up"),
    "movingDownloads": MessageLookupByLibrary.simpleMessage(
      "Moving downloads…",
    ),
    "mute": MessageLookupByLibrary.simpleMessage("Mute"),
    "myOrder": MessageLookupByLibrary.simpleMessage("My order"),
    "nameLabel": MessageLookupByLibrary.simpleMessage("Name"),
    "nameRequired": MessageLookupByLibrary.simpleMessage("Type your name"),
    "navigation": MessageLookupByLibrary.simpleMessage("Navigation"),
    "needed": MessageLookupByLibrary.simpleMessage("Needed"),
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
    "noCoverFound": MessageLookupByLibrary.simpleMessage(
      "MusicBrainz has none for it",
    ),
    "noDlnaDevices": MessageLookupByLibrary.simpleMessage(
      "No DLNA devices found on this network.",
    ),
    "noDownloadsMessage": MessageLookupByLibrary.simpleMessage(
      "Download albums, playlists or songs from their menu to play them offline.",
    ),
    "noDownloadsYet": MessageLookupByLibrary.simpleMessage("No downloads yet"),
    "noFavouritesHere": MessageLookupByLibrary.simpleMessage(
      "None of your favourites are on this computer",
    ),
    "noFavouritesMessage": MessageLookupByLibrary.simpleMessage(
      "Use the heart on an album, artist or song to keep it here.",
    ),
    "noFavouritesYet": MessageLookupByLibrary.simpleMessage(
      "No favourites yet",
    ),
    "noGenre": MessageLookupByLibrary.simpleMessage("No genre"),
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
    "noLyricsFound": MessageLookupByLibrary.simpleMessage(
      "No saved lyrics have these words",
    ),
    "noPlaylistMatches": m142,
    "noPlaylistsYet": MessageLookupByLibrary.simpleMessage("No playlists yet"),
    "noServer": MessageLookupByLibrary.simpleMessage("No server"),
    "noSettingsFound": m143,
    "noSongsFit": MessageLookupByLibrary.simpleMessage("No songs fit"),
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
    "noYear": MessageLookupByLibrary.simpleMessage("No year"),
    "noYearNoGenre": MessageLookupByLibrary.simpleMessage("No year, no genre"),
    "noYearOrGenre": MessageLookupByLibrary.simpleMessage("No year or genre"),
    "noYearOrGenreText": MessageLookupByLibrary.simpleMessage(
      "They get lost in sorting",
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
    "nothingKeptYet": MessageLookupByLibrary.simpleMessage("Nothing kept yet"),
    "nothingLeftHere": MessageLookupByLibrary.simpleMessage(
      "Nothing left here",
    ),
    "nothingOnTheWay": MessageLookupByLibrary.simpleMessage(
      "Nothing on the way",
    ),
    "nothingOnTheWayMessage": MessageLookupByLibrary.simpleMessage(
      "Albums you get through Lidarr show here until they are on your server.",
    ),
    "nothingOwnedMatches": m144,
    "nothingPlayedThen": MessageLookupByLibrary.simpleMessage("Nothing played"),
    "nothingPlayedThenText": MessageLookupByLibrary.simpleMessage(
      "Songs you listen to on this computer show up here.",
    ),
    "nothingPlaying": MessageLookupByLibrary.simpleMessage("Nothing playing"),
    "nothingPlayingInfo": MessageLookupByLibrary.simpleMessage(
      "Play a song to see its details here.",
    ),
    "nothingSavedMatches": m145,
    "nothingToDownload": MessageLookupByLibrary.simpleMessage(
      "Nothing to download",
    ),
    "nothingToPin": MessageLookupByLibrary.simpleMessage(
      "Nothing found to pin.",
    ),
    "nothingToPlay": m146,
    "nothingToResume": m147,
    "notifySongChanges": MessageLookupByLibrary.simpleMessage(
      "Notify when the song changes",
    ),
    "nowPanel": MessageLookupByLibrary.simpleMessage("Now panel"),
    "numberGaps": MessageLookupByLibrary.simpleMessage("Gaps in the numbering"),
    "numberGapsText": MessageLookupByLibrary.simpleMessage(
      "A song seems to be missing",
    ),
    "octoHint": MessageLookupByLibrary.simpleMessage(
      "Plays what you don’t own",
    ),
    "octoReadyFrom": m148,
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
    "offlineSearchHint": MessageLookupByLibrary.simpleMessage(
      "You’re offline, so only the music on this computer is searched.",
    ),
    "offlineSwitchHint": MessageLookupByLibrary.simpleMessage(
      "Play only what’s on this computer",
    ),
    "older": MessageLookupByLibrary.simpleMessage("Older"),
    "onNow": MessageLookupByLibrary.simpleMessage("On now"),
    "onTheWay": MessageLookupByLibrary.simpleMessage("On the way"),
    "onTheWayExplained": MessageLookupByLibrary.simpleMessage(
      "What Lidarr is fetching for your server",
    ),
    "onTheWayShort": MessageLookupByLibrary.simpleMessage("on the way"),
    "onThisComputer": MessageLookupByLibrary.simpleMessage("On this computer"),
    "onThisComputerOnly": MessageLookupByLibrary.simpleMessage(
      "On this computer only",
    ),
    "onYourNetwork": MessageLookupByLibrary.simpleMessage("On your network"),
    "oneSongLess": MessageLookupByLibrary.simpleMessage("One song less"),
    "oneSongMore": MessageLookupByLibrary.simpleMessage("One song more"),
    "onlyOnThisComputer": MessageLookupByLibrary.simpleMessage(
      "Only saved songs",
    ),
    "onlyOnThisComputerHint": MessageLookupByLibrary.simpleMessage(
      "What is on this computer",
    ),
    "onlyPointsOut": MessageLookupByLibrary.simpleMessage(
      "Rondo only points these out. You change the files on your server.",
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
    "openOn": m149,
    "openPin": MessageLookupByLibrary.simpleMessage("Open"),
    "openPlayer": MessageLookupByLibrary.simpleMessage("Open player"),
    "openRondo": MessageLookupByLibrary.simpleMessage("Open Rondo"),
    "openServer": MessageLookupByLibrary.simpleMessage("Open"),
    "optionsFor": m150,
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
    "outputAndChange": m151,
    "outsideYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Outside your library",
    ),
    "packDue": MessageLookupByLibrary.simpleMessage("Things that are due back"),
    "packForTrip": MessageLookupByLibrary.simpleMessage("Pack for a trip"),
    "packIt": MessageLookupByLibrary.simpleMessage("Pack it"),
    "packMiddle": MessageLookupByLibrary.simpleMessage(
      "Albums I’m in the middle of",
    ),
    "packNew": MessageLookupByLibrary.simpleMessage(
      "Something I’ve never played",
    ),
    "packNoRoom": m152,
    "packNothing": MessageLookupByLibrary.simpleMessage("Nothing to pack"),
    "packNothingChosen": MessageLookupByLibrary.simpleMessage(
      "No library to choose from yet.",
    ),
    "packNothingText": MessageLookupByLibrary.simpleMessage(
      "Everything that fits is already here. Switch on more above.",
    ),
    "packReading": MessageLookupByLibrary.simpleMessage("Choosing…"),
    "packRemove": MessageLookupByLibrary.simpleMessage(
      "Remove it all when I’m home",
    ),
    "packRemoveHint": MessageLookupByLibrary.simpleMessage(
      "Only what the trip brought, once this computer is back at your server",
    ),
    "packShort": m153,
    "packSize": m154,
    "packedForTrip": MessageLookupByLibrary.simpleMessage(
      "Packed for your trip",
    ),
    "packingForTrip": m155,
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "pause": MessageLookupByLibrary.simpleMessage("Pause"),
    "pauseAll": MessageLookupByLibrary.simpleMessage("Pause all"),
    "peak": m156,
    "perAlbum": MessageLookupByLibrary.simpleMessage("Per album"),
    "perSong": MessageLookupByLibrary.simpleMessage("Per song"),
    "periodDays": m157,
    "periodMonths": m158,
    "periodUnit": MessageLookupByLibrary.simpleMessage("Days, weeks or months"),
    "periodWeeks": m159,
    "pickCoverText": MessageLookupByLibrary.simpleMessage(
      "Pick the right one. It shows in Rondo on this computer; your files stay untouched.",
    ),
    "pickYourColors": MessageLookupByLibrary.simpleMessage("Pick your colors"),
    "pictureSaved": MessageLookupByLibrary.simpleMessage("Picture saved"),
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
    "placeAndLeft": m160,
    "play": MessageLookupByLibrary.simpleMessage("Play"),
    "playAll": MessageLookupByLibrary.simpleMessage("Play all"),
    "playCount": m161,
    "playDisc": MessageLookupByLibrary.simpleMessage("Play disc"),
    "playItem": m162,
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
    "playSongsCount": m163,
    "playTheLot": MessageLookupByLibrary.simpleMessage("Play the lot"),
    "playThrough": MessageLookupByLibrary.simpleMessage("Play through"),
    "playThroughHint": MessageLookupByLibrary.simpleMessage(
      "Rondo remembers it for this computer",
    ),
    "playback": MessageLookupByLibrary.simpleMessage("Playback"),
    "playbackPosition": MessageLookupByLibrary.simpleMessage("Position"),
    "playedThroughTimes": m164,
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
    "playingOn": m165,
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
    "playsForgotten": MessageLookupByLibrary.simpleMessage("Forgotten"),
    "playsOfSong": m166,
    "playsShort": m167,
    "playsThroughOcto": MessageLookupByLibrary.simpleMessage(
      "Songs play in full through Octo",
    ),
    "popular": MessageLookupByLibrary.simpleMessage("Popular"),
    "previewsFrom": m168,
    "previousTrack": MessageLookupByLibrary.simpleMessage("Previous track"),
    "privacy": MessageLookupByLibrary.simpleMessage("Privacy"),
    "privacyIntro": MessageLookupByLibrary.simpleMessage(
      "Every address Rondo talks to from this computer. Nothing is counted or sent to the makers of Rondo.",
    ),
    "privacyNearby": MessageLookupByLibrary.simpleMessage(
      "Speakers and TVs on your network are only spoken to when you play on them.",
    ),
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
    "queueCacheOff": MessageLookupByLibrary.simpleMessage(
      "Getting the next songs ready is off. Turn it on in Quality and storage.",
    ),
    "queueEmpty": MessageLookupByLibrary.simpleMessage("The queue is empty"),
    "queueEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Play an album, a playlist or a song to start one.",
    ),
    "queueNextFrom": m169,
    "queueNowPlaying": MessageLookupByLibrary.simpleMessage("Now playing"),
    "queuePlayed": MessageLookupByLibrary.simpleMessage("Played"),
    "queueUpNext": MessageLookupByLibrary.simpleMessage("Next up"),
    "quickConnect": MessageLookupByLibrary.simpleMessage("Quick Connect"),
    "quitApp": MessageLookupByLibrary.simpleMessage("Quit"),
    "quitRondo": MessageLookupByLibrary.simpleMessage("Quit Rondo"),
    "rangeOf": m170,
    "rateStars": m171,
    "ratingLabel": m172,
    "readLess": MessageLookupByLibrary.simpleMessage("Read less"),
    "readMore": MessageLookupByLibrary.simpleMessage("Read more"),
    "readThisAs": MessageLookupByLibrary.simpleMessage("Rondo read this as"),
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
    "releaseEp": MessageLookupByLibrary.simpleMessage("EP"),
    "releaseLive": MessageLookupByLibrary.simpleMessage("Live album"),
    "releaseSingle": MessageLookupByLibrary.simpleMessage("Single"),
    "released": MessageLookupByLibrary.simpleMessage("Released"),
    "releasedOn": m173,
    "rememberServer": MessageLookupByLibrary.simpleMessage(
      "Remember this server on this computer",
    ),
    "remoteAddress": MessageLookupByLibrary.simpleMessage("Remote"),
    "remoteAddressHint": MessageLookupByLibrary.simpleMessage(
      "A second address for the same server, used when the home address does not answer",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Remove"),
    "removeDownload": MessageLookupByLibrary.simpleMessage("Remove download"),
    "removeDownloadLabel": m174,
    "removeDownloadMessage": MessageLookupByLibrary.simpleMessage(
      "Its songs will be deleted from this computer. You can download it again.",
    ),
    "removeDownloadOf": m175,
    "removeFavourite": MessageLookupByLibrary.simpleMessage(
      "Remove from favourites",
    ),
    "removeFromComputer": MessageLookupByLibrary.simpleMessage(
      "Remove from this computer",
    ),
    "removeFromFavourites": MessageLookupByLibrary.simpleMessage(
      "Remove from favourites",
    ),
    "removeFromGroup": m176,
    "removeFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Remove from playlist",
    ),
    "removeFromQueue": MessageLookupByLibrary.simpleMessage(
      "Remove from queue",
    ),
    "removeGroup": MessageLookupByLibrary.simpleMessage("Remove this group"),
    "removeItem": m177,
    "removeKeys": MessageLookupByLibrary.simpleMessage("Remove keys"),
    "removeName": m178,
    "removeRemoteAddress": MessageLookupByLibrary.simpleMessage(
      "Remove remote address",
    ),
    "removeRule": MessageLookupByLibrary.simpleMessage("Remove this rule"),
    "removeSavedOf": m179,
    "removeTrip": MessageLookupByLibrary.simpleMessage("Remove it all"),
    "removeTripMessage": m180,
    "removeTripTitle": MessageLookupByLibrary.simpleMessage(
      "Remove what you packed?",
    ),
    "removedFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Removed from the playlist",
    ),
    "repeat": MessageLookupByLibrary.simpleMessage("Repeat"),
    "resetFilters": MessageLookupByLibrary.simpleMessage("Reset filters"),
    "restoreWindow": MessageLookupByLibrary.simpleMessage("Restore"),
    "resultsFor": m181,
    "resumeAll": MessageLookupByLibrary.simpleMessage("Resume"),
    "resumeAt": m182,
    "resumeItem": m183,
    "resumeSong": m184,
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "rondoForDesktop": MessageLookupByLibrary.simpleMessage(
      "Rondo for desktop",
    ),
    "rootFolder": MessageLookupByLibrary.simpleMessage("Root folder"),
    "rowHeight": MessageLookupByLibrary.simpleMessage("Rows"),
    "rows": MessageLookupByLibrary.simpleMessage("Rows"),
    "ruleField": MessageLookupByLibrary.simpleMessage("What to look at"),
    "ruleListOr": m185,
    "ruleTest": MessageLookupByLibrary.simpleMessage("How to compare"),
    "rulesIncomplete": MessageLookupByLibrary.simpleMessage(
      "Some rules are incomplete.",
    ),
    "rulesUseThisPlaylist": MessageLookupByLibrary.simpleMessage(
      "A playlist in these rules already uses this one.",
    ),
    "sameAlbumTwice": MessageLookupByLibrary.simpleMessage("Same album twice"),
    "sameAlbumTwiceText": MessageLookupByLibrary.simpleMessage(
      "Two copies next to each other",
    ),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveAsPlaylist": MessageLookupByLibrary.simpleMessage("Save as playlist"),
    "saveCopy": MessageLookupByLibrary.simpleMessage("Save a copy"),
    "saveListAsText": MessageLookupByLibrary.simpleMessage(
      "Save the list as a text file",
    ),
    "saveOnComputer": MessageLookupByLibrary.simpleMessage(
      "Save on this computer",
    ),
    "saved": MessageLookupByLibrary.simpleMessage("Saved"),
    "savedByPlaylists": MessageLookupByLibrary.simpleMessage("From playlists"),
    "savedByYou": MessageLookupByLibrary.simpleMessage("Saved by you"),
    "savedSongs": MessageLookupByLibrary.simpleMessage("Saved songs"),
    "savingItem": m186,
    "savingPaused": MessageLookupByLibrary.simpleMessage("Paused"),
    "savingProgress": m187,
    "savingSongs": m188,
    "scanAgain": MessageLookupByLibrary.simpleMessage("Scan again"),
    "scrobbling": MessageLookupByLibrary.simpleMessage("Scrobbling"),
    "searchAgain": MessageLookupByLibrary.simpleMessage("Search again"),
    "searchCheckConnection": MessageLookupByLibrary.simpleMessage(
      "Check the connection and try again.",
    ),
    "searchFailed": MessageLookupByLibrary.simpleMessage("Search failed"),
    "searchHiddenSongs": m189,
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
    "searchMixName": m190,
    "searchMixSubtitle": m191,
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
      "Songs, albums, artists, words in lyrics",
    ),
    "searchResults": MessageLookupByLibrary.simpleMessage("Search"),
    "searchResultsCount": m192,
    "searchSettings": MessageLookupByLibrary.simpleMessage("Search settings"),
    "searchTryAnother": MessageLookupByLibrary.simpleMessage(
      "Try another spelling, or a shorter word.",
    ),
    "searchTurnFilterOff": MessageLookupByLibrary.simpleMessage(
      "Turn a filter off to see more.",
    ),
    "searchWord": MessageLookupByLibrary.simpleMessage("Search"),
    "searchWordsInstead": m193,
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
    "serverFound": m194,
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
    "shareAsPicture": MessageLookupByLibrary.simpleMessage(
      "Share as a picture",
    ),
    "shortcutBack": MessageLookupByLibrary.simpleMessage("Back"),
    "shortcutForward": MessageLookupByLibrary.simpleMessage("Forward"),
    "shortcutJumpToSection": MessageLookupByLibrary.simpleMessage(
      "Jump to a section",
    ),
    "shortcutLarger": MessageLookupByLibrary.simpleMessage("Everything larger"),
    "shortcutNext": MessageLookupByLibrary.simpleMessage("Next song"),
    "shortcutPlayPause": MessageLookupByLibrary.simpleMessage("Play or pause"),
    "shortcutPrevious": MessageLookupByLibrary.simpleMessage("Previous song"),
    "shortcutSearch": MessageLookupByLibrary.simpleMessage("Search"),
    "shortcutSmaller": MessageLookupByLibrary.simpleMessage(
      "Everything smaller",
    ),
    "shortcutUsualSize": MessageLookupByLibrary.simpleMessage("Usual size"),
    "shortcutVolumeDown": MessageLookupByLibrary.simpleMessage("Volume down"),
    "shortcutVolumeUp": MessageLookupByLibrary.simpleMessage("Volume up"),
    "shortcutsNote": MessageLookupByLibrary.simpleMessage(
      "Media keys work when Rondo is in the background.",
    ),
    "shortcutsNoteMac": MessageLookupByLibrary.simpleMessage(
      "Media keys work when Rondo is in the background.",
    ),
    "showAll": MessageLookupByLibrary.simpleMessage("Show all"),
    "showAllCount": m195,
    "showAllSongs": m196,
    "showFullAlbum": MessageLookupByLibrary.simpleMessage("Show full album"),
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
    "showOnHomeLabel": m197,
    "showOnly": MessageLookupByLibrary.simpleMessage("Show only"),
    "showOnlyMySongs": MessageLookupByLibrary.simpleMessage(
      "Show only my songs",
    ),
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
    "signInAt": m198,
    "signInButton": MessageLookupByLibrary.simpleMessage("Sign in"),
    "signInSubtitle": MessageLookupByLibrary.simpleMessage(
      "Navidrome, Subsonic or OpenSubsonic",
    ),
    "signInToRondo": MessageLookupByLibrary.simpleMessage("Sign in to Rondo"),
    "signedInAs": m199,
    "signedOut": MessageLookupByLibrary.simpleMessage("signed out"),
    "signingIn": MessageLookupByLibrary.simpleMessage("Signing in…"),
    "similarInLibrary": MessageLookupByLibrary.simpleMessage(
      "Similar, in your library",
    ),
    "singles": MessageLookupByLibrary.simpleMessage("Singles"),
    "size": MessageLookupByLibrary.simpleMessage("Size"),
    "sizeKeys": MessageLookupByLibrary.simpleMessage(
      "Ctrl + and Ctrl − work too",
    ),
    "sizeKeysMac": MessageLookupByLibrary.simpleMessage("⌘ + and ⌘ − work too"),
    "sizeNeedsWindow": MessageLookupByLibrary.simpleMessage(
      "Make the window larger to see this size",
    ),
    "sizeOfEverything": MessageLookupByLibrary.simpleMessage(
      "Size of everything",
    ),
    "skipCover": MessageLookupByLibrary.simpleMessage("Skip"),
    "skipSongsThere": MessageLookupByLibrary.simpleMessage(
      "Skip songs already there",
    ),
    "sleep": MessageLookupByLibrary.simpleMessage("Sleep"),
    "sleepAfterSongs": m200,
    "sleepClock": MessageLookupByLibrary.simpleMessage("Clock"),
    "sleepEndOfSong": MessageLookupByLibrary.simpleMessage("End of this song"),
    "sleepFromNow": m201,
    "sleepMinutes": m202,
    "sleepMinutesUnit": MessageLookupByLibrary.simpleMessage("minutes"),
    "sleepSongs": m203,
    "sleepSongsLeft": m204,
    "sleepSongsUnit": m205,
    "sleepStopAfter": MessageLookupByLibrary.simpleMessage("Or stop after"),
    "sleepStopAt": MessageLookupByLibrary.simpleMessage("Or stop at"),
    "sleepStopsAt": m206,
    "sleepStopsIn": m207,
    "sleepTime": MessageLookupByLibrary.simpleMessage("Time"),
    "sleepTimer": MessageLookupByLibrary.simpleMessage("Sleep timer"),
    "sleepTimerOn": m208,
    "sleepTracks": MessageLookupByLibrary.simpleMessage("Tracks"),
    "sleepWhenAlbumEnds": MessageLookupByLibrary.simpleMessage(
      "When the album ends",
    ),
    "sleepWhenSongEnds": MessageLookupByLibrary.simpleMessage(
      "When this song ends",
    ),
    "sleepWillStopAt": m209,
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
    "someOfSongs": m210,
    "someWorkToDo": MessageLookupByLibrary.simpleMessage("Some work to do"),
    "song": MessageLookupByLibrary.simpleMessage("Song"),
    "songCount": m211,
    "songInfo": MessageLookupByLibrary.simpleMessage("Info"),
    "songNotInLibrary": m212,
    "songOfSongs": m213,
    "songOptions": MessageLookupByLibrary.simpleMessage("Song options"),
    "songs": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsAndTimeLeft": m214,
    "songsHasSome": m215,
    "songsIDontOwn": MessageLookupByLibrary.simpleMessage("Songs I don’t own"),
    "songsKept": m216,
    "songsLow": m217,
    "songsMatchNow": m218,
    "songsMissing": m219,
    "songsSelected": m220,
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
    "sortedBy": m221,
    "sourceCode": MessageLookupByLibrary.simpleMessage("Source code"),
    "spanDay": MessageLookupByLibrary.simpleMessage("Day"),
    "spanMonth": MessageLookupByLibrary.simpleMessage("Month"),
    "spanRingLabel": m222,
    "spanWeek": MessageLookupByLibrary.simpleMessage("Week"),
    "spanYear": MessageLookupByLibrary.simpleMessage("Year"),
    "stageView": MessageLookupByLibrary.simpleMessage("Full window player"),
    "starCount": m223,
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
    "startToFinish": MessageLookupByLibrary.simpleMessage("Start to finish"),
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
    "stillUnopened": MessageLookupByLibrary.simpleMessage("Still unopened"),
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
    "takeOffToSeeMore": MessageLookupByLibrary.simpleMessage(
      "Take something off to see more.",
    ),
    "talkCovers": MessageLookupByLibrary.simpleMessage(
      "Covers for albums that have none",
    ),
    "talkDeezerFiles": MessageLookupByLibrary.simpleMessage(
      "Covers and previews from outside your library",
    ),
    "talkLidarr": MessageLookupByLibrary.simpleMessage("Albums you ask for"),
    "talkLyrics": MessageLookupByLibrary.simpleMessage(
      "Artist and title, to find lyrics",
    ),
    "talkNames": MessageLookupByLibrary.simpleMessage("Artist and album names"),
    "talkOcto": MessageLookupByLibrary.simpleMessage("Songs you don’t own"),
    "talkPictures": MessageLookupByLibrary.simpleMessage("Pictures of artists"),
    "talkPlays": MessageLookupByLibrary.simpleMessage("What you play"),
    "talkSearch": MessageLookupByLibrary.simpleMessage(
      "What you search for outside your library",
    ),
    "talkServer": MessageLookupByLibrary.simpleMessage(
      "Your server. Music, covers, playlists.",
    ),
    "talkVersion": MessageLookupByLibrary.simpleMessage(
      "Asks once a day for a new version",
    ),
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
    "timeLeft": m224,
    "timesInTheLast": MessageLookupByLibrary.simpleMessage("times in the last"),
    "timesPlayed": m225,
    "tintAlbumPages": MessageLookupByLibrary.simpleMessage(
      "Tint album pages with cover art colours",
    ),
    "title": MessageLookupByLibrary.simpleMessage("Title"),
    "titleBar": MessageLookupByLibrary.simpleMessage("Title bar"),
    "titleBarHint": MessageLookupByLibrary.simpleMessage(
      "Linux only: use your desktop\'s own title bar",
    ),
    "todayAt": m226,
    "topAlbums": MessageLookupByLibrary.simpleMessage("Top albums"),
    "topArtists": MessageLookupByLibrary.simpleMessage("Top artists"),
    "topSongs": MessageLookupByLibrary.simpleMessage("Top songs"),
    "trackOfCount": m227,
    "tripFlight": MessageLookupByLibrary.simpleMessage("Flight"),
    "tripGoes": MessageLookupByLibrary.simpleMessage(
      "they go when you’re home again",
    ),
    "tripLonger": MessageLookupByLibrary.simpleMessage("Longer"),
    "tripStays": MessageLookupByLibrary.simpleMessage(
      "they stay until you remove them",
    ),
    "tripTrain": MessageLookupByLibrary.simpleMessage("Train"),
    "tripWeekend": MessageLookupByLibrary.simpleMessage("Weekend"),
    "trustCertificate": MessageLookupByLibrary.simpleMessage(
      "Trust this certificate",
    ),
    "tune": MessageLookupByLibrary.simpleMessage("Tune"),
    "tuneDrift": MessageLookupByLibrary.simpleMessage("Tune Drift"),
    "typeLabel": MessageLookupByLibrary.simpleMessage("Type"),
    "typeToPin": MessageLookupByLibrary.simpleMessage(
      "Type a name to search your library.",
    ),
    "undo": MessageLookupByLibrary.simpleMessage("Undo"),
    "unmute": MessageLookupByLibrary.simpleMessage("Unmute"),
    "unpin": MessageLookupByLibrary.simpleMessage("Unpin"),
    "unpinFromHome": MessageLookupByLibrary.simpleMessage("Unpin from home"),
    "upToDate": MessageLookupByLibrary.simpleMessage("Rondo is up to date"),
    "updateAvailable": m228,
    "updateTimer": MessageLookupByLibrary.simpleMessage("Update"),
    "updatedAgo": m229,
    "updates": MessageLookupByLibrary.simpleMessage("Updates"),
    "updatesByHand": MessageLookupByLibrary.simpleMessage(
      "Updates when you ask",
    ),
    "updatesDaily": MessageLookupByLibrary.simpleMessage("Updates daily"),
    "updatesEvery": m230,
    "updatesLive": MessageLookupByLibrary.simpleMessage("Updates as you play"),
    "updatesWeekly": MessageLookupByLibrary.simpleMessage("Updates weekly"),
    "useTheFourCovers": MessageLookupByLibrary.simpleMessage(
      "Use the four covers",
    ),
    "useThisCover": MessageLookupByLibrary.simpleMessage("Use this cover"),
    "useThisServer": MessageLookupByLibrary.simpleMessage("Use this"),
    "useYourOwnKeys": MessageLookupByLibrary.simpleMessage("Use your own keys"),
    "usedOf": m231,
    "usedSize": m232,
    "usingYourFanartKey": MessageLookupByLibrary.simpleMessage(
      "Using your fanart.tv key",
    ),
    "valueFor": m233,
    "valueStars": m234,
    "versionBuild": m235,
    "versionIsAvailable": m236,
    "versionLabel": m237,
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
    "weekAfter": MessageLookupByLibrary.simpleMessage("Week after"),
    "weekBefore": MessageLookupByLibrary.simpleMessage("Week before"),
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
    "withoutCover": MessageLookupByLibrary.simpleMessage(
      "Albums without a cover",
    ),
    "withoutCoverText": MessageLookupByLibrary.simpleMessage(
      "Pick one from MusicBrainz",
    ),
    "yearLabel": MessageLookupByLibrary.simpleMessage("Year"),
    "yesterday": MessageLookupByLibrary.simpleMessage("yesterday"),
    "yesterdayAt": m238,
    "youAreOffline": MessageLookupByLibrary.simpleMessage("You\'re offline"),
    "youMayAlsoLike": MessageLookupByLibrary.simpleMessage("You may also like"),
    "youPlayTheseMost": MessageLookupByLibrary.simpleMessage(
      "You play these most",
    ),
    "youQueuedIt": MessageLookupByLibrary.simpleMessage("You queued it"),
    "yourServer": MessageLookupByLibrary.simpleMessage("Your server"),
    "yourYear": m239,
  };
}
