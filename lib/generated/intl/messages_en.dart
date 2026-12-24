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

  static String m0(year) => "Active since ${year}";

  static String m1(count) =>
      "${Intl.plural(count, zero: 'Add', one: 'Add to 1 playlist', other: 'Add to ${count} playlists')}";

  static String m2(added, total, playlist) =>
      "${added} of ${total} songs added to ${playlist}";

  static String m3(songs, where) => "${songs} added to ${where}";

  static String m4(name) => "Added “${name}” to the queue";

  static String m5(count) =>
      "${Intl.plural(count, one: 'a day', other: '${count} days')}";

  static String m6(count) =>
      "${Intl.plural(count, one: 'a month', other: '${count} months')}";

  static String m7(count) =>
      "${Intl.plural(count, one: 'a week', other: '${count} weeks')}";

  static String m8(count) =>
      "${Intl.plural(count, one: '1 album', other: '${count} albums')}";

  static String m9(count) =>
      "${Intl.plural(count, one: '1 album in your library', other: '${count} albums in your library')}";

  static String m10(count, source) =>
      "${Intl.plural(count, one: '1 album on ${source}.', other: '${count} albums on ${source}.')}";

  static String m11(count) =>
      "${Intl.plural(count, one: '1 release', other: 'All ${count} releases')}";

  static String m12(count) =>
      "${Intl.plural(count, one: '1 song', other: 'All ${count} songs')}";

  static String m13(first, second) => "${first} and ${second}";

  static String m14(artist, year) => "${artist}, added ${year}";

  static String m15(count) =>
      "${Intl.plural(count, one: '1 artist', other: '${count} artists')}";

  static String m16(server, host) => "*${server}* at ${host}";

  static String m17(count) => "At least ${count} songs match now";

  static String m18(count) => "At most ${count} min";

  static String m19(count) =>
      "${Intl.plural(count, one: 'At most 1 song', other: 'At most ${count} songs')}";

  static String m20(name) => "Based on ${name}";

  static String m21(host) =>
      "${host} signed its own certificate, so nobody else can vouch for it. That’s normal at home. It isn’t in a café.";

  static String m22(host) =>
      "Rondo trusts ${host} from then on, even if its certificate changes.";

  static String m23(host) =>
      "${host} uses a certificate that this phone can’t check.";

  static String m24(how) => "Changes ${how}";

  static String m25(count) => "Checked ${count} songs…";

  static String m26(value) => "in the last ${value}";

  static String m27(value) => "not in the last ${value}";

  static String m28(field, value) => "${field}: ${value}";

  static String m29(value) => "over ${value}";

  static String m30(value) => "under ${value}";

  static String m31(count) =>
      "${Intl.plural(count, zero: 'Choose songs', other: '${count} chosen')}";

  static String m32(number) => "Colours ${number}";

  static String m33(name) => "Could not add “${name}”";

  static String m34(name, playlist) => "Could not add “${name}” to ${playlist}";

  static String m35(name) => "Could not start playing “${name}”";

  static String m36(failed, total) =>
      "Could not save ${failed} of ${total} albums";

  static String m37(name) => "Could not update “${name}”";

  static String m38(title, artist) => "${title}, ${artist}";

  static String m39(count) => "${count} days ago";

  static String m40(name) => "Delete ${name}?";

  static String m41(name) => "Did you mean *${name}*?";

  static String m42(number) => "Disc ${number}";

  static String m43(name) => "Move ${name}";

  static String m44(name) => "Edit the cover of ${name}";

  static String m45(name) => "Everything by ${name} is already on this phone";

  static String m46(amount) => "${amount} fans";

  static String m47(number) => "All ${number}";

  static String m48(year) => "First release here in ${year}";

  static String m49(name) => "Forget ${name}";

  static String m50(name) =>
      "From ${name}’s catalogue. Your search text was sent there. You can turn this off in Settings.";

  static String m51(date) =>
      "The saved songs stay as they were on ${date}, because this playlist changes every time you open it.";

  static String m52(count) =>
      "${Intl.plural(count, one: '1 genre', other: '${count} genres')}";

  static String m53(name) => "Nothing in ${name} here";

  static String m54(name) => "Lidarr gets every album it knows by ${name}.";

  static String m55(name) => "Get ${name}";

  static String m56(name) => "Lidarr will watch ${name} from now on";

  static String m57(folder) => "Goes to ${folder} on your server";

  static String m58(count) =>
      "${Intl.plural(count, two: 'Both play the same thing. Move the top slider and they change together.', other: 'They all play the same thing. Move the top slider and they change together.')}";

  static String m59(name) => "Group with ${name}";

  static String m60(quality) =>
      "Your server converts it to ${quality} on the way.";

  static String m61(count) => "${count} h ago";

  static String m62(hours, minutes) => "${hours} h ${minutes}";

  static String m63(time) => "In ${time}";

  static String m64(month) => "in ${month}";

  static String m65(year) => "in ${year}";

  static String m66(number) => "${number} in your library";

  static String m67(name) =>
      "“${name}” will change every time you open it, so its saved songs can’t follow. You can keep the ones that are on this phone now, or remove them.";

  static String m68(count) => "${count} of them make it into the list.";

  static String m69(when) => "last played ${when}";

  static String m70(name) => "Take ${name} out of the group";

  static String m71(count) =>
      "${Intl.plural(count, two: 'Lidarr found two versions. Pick the one you want.', other: 'Lidarr found ${count} versions. Pick the one you want.')}";

  static String m72(name) =>
      "Lidarr is watching for new albums by ${name} already.";

  static String m73(when) => "loved ${when}";

  static String m74(line) => "“${line}”";

  static String m75(line, time) => "“${line}” at ${time}";

  static String m76(name) => "Made by ${name}";

  static String m77(name, year) => "Made by ${name} in ${year}";

  static String m78(year) => "Made by you in ${year}";

  static String m79(count) =>
      "${Intl.plural(count, zero: 'No songs match now', one: '1 song matches now', other: '${count} songs match now')}";

  static String m80(count) => "${count} min ago";

  static String m81(time) => "${time} left";

  static String m82(value) => "${value} min";

  static String m83(minutes) => "${minutes} min";

  static String m84(count) =>
      "${Intl.plural(count, one: 'minute', other: 'minutes')}";

  static String m85(number) => "Missing ${number}";

  static String m86(number) => "Missing ${number}";

  static String m87(count) =>
      "${Intl.plural(count, one: '1 more album', other: '${count} more albums')}";

  static String m88(name) => "More from ${name}";

  static String m89(name) => "Move ${name}";

  static String m90(cast) =>
      "${Intl.select(cast, {'yes': 'No Cast or DLNA devices found on this network.', 'other': 'No DLNA devices found on this network.'})}";

  static String m91(name) =>
      "Your server hasn’t added ${name} yet. Try again in a few minutes.";

  static String m92(count, query, songs) =>
      "${Intl.plural(count, one: 'Nothing in 1 song matches “${query}”.', other: 'Nothing in ${songs} songs matches “${query}”.')}";

  static String m93(query) => "Nothing matches “${query}”.";

  static String m94(name) => "Nothing to add from “${name}”";

  static String m95(name) => "Nothing to play in “${name}”";

  static String m96(name) => "Nothing to play in “${name}”";

  static String m97(percent) => "On the way, ${percent} percent";

  static String m98(day) => "on ${day}";

  static String m99(source) => "Open on ${source}";

  static String m100(name) => "Options for ${name}";

  static String m101(what) => "Order ${what}";

  static String m102(count) =>
      "${Intl.plural(count, one: 'At most 1 song per artist', other: 'At most ${count} songs per artist')}";

  static String m103(count) =>
      "${Intl.plural(count, one: 'day', other: '${count} days')}";

  static String m104(count) =>
      "${Intl.plural(count, one: 'month', other: '${count} months')}";

  static String m105(count) =>
      "${Intl.plural(count, one: 'week', other: '${count} weeks')}";

  static String m106(name) => "Play ${name}";

  static String m107(count) =>
      "${Intl.plural(count, one: 'Play 1 song', other: 'Play ${count} songs')}";

  static String m108(count) =>
      "${Intl.plural(count, one: '1 playlist', other: '${count} playlists')}";

  static String m109(songs) => "${songs}, saved";

  static String m110(name) => "Preview ${name}";

  static String m111(low, high) => "${low} to ${high}";

  static String m112(name) => "Remove ${name} from this phone?";

  static String m113(song, time) => "Go on with ${song}, ${time}";

  static String m114(name) => "Resume ${name}";

  static String m115(period) => "added *more than ${period} ago*";

  static String m116(period) => "added *in the last ${period}*";

  static String m117(value) => "from albums with *${value}* in the title";

  static String m118(value) => "not from albums with *${value}* in the title";

  static String m119(value) => "on albums by *${value}*";

  static String m120(value) =>
      "on albums by someone with *${value}* in the name";

  static String m121(value) =>
      "not on albums by anyone with *${value}* in the name";

  static String m122(value) => "by someone with *${value}* in the name";

  static String m123(value) => "not by anyone with *${value}* in the name";

  static String m124(value) => "by *${value}*";

  static String m125(value) => "saved as *${value}*";

  static String m126(value) => "from *${value}*";

  static String m127(value) => "in *${value}*";

  static String m128(value) => "in genres with *${value}* in the name";

  static String m129(value) => "except genres with *${value}* in the name";

  static String m130(value) => "in the playlist *${value}*";

  static String m131(value) => "that last *${value} min*";

  static String m132(low, high) => "that last *${low} to ${high} min*";

  static String m133(list, last) => "${list} or ${last}";

  static String m134(value) => "*longer than ${value} min*";

  static String m135(value) => "not on albums by *${value}*";

  static String m136(value) => "not by *${value}*";

  static String m137(value) => "not saved as *${value}*";

  static String m138(value) => "not from *${value}*";

  static String m139(value) => "except *${value}*";

  static String m140(value) => "not in the playlist *${value}*";

  static String m141(period) => "*not played in the last ${period}*";

  static String m142(count) =>
      "${Intl.plural(count, zero: '*played 0 times*', one: '*played once*', other: '*played ${count} times*')}";

  static String m143(low, high) => "*played ${low} to ${high} times*";

  static String m144(period) => "played *in the last ${period}*";

  static String m145(count) =>
      "${Intl.plural(count, zero: '*played at least once*', one: '*played more than once*', other: '*played more than ${count} times*')}";

  static String m146(count) =>
      "${Intl.plural(count, one: '*never played*', other: '*played less than ${count} times*')}";

  static String m147(plays, period) => "${plays} here in the last ${period}";

  static String m148(value) => "rated *${value} stars*";

  static String m149(low, high) => "rated *${low} to ${high} stars*";

  static String m150(value) => "rated *more than ${value} stars*";

  static String m151(value) => "rated *less than ${value} stars*";

  static String m152(value) => "*shorter than ${value} min*";

  static String m153(value) => "with *${value}* in the title";

  static String m154(value) => "without *${value}* in the title";

  static String m155(value) => "called *${value}*";

  static String m156(value) => "from *after ${value}*";

  static String m157(value) => "from *before ${value}*";

  static String m158(low, high) => "from *${low} to ${high}*";

  static String m159(value) => "from *${value}*";

  static String m160(count) =>
      "${Intl.plural(count, one: 'Save the album', other: 'Save all ${count} albums')}";

  static String m161(albums, size) =>
      "${albums}, ${size}, will be saved on this phone.";

  static String m162(albums) => "${albums} will be saved on this phone.";

  static String m163(name) => "Save ${name}?";

  static String m164(count) =>
      "${Intl.plural(count, one: 'Save 1 new song', other: 'Save ${count} new songs')}";

  static String m165(name) => "Saved “${name}” to your server";

  static String m166(count) =>
      "${Intl.plural(count, one: 'Saving 1 album', other: 'Saving ${count} albums')}";

  static String m167(count) => "Filters, ${count}";

  static String m168(query) => "Search for “${query}” instead";

  static String m169(name) => "${name} is sent to Lidarr";

  static String m170(server) => "${server} server found";

  static String m171(number, count) => "Step ${number} of ${count}";

  static String m172(number) => "Picture ${number}";

  static String m173(what) => "Show ${what} as";

  static String m174(count) => "${count} min";

  static String m175(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m176(count) =>
      "${Intl.plural(count, one: 'song', other: 'songs')}";

  static String m177(query) => "Sounds like “${query}”";

  static String m178(name) => "Stop the preview of ${name}";

  static String m179(time) => "Stops at ${time}";

  static String m180(name) => "Switch library, now ${name}";

  static String m181(count) =>
      "${Intl.plural(count, zero: 'Not yet', one: 'Once', other: '${count} times')}";

  static String m182(index, count) => "Track ${index} of ${count}";

  static String m183(count) =>
      "${Intl.plural(count, one: '1 album you own and haven’t heard.', other: '${count} albums you own and haven’t heard.')}";

  static String m184(when, how) => "Checked ${when}, changes ${how}";

  static String m185(name) => "Use ${name}";

  static String m186(count) =>
      "${Intl.plural(count, one: '1 star', other: '${count} stars')}";

  static String m187(value, period) => "${value} in ${period}";

  static String m188(name) => "Volume of ${name}";

  static String m189(name) =>
      "Lidarr gets what ${name} releases from now on. Older albums stay as they are.";

  static String m190(when) => "arrived ${when}";

  static String m191(hours) => "about ${hours} h left";

  static String m192(name) => "Looking up the albums of ${name}";

  static String m193(minutes) => "about ${minutes} min left";

  static String m194(percent) => "${percent}%";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "aboutArtist": MessageLookupByLibrary.simpleMessage("About"),
    "aboutThisFile": MessageLookupByLibrary.simpleMessage("About this file"),
    "activeSince": m0,
    "addFavourite": MessageLookupByLibrary.simpleMessage("Add to favourites"),
    "addRuleFirst": MessageLookupByLibrary.simpleMessage(
      "Add a rule to see which songs match.",
    ),
    "addTo": MessageLookupByLibrary.simpleMessage("Add to"),
    "addToAPlaylist": MessageLookupByLibrary.simpleMessage("Add to a playlist"),
    "addToFavourites": MessageLookupByLibrary.simpleMessage(
      "Add to favourites",
    ),
    "addToPlaylists": m1,
    "addToQueue": MessageLookupByLibrary.simpleMessage("Add to queue"),
    "addedSomeToPlaylist": m2,
    "addedToPlaylists": m3,
    "addedToQueue": m4,
    "address": MessageLookupByLibrary.simpleMessage("Address"),
    "addressIncomplete": MessageLookupByLibrary.simpleMessage(
      "That address is incomplete. It should look like 192.168.1.10:4533 or music.example.com.",
    ),
    "agoDays": m5,
    "agoMonths": m6,
    "agoWeeks": m7,
    "albumArtistsOnly": MessageLookupByLibrary.simpleMessage("Album artists"),
    "albumCount": m8,
    "albumDidntLoad": MessageLookupByLibrary.simpleMessage(
      "This album didn’t load",
    ),
    "albumLabel": MessageLookupByLibrary.simpleMessage("Album"),
    "albumNotSaved": MessageLookupByLibrary.simpleMessage(
      "You’re offline and this album isn’t on this phone.",
    ),
    "albums": MessageLookupByLibrary.simpleMessage("Albums"),
    "albumsDidntLoad": MessageLookupByLibrary.simpleMessage(
      "The albums didn’t load",
    ),
    "albumsInLibrary": m9,
    "albumsOnSource": m10,
    "allAlbums": MessageLookupByLibrary.simpleMessage("All albums"),
    "allArtists": MessageLookupByLibrary.simpleMessage("All artists"),
    "allOf": MessageLookupByLibrary.simpleMessage("all"),
    "allReleases": m11,
    "allSongsCount": m12,
    "alreadyInHere": MessageLookupByLibrary.simpleMessage("Already in here"),
    "alsoInLibrary": MessageLookupByLibrary.simpleMessage(
      "Also in your library",
    ),
    "and": m13,
    "anyOf": MessageLookupByLibrary.simpleMessage("any"),
    "appearsOn": MessageLookupByLibrary.simpleMessage("Appears on"),
    "artistAdded": m14,
    "artistCount": m15,
    "artists": MessageLookupByLibrary.simpleMessage("Artists"),
    "askingAboutAlbum": MessageLookupByLibrary.simpleMessage(
      "Asking Lidarr about this album",
    ),
    "askingAboutArtist": MessageLookupByLibrary.simpleMessage(
      "Asking Lidarr about this artist",
    ),
    "atHost": m16,
    "atLeastMatchNow": m17,
    "atMost": MessageLookupByLibrary.simpleMessage("At most"),
    "atMostMinutes": m18,
    "atMostSongs": m19,
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "basedOn": m20,
    "byAlbum": MessageLookupByLibrary.simpleMessage("Album"),
    "byPlaysOnServer": MessageLookupByLibrary.simpleMessage(
      "by plays on your server",
    ),
    "byTitle": MessageLookupByLibrary.simpleMessage("Title"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "certificateExpired": MessageLookupByLibrary.simpleMessage("Expired"),
    "certificateFingerprint": MessageLookupByLibrary.simpleMessage(
      "Fingerprint",
    ),
    "certificateIssuer": MessageLookupByLibrary.simpleMessage("Issued by"),
    "certificateName": MessageLookupByLibrary.simpleMessage("Name"),
    "certificateSelfSigned": m21,
    "certificateTrusted": m22,
    "certificateUnknown": m23,
    "certificateValidUntil": MessageLookupByLibrary.simpleMessage(
      "Valid until",
    ),
    "change": MessageLookupByLibrary.simpleMessage("Change"),
    "changeFromHome": MessageLookupByLibrary.simpleMessage(
      "You can change this at any time from Home.",
    ),
    "changeRules": MessageLookupByLibrary.simpleMessage("Change the rules"),
    "changeView": MessageLookupByLibrary.simpleMessage("Change"),
    "changesHow": m24,
    "changesLabel": MessageLookupByLibrary.simpleMessage("Changes"),
    "checkConnection": MessageLookupByLibrary.simpleMessage(
      "Check the connection and try again.",
    ),
    "checkNow": MessageLookupByLibrary.simpleMessage("Check the rules now"),
    "checkedSongs": m25,
    "checking": MessageLookupByLibrary.simpleMessage("Checking your library…"),
    "chipInLast": m26,
    "chipNone": MessageLookupByLibrary.simpleMessage("none"),
    "chipNotInLast": m27,
    "chipOf": m28,
    "chipOver": m29,
    "chipUnder": m30,
    "choose": MessageLookupByLibrary.simpleMessage("Choose"),
    "chosenCount": m31,
    "clear": MessageLookupByLibrary.simpleMessage("Clear"),
    "clearAll": MessageLookupByLibrary.simpleMessage("Clear all"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closeLyrics": MessageLookupByLibrary.simpleMessage("Close lyrics"),
    "closePlayer": MessageLookupByLibrary.simpleMessage("Close player"),
    "closeSearch": MessageLookupByLibrary.simpleMessage("Close search"),
    "colourNumber": m32,
    "colourTab": MessageLookupByLibrary.simpleMessage("Colour"),
    "coloursOnIt": MessageLookupByLibrary.simpleMessage("Colours of the cover"),
    "connectLidarr": MessageLookupByLibrary.simpleMessage("Connect Lidarr"),
    "connectMyServer": MessageLookupByLibrary.simpleMessage(
      "Connect my server",
    ),
    "continueLabel": MessageLookupByLibrary.simpleMessage("Continue"),
    "copyTo": MessageLookupByLibrary.simpleMessage("Copy to"),
    "copyingToLibrary": MessageLookupByLibrary.simpleMessage(
      "Copying to your library…",
    ),
    "couldNotAdd": m33,
    "couldNotAddTo": m34,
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
    "couldNotPlay": m35,
    "couldNotSaveCover": MessageLookupByLibrary.simpleMessage(
      "Could not save the cover. Try again.",
    ),
    "couldNotSavePlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not save the playlist. Nothing here is lost, try again.",
    ),
    "couldNotSaveRules": MessageLookupByLibrary.simpleMessage(
      "Could not save. Try again.",
    ),
    "couldNotSaveSome": m36,
    "couldNotUpdate": m37,
    "coverOf": m38,
    "coverTitle": MessageLookupByLibrary.simpleMessage("Cover"),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "dateFavourite": MessageLookupByLibrary.simpleMessage("When you marked it"),
    "days": MessageLookupByLibrary.simpleMessage("Days"),
    "daysAgo": m39,
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteNamed": m40,
    "deleteRules": MessageLookupByLibrary.simpleMessage(
      "Its rules are deleted. The songs stay in your library.",
    ),
    "deleteRulesSaved": MessageLookupByLibrary.simpleMessage(
      "Its rules and its songs on this phone are deleted. The songs stay in your library.",
    ),
    "demoText": MessageLookupByLibrary.simpleMessage(
      "Navidrome runs a public demo with free music. Rondo can connect to it for you.",
    ),
    "didYouMean": m41,
    "didntWork": MessageLookupByLibrary.simpleMessage("That didn’t work"),
    "discNumber": m42,
    "discOther": MessageLookupByLibrary.simpleMessage("Other"),
    "discardChangesNote": MessageLookupByLibrary.simpleMessage(
      "Your changes to this playlist are lost.",
    ),
    "discardChangesTitle": MessageLookupByLibrary.simpleMessage(
      "Leave without saving?",
    ),
    "discography": MessageLookupByLibrary.simpleMessage("Discography"),
    "dismiss": MessageLookupByLibrary.simpleMessage("Dismiss"),
    "doYouUseOcto": MessageLookupByLibrary.simpleMessage("Do you use Octo?"),
    "done": MessageLookupByLibrary.simpleMessage("Done"),
    "dragToReorder": m43,
    "drawnPicture": MessageLookupByLibrary.simpleMessage("Drawn by Rondo"),
    "editCoverOf": m44,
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
    "everythingSaved": m45,
    "fansCount": m46,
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
    "filterAll": m47,
    "finishRules": MessageLookupByLibrary.simpleMessage(
      "Finish the rules in red to see which songs match.",
    ),
    "finishesEachSong": MessageLookupByLibrary.simpleMessage(
      "Finishes each song",
    ),
    "firstReleaseIn": m48,
    "folder": MessageLookupByLibrary.simpleMessage("Folder"),
    "forgetIt": MessageLookupByLibrary.simpleMessage("Forget it"),
    "forgetNamed": m49,
    "fourCovers": MessageLookupByLibrary.simpleMessage("Four covers together"),
    "fromCatalogue": m50,
    "fromNumber": MessageLookupByLibrary.simpleMessage("From"),
    "fromSongsHere": MessageLookupByLibrary.simpleMessage(
      "From songs in this playlist",
    ),
    "frozenDownload": m51,
    "genreCount": m52,
    "genreEmpty": m53,
    "genreEmptyNote": MessageLookupByLibrary.simpleMessage(
      "No album in this library has this genre.",
    ),
    "genres": MessageLookupByLibrary.simpleMessage("Genres"),
    "getAllNote": m54,
    "getEverything": MessageLookupByLibrary.simpleMessage("Get everything"),
    "getLabel": MessageLookupByLibrary.simpleMessage("Get"),
    "getNamed": m55,
    "getTheirNew": MessageLookupByLibrary.simpleMessage(
      "Get their new albums too",
    ),
    "getTheirNewNote": m56,
    "getThisAlbum": MessageLookupByLibrary.simpleMessage("Get this album"),
    "goOffline": MessageLookupByLibrary.simpleMessage("Go offline"),
    "goOnAnyway": MessageLookupByLibrary.simpleMessage("Go on anyway"),
    "goOnline": MessageLookupByLibrary.simpleMessage("Go online"),
    "goesTo": m57,
    "groupHint": m58,
    "groupOfRules": MessageLookupByLibrary.simpleMessage("Group of rules"),
    "groupWith": m59,
    "hearCopy": MessageLookupByLibrary.simpleMessage(
      "You hear a smaller copy.",
    ),
    "hearCopyHint": m60,
    "hearOriginal": MessageLookupByLibrary.simpleMessage(
      "You hear the original.",
    ),
    "hearOriginalHint": MessageLookupByLibrary.simpleMessage(
      "Rondo plays the file as it is, without converting it.",
    ),
    "hideLyrics": MessageLookupByLibrary.simpleMessage("Hide lyrics"),
    "hidePassword": MessageLookupByLibrary.simpleMessage("Hide password"),
    "hoursAgo": m61,
    "hoursMinutes": m62,
    "howOftenChanges": MessageLookupByLibrary.simpleMessage(
      "How often should it change?",
    ),
    "howYouListen": MessageLookupByLibrary.simpleMessage("How you listen"),
    "iconOnIt": MessageLookupByLibrary.simpleMessage("Icon"),
    "inMinutes": m63,
    "inMonth": m64,
    "inTheLyrics": MessageLookupByLibrary.simpleMessage("In the lyrics"),
    "inYear": m65,
    "inYourLibrary": MessageLookupByLibrary.simpleMessage("In your library"),
    "inYourLibraryCount": m66,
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
    "isThisYourServer": MessageLookupByLibrary.simpleMessage(
      "Is this your server?",
    ),
    "justLookAround": MessageLookupByLibrary.simpleMessage(
      "Just want to look around?",
    ),
    "justNow": MessageLookupByLibrary.simpleMessage("just now"),
    "keepAsPlaylist": MessageLookupByLibrary.simpleMessage("Keep as playlist"),
    "keepDownloadNote": m67,
    "keepDownloadTitle": MessageLookupByLibrary.simpleMessage(
      "Keep the saved songs?",
    ),
    "keepIt": MessageLookupByLibrary.simpleMessage("Keep it"),
    "keepOnHome": MessageLookupByLibrary.simpleMessage("Keep on Home"),
    "keepSaved": MessageLookupByLibrary.simpleMessage("Keep them"),
    "keepUpToDate": MessageLookupByLibrary.simpleMessage(
      "Keep themselves up to date",
    ),
    "keptOf": m68,
    "kindAlbum": MessageLookupByLibrary.simpleMessage("Album"),
    "kindArtist": MessageLookupByLibrary.simpleMessage("Artist"),
    "kindPlaylist": MessageLookupByLibrary.simpleMessage("Playlist"),
    "kindSong": MessageLookupByLibrary.simpleMessage("Song"),
    "lastPlayedWhen": m69,
    "latestRelease": MessageLookupByLibrary.simpleMessage("Latest release"),
    "leave": MessageLookupByLibrary.simpleMessage("Leave"),
    "leaveGroup": m70,
    "leaveOfflineMode": MessageLookupByLibrary.simpleMessage(
      "Leave offline mode",
    ),
    "letterIndex": MessageLookupByLibrary.simpleMessage("A to Z index"),
    "lidarrFoundOne": MessageLookupByLibrary.simpleMessage("Lidarr found it."),
    "lidarrFoundOthers": MessageLookupByLibrary.simpleMessage(
      "Lidarr isn’t sure. Pick the one you mean.",
    ),
    "lidarrFoundVersions": m71,
    "lidarrGetsIt": MessageLookupByLibrary.simpleMessage(
      "Lidarr is getting it already.",
    ),
    "lidarrHasIt": MessageLookupByLibrary.simpleMessage(
      "Lidarr has it already.",
    ),
    "lidarrNoFolder": MessageLookupByLibrary.simpleMessage(
      "Lidarr has no folder for music yet. Choose one in Lidarr first.",
    ),
    "lidarrNotConnected": MessageLookupByLibrary.simpleMessage(
      "Lidarr isn’t connected",
    ),
    "lidarrNotConnectedNote": MessageLookupByLibrary.simpleMessage(
      "Lidarr is a separate program that finds albums and puts them on your server. You need your own.",
    ),
    "lidarrSettings": MessageLookupByLibrary.simpleMessage("Lidarr settings"),
    "lidarrUnknownAlbum": MessageLookupByLibrary.simpleMessage(
      "Lidarr doesn’t know this album",
    ),
    "lidarrUnknownAlbumNote": MessageLookupByLibrary.simpleMessage(
      "It may be listed under another name on MusicBrainz. You can still keep it on your list.",
    ),
    "lidarrUnknownArtist": MessageLookupByLibrary.simpleMessage(
      "Lidarr doesn’t know this artist",
    ),
    "lidarrUnknownArtistNote": MessageLookupByLibrary.simpleMessage(
      "They may be listed under another name on MusicBrainz.",
    ),
    "lidarrWatches": MessageLookupByLibrary.simpleMessage(
      "Lidarr watches for them",
    ),
    "lidarrWatchesAlready": m72,
    "listNeedsConnection": MessageLookupByLibrary.simpleMessage(
      "You’re offline, and this list isn’t saved on this phone.",
    ),
    "loadFailed": MessageLookupByLibrary.simpleMessage("Couldn’t load this"),
    "loadFailedHint": MessageLookupByLibrary.simpleMessage(
      "The server didn’t answer. Try again.",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "logout": MessageLookupByLibrary.simpleMessage("Log out"),
    "lookLabel": MessageLookupByLibrary.simpleMessage("Look"),
    "lookingFor": MessageLookupByLibrary.simpleMessage("Looking for"),
    "lookingForDevices": MessageLookupByLibrary.simpleMessage(
      "Looking for devices",
    ),
    "lookingForLyrics": MessageLookupByLibrary.simpleMessage(
      "Looking for lyrics",
    ),
    "looksAroundWifi": MessageLookupByLibrary.simpleMessage(
      "Rondo looks around your Wi-Fi first.",
    ),
    "love": MessageLookupByLibrary.simpleMessage("Love"),
    "loved": MessageLookupByLibrary.simpleMessage("Loved"),
    "lovedWhen": m73,
    "lyricLine": m74,
    "lyricLineAt": m75,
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
    "madeBy": m76,
    "madeByIn": m77,
    "madeByYou": MessageLookupByLibrary.simpleMessage("Made by you"),
    "madeByYouIn": m78,
    "makeAMix": MessageLookupByLibrary.simpleMessage("Make a mix"),
    "matchNow": m79,
    "minutesAgo": m80,
    "minutesLabel": MessageLookupByLibrary.simpleMessage("Minutes"),
    "minutesLeft": m81,
    "minutesOf": m82,
    "minutesOnly": m83,
    "minutesWord": m84,
    "missingCount": m85,
    "missingReleases": m86,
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
    "moreAlbums": m87,
    "moreFrom": m88,
    "moreLabel": MessageLookupByLibrary.simpleMessage("More"),
    "moreOptions": MessageLookupByLibrary.simpleMessage("More options"),
    "mostPlayedLately": MessageLookupByLibrary.simpleMessage(
      "Most played in the last 30 days",
    ),
    "mostPlayedOnDeezer": MessageLookupByLibrary.simpleMessage(
      "most played on Deezer",
    ),
    "mostPopular": MessageLookupByLibrary.simpleMessage("Most popular"),
    "moveSong": m89,
    "mute": MessageLookupByLibrary.simpleMessage("Mute"),
    "nameLabel": MessageLookupByLibrary.simpleMessage("Name"),
    "needComputer": MessageLookupByLibrary.simpleMessage(
      "A computer that stays on",
    ),
    "needComputerText": MessageLookupByLibrary.simpleMessage(
      "An old laptop, a Raspberry Pi or a NAS. It holds your music files.",
    ),
    "needServer": MessageLookupByLibrary.simpleMessage("A music server on it"),
    "needServerText": MessageLookupByLibrary.simpleMessage(
      "Navidrome is free and what Rondo is tested with. Its website walks you through the setup.",
    ),
    "neverPlayedRow": MessageLookupByLibrary.simpleMessage("never played"),
    "newPlaylist": MessageLookupByLibrary.simpleMessage("New playlist"),
    "newRulesPlaylist": MessageLookupByLibrary.simpleMessage("New playlist"),
    "new_": MessageLookupByLibrary.simpleMessage("New"),
    "newestReleases": MessageLookupByLibrary.simpleMessage("Newest first"),
    "nextTrack": MessageLookupByLibrary.simpleMessage("Next track"),
    "nextUp": MessageLookupByLibrary.simpleMessage("Next up"),
    "noDevices": m90,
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
    "noServerYet": MessageLookupByLibrary.simpleMessage(
      "I don’t have a server yet",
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
    "noStop": MessageLookupByLibrary.simpleMessage("No, stop"),
    "notInLibrary": MessageLookupByLibrary.simpleMessage("Not in library"),
    "notInLibraryHint": MessageLookupByLibrary.simpleMessage(
      "This item is not hosted in your Navidrome library. It streams on demand.",
    ),
    "notInLibraryYet": MessageLookupByLibrary.simpleMessage(
      "Not in your library yet",
    ),
    "notInYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Not in your library",
    ),
    "notInYourLibraryDot": MessageLookupByLibrary.simpleMessage(
      "Not in your library.",
    ),
    "notOffline": MessageLookupByLibrary.simpleMessage("Not available offline"),
    "notOnServerYet": m91,
    "nothingAdded": MessageLookupByLibrary.simpleMessage("Nothing added"),
    "nothingAnsweredHere": MessageLookupByLibrary.simpleMessage(
      "Nothing answered at this address.",
    ),
    "nothingFound": MessageLookupByLibrary.simpleMessage("Nothing found."),
    "nothingHere": MessageLookupByLibrary.simpleMessage("Nothing here"),
    "nothingInSongs": m92,
    "nothingMatches": m93,
    "nothingMatchesFilter": MessageLookupByLibrary.simpleMessage(
      "Nothing in your library fits. Change what the list shows.",
    ),
    "nothingOnTheWay": MessageLookupByLibrary.simpleMessage(
      "Nothing on the way",
    ),
    "nothingOnTheWayNote": MessageLookupByLibrary.simpleMessage(
      "Albums you ask for or remember show up here.",
    ),
    "nothingPlayedLately": MessageLookupByLibrary.simpleMessage(
      "Nothing played in the last 30 days",
    ),
    "nothingToAdd": m94,
    "nothingToPlay": m95,
    "nothingToPlayIn": m96,
    "number": MessageLookupByLibrary.simpleMessage("Number"),
    "octoAddress": MessageLookupByLibrary.simpleMessage("Octo address"),
    "octoAnswered": MessageLookupByLibrary.simpleMessage("Octo answered"),
    "octoAnsweredText": MessageLookupByLibrary.simpleMessage(
      "Missing songs now play like any other",
    ),
    "octoExplained": MessageLookupByLibrary.simpleMessage(
      "Octo runs next to your server and plays songs you don’t own yet. Skip this if you don’t use it.",
    ),
    "octoPasswordRefused": MessageLookupByLibrary.simpleMessage(
      "Octo didn’t accept your saved sign-in. Type your server password once more.",
    ),
    "octoSameLogin": MessageLookupByLibrary.simpleMessage(
      "Signs in with the same name and password as your music server.",
    ),
    "octoTipHttps": MessageLookupByLibrary.simpleMessage(
      "The address has to start with https.",
    ),
    "octoTipLater": MessageLookupByLibrary.simpleMessage(
      "You can add it later in Settings, Connections.",
    ),
    "octoTipOwnAddress": MessageLookupByLibrary.simpleMessage(
      "Use Octo’s own address, not Navidrome’s.",
    ),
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
    "onTheWay": MessageLookupByLibrary.simpleMessage("On the way"),
    "onTheWayNote": MessageLookupByLibrary.simpleMessage(
      "What you asked for, and where it is.",
    ),
    "onTheWayPercent": m97,
    "onThisPhone": MessageLookupByLibrary.simpleMessage("On this phone"),
    "onWeekday": m98,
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
    "openMusicBrainz": MessageLookupByLibrary.simpleMessage("Open MusicBrainz"),
    "openMyLibrary": MessageLookupByLibrary.simpleMessage("Open my library"),
    "openNavidrome": MessageLookupByLibrary.simpleMessage("Open navidrome.org"),
    "openOnSource": m99,
    "openPlayer": MessageLookupByLibrary.simpleMessage("Open player"),
    "optionsFor": m100,
    "orStopAfter": MessageLookupByLibrary.simpleMessage("Or stop after"),
    "orStopAt": MessageLookupByLibrary.simpleMessage("Or stop at"),
    "orTypeAddress": MessageLookupByLibrary.simpleMessage(
      "Or type the address",
    ),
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
    "orderOf": m101,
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
    "passwordForgotten": MessageLookupByLibrary.simpleMessage(
      "Forgotten it? You can only reset it on the server itself.",
    ),
    "passwordKept": MessageLookupByLibrary.simpleMessage(
      "Kept in Android’s secure storage and sent only to your server.",
    ),
    "passwordRefused": MessageLookupByLibrary.simpleMessage(
      "Your server didn’t accept that name and password.",
    ),
    "pause": MessageLookupByLibrary.simpleMessage("Pause"),
    "perAlbum": MessageLookupByLibrary.simpleMessage("per album"),
    "perArtist": m102,
    "perSong": MessageLookupByLibrary.simpleMessage("per song"),
    "periodDays": m103,
    "periodMonths": m104,
    "periodWeeks": m105,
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
    "playNamed": m106,
    "playNext": MessageLookupByLibrary.simpleMessage("Play next"),
    "playOn": MessageLookupByLibrary.simpleMessage("Play on"),
    "playOnDevice": MessageLookupByLibrary.simpleMessage(
      "Play on another device",
    ),
    "playPopular": MessageLookupByLibrary.simpleMessage("Play popular tracks"),
    "playSomeMusic": MessageLookupByLibrary.simpleMessage(
      "Play some music and it turns up here.",
    ),
    "playSongsCount": m107,
    "playSongsLikeThis": MessageLookupByLibrary.simpleMessage(
      "Play songs like this",
    ),
    "playTheLot": MessageLookupByLibrary.simpleMessage("Play the lot"),
    "playedThroughOcto": MessageLookupByLibrary.simpleMessage(
      "played through Octo",
    ),
    "playingFromAlbum": MessageLookupByLibrary.simpleMessage(
      "Playing from album",
    ),
    "playingHere": MessageLookupByLibrary.simpleMessage("Playing here"),
    "playingNow": MessageLookupByLibrary.simpleMessage("Playing now"),
    "playingNowRow": MessageLookupByLibrary.simpleMessage("playing now"),
    "playingOn": MessageLookupByLibrary.simpleMessage("Playing on"),
    "playlistCount": m108,
    "playlistNameHint": MessageLookupByLibrary.simpleMessage("Rainy commute"),
    "playlistOrder": MessageLookupByLibrary.simpleMessage("Playlist order"),
    "playlistSaved": m109,
    "playlists": MessageLookupByLibrary.simpleMessage("Playlists"),
    "playsFromOcto": MessageLookupByLibrary.simpleMessage(
      "Octo, not in your library",
    ),
    "playsFromPhone": MessageLookupByLibrary.simpleMessage(
      "This phone, saved copy",
    ),
    "playsFromServer": MessageLookupByLibrary.simpleMessage("Your server"),
    "popularTracks": MessageLookupByLibrary.simpleMessage("Popular tracks"),
    "previewNamed": m110,
    "previewsOnly": MessageLookupByLibrary.simpleMessage("30-second previews"),
    "previousTrack": MessageLookupByLibrary.simpleMessage("Previous track"),
    "quality": MessageLookupByLibrary.simpleMessage("Quality"),
    "queue": MessageLookupByLibrary.simpleMessage("Queue"),
    "quickConnect": MessageLookupByLibrary.simpleMessage("Quick Connect"),
    "rangeOf": m111,
    "readLess": MessageLookupByLibrary.simpleMessage("Read less"),
    "readMore": MessageLookupByLibrary.simpleMessage("Read more"),
    "readThisAs": MessageLookupByLibrary.simpleMessage("Rondo read this as"),
    "recentlyOpened": MessageLookupByLibrary.simpleMessage("Recently opened"),
    "rememberIt": MessageLookupByLibrary.simpleMessage("Remember it"),
    "rememberedForLater": MessageLookupByLibrary.simpleMessage(
      "Remembered for later",
    ),
    "rememberedIt": MessageLookupByLibrary.simpleMessage("Remembered"),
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
    "removeSongFromPhone": m112,
    "repeat": MessageLookupByLibrary.simpleMessage("Repeat"),
    "resumeAt": m113,
    "resumeItem": m114,
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "reverseOrder": MessageLookupByLibrary.simpleMessage(
      "Turn the order around",
    ),
    "rule": MessageLookupByLibrary.simpleMessage("Rule"),
    "ruleAddedBefore": m115,
    "ruleAddedInLast": m116,
    "ruleAlbumHas": m117,
    "ruleAlbumHasNot": m118,
    "ruleAlbumsBy": m119,
    "ruleAlbumsByHas": m120,
    "ruleAlbumsByHasNot": m121,
    "ruleAnd": MessageLookupByLibrary.simpleMessage(" and "),
    "ruleArtistHas": m122,
    "ruleArtistHasNot": m123,
    "ruleBy": m124,
    "ruleCycle": MessageLookupByLibrary.simpleMessage(
      "A playlist in these rules already uses this one.",
    ),
    "ruleEverPlayed": MessageLookupByLibrary.simpleMessage("*played before*"),
    "ruleFavourite": MessageLookupByLibrary.simpleMessage(
      "*you marked as favourite*",
    ),
    "ruleFormat": m125,
    "ruleFrom": m126,
    "ruleGenre": m127,
    "ruleGenreHas": m128,
    "ruleGenreHasNot": m129,
    "ruleHasAddedDate": MessageLookupByLibrary.simpleMessage(
      "*with a date added*",
    ),
    "ruleHasRating": MessageLookupByLibrary.simpleMessage("*with a rating*"),
    "ruleHasYear": MessageLookupByLibrary.simpleMessage("*with a year*"),
    "ruleInPlaylist": m130,
    "ruleLasts": m131,
    "ruleLastsBetween": m132,
    "ruleListOr": m133,
    "ruleLonger": m134,
    "ruleLoud": MessageLookupByLibrary.simpleMessage("that are *loud*"),
    "ruleNeverPlayed": MessageLookupByLibrary.simpleMessage("*never played*"),
    "ruleNoAddedDate": MessageLookupByLibrary.simpleMessage(
      "*without a date added*",
    ),
    "ruleNoGenre": MessageLookupByLibrary.simpleMessage("*without a genre*"),
    "ruleNoYear": MessageLookupByLibrary.simpleMessage("*without a year*"),
    "ruleNotAlbumsBy": m135,
    "ruleNotBy": m136,
    "ruleNotFavourite": MessageLookupByLibrary.simpleMessage(
      "*not among your favourites*",
    ),
    "ruleNotFormat": m137,
    "ruleNotFrom": m138,
    "ruleNotGenre": m139,
    "ruleNotInPlaylist": m140,
    "ruleNotPlayedInLast": m141,
    "ruleNotRated": MessageLookupByLibrary.simpleMessage("*without a rating*"),
    "ruleOr": MessageLookupByLibrary.simpleMessage(" or "),
    "rulePlayed": m142,
    "rulePlayedBetween": m143,
    "rulePlayedInLast": m144,
    "rulePlayedOver": m145,
    "rulePlayedUnder": m146,
    "rulePlaysHere": m147,
    "ruleQuiet": MessageLookupByLibrary.simpleMessage("that are *quiet*"),
    "ruleRated": m148,
    "ruleRatedBetween": m149,
    "ruleRatedOver": m150,
    "ruleRatedUnder": m151,
    "ruleShorter": m152,
    "ruleSongs": MessageLookupByLibrary.simpleMessage("Songs"),
    "ruleTitleHas": m153,
    "ruleTitleHasNot": m154,
    "ruleTitleIs": m155,
    "ruleUnfinished": MessageLookupByLibrary.simpleMessage(
      "*a rule that isn’t finished*",
    ),
    "ruleYearAfter": m156,
    "ruleYearBefore": m157,
    "ruleYearBetween": m158,
    "ruleYearIs": m159,
    "rulesIncomplete": MessageLookupByLibrary.simpleMessage(
      "Some rules aren’t finished.",
    ),
    "rulesTruncated": MessageLookupByLibrary.simpleMessage(
      "These rules cover a large part of the library, so only part of it was checked. A narrower rule helps.",
    ),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveAllAlbums": m160,
    "saveArtistNote": m161,
    "saveArtistNoteNoSize": m162,
    "saveArtistTitle": m163,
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
    "saveNewSongs": m164,
    "saveOnThisPhone": MessageLookupByLibrary.simpleMessage(
      "Save on this phone",
    ),
    "saved": MessageLookupByLibrary.simpleMessage("Saved"),
    "savedOnThisPhone": MessageLookupByLibrary.simpleMessage(
      "Saved on this phone",
    ),
    "savedServers": MessageLookupByLibrary.simpleMessage("Servers you’ve used"),
    "savedStillPlays": MessageLookupByLibrary.simpleMessage(
      "What’s on this phone still plays",
    ),
    "savedToServer": m165,
    "savingAlbums": m166,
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
    "searchFiltersOn": m167,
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
    "searchWordsInstead": m168,
    "seeAll": MessageLookupByLibrary.simpleMessage("See all"),
    "selectLibrary": MessageLookupByLibrary.simpleMessage("Select Library"),
    "sendToLidarr": MessageLookupByLibrary.simpleMessage("Send to Lidarr"),
    "sentToLidarr": m169,
    "serverFound": m170,
    "serverPassword": MessageLookupByLibrary.simpleMessage("Server password"),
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
    "setupStep": m171,
    "shapeNumber": m172,
    "showAs": m173,
    "showPassword": MessageLookupByLibrary.simpleMessage("Show password"),
    "shuffle": MessageLookupByLibrary.simpleMessage("Shuffle"),
    "shuffleAll": MessageLookupByLibrary.simpleMessage("Shuffle all"),
    "shuffleEverything": MessageLookupByLibrary.simpleMessage(
      "Shuffle everything",
    ),
    "shufflePopular": MessageLookupByLibrary.simpleMessage(
      "Shuffle popular tracks",
    ),
    "shuffleShapes": MessageLookupByLibrary.simpleMessage("Another one"),
    "signIn": MessageLookupByLibrary.simpleMessage("Sign in"),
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
    "skipForNow": MessageLookupByLibrary.simpleMessage("Skip for now"),
    "sleep": MessageLookupByLibrary.simpleMessage("Sleep"),
    "sleepAmount": MessageLookupByLibrary.simpleMessage("Amount"),
    "sleepClock": MessageLookupByLibrary.simpleMessage("Clock"),
    "sleepMinutes": m174,
    "sleepSongs": MessageLookupByLibrary.simpleMessage("Songs"),
    "sleepTime": MessageLookupByLibrary.simpleMessage("Time"),
    "sleepTracks": MessageLookupByLibrary.simpleMessage("Tracks"),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Something went wrong. Try again.",
    ),
    "songCount": m175,
    "songOptions": MessageLookupByLibrary.simpleMessage("Song options"),
    "songs": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsLabel": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsPerArtist": MessageLookupByLibrary.simpleMessage("Songs per artist"),
    "songsThatMatch": MessageLookupByLibrary.simpleMessage("Songs that match"),
    "songsWord": m176,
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
    "soundsLike": m177,
    "speakerGroup": MessageLookupByLibrary.simpleMessage("Speaker group"),
    "stageArrived": MessageLookupByLibrary.simpleMessage("In your library"),
    "stageAsked": MessageLookupByLibrary.simpleMessage("Asked"),
    "stageDownloading": MessageLookupByLibrary.simpleMessage("Downloading"),
    "stageFound": MessageLookupByLibrary.simpleMessage("Found"),
    "starsChoice": MessageLookupByLibrary.simpleMessage("Stars"),
    "startFrom": MessageLookupByLibrary.simpleMessage("Start from"),
    "startTimer": MessageLookupByLibrary.simpleMessage("Start timer"),
    "stay": MessageLookupByLibrary.simpleMessage("Stay"),
    "stillLooking": MessageLookupByLibrary.simpleMessage("Still looking"),
    "stillNothing": MessageLookupByLibrary.simpleMessage("Still nothing?"),
    "stopIn": MessageLookupByLibrary.simpleMessage("Stop in"),
    "stopPreviewNamed": m178,
    "stopSaving": MessageLookupByLibrary.simpleMessage("Stop saving"),
    "stopTimer": MessageLookupByLibrary.simpleMessage("Stop timer"),
    "stopWatching": MessageLookupByLibrary.simpleMessage("Stop watching"),
    "stopsAt": m179,
    "switchLibrary": m180,
    "switchServer": MessageLookupByLibrary.simpleMessage("Switch server"),
    "tabHome": MessageLookupByLibrary.simpleMessage("Home"),
    "tabLibrary": MessageLookupByLibrary.simpleMessage("Library"),
    "tabSearch": MessageLookupByLibrary.simpleMessage("Search"),
    "takeOffHome": MessageLookupByLibrary.simpleMessage("Take off Home"),
    "takeOffList": MessageLookupByLibrary.simpleMessage("Take off this list"),
    "takeOffToSeeMore": MessageLookupByLibrary.simpleMessage(
      "Take something off to see more.",
    ),
    "takeOut": MessageLookupByLibrary.simpleMessage("Take out"),
    "takenOut": MessageLookupByLibrary.simpleMessage(
      "Taken out of the playlist",
    ),
    "testAndConnect": MessageLookupByLibrary.simpleMessage("Test and connect"),
    "text": MessageLookupByLibrary.simpleMessage("Text"),
    "theFile": MessageLookupByLibrary.simpleMessage("The file"),
    "theSong": MessageLookupByLibrary.simpleMessage("The song"),
    "thisDevice": MessageLookupByLibrary.simpleMessage("This device"),
    "thisPhone": MessageLookupByLibrary.simpleMessage("This phone"),
    "thisTablet": MessageLookupByLibrary.simpleMessage("This tablet"),
    "timePeriod": MessageLookupByLibrary.simpleMessage("How long"),
    "timesPlayed": m181,
    "tipHttpAndHttps": MessageLookupByLibrary.simpleMessage(
      "Try both http and https.",
    ),
    "tipOpenInBrowser": MessageLookupByLibrary.simpleMessage(
      "Open the address in a browser on this phone.",
    ),
    "tipSameWifi": MessageLookupByLibrary.simpleMessage(
      "Check the phone is on the same Wi-Fi as the server.",
    ),
    "titleLabel": MessageLookupByLibrary.simpleMessage("Title"),
    "toNumber": MessageLookupByLibrary.simpleMessage("To"),
    "toTheTop": MessageLookupByLibrary.simpleMessage("To the top"),
    "today": MessageLookupByLibrary.simpleMessage("today"),
    "together": MessageLookupByLibrary.simpleMessage("Together"),
    "trackOfCount": m182,
    "tryAgain": MessageLookupByLibrary.simpleMessage("Try again"),
    "tryAnotherWord": MessageLookupByLibrary.simpleMessage("Try another word."),
    "tryTheDemo": MessageLookupByLibrary.simpleMessage("Try the demo"),
    "typeSongs": MessageLookupByLibrary.simpleMessage("How many songs?"),
    "ungroup": MessageLookupByLibrary.simpleMessage("Ungroup"),
    "unmute": MessageLookupByLibrary.simpleMessage("Unmute"),
    "unplayedAlbums": MessageLookupByLibrary.simpleMessage("Unplayed"),
    "unplayedAlbumsNote": m183,
    "updatedAgo": m184,
    "use": MessageLookupByLibrary.simpleMessage("Use"),
    "useCoverOf": m185,
    "useOriginal": MessageLookupByLibrary.simpleMessage(
      "Use the original cover",
    ),
    "userName": MessageLookupByLibrary.simpleMessage("User name"),
    "userNameNeeded": MessageLookupByLibrary.simpleMessage(
      "Type your user name.",
    ),
    "valueStars": m186,
    "valueTimesIn": m187,
    "viewCovers": MessageLookupByLibrary.simpleMessage("Covers"),
    "viewList": MessageLookupByLibrary.simpleMessage("List"),
    "viewOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "View on MusicBrainz",
    ),
    "viewWall": MessageLookupByLibrary.simpleMessage("Wall"),
    "volume": MessageLookupByLibrary.simpleMessage("Volume"),
    "volumeOf": m188,
    "watchArtist": MessageLookupByLibrary.simpleMessage("Watch"),
    "watchNote": m189,
    "watchTheirNew": MessageLookupByLibrary.simpleMessage(
      "Get their new albums",
    ),
    "watchingArtist": MessageLookupByLibrary.simpleMessage("Watching"),
    "wayArrived": m190,
    "wayAskedNow": MessageLookupByLibrary.simpleMessage("asked just now"),
    "wayHoursLeft": m191,
    "wayListing": m192,
    "wayMinutesLeft": m193,
    "wayNothingYet": MessageLookupByLibrary.simpleMessage("Nothing found yet"),
    "wayPercent": m194,
    "wayProblem": MessageLookupByLibrary.simpleMessage(
      "Stopped. Have a look in Lidarr.",
    ),
    "wayWaiting": MessageLookupByLibrary.simpleMessage("waiting to start"),
    "weeks": MessageLookupByLibrary.simpleMessage("Weeks"),
    "welcomeText": MessageLookupByLibrary.simpleMessage(
      "Rondo plays the library on your own server: Navidrome, or anything that speaks Subsonic.",
    ),
    "welcomeTitle": MessageLookupByLibrary.simpleMessage(
      "Your music, on your phone.",
    ),
    "whatRule": MessageLookupByLibrary.simpleMessage(
      "What should the rule look at?",
    ),
    "whatShouldRondoShow": MessageLookupByLibrary.simpleMessage(
      "What should Rondo show?",
    ),
    "whereMusicLives": MessageLookupByLibrary.simpleMessage(
      "Where does your music live?",
    ),
    "whichArtists": MessageLookupByLibrary.simpleMessage("Which artists"),
    "whosListening": MessageLookupByLibrary.simpleMessage("Who’s listening?"),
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
    "yesItsMine": MessageLookupByLibrary.simpleMessage("Yes, it’s mine"),
    "yesterday": MessageLookupByLibrary.simpleMessage("yesterday"),
    "youMayLike": MessageLookupByLibrary.simpleMessage("You may also like"),
    "youNeedTwoThings": MessageLookupByLibrary.simpleMessage(
      "You’ll need two things",
    ),
    "youPlayTheseMost": MessageLookupByLibrary.simpleMessage(
      "You play these most",
    ),
    "yourRating": MessageLookupByLibrary.simpleMessage("Your rating"),
  };
}
