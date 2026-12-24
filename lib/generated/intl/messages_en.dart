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

  static String m0(count) =>
      "${Intl.plural(count, zero: 'Add', one: 'Add to 1 playlist', other: 'Add to ${count} playlists')}";

  static String m1(added, total, playlist) =>
      "${added} of ${total} songs added to ${playlist}";

  static String m2(songs, where) => "${songs} added to ${where}";

  static String m3(name) => "Added “${name}” to the queue";

  static String m4(count) =>
      "${Intl.plural(count, one: 'a day', other: '${count} days')}";

  static String m5(count) =>
      "${Intl.plural(count, one: 'a month', other: '${count} months')}";

  static String m6(count) =>
      "${Intl.plural(count, one: 'a week', other: '${count} weeks')}";

  static String m7(count) =>
      "${Intl.plural(count, one: '1 album', other: '${count} albums')}";

  static String m8(count) =>
      "${Intl.plural(count, one: '1 album in your library', other: '${count} albums in your library')}";

  static String m9(count) =>
      "${Intl.plural(count, one: '1 release', other: 'All ${count} releases')}";

  static String m10(count) =>
      "${Intl.plural(count, one: '1 song', other: 'All ${count} songs')}";

  static String m11(first, second) => "${first} and ${second}";

  static String m12(artist, year) => "${artist}, added ${year}";

  static String m13(count) =>
      "${Intl.plural(count, one: '1 artist', other: '${count} artists')}";

  static String m14(count) => "At least ${count} songs match now";

  static String m15(count) => "At most ${count} min";

  static String m16(count) =>
      "${Intl.plural(count, one: 'At most 1 song', other: 'At most ${count} songs')}";

  static String m17(name) => "Based on ${name}";

  static String m18(how) => "Changes ${how}";

  static String m19(count) => "Checked ${count} songs…";

  static String m20(value) => "in the last ${value}";

  static String m21(value) => "not in the last ${value}";

  static String m22(field, value) => "${field}: ${value}";

  static String m23(value) => "over ${value}";

  static String m24(value) => "under ${value}";

  static String m25(count) =>
      "${Intl.plural(count, zero: 'Choose songs', other: '${count} chosen')}";

  static String m26(number) => "Colours ${number}";

  static String m27(name) => "Could not add “${name}”";

  static String m28(name, playlist) => "Could not add “${name}” to ${playlist}";

  static String m29(name) => "Could not start playing “${name}”";

  static String m30(failed, total) =>
      "Could not save ${failed} of ${total} albums";

  static String m31(name) => "Could not update “${name}”";

  static String m32(title, artist) => "${title}, ${artist}";

  static String m33(count) => "${count} days ago";

  static String m34(name) => "Delete ${name}?";

  static String m35(name) => "Did you mean *${name}*?";

  static String m36(number) => "Disc ${number}";

  static String m37(name) => "Move ${name}";

  static String m38(name) => "Edit the cover of ${name}";

  static String m39(name) => "Everything by ${name} is already on this phone";

  static String m40(number) => "All ${number}";

  static String m41(year) => "First release here in ${year}";

  static String m42(name) => "Forget ${name}";

  static String m43(name) =>
      "From ${name}’s catalogue. Your search text was sent there. You can turn this off in Settings.";

  static String m44(date) =>
      "The saved songs stay as they were on ${date}, because this playlist changes every time you open it.";

  static String m45(count) =>
      "${Intl.plural(count, one: '1 genre', other: '${count} genres')}";

  static String m46(name) => "Nothing in ${name} here";

  static String m47(count) =>
      "${Intl.plural(count, two: 'Both play the same thing. Move the top slider and they change together.', other: 'They all play the same thing. Move the top slider and they change together.')}";

  static String m48(name) => "Group with ${name}";

  static String m49(quality) =>
      "Your server converts it to ${quality} on the way.";

  static String m50(count) => "${count} h ago";

  static String m51(hours, minutes) => "${hours} h ${minutes}";

  static String m52(time) => "In ${time}";

  static String m53(month) => "in ${month}";

  static String m54(year) => "in ${year}";

  static String m55(number) => "${number} in your library";

  static String m56(name) =>
      "“${name}” will change every time you open it, so its saved songs can’t follow. You can keep the ones that are on this phone now, or remove them.";

  static String m57(count) => "${count} of them make it into the list.";

  static String m58(when) => "last played ${when}";

  static String m59(name) => "Take ${name} out of the group";

  static String m60(when) => "loved ${when}";

  static String m61(line) => "“${line}”";

  static String m62(line, time) => "“${line}” at ${time}";

  static String m63(name) => "Made by ${name}";

  static String m64(name, year) => "Made by ${name} in ${year}";

  static String m65(year) => "Made by you in ${year}";

  static String m66(count) =>
      "${Intl.plural(count, zero: 'No songs match now', one: '1 song matches now', other: '${count} songs match now')}";

  static String m67(count) => "${count} min ago";

  static String m68(time) => "${time} left";

  static String m69(value) => "${value} min";

  static String m70(minutes) => "${minutes} min";

  static String m71(count) =>
      "${Intl.plural(count, one: 'minute', other: 'minutes')}";

  static String m72(number) => "Missing ${number}";

  static String m73(number) => "Missing ${number}";

  static String m74(name) => "More from ${name}";

  static String m75(name) => "Move ${name}";

  static String m76(cast) =>
      "${Intl.select(cast, {'yes': 'No Cast or DLNA devices found on this network.', 'other': 'No DLNA devices found on this network.'})}";

  static String m77(count, query, songs) =>
      "${Intl.plural(count, one: 'Nothing in 1 song matches “${query}”.', other: 'Nothing in ${songs} songs matches “${query}”.')}";

  static String m78(query) => "Nothing matches “${query}”.";

  static String m79(name) => "Nothing to add from “${name}”";

  static String m80(name) => "Nothing to play in “${name}”";

  static String m81(name) => "Nothing to play in “${name}”";

  static String m82(day) => "on ${day}";

  static String m83(name) => "Options for ${name}";

  static String m84(what) => "Order ${what}";

  static String m85(count) =>
      "${Intl.plural(count, one: 'At most 1 song per artist', other: 'At most ${count} songs per artist')}";

  static String m86(count) =>
      "${Intl.plural(count, one: 'day', other: '${count} days')}";

  static String m87(count) =>
      "${Intl.plural(count, one: 'month', other: '${count} months')}";

  static String m88(count) =>
      "${Intl.plural(count, one: 'week', other: '${count} weeks')}";

  static String m89(name) => "Play ${name}";

  static String m90(count) =>
      "${Intl.plural(count, one: 'Play 1 song', other: 'Play ${count} songs')}";

  static String m91(count) =>
      "${Intl.plural(count, one: '1 playlist', other: '${count} playlists')}";

  static String m92(songs) => "${songs}, saved";

  static String m93(low, high) => "${low} to ${high}";

  static String m94(name) => "Remove ${name} from this phone?";

  static String m95(song, time) => "Go on with ${song}, ${time}";

  static String m96(name) => "Resume ${name}";

  static String m97(period) => "added *more than ${period} ago*";

  static String m98(period) => "added *in the last ${period}*";

  static String m99(value) => "from albums with *${value}* in the title";

  static String m100(value) => "not from albums with *${value}* in the title";

  static String m101(value) => "on albums by *${value}*";

  static String m102(value) =>
      "on albums by someone with *${value}* in the name";

  static String m103(value) =>
      "not on albums by anyone with *${value}* in the name";

  static String m104(value) => "by someone with *${value}* in the name";

  static String m105(value) => "not by anyone with *${value}* in the name";

  static String m106(value) => "by *${value}*";

  static String m107(value) => "saved as *${value}*";

  static String m108(value) => "from *${value}*";

  static String m109(value) => "in *${value}*";

  static String m110(value) => "in genres with *${value}* in the name";

  static String m111(value) => "except genres with *${value}* in the name";

  static String m112(value) => "in the playlist *${value}*";

  static String m113(value) => "that last *${value} min*";

  static String m114(low, high) => "that last *${low} to ${high} min*";

  static String m115(list, last) => "${list} or ${last}";

  static String m116(value) => "*longer than ${value} min*";

  static String m117(value) => "not on albums by *${value}*";

  static String m118(value) => "not by *${value}*";

  static String m119(value) => "not saved as *${value}*";

  static String m120(value) => "not from *${value}*";

  static String m121(value) => "except *${value}*";

  static String m122(value) => "not in the playlist *${value}*";

  static String m123(period) => "*not played in the last ${period}*";

  static String m124(count) =>
      "${Intl.plural(count, zero: '*played 0 times*', one: '*played once*', other: '*played ${count} times*')}";

  static String m125(low, high) => "*played ${low} to ${high} times*";

  static String m126(period) => "played *in the last ${period}*";

  static String m127(count) =>
      "${Intl.plural(count, zero: '*played at least once*', one: '*played more than once*', other: '*played more than ${count} times*')}";

  static String m128(count) =>
      "${Intl.plural(count, one: '*never played*', other: '*played less than ${count} times*')}";

  static String m129(plays, period) => "${plays} here in the last ${period}";

  static String m130(value) => "rated *${value} stars*";

  static String m131(low, high) => "rated *${low} to ${high} stars*";

  static String m132(value) => "rated *more than ${value} stars*";

  static String m133(value) => "rated *less than ${value} stars*";

  static String m134(value) => "*shorter than ${value} min*";

  static String m135(value) => "with *${value}* in the title";

  static String m136(value) => "without *${value}* in the title";

  static String m137(value) => "called *${value}*";

  static String m138(value) => "from *after ${value}*";

  static String m139(value) => "from *before ${value}*";

  static String m140(low, high) => "from *${low} to ${high}*";

  static String m141(value) => "from *${value}*";

  static String m142(count) =>
      "${Intl.plural(count, one: 'Save the album', other: 'Save all ${count} albums')}";

  static String m143(albums, size) =>
      "${albums}, ${size}, will be saved on this phone.";

  static String m144(albums) => "${albums} will be saved on this phone.";

  static String m145(name) => "Save ${name}?";

  static String m146(count) =>
      "${Intl.plural(count, one: 'Save 1 new song', other: 'Save ${count} new songs')}";

  static String m147(name) => "Saved “${name}” to your server";

  static String m148(count) =>
      "${Intl.plural(count, one: 'Saving 1 album', other: 'Saving ${count} albums')}";

  static String m149(count) => "Filters, ${count}";

  static String m150(query) => "Search for “${query}” instead";

  static String m151(server) => "${server} server found";

  static String m152(number) => "Picture ${number}";

  static String m153(what) => "Show ${what} as";

  static String m154(count) => "${count} min";

  static String m155(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m156(count) =>
      "${Intl.plural(count, one: 'song', other: 'songs')}";

  static String m157(query) => "Sounds like “${query}”";

  static String m158(time) => "Stops at ${time}";

  static String m159(name) => "Switch library, now ${name}";

  static String m160(count) =>
      "${Intl.plural(count, zero: 'Not yet', one: 'Once', other: '${count} times')}";

  static String m161(index, count) => "Track ${index} of ${count}";

  static String m162(count) =>
      "${Intl.plural(count, one: '1 album you own and haven’t heard.', other: '${count} albums you own and haven’t heard.')}";

  static String m163(when, how) => "Checked ${when}, changes ${how}";

  static String m164(name) => "Use ${name}";

  static String m165(count) =>
      "${Intl.plural(count, one: '1 star', other: '${count} stars')}";

  static String m166(value, period) => "${value} in ${period}";

  static String m167(name) => "Volume of ${name}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "aboutArtist": MessageLookupByLibrary.simpleMessage("About"),
    "aboutThisFile": MessageLookupByLibrary.simpleMessage("About this file"),
    "addFavourite": MessageLookupByLibrary.simpleMessage("Add to favourites"),
    "addRuleFirst": MessageLookupByLibrary.simpleMessage(
      "Add a rule to see which songs match.",
    ),
    "addTo": MessageLookupByLibrary.simpleMessage("Add to"),
    "addToAPlaylist": MessageLookupByLibrary.simpleMessage("Add to a playlist"),
    "addToFavourites": MessageLookupByLibrary.simpleMessage(
      "Add to favourites",
    ),
    "addToPlaylists": m0,
    "addToQueue": MessageLookupByLibrary.simpleMessage("Add to queue"),
    "addedSomeToPlaylist": m1,
    "addedToPlaylists": m2,
    "addedToQueue": m3,
    "agoDays": m4,
    "agoMonths": m5,
    "agoWeeks": m6,
    "albumArtistsOnly": MessageLookupByLibrary.simpleMessage("Album artists"),
    "albumCount": m7,
    "albumLabel": MessageLookupByLibrary.simpleMessage("Album"),
    "albumNotSaved": MessageLookupByLibrary.simpleMessage(
      "You’re offline and this album isn’t on this phone.",
    ),
    "albums": MessageLookupByLibrary.simpleMessage("Albums"),
    "albumsInLibrary": m8,
    "allAlbums": MessageLookupByLibrary.simpleMessage("All albums"),
    "allArtists": MessageLookupByLibrary.simpleMessage("All artists"),
    "allOf": MessageLookupByLibrary.simpleMessage("all"),
    "allReleases": m9,
    "allSongsCount": m10,
    "alreadyInHere": MessageLookupByLibrary.simpleMessage("Already in here"),
    "alsoInLibrary": MessageLookupByLibrary.simpleMessage(
      "Also in your library",
    ),
    "and": m11,
    "anyOf": MessageLookupByLibrary.simpleMessage("any"),
    "appearsOn": MessageLookupByLibrary.simpleMessage("Appears on"),
    "artistAdded": m12,
    "artistCount": m13,
    "artists": MessageLookupByLibrary.simpleMessage("Artists"),
    "atLeastMatchNow": m14,
    "atMost": MessageLookupByLibrary.simpleMessage("At most"),
    "atMostMinutes": m15,
    "atMostSongs": m16,
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "basedOn": m17,
    "byAlbum": MessageLookupByLibrary.simpleMessage("Album"),
    "byPlaysOnServer": MessageLookupByLibrary.simpleMessage(
      "by plays on your server",
    ),
    "byTitle": MessageLookupByLibrary.simpleMessage("Title"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "change": MessageLookupByLibrary.simpleMessage("Change"),
    "changeRules": MessageLookupByLibrary.simpleMessage("Change the rules"),
    "changeView": MessageLookupByLibrary.simpleMessage("Change"),
    "changesHow": m18,
    "changesLabel": MessageLookupByLibrary.simpleMessage("Changes"),
    "checkConnection": MessageLookupByLibrary.simpleMessage(
      "Check the connection and try again.",
    ),
    "checkNow": MessageLookupByLibrary.simpleMessage("Check the rules now"),
    "checkedSongs": m19,
    "checking": MessageLookupByLibrary.simpleMessage("Checking your library…"),
    "chipInLast": m20,
    "chipNone": MessageLookupByLibrary.simpleMessage("none"),
    "chipNotInLast": m21,
    "chipOf": m22,
    "chipOver": m23,
    "chipUnder": m24,
    "choose": MessageLookupByLibrary.simpleMessage("Choose"),
    "chosenCount": m25,
    "clear": MessageLookupByLibrary.simpleMessage("Clear"),
    "clearAll": MessageLookupByLibrary.simpleMessage("Clear all"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closeLyrics": MessageLookupByLibrary.simpleMessage("Close lyrics"),
    "closePlayer": MessageLookupByLibrary.simpleMessage("Close player"),
    "closeSearch": MessageLookupByLibrary.simpleMessage("Close search"),
    "colourNumber": m26,
    "colourTab": MessageLookupByLibrary.simpleMessage("Colour"),
    "coloursOnIt": MessageLookupByLibrary.simpleMessage("Colours of the cover"),
    "copyTo": MessageLookupByLibrary.simpleMessage("Copy to"),
    "copyingToLibrary": MessageLookupByLibrary.simpleMessage(
      "Copying to your library…",
    ),
    "couldNotAdd": m27,
    "couldNotAddTo": m28,
    "couldNotCheckLibrary": MessageLookupByLibrary.simpleMessage(
      "Could not check the library. Try again later.",
    ),
    "couldNotCheckRules": MessageLookupByLibrary.simpleMessage(
      "Could not check the rules. Showing the last result.",
    ),
    "couldNotCreatePlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not create the playlist",
    ),
    "couldNotLoadAlbum": MessageLookupByLibrary.simpleMessage(
      "Could not load this album.",
    ),
    "couldNotLoadFavourites": MessageLookupByLibrary.simpleMessage(
      "Could not load your favourites",
    ),
    "couldNotLoadLibraries": MessageLookupByLibrary.simpleMessage(
      "Could not load your libraries.",
    ),
    "couldNotLoadList": MessageLookupByLibrary.simpleMessage(
      "Could not load the list.",
    ),
    "couldNotLoadLyrics": MessageLookupByLibrary.simpleMessage(
      "Couldn’t load lyrics",
    ),
    "couldNotLoadSongs": MessageLookupByLibrary.simpleMessage(
      "Could not load the songs",
    ),
    "couldNotPlay": m29,
    "couldNotSaveCover": MessageLookupByLibrary.simpleMessage(
      "Could not save the cover. Try again.",
    ),
    "couldNotSavePlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not save the playlist. Nothing here is lost, try again.",
    ),
    "couldNotSaveRules": MessageLookupByLibrary.simpleMessage(
      "Could not save. Try again.",
    ),
    "couldNotSaveSome": m30,
    "couldNotUpdate": m31,
    "coverOf": m32,
    "coverTitle": MessageLookupByLibrary.simpleMessage("Cover"),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "dateFavourite": MessageLookupByLibrary.simpleMessage("When you marked it"),
    "days": MessageLookupByLibrary.simpleMessage("Days"),
    "daysAgo": m33,
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteNamed": m34,
    "deleteRules": MessageLookupByLibrary.simpleMessage(
      "Its rules are deleted. The songs stay in your library.",
    ),
    "deleteRulesSaved": MessageLookupByLibrary.simpleMessage(
      "Its rules and its songs on this phone are deleted. The songs stay in your library.",
    ),
    "didYouMean": m35,
    "discNumber": m36,
    "discOther": MessageLookupByLibrary.simpleMessage("Other"),
    "discardChangesNote": MessageLookupByLibrary.simpleMessage(
      "Your changes to this playlist are lost.",
    ),
    "discardChangesTitle": MessageLookupByLibrary.simpleMessage(
      "Leave without saving?",
    ),
    "discography": MessageLookupByLibrary.simpleMessage("Discography"),
    "dismiss": MessageLookupByLibrary.simpleMessage("Dismiss"),
    "done": MessageLookupByLibrary.simpleMessage("Done"),
    "dragToReorder": m37,
    "drawnPicture": MessageLookupByLibrary.simpleMessage("Drawn by Rondo"),
    "editCoverOf": m38,
    "editThisPlaylist": MessageLookupByLibrary.simpleMessage(
      "Edit this playlist",
    ),
    "emptyAlbums": MessageLookupByLibrary.simpleMessage("No albums yet"),
    "emptyArtists": MessageLookupByLibrary.simpleMessage("No artists yet"),
    "emptyGenres": MessageLookupByLibrary.simpleMessage("No genres yet"),
    "emptyLibraryHint": MessageLookupByLibrary.simpleMessage(
      "Music you add to your server shows up here.",
    ),
    "emptyPlaylists": MessageLookupByLibrary.simpleMessage("No playlists yet"),
    "emptyPlaylistsHint": MessageLookupByLibrary.simpleMessage(
      "Make one, or let rules fill it.",
    ),
    "emptySongs": MessageLookupByLibrary.simpleMessage("No songs yet"),
    "enterServerAddress": MessageLookupByLibrary.simpleMessage(
      "Enter a server address",
    ),
    "everyDay": MessageLookupByLibrary.simpleMessage("every day"),
    "everyDayLabel": MessageLookupByLibrary.simpleMessage("Every day"),
    "everyTimeYouOpen": MessageLookupByLibrary.simpleMessage(
      "every time you open it",
    ),
    "everyTimeYouOpenIt": MessageLookupByLibrary.simpleMessage(
      "Every time you open it",
    ),
    "everyWeek": MessageLookupByLibrary.simpleMessage("every week"),
    "everyWeekLabel": MessageLookupByLibrary.simpleMessage("Every week"),
    "everythingSaved": m39,
    "favourite": MessageLookupByLibrary.simpleMessage("Favourite"),
    "favouriteSongs": MessageLookupByLibrary.simpleMessage("Favourite songs"),
    "favourites": MessageLookupByLibrary.simpleMessage("Favourites"),
    "favouritesNotSaved": MessageLookupByLibrary.simpleMessage(
      "Your favourite songs aren’t saved on this phone.",
    ),
    "fieldAdded": MessageLookupByLibrary.simpleMessage("Added"),
    "fieldAlbum": MessageLookupByLibrary.simpleMessage("Album"),
    "fieldAlbumArtist": MessageLookupByLibrary.simpleMessage("Album artist"),
    "fieldArtist": MessageLookupByLibrary.simpleMessage("Artist"),
    "fieldFavourite": MessageLookupByLibrary.simpleMessage("Favourite"),
    "fieldFormat": MessageLookupByLibrary.simpleMessage("Format"),
    "fieldGenre": MessageLookupByLibrary.simpleMessage("Genre"),
    "fieldLastPlayed": MessageLookupByLibrary.simpleMessage("Last played"),
    "fieldLength": MessageLookupByLibrary.simpleMessage("Length"),
    "fieldLoudness": MessageLookupByLibrary.simpleMessage("Loudness"),
    "fieldPlaylist": MessageLookupByLibrary.simpleMessage("Playlist"),
    "fieldPlays": MessageLookupByLibrary.simpleMessage("Plays"),
    "fieldPlaysHere": MessageLookupByLibrary.simpleMessage(
      "Plays on this phone",
    ),
    "fieldPlaysLinked": MessageLookupByLibrary.simpleMessage("Plays in Rondo"),
    "fieldRating": MessageLookupByLibrary.simpleMessage("Rating"),
    "fieldTitle": MessageLookupByLibrary.simpleMessage("Title"),
    "fieldYear": MessageLookupByLibrary.simpleMessage("Year"),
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
    "filterAll": m40,
    "finishRules": MessageLookupByLibrary.simpleMessage(
      "Finish the rules in red to see which songs match.",
    ),
    "finishesEachSong": MessageLookupByLibrary.simpleMessage(
      "Finishes each song",
    ),
    "firstReleaseIn": m41,
    "forgetNamed": m42,
    "fourCovers": MessageLookupByLibrary.simpleMessage("Four covers together"),
    "fromCatalogue": m43,
    "fromNumber": MessageLookupByLibrary.simpleMessage("From"),
    "fromSongsHere": MessageLookupByLibrary.simpleMessage(
      "From songs in this playlist",
    ),
    "frozenDownload": m44,
    "genreCount": m45,
    "genreEmpty": m46,
    "genreEmptyNote": MessageLookupByLibrary.simpleMessage(
      "No album in this library has this genre.",
    ),
    "genres": MessageLookupByLibrary.simpleMessage("Genres"),
    "goOffline": MessageLookupByLibrary.simpleMessage("Go offline"),
    "goOnline": MessageLookupByLibrary.simpleMessage("Go online"),
    "groupHint": m47,
    "groupOfRules": MessageLookupByLibrary.simpleMessage("Group of rules"),
    "groupWith": m48,
    "hearCopy": MessageLookupByLibrary.simpleMessage(
      "You hear a smaller copy.",
    ),
    "hearCopyHint": m49,
    "hearOriginal": MessageLookupByLibrary.simpleMessage(
      "You hear the original.",
    ),
    "hearOriginalHint": MessageLookupByLibrary.simpleMessage(
      "Rondo plays the file as it is, without converting it.",
    ),
    "hideLyrics": MessageLookupByLibrary.simpleMessage("Hide lyrics"),
    "hoursAgo": m50,
    "hoursMinutes": m51,
    "howOftenChanges": MessageLookupByLibrary.simpleMessage(
      "How often should it change?",
    ),
    "howYouListen": MessageLookupByLibrary.simpleMessage("How you listen"),
    "iconOnIt": MessageLookupByLibrary.simpleMessage("Icon"),
    "inMinutes": m52,
    "inMonth": m53,
    "inTheLyrics": MessageLookupByLibrary.simpleMessage("In the lyrics"),
    "inYear": m54,
    "inYourLibraryCount": m55,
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
    "justNow": MessageLookupByLibrary.simpleMessage("just now"),
    "keepAsPlaylist": MessageLookupByLibrary.simpleMessage("Keep as playlist"),
    "keepDownloadNote": m56,
    "keepDownloadTitle": MessageLookupByLibrary.simpleMessage(
      "Keep the saved songs?",
    ),
    "keepIt": MessageLookupByLibrary.simpleMessage("Keep it"),
    "keepOnHome": MessageLookupByLibrary.simpleMessage("Keep on Home"),
    "keepSaved": MessageLookupByLibrary.simpleMessage("Keep them"),
    "keepUpToDate": MessageLookupByLibrary.simpleMessage(
      "Keep themselves up to date",
    ),
    "keptOf": m57,
    "kindAlbum": MessageLookupByLibrary.simpleMessage("Album"),
    "kindArtist": MessageLookupByLibrary.simpleMessage("Artist"),
    "kindPlaylist": MessageLookupByLibrary.simpleMessage("Playlist"),
    "kindSong": MessageLookupByLibrary.simpleMessage("Song"),
    "lastPlayedWhen": m58,
    "latestRelease": MessageLookupByLibrary.simpleMessage("Latest release"),
    "leave": MessageLookupByLibrary.simpleMessage("Leave"),
    "leaveGroup": m59,
    "leaveOfflineMode": MessageLookupByLibrary.simpleMessage(
      "Leave offline mode",
    ),
    "letterIndex": MessageLookupByLibrary.simpleMessage("A to Z index"),
    "listNeedsConnection": MessageLookupByLibrary.simpleMessage(
      "You’re offline, and this list isn’t saved on this phone.",
    ),
    "loadFailed": MessageLookupByLibrary.simpleMessage("Couldn’t load this"),
    "loadFailedHint": MessageLookupByLibrary.simpleMessage(
      "The server didn’t answer. Try again.",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "logout": MessageLookupByLibrary.simpleMessage("Logout"),
    "lookLabel": MessageLookupByLibrary.simpleMessage("Look"),
    "lookingFor": MessageLookupByLibrary.simpleMessage("Looking for"),
    "lookingForDevices": MessageLookupByLibrary.simpleMessage(
      "Looking for devices",
    ),
    "lookingForLyrics": MessageLookupByLibrary.simpleMessage(
      "Looking for lyrics",
    ),
    "love": MessageLookupByLibrary.simpleMessage("Love"),
    "loved": MessageLookupByLibrary.simpleMessage("Loved"),
    "lovedWhen": m60,
    "lyricLine": m61,
    "lyricLineAt": m62,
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
    "lyricsSearchHint": MessageLookupByLibrary.simpleMessage(
      "Searches the lyrics of the songs saved on this phone.",
    ),
    "madeBy": m63,
    "madeByIn": m64,
    "madeByYou": MessageLookupByLibrary.simpleMessage("Made by you"),
    "madeByYouIn": m65,
    "makeAMix": MessageLookupByLibrary.simpleMessage("Make a mix"),
    "matchNow": m66,
    "minutesAgo": m67,
    "minutesLabel": MessageLookupByLibrary.simpleMessage("Minutes"),
    "minutesLeft": m68,
    "minutesOf": m69,
    "minutesOnly": m70,
    "minutesWord": m71,
    "missingCount": m72,
    "missingReleases": m73,
    "mix": MessageLookupByLibrary.simpleMessage("Mix"),
    "mixFromArtist": MessageLookupByLibrary.simpleMessage(
      "Mix from this artist",
    ),
    "mixGone": MessageLookupByLibrary.simpleMessage(
      "This mix is no longer available",
    ),
    "mixGoneNote": MessageLookupByLibrary.simpleMessage(
      "Make a new one from any song, album or artist.",
    ),
    "mixOrder": MessageLookupByLibrary.simpleMessage("Mix order"),
    "months": MessageLookupByLibrary.simpleMessage("Months"),
    "moreFrom": m74,
    "moreLabel": MessageLookupByLibrary.simpleMessage("More"),
    "moreOptions": MessageLookupByLibrary.simpleMessage("More options"),
    "mostPlayedLately": MessageLookupByLibrary.simpleMessage(
      "Most played in the last 30 days",
    ),
    "mostPlayedOnDeezer": MessageLookupByLibrary.simpleMessage(
      "most played on Deezer",
    ),
    "mostPopular": MessageLookupByLibrary.simpleMessage("Most popular"),
    "moveSong": m75,
    "mute": MessageLookupByLibrary.simpleMessage("Mute"),
    "nameLabel": MessageLookupByLibrary.simpleMessage("Name"),
    "neverPlayedRow": MessageLookupByLibrary.simpleMessage("never played"),
    "newPlaylist": MessageLookupByLibrary.simpleMessage("New playlist"),
    "newRulesPlaylist": MessageLookupByLibrary.simpleMessage("New playlist"),
    "new_": MessageLookupByLibrary.simpleMessage("New"),
    "newestReleases": MessageLookupByLibrary.simpleMessage("Newest first"),
    "nextTrack": MessageLookupByLibrary.simpleMessage("Next track"),
    "nextUp": MessageLookupByLibrary.simpleMessage("Next up"),
    "noDevices": m76,
    "noFavouriteSongs": MessageLookupByLibrary.simpleMessage(
      "No favourite songs yet",
    ),
    "noFavouriteSongsNote": MessageLookupByLibrary.simpleMessage(
      "Tap the heart on a song to keep it here.",
    ),
    "noFavourites": MessageLookupByLibrary.simpleMessage("Nothing loved yet"),
    "noFavouritesNote": MessageLookupByLibrary.simpleMessage(
      "Tap the heart on a song, an album or an artist and it lands here.",
    ),
    "noIcon": MessageLookupByLibrary.simpleMessage("No icon"),
    "noLibraries": MessageLookupByLibrary.simpleMessage(
      "No libraries found :(",
    ),
    "noLimit": MessageLookupByLibrary.simpleMessage("No limit"),
    "noLyrics": MessageLookupByLibrary.simpleMessage("No lyrics for this song"),
    "noLyricsBoth": MessageLookupByLibrary.simpleMessage(
      "Neither your server nor LRCLIB has them. If you do, add an .lrc file next to the song.",
    ),
    "noLyricsFound": MessageLookupByLibrary.simpleMessage(
      "No saved lyrics have these words",
    ),
    "noLyricsOffline": MessageLookupByLibrary.simpleMessage(
      "There are none saved on this phone, and your server can’t be asked right now.",
    ),
    "noLyricsServer": MessageLookupByLibrary.simpleMessage(
      "Your server doesn’t have them. If you do, add an .lrc file next to the song.",
    ),
    "noPlaylistsToAddTo": MessageLookupByLibrary.simpleMessage(
      "You have no playlists yet. Make the first one.",
    ),
    "noPopular": MessageLookupByLibrary.simpleMessage(
      "No popular tracks found",
    ),
    "noReleasesMatch": MessageLookupByLibrary.simpleMessage(
      "No release matches",
    ),
    "noRulesMatch": MessageLookupByLibrary.simpleMessage(
      "No song fits these rules right now.",
    ),
    "noSongsFit": MessageLookupByLibrary.simpleMessage("No songs fit"),
    "noSongsInAlbum": MessageLookupByLibrary.simpleMessage(
      "No songs in this album",
    ),
    "noSongsMatch": MessageLookupByLibrary.simpleMessage("No song matches"),
    "noSongsMatchTitle": MessageLookupByLibrary.simpleMessage("No songs match"),
    "noSongsYetNote": MessageLookupByLibrary.simpleMessage(
      "Add songs from an album or the song menu.",
    ),
    "noSongsYetTitle": MessageLookupByLibrary.simpleMessage("No songs yet"),
    "notInLibrary": MessageLookupByLibrary.simpleMessage("Not in library"),
    "notInLibraryHint": MessageLookupByLibrary.simpleMessage(
      "This item is not hosted in your Navidrome library. It streams on demand.",
    ),
    "notInYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Not in your library",
    ),
    "notOffline": MessageLookupByLibrary.simpleMessage("Not available offline"),
    "nothingAdded": MessageLookupByLibrary.simpleMessage("Nothing added"),
    "nothingFound": MessageLookupByLibrary.simpleMessage("Nothing found."),
    "nothingHere": MessageLookupByLibrary.simpleMessage("Nothing here"),
    "nothingInSongs": m77,
    "nothingMatches": m78,
    "nothingMatchesFilter": MessageLookupByLibrary.simpleMessage(
      "Nothing in your library fits. Change what the list shows.",
    ),
    "nothingPlayedLately": MessageLookupByLibrary.simpleMessage(
      "Nothing played in the last 30 days",
    ),
    "nothingToAdd": m79,
    "nothingToPlay": m80,
    "nothingToPlayIn": m81,
    "number": MessageLookupByLibrary.simpleMessage("Number"),
    "ofThese": MessageLookupByLibrary.simpleMessage("of these"),
    "offlineByChoice": MessageLookupByLibrary.simpleMessage(
      "You’re offline by choice",
    ),
    "offlineFavourites": MessageLookupByLibrary.simpleMessage(
      "You’re offline. Your favourites are back once the server answers.",
    ),
    "offlineGenre": MessageLookupByLibrary.simpleMessage(
      "You’re offline. This genre needs a connection.",
    ),
    "offlineLibraries": MessageLookupByLibrary.simpleMessage(
      "You\'re offline, so your libraries can\'t be loaded.",
    ),
    "offlineLibrary": MessageLookupByLibrary.simpleMessage(
      "You’re offline. Your library is back once the server answers.",
    ),
    "oldestReleases": MessageLookupByLibrary.simpleMessage("Oldest first"),
    "onTheClock": MessageLookupByLibrary.simpleMessage("on the clock"),
    "onThisPhone": MessageLookupByLibrary.simpleMessage("On this phone"),
    "onWeekday": m82,
    "onlyOnThisPhone": MessageLookupByLibrary.simpleMessage(
      "Only what’s on this phone",
    ),
    "onlySavedPlays": MessageLookupByLibrary.simpleMessage(
      "Only saved music plays",
    ),
    "onlyUnfinishedAlbums": MessageLookupByLibrary.simpleMessage(
      "Only albums I haven’t finished",
    ),
    "onlyUnfinishedAlbumsNote": MessageLookupByLibrary.simpleMessage(
      "Going by what this phone has played",
    ),
    "onlyWhenYouAsk": MessageLookupByLibrary.simpleMessage("only when you ask"),
    "onlyWhenYouAskLabel": MessageLookupByLibrary.simpleMessage(
      "Only when you ask",
    ),
    "opBefore": MessageLookupByLibrary.simpleMessage("longer ago than"),
    "opBetween": MessageLookupByLibrary.simpleMessage("between"),
    "opContains": MessageLookupByLibrary.simpleMessage("contains"),
    "opContainsNot": MessageLookupByLibrary.simpleMessage("doesn’t contain"),
    "opEver": MessageLookupByLibrary.simpleMessage("ever"),
    "opHigh": MessageLookupByLibrary.simpleMessage("high"),
    "opIn": MessageLookupByLibrary.simpleMessage("is in"),
    "opInLast": MessageLookupByLibrary.simpleMessage("in the last"),
    "opIs": MessageLookupByLibrary.simpleMessage("is"),
    "opIsnt": MessageLookupByLibrary.simpleMessage("isn’t"),
    "opKnown": MessageLookupByLibrary.simpleMessage("is known"),
    "opLess": MessageLookupByLibrary.simpleMessage("less than"),
    "opLonger": MessageLookupByLibrary.simpleMessage("longer than"),
    "opLow": MessageLookupByLibrary.simpleMessage("low"),
    "opMissing": MessageLookupByLibrary.simpleMessage("is missing"),
    "opMore": MessageLookupByLibrary.simpleMessage("more than"),
    "opNever": MessageLookupByLibrary.simpleMessage("never"),
    "opNo": MessageLookupByLibrary.simpleMessage("no"),
    "opNotIn": MessageLookupByLibrary.simpleMessage("isn’t in"),
    "opNotInLast": MessageLookupByLibrary.simpleMessage("not in the last"),
    "opShorter": MessageLookupByLibrary.simpleMessage("shorter than"),
    "opYes": MessageLookupByLibrary.simpleMessage("yes"),
    "openPlayer": MessageLookupByLibrary.simpleMessage("Open player"),
    "optionsFor": m83,
    "orStopAfter": MessageLookupByLibrary.simpleMessage("Or stop after"),
    "orStopAt": MessageLookupByLibrary.simpleMessage("Or stop at"),
    "order": MessageLookupByLibrary.simpleMessage("Order"),
    "orderAlbum": MessageLookupByLibrary.simpleMessage("Album, A to Z"),
    "orderAlbumDown": MessageLookupByLibrary.simpleMessage("Album, Z to A"),
    "orderArtist": MessageLookupByLibrary.simpleMessage("Artist, A to Z"),
    "orderArtistDown": MessageLookupByLibrary.simpleMessage("Artist, Z to A"),
    "orderBest": MessageLookupByLibrary.simpleMessage("Best rated first"),
    "orderLeastPlayed": MessageLookupByLibrary.simpleMessage(
      "Least played first",
    ),
    "orderLongest": MessageLookupByLibrary.simpleMessage("Longest first"),
    "orderMostPlayed": MessageLookupByLibrary.simpleMessage(
      "Most played first",
    ),
    "orderNewest": MessageLookupByLibrary.simpleMessage("Newest first"),
    "orderOf": m84,
    "orderOldest": MessageLookupByLibrary.simpleMessage("Oldest first"),
    "orderPlayedLast": MessageLookupByLibrary.simpleMessage(
      "Last played first",
    ),
    "orderPlayedLately": MessageLookupByLibrary.simpleMessage(
      "Most played lately first",
    ),
    "orderPlayedLatelyDown": MessageLookupByLibrary.simpleMessage(
      "Least played lately first",
    ),
    "orderPlayedLongAgo": MessageLookupByLibrary.simpleMessage(
      "Longest since last played first",
    ),
    "orderPopular": MessageLookupByLibrary.simpleMessage("Order of the songs"),
    "orderRandom": MessageLookupByLibrary.simpleMessage("Random order"),
    "orderReleases": MessageLookupByLibrary.simpleMessage(
      "Order of the releases",
    ),
    "orderShortest": MessageLookupByLibrary.simpleMessage("Shortest first"),
    "orderSongs": MessageLookupByLibrary.simpleMessage("Order songs"),
    "orderTitle": MessageLookupByLibrary.simpleMessage("Title, A to Z"),
    "orderTitleDown": MessageLookupByLibrary.simpleMessage("Title, Z to A"),
    "orderWorst": MessageLookupByLibrary.simpleMessage("Lowest rated first"),
    "orderYear": MessageLookupByLibrary.simpleMessage("Earliest year first"),
    "orderYearDown": MessageLookupByLibrary.simpleMessage("Latest year first"),
    "otherOutputs": MessageLookupByLibrary.simpleMessage(
      "Bluetooth and other outputs",
    ),
    "otherOutputsFailed": MessageLookupByLibrary.simpleMessage(
      "Android has no output switcher here",
    ),
    "otherOutputsHint": MessageLookupByLibrary.simpleMessage(
      "Opens Android’s output switcher",
    ),
    "othersCanSee": MessageLookupByLibrary.simpleMessage(
      "Others on this server can see it",
    ),
    "outsideLibrary": MessageLookupByLibrary.simpleMessage(
      "Outside your library",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "pause": MessageLookupByLibrary.simpleMessage("Pause"),
    "perAlbum": MessageLookupByLibrary.simpleMessage("per album"),
    "perArtist": m85,
    "perSong": MessageLookupByLibrary.simpleMessage("per song"),
    "periodDays": m86,
    "periodMonths": m87,
    "periodWeeks": m88,
    "pickSongsMyself": MessageLookupByLibrary.simpleMessage(
      "Pick songs myself",
    ),
    "pickSongsMyselfNote": MessageLookupByLibrary.simpleMessage(
      "You add, order and remove",
    ),
    "pickYourColors": MessageLookupByLibrary.simpleMessage("Pick your colors"),
    "pictureTab": MessageLookupByLibrary.simpleMessage("Picture"),
    "pinned": MessageLookupByLibrary.simpleMessage("Pinned"),
    "play": MessageLookupByLibrary.simpleMessage("Play"),
    "playAfterThisSong": MessageLookupByLibrary.simpleMessage(
      "Play after this song",
    ),
    "playAll": MessageLookupByLibrary.simpleMessage("Play all"),
    "playDisc": MessageLookupByLibrary.simpleMessage("Play this disc"),
    "playNamed": m89,
    "playNext": MessageLookupByLibrary.simpleMessage("Play next"),
    "playOn": MessageLookupByLibrary.simpleMessage("Play on"),
    "playOnDevice": MessageLookupByLibrary.simpleMessage(
      "Play on another device",
    ),
    "playSomeMusic": MessageLookupByLibrary.simpleMessage(
      "Play some music and it turns up here.",
    ),
    "playSongsCount": m90,
    "playSongsLikeThis": MessageLookupByLibrary.simpleMessage(
      "Play songs like this",
    ),
    "playTheLot": MessageLookupByLibrary.simpleMessage("Play the lot"),
    "playingFromAlbum": MessageLookupByLibrary.simpleMessage(
      "Playing from album",
    ),
    "playingHere": MessageLookupByLibrary.simpleMessage("Playing here"),
    "playingNow": MessageLookupByLibrary.simpleMessage("Playing now"),
    "playingNowRow": MessageLookupByLibrary.simpleMessage("playing now"),
    "playingOn": MessageLookupByLibrary.simpleMessage("Playing on"),
    "playlistCount": m91,
    "playlistNameHint": MessageLookupByLibrary.simpleMessage("Rainy commute"),
    "playlistOrder": MessageLookupByLibrary.simpleMessage("Playlist order"),
    "playlistSaved": m92,
    "playlists": MessageLookupByLibrary.simpleMessage("Playlists"),
    "playsFromOcto": MessageLookupByLibrary.simpleMessage(
      "Octo, not in your library",
    ),
    "playsFromPhone": MessageLookupByLibrary.simpleMessage(
      "This phone, saved copy",
    ),
    "playsFromServer": MessageLookupByLibrary.simpleMessage("Your server"),
    "popularTracks": MessageLookupByLibrary.simpleMessage("Popular tracks"),
    "previousTrack": MessageLookupByLibrary.simpleMessage("Previous track"),
    "queue": MessageLookupByLibrary.simpleMessage("Queue"),
    "quickConnect": MessageLookupByLibrary.simpleMessage("Quick Connect"),
    "rangeOf": m93,
    "readLess": MessageLookupByLibrary.simpleMessage("Read less"),
    "readMore": MessageLookupByLibrary.simpleMessage("Read more"),
    "readThisAs": MessageLookupByLibrary.simpleMessage("Rondo read this as"),
    "recentlyOpened": MessageLookupByLibrary.simpleMessage("Recently opened"),
    "remove": MessageLookupByLibrary.simpleMessage("Remove"),
    "removeFavourite": MessageLookupByLibrary.simpleMessage(
      "Remove from favourites",
    ),
    "removeFromFavourites": MessageLookupByLibrary.simpleMessage(
      "Remove from favourites",
    ),
    "removeFromPhoneHint": MessageLookupByLibrary.simpleMessage(
      "It stays in your library and on your server, and plays whenever you’re connected.",
    ),
    "removeFromPlaylist": MessageLookupByLibrary.simpleMessage(
      "Remove from playlist",
    ),
    "removeFromQueue": MessageLookupByLibrary.simpleMessage(
      "Remove from queue",
    ),
    "removeGroup": MessageLookupByLibrary.simpleMessage("Remove this group"),
    "removeRule": MessageLookupByLibrary.simpleMessage("Remove this rule"),
    "removeSaved": MessageLookupByLibrary.simpleMessage(
      "Remove from this phone",
    ),
    "removeSongFromPhone": m94,
    "repeat": MessageLookupByLibrary.simpleMessage("Repeat"),
    "resumeAt": m95,
    "resumeItem": m96,
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "reverseOrder": MessageLookupByLibrary.simpleMessage(
      "Turn the order around",
    ),
    "rule": MessageLookupByLibrary.simpleMessage("Rule"),
    "ruleAddedBefore": m97,
    "ruleAddedInLast": m98,
    "ruleAlbumHas": m99,
    "ruleAlbumHasNot": m100,
    "ruleAlbumsBy": m101,
    "ruleAlbumsByHas": m102,
    "ruleAlbumsByHasNot": m103,
    "ruleAnd": MessageLookupByLibrary.simpleMessage(" and "),
    "ruleArtistHas": m104,
    "ruleArtistHasNot": m105,
    "ruleBy": m106,
    "ruleCycle": MessageLookupByLibrary.simpleMessage(
      "A playlist in these rules already uses this one.",
    ),
    "ruleEverPlayed": MessageLookupByLibrary.simpleMessage("*played before*"),
    "ruleFavourite": MessageLookupByLibrary.simpleMessage(
      "*you marked as favourite*",
    ),
    "ruleFormat": m107,
    "ruleFrom": m108,
    "ruleGenre": m109,
    "ruleGenreHas": m110,
    "ruleGenreHasNot": m111,
    "ruleHasAddedDate": MessageLookupByLibrary.simpleMessage(
      "*with a date added*",
    ),
    "ruleHasRating": MessageLookupByLibrary.simpleMessage("*with a rating*"),
    "ruleHasYear": MessageLookupByLibrary.simpleMessage("*with a year*"),
    "ruleInPlaylist": m112,
    "ruleLasts": m113,
    "ruleLastsBetween": m114,
    "ruleListOr": m115,
    "ruleLonger": m116,
    "ruleLoud": MessageLookupByLibrary.simpleMessage("that are *loud*"),
    "ruleNeverPlayed": MessageLookupByLibrary.simpleMessage("*never played*"),
    "ruleNoAddedDate": MessageLookupByLibrary.simpleMessage(
      "*without a date added*",
    ),
    "ruleNoGenre": MessageLookupByLibrary.simpleMessage("*without a genre*"),
    "ruleNoYear": MessageLookupByLibrary.simpleMessage("*without a year*"),
    "ruleNotAlbumsBy": m117,
    "ruleNotBy": m118,
    "ruleNotFavourite": MessageLookupByLibrary.simpleMessage(
      "*not among your favourites*",
    ),
    "ruleNotFormat": m119,
    "ruleNotFrom": m120,
    "ruleNotGenre": m121,
    "ruleNotInPlaylist": m122,
    "ruleNotPlayedInLast": m123,
    "ruleNotRated": MessageLookupByLibrary.simpleMessage("*without a rating*"),
    "ruleOr": MessageLookupByLibrary.simpleMessage(" or "),
    "rulePlayed": m124,
    "rulePlayedBetween": m125,
    "rulePlayedInLast": m126,
    "rulePlayedOver": m127,
    "rulePlayedUnder": m128,
    "rulePlaysHere": m129,
    "ruleQuiet": MessageLookupByLibrary.simpleMessage("that are *quiet*"),
    "ruleRated": m130,
    "ruleRatedBetween": m131,
    "ruleRatedOver": m132,
    "ruleRatedUnder": m133,
    "ruleShorter": m134,
    "ruleSongs": MessageLookupByLibrary.simpleMessage("Songs"),
    "ruleTitleHas": m135,
    "ruleTitleHasNot": m136,
    "ruleTitleIs": m137,
    "ruleUnfinished": MessageLookupByLibrary.simpleMessage(
      "*a rule that isn’t finished*",
    ),
    "ruleYearAfter": m138,
    "ruleYearBefore": m139,
    "ruleYearBetween": m140,
    "ruleYearIs": m141,
    "rulesIncomplete": MessageLookupByLibrary.simpleMessage(
      "Some rules aren’t finished.",
    ),
    "rulesTruncated": MessageLookupByLibrary.simpleMessage(
      "These rules cover a large part of the library, so only part of it was checked. A narrower rule helps.",
    ),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveAllAlbums": m142,
    "saveArtistNote": m143,
    "saveArtistNoteNoSize": m144,
    "saveArtistTitle": m145,
    "saveAsPlaylist": MessageLookupByLibrary.simpleMessage(
      "Save as a normal playlist",
    ),
    "saveAsPlaylistNote": MessageLookupByLibrary.simpleMessage(
      "Keeps the songs of now on your server. It won’t change when the rules find others.",
    ),
    "saveCover": MessageLookupByLibrary.simpleMessage("Save cover"),
    "saveNewMatches": MessageLookupByLibrary.simpleMessage(
      "Save new matches to this phone",
    ),
    "saveNewSongs": m146,
    "saveOnThisPhone": MessageLookupByLibrary.simpleMessage(
      "Save on this phone",
    ),
    "saved": MessageLookupByLibrary.simpleMessage("Saved"),
    "savedOnThisPhone": MessageLookupByLibrary.simpleMessage(
      "Saved on this phone",
    ),
    "savedStillPlays": MessageLookupByLibrary.simpleMessage(
      "What’s on this phone still plays",
    ),
    "savedToServer": m147,
    "savingAlbums": m148,
    "savingNeedsServer": MessageLookupByLibrary.simpleMessage(
      "Saving needs a connection to the server",
    ),
    "scanAgain": MessageLookupByLibrary.simpleMessage("Scan again"),
    "searchAgain": MessageLookupByLibrary.simpleMessage("Search again"),
    "searchAll": MessageLookupByLibrary.simpleMessage("All"),
    "searchEverything": MessageLookupByLibrary.simpleMessage(
      "Search everything",
    ),
    "searchEverythingBody": MessageLookupByLibrary.simpleMessage(
      "Songs, albums, artists, playlists and saved lyrics.",
    ),
    "searchFailed": MessageLookupByLibrary.simpleMessage("Search didn’t work"),
    "searchFilters": MessageLookupByLibrary.simpleMessage("Filters"),
    "searchFiltersOn": m149,
    "searchHint": MessageLookupByLibrary.simpleMessage(
      "Songs, albums, lyrics, artists",
    ),
    "searchInList": MessageLookupByLibrary.simpleMessage("Search"),
    "searchInPlaylist": MessageLookupByLibrary.simpleMessage(
      "Search in this playlist",
    ),
    "searchNeedsConnection": MessageLookupByLibrary.simpleMessage(
      "You’re offline, so search needs a connection.",
    ),
    "searchReleases": MessageLookupByLibrary.simpleMessage("Search releases"),
    "searchSongs": MessageLookupByLibrary.simpleMessage("Search songs"),
    "searchWordsInstead": m150,
    "seeAll": MessageLookupByLibrary.simpleMessage("See all"),
    "selectLibrary": MessageLookupByLibrary.simpleMessage("Select Library"),
    "serverFound": m151,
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
    "setRules": MessageLookupByLibrary.simpleMessage("Set rules"),
    "setRulesNote": MessageLookupByLibrary.simpleMessage(
      "Fills itself and stays up to date",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "shapeNumber": m152,
    "showAs": m153,
    "shuffle": MessageLookupByLibrary.simpleMessage("Shuffle"),
    "shuffleAll": MessageLookupByLibrary.simpleMessage("Shuffle all"),
    "shuffleEverything": MessageLookupByLibrary.simpleMessage(
      "Shuffle everything",
    ),
    "shuffleShapes": MessageLookupByLibrary.simpleMessage("Another one"),
    "signIn": MessageLookupByLibrary.simpleMessage("Sign In"),
    "signInSubtitle": MessageLookupByLibrary.simpleMessage(
      "Navidrome, Subsonic or OpenSubsonic",
    ),
    "signInToRondo": MessageLookupByLibrary.simpleMessage("Sign in to Rondo"),
    "similarElsewhere": MessageLookupByLibrary.simpleMessage(
      "Similar, not in your library",
    ),
    "similarInLibrary": MessageLookupByLibrary.simpleMessage(
      "Similar, in your library",
    ),
    "sleep": MessageLookupByLibrary.simpleMessage("Sleep"),
    "sleepAmount": MessageLookupByLibrary.simpleMessage("Amount"),
    "sleepClock": MessageLookupByLibrary.simpleMessage("Clock"),
    "sleepMinutes": m154,
    "sleepSongs": MessageLookupByLibrary.simpleMessage("Songs"),
    "sleepTime": MessageLookupByLibrary.simpleMessage("Time"),
    "sleepTracks": MessageLookupByLibrary.simpleMessage("Tracks"),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Something went wrong. Try again.",
    ),
    "songCount": m155,
    "songOptions": MessageLookupByLibrary.simpleMessage("Song options"),
    "songs": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsLabel": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsPerArtist": MessageLookupByLibrary.simpleMessage("Songs per artist"),
    "songsThatMatch": MessageLookupByLibrary.simpleMessage("Songs that match"),
    "songsWord": m156,
    "sortArtist": MessageLookupByLibrary.simpleMessage("Artist"),
    "sortByArtist": MessageLookupByLibrary.simpleMessage("By artist"),
    "sortByArtistReversed": MessageLookupByLibrary.simpleMessage(
      "By artist, Z to A",
    ),
    "sortByName": MessageLookupByLibrary.simpleMessage("By name"),
    "sortByNameReversed": MessageLookupByLibrary.simpleMessage(
      "By name, Z to A",
    ),
    "sortByRating": MessageLookupByLibrary.simpleMessage("By rating"),
    "sortByRatingReversed": MessageLookupByLibrary.simpleMessage(
      "Lowest rating first",
    ),
    "sortByYear": MessageLookupByLibrary.simpleMessage("By release year"),
    "sortByYearReversed": MessageLookupByLibrary.simpleMessage(
      "Oldest release first",
    ),
    "sortDateAdded": MessageLookupByLibrary.simpleMessage("Date added"),
    "sortFewestAlbums": MessageLookupByLibrary.simpleMessage("Fewest albums"),
    "sortInRandomOrder": MessageLookupByLibrary.simpleMessage(
      "In random order",
    ),
    "sortLeastPlayed": MessageLookupByLibrary.simpleMessage("Least played"),
    "sortLiked": MessageLookupByLibrary.simpleMessage("Recently loved"),
    "sortLikedReversed": MessageLookupByLibrary.simpleMessage("Loved first"),
    "sortLongestSincePlayed": MessageLookupByLibrary.simpleMessage(
      "Longest since last played",
    ),
    "sortMostAlbums": MessageLookupByLibrary.simpleMessage("Most albums"),
    "sortMostPlayed": MessageLookupByLibrary.simpleMessage("Most played"),
    "sortName": MessageLookupByLibrary.simpleMessage("Name"),
    "sortNewest": MessageLookupByLibrary.simpleMessage("Newest first"),
    "sortOldest": MessageLookupByLibrary.simpleMessage("Oldest first"),
    "sortPlaylists": MessageLookupByLibrary.simpleMessage("Sort playlists"),
    "sortRandom": MessageLookupByLibrary.simpleMessage("Random"),
    "sortRating": MessageLookupByLibrary.simpleMessage("Rating"),
    "sortRecentlyPlayed": MessageLookupByLibrary.simpleMessage("Last played"),
    "sortRecentlyUpdated": MessageLookupByLibrary.simpleMessage(
      "Recently updated",
    ),
    "sortReleaseYear": MessageLookupByLibrary.simpleMessage("Release year"),
    "sortUpdatedReversed": MessageLookupByLibrary.simpleMessage(
      "Longest unchanged",
    ),
    "soundsLike": m157,
    "speakerGroup": MessageLookupByLibrary.simpleMessage("Speaker group"),
    "starsChoice": MessageLookupByLibrary.simpleMessage("Stars"),
    "startFrom": MessageLookupByLibrary.simpleMessage("Start from"),
    "startTimer": MessageLookupByLibrary.simpleMessage("Start timer"),
    "stay": MessageLookupByLibrary.simpleMessage("Stay"),
    "stopIn": MessageLookupByLibrary.simpleMessage("Stop in"),
    "stopSaving": MessageLookupByLibrary.simpleMessage("Stop saving"),
    "stopTimer": MessageLookupByLibrary.simpleMessage("Stop timer"),
    "stopsAt": m158,
    "switchLibrary": m159,
    "switchServer": MessageLookupByLibrary.simpleMessage("Switch server"),
    "tabHome": MessageLookupByLibrary.simpleMessage("Home"),
    "tabLibrary": MessageLookupByLibrary.simpleMessage("Library"),
    "tabSearch": MessageLookupByLibrary.simpleMessage("Search"),
    "takeOffHome": MessageLookupByLibrary.simpleMessage("Take off Home"),
    "takeOffToSeeMore": MessageLookupByLibrary.simpleMessage(
      "Take something off to see more.",
    ),
    "takeOut": MessageLookupByLibrary.simpleMessage("Take out"),
    "takenOut": MessageLookupByLibrary.simpleMessage(
      "Taken out of the playlist",
    ),
    "text": MessageLookupByLibrary.simpleMessage("Text"),
    "theFile": MessageLookupByLibrary.simpleMessage("The file"),
    "theSong": MessageLookupByLibrary.simpleMessage("The song"),
    "thisDevice": MessageLookupByLibrary.simpleMessage("This device"),
    "thisPhone": MessageLookupByLibrary.simpleMessage("This phone"),
    "thisTablet": MessageLookupByLibrary.simpleMessage("This tablet"),
    "timePeriod": MessageLookupByLibrary.simpleMessage("How long"),
    "timesPlayed": m160,
    "titleLabel": MessageLookupByLibrary.simpleMessage("Title"),
    "toNumber": MessageLookupByLibrary.simpleMessage("To"),
    "toTheTop": MessageLookupByLibrary.simpleMessage("To the top"),
    "today": MessageLookupByLibrary.simpleMessage("today"),
    "together": MessageLookupByLibrary.simpleMessage("Together"),
    "trackOfCount": m161,
    "tryAgain": MessageLookupByLibrary.simpleMessage("Try again"),
    "tryAnotherWord": MessageLookupByLibrary.simpleMessage("Try another word."),
    "typeSongs": MessageLookupByLibrary.simpleMessage("How many songs?"),
    "ungroup": MessageLookupByLibrary.simpleMessage("Ungroup"),
    "unmute": MessageLookupByLibrary.simpleMessage("Unmute"),
    "unplayedAlbums": MessageLookupByLibrary.simpleMessage("Unplayed"),
    "unplayedAlbumsNote": m162,
    "updatedAgo": m163,
    "use": MessageLookupByLibrary.simpleMessage("Use"),
    "useCoverOf": m164,
    "useOriginal": MessageLookupByLibrary.simpleMessage(
      "Use the original cover",
    ),
    "valueStars": m165,
    "valueTimesIn": m166,
    "viewCovers": MessageLookupByLibrary.simpleMessage("Covers"),
    "viewList": MessageLookupByLibrary.simpleMessage("List"),
    "viewOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "View on MusicBrainz",
    ),
    "viewWall": MessageLookupByLibrary.simpleMessage("Wall"),
    "volume": MessageLookupByLibrary.simpleMessage("Volume"),
    "volumeOf": m167,
    "weeks": MessageLookupByLibrary.simpleMessage("Weeks"),
    "whatRule": MessageLookupByLibrary.simpleMessage(
      "What should the rule look at?",
    ),
    "whichArtists": MessageLookupByLibrary.simpleMessage("Which artists"),
    "wordsBottom": MessageLookupByLibrary.simpleMessage("Bottom"),
    "wordsCentre": MessageLookupByLibrary.simpleMessage("Centre"),
    "wordsFont": MessageLookupByLibrary.simpleMessage("Letters"),
    "wordsHidden": MessageLookupByLibrary.simpleMessage("Hidden"),
    "wordsOnIt": MessageLookupByLibrary.simpleMessage("Words on the cover"),
    "wordsSize": MessageLookupByLibrary.simpleMessage("Size"),
    "wordsTab": MessageLookupByLibrary.simpleMessage("Words"),
    "wordsTop": MessageLookupByLibrary.simpleMessage("Top"),
    "wordsWhere": MessageLookupByLibrary.simpleMessage("Where"),
    "workedOutHere": MessageLookupByLibrary.simpleMessage(
      "Worked out on the phone from your file tags.",
    ),
    "yesterday": MessageLookupByLibrary.simpleMessage("yesterday"),
    "youMayLike": MessageLookupByLibrary.simpleMessage("You may also like"),
    "youPlayTheseMost": MessageLookupByLibrary.simpleMessage(
      "You play these most",
    ),
    "yourRating": MessageLookupByLibrary.simpleMessage("Your rating"),
  };
}
