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

  static String m16(number) => "At home, answers in ${number} ms";

  static String m17(server, host) => "*${server}* at ${host}";

  static String m18(count) => "At least ${count} songs match now";

  static String m19(count) => "At most ${count} min";

  static String m20(count) =>
      "${Intl.plural(count, one: 'At most 1 song', other: 'At most ${count} songs')}";

  static String m21(number) => "Away from home, answers in ${number} ms";

  static String m22(name) => "Based on ${name}";

  static String m23(host) =>
      "${host} signed its own certificate, so nobody else can vouch for it. That’s normal at home. It isn’t in a café.";

  static String m24(host) =>
      "Rondo trusts ${host} from then on, even if its certificate changes.";

  static String m25(host) =>
      "${host} uses a certificate that this phone can’t check.";

  static String m26(how) => "Changes ${how}";

  static String m27(count) => "Checked ${count} songs…";

  static String m28(value) => "in the last ${value}";

  static String m29(value) => "not in the last ${value}";

  static String m30(field, value) => "${field}: ${value}";

  static String m31(value) => "over ${value}";

  static String m32(value) => "under ${value}";

  static String m33(count) =>
      "${Intl.plural(count, zero: 'Choose songs', other: '${count} chosen')}";

  static String m34(size, count) =>
      "Frees ${size}. The ${Intl.plural(count, one: 'song', other: '${count} songs')} you saved stay where they are.";

  static String m35(size) => "Frees ${size}.";

  static String m36(number) => "Colours ${number}";

  static String m37(name) => "Connect ${name}";

  static String m38(name) => "Connected as ${name}";

  static String m39(count) => "Connected, ${count} on the way";

  static String m40(name) => "Could not add “${name}”";

  static String m41(name, playlist) => "Could not add “${name}” to ${playlist}";

  static String m42(name) => "Could not start playing “${name}”";

  static String m43(failed, total) =>
      "Could not save ${failed} of ${total} albums";

  static String m44(name) => "Could not update “${name}”";

  static String m45(title, artist) => "${title}, ${artist}";

  static String m46(count) => "${count} days ago";

  static String m47(name) => "Delete ${name}?";

  static String m48(name) => "Did you mean *${name}*?";

  static String m49(number) => "Disc ${number}";

  static String m50(percent, size) => "Downloading, ${percent} % of ${size}";

  static String m51(version) => "Downloading Rondo ${version}";

  static String m52(name) => "Move ${name}";

  static String m53(name) => "Edit the cover of ${name}";

  static String m54(number) => "Every ${number} minutes";

  static String m55(name) => "Everything by ${name} is already on this phone";

  static String m56(amount) => "${amount} fans";

  static String m57(number) => "All ${number}";

  static String m58(year) => "First release here in ${year}";

  static String m59(name) => "Forget ${name}";

  static String m60(name) =>
      "From ${name}’s catalogue. Your search text was sent there. You can turn this off in Settings.";

  static String m61(date) =>
      "The saved songs stay as they were on ${date}, because this playlist changes every time you open it.";

  static String m62(count) =>
      "${Intl.plural(count, one: '1 genre', other: '${count} genres')}";

  static String m63(name) => "Nothing in ${name} here";

  static String m64(name) => "Lidarr gets every album it knows by ${name}.";

  static String m65(name) => "Get ${name}";

  static String m66(name) => "Lidarr will watch ${name} from now on";

  static String m67(folder) => "Goes to ${folder} on your server";

  static String m68(count) =>
      "${Intl.plural(count, two: 'Both play the same thing. Move the top slider and they change together.', other: 'They all play the same thing. Move the top slider and they change together.')}";

  static String m69(name) => "Group with ${name}";

  static String m70(quality) =>
      "Your server converts it to ${quality} on the way.";

  static String m71(count) => "${count} h ago";

  static String m72(hours, minutes) => "${hours} h ${minutes}";

  static String m73(time) => "In ${time}";

  static String m74(month) => "in ${month}";

  static String m75(where) => "${where}, in use now";

  static String m76(year) => "in ${year}";

  static String m77(number) => "${number} in your library";

  static String m78(name) =>
      "“${name}” will change every time you open it, so its saved songs can’t follow. You can keep the ones that are on this phone now, or remove them.";

  static String m79(count) => "${count} of them make it into the list.";

  static String m80(used, limit) => "${used} of ${limit}";

  static String m81(used) => "${used}, and nothing new is kept";

  static String m82(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m83(when) => "last played ${when}";

  static String m84(name) => "Take ${name} out of the group";

  static String m85(count, size) =>
      "${Intl.plural(count, one: '1 song saved from it (${size}) leaves this phone.', other: '${count} songs saved from it (${size}) leave this phone.')} Nothing on the server changes.";

  static String m86(count) =>
      "${Intl.plural(count, two: 'Lidarr found two versions. Pick the one you want.', other: 'Lidarr found ${count} versions. Pick the one you want.')}";

  static String m87(name) =>
      "Lidarr is watching for new albums by ${name} already.";

  static String m88(name) => "Log out of ${name}?";

  static String m89(colours, font) => "${colours}, ${font}";

  static String m90(when) => "loved ${when}";

  static String m91(line) => "“${line}”";

  static String m92(line, time) => "“${line}” at ${time}";

  static String m93(name) => "Made by ${name}";

  static String m94(name, year) => "Made by ${name} in ${year}";

  static String m95(year) => "Made by you in ${year}";

  static String m96(count) =>
      "${Intl.plural(count, zero: 'No songs match now', one: '1 song matches now', other: '${count} songs match now')}";

  static String m97(count) => "${count} min ago";

  static String m98(time) => "${time} left";

  static String m99(number) => "${number} minutes";

  static String m100(value) => "${value} min";

  static String m101(minutes) => "${minutes} min";

  static String m102(count) =>
      "${Intl.plural(count, one: 'minute', other: 'minutes')}";

  static String m103(number) => "Missing ${number}";

  static String m104(number) => "Missing ${number}";

  static String m105(count) =>
      "${Intl.plural(count, one: '1 more album', other: '${count} more albums')}";

  static String m106(name) => "More from ${name}";

  static String m107(name) => "Move ${name}";

  static String m108(number) =>
      "${number} minutes ahead, so gaps in signal don’t matter";

  static String m109(cast) =>
      "${Intl.select(cast, {'yes': 'No Cast or DLNA devices found on this network.', 'other': 'No DLNA devices found on this network.'})}";

  static String m110(name) =>
      "Your server hasn’t added ${name} yet. Try again in a few minutes.";

  static String m111(query) => "Nothing in Settings is called “${query}”.";

  static String m112(count, query, songs) =>
      "${Intl.plural(count, one: 'Nothing in 1 song matches “${query}”.', other: 'Nothing in ${songs} songs matches “${query}”.')}";

  static String m113(query) => "Nothing matches “${query}”.";

  static String m114(name) => "Nothing to add from “${name}”";

  static String m115(name) => "Nothing to play in “${name}”";

  static String m116(name) => "Nothing to play in “${name}”";

  static String m117(percent) => "On the way, ${percent} percent";

  static String m118(size) => "${size} on this phone";

  static String m119(day) => "on ${day}";

  static String m120(name) =>
      "You’re offline and ${name} isn’t saved here. Rondo can save it the next time you’re home.";

  static String m121(name) =>
      "You’re offline and ${name} isn’t saved here. Rondo saves it the next time you’re home.";

  static String m122(source) => "Open on ${source}";

  static String m123(name) => "Options for ${name}";

  static String m124(name) => "Options for ${name}";

  static String m125(what) => "Order ${what}";

  static String m126(count) =>
      "${Intl.plural(count, one: 'At most 1 song per artist', other: 'At most ${count} songs per artist')}";

  static String m127(count) =>
      "${Intl.plural(count, one: 'day', other: '${count} days')}";

  static String m128(count) =>
      "${Intl.plural(count, one: 'month', other: '${count} months')}";

  static String m129(count) =>
      "${Intl.plural(count, one: 'week', other: '${count} weeks')}";

  static String m130(name) => "Play ${name}";

  static String m131(count) =>
      "${Intl.plural(count, one: 'Play 1 song', other: 'Play ${count} songs')}";

  static String m132(size, when) => "${size}, played ${when}";

  static String m133(count) =>
      "${Intl.plural(count, one: '1 playlist', other: '${count} playlists')}";

  static String m134(songs) => "${songs}, saved";

  static String m135(name) => "Preview ${name}";

  static String m136(wifi, mobile) => "${wifi} on Wi-Fi, ${mobile} outside";

  static String m137(rate, size) => "${rate} kbps, about ${size} MB an hour";

  static String m138(quality) => "${quality} everywhere";

  static String m139(low, high) => "${low} to ${high}";

  static String m140(number) => "Reached it. Same library, ${number} ms.";

  static String m141(name) => "Remove ${name} from this phone?";

  static String m142(song, time) => "Go on with ${song}, ${time}";

  static String m143(name) => "Resume ${name}";

  static String m144(period) => "added *more than ${period} ago*";

  static String m145(period) => "added *in the last ${period}*";

  static String m146(value) => "from albums with *${value}* in the title";

  static String m147(value) => "not from albums with *${value}* in the title";

  static String m148(value) => "on albums by *${value}*";

  static String m149(value) =>
      "on albums by someone with *${value}* in the name";

  static String m150(value) =>
      "not on albums by anyone with *${value}* in the name";

  static String m151(value) => "by someone with *${value}* in the name";

  static String m152(value) => "not by anyone with *${value}* in the name";

  static String m153(value) => "by *${value}*";

  static String m154(value) => "saved as *${value}*";

  static String m155(value) => "from *${value}*";

  static String m156(value) => "in *${value}*";

  static String m157(value) => "in genres with *${value}* in the name";

  static String m158(value) => "except genres with *${value}* in the name";

  static String m159(value) => "in the playlist *${value}*";

  static String m160(value) => "that last *${value} min*";

  static String m161(low, high) => "that last *${low} to ${high} min*";

  static String m162(list, last) => "${list} or ${last}";

  static String m163(value) => "*longer than ${value} min*";

  static String m164(value) => "not on albums by *${value}*";

  static String m165(value) => "not by *${value}*";

  static String m166(value) => "not saved as *${value}*";

  static String m167(value) => "not from *${value}*";

  static String m168(value) => "except *${value}*";

  static String m169(value) => "not in the playlist *${value}*";

  static String m170(period) => "*not played in the last ${period}*";

  static String m171(count) =>
      "${Intl.plural(count, zero: '*played 0 times*', one: '*played once*', other: '*played ${count} times*')}";

  static String m172(low, high) => "*played ${low} to ${high} times*";

  static String m173(period) => "played *in the last ${period}*";

  static String m174(count) =>
      "${Intl.plural(count, zero: '*played at least once*', one: '*played more than once*', other: '*played more than ${count} times*')}";

  static String m175(count) =>
      "${Intl.plural(count, one: '*never played*', other: '*played less than ${count} times*')}";

  static String m176(plays, period) => "${plays} here in the last ${period}";

  static String m177(value) => "rated *${value} stars*";

  static String m178(low, high) => "rated *${low} to ${high} stars*";

  static String m179(value) => "rated *more than ${value} stars*";

  static String m180(value) => "rated *less than ${value} stars*";

  static String m181(value) => "*shorter than ${value} min*";

  static String m182(value) => "with *${value}* in the title";

  static String m183(value) => "without *${value}* in the title";

  static String m184(value) => "called *${value}*";

  static String m185(value) => "from *after ${value}*";

  static String m186(value) => "from *before ${value}*";

  static String m187(low, high) => "from *${low} to ${high}*";

  static String m188(value) => "from *${value}*";

  static String m189(count) =>
      "${Intl.plural(count, one: 'Save the album', other: 'Save all ${count} albums')}";

  static String m190(albums, size) =>
      "${albums}, ${size}, will be saved on this phone.";

  static String m191(albums) => "${albums} will be saved on this phone.";

  static String m192(name) => "Save ${name}?";

  static String m193(count) =>
      "${Intl.plural(count, one: 'Save 1 new song', other: 'Save ${count} new songs')}";

  static String m194(name) => "Saving ${name} now";

  static String m195(name) => "Saved “${name}” to your server";

  static String m196(count) =>
      "${Intl.plural(count, one: 'Saving 1 album', other: 'Saving ${count} albums')}";

  static String m197(count) => "Filters, ${count}";

  static String m198(query) => "Search for “${query}” instead";

  static String m199(name) => "${name} is sent to Lidarr";

  static String m200(type, address, number) =>
      "${type}, ${address}, answers in ${number} ms";

  static String m201(type, address) => "${type}, ${address}";

  static String m202(user, type) => "${user}, ${type}";

  static String m203(server) => "${server} server found";

  static String m204(number, count) => "Step ${number} of ${count}";

  static String m205(number) => "Picture ${number}";

  static String m206(what) => "Show ${what} as";

  static String m207(count) => "${count} min";

  static String m208(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m209(count) =>
      "${Intl.plural(count, one: 'song', other: 'songs')}";

  static String m210(query) => "Sounds like “${query}”";

  static String m211(name) => "Stop the preview of ${name}";

  static String m212(time) => "Stops at ${time}";

  static String m213(name) => "Switch library, now ${name}";

  static String m214(what) => "${what}, not connected";

  static String m215(what) => "${what}, off";

  static String m216(count) =>
      "${Intl.plural(count, zero: 'Not yet', one: 'Once', other: '${count} times')}";

  static String m217(index, count) => "Track ${index} of ${count}";

  static String m218(count) =>
      "${Intl.plural(count, one: '1 album you own and haven’t heard.', other: '${count} albums you own and haven’t heard.')}";

  static String m219(size) => "Up to ${size}";

  static String m220(size) =>
      "${size}. Installs over this version and keeps your downloads, servers and queue. The music stops while it installs.";

  static String m221(when, how) => "Checked ${when}, changes ${how}";

  static String m222(version) => "Updating to Rondo ${version}";

  static String m223(name) => "Use ${name}";

  static String m224(count) =>
      "${Intl.plural(count, one: '1 star', other: '${count} stars')}";

  static String m225(value, period) => "${value} in ${period}";

  static String m226(version, build) => "${version}, build ${build}";

  static String m227(version) => "Version ${version}";

  static String m228(version) => "Rondo ${version} is ready";

  static String m229(name) => "Volume of ${name}";

  static String m230(name) => "${name} wants your password again";

  static String m231(name) =>
      "Lidarr gets what ${name} releases from now on. Older albums stay as they are.";

  static String m232(when) => "arrived ${when}";

  static String m233(hours) => "about ${hours} h left";

  static String m234(name) => "Looking up the albums of ${name}";

  static String m235(minutes) => "about ${minutes} min left";

  static String m236(percent) => "${percent}%";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "aboutArtist": MessageLookupByLibrary.simpleMessage("About"),
    "aboutThisFile": MessageLookupByLibrary.simpleMessage("About this file"),
    "activeSince": m0,
    "addAServer": MessageLookupByLibrary.simpleMessage("Add a server"),
    "addAwayAddress": MessageLookupByLibrary.simpleMessage(
      "Add an address for away",
    ),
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
    "addressEmpty": MessageLookupByLibrary.simpleMessage(
      "Type the address of the server.",
    ),
    "addressIncomplete": MessageLookupByLibrary.simpleMessage(
      "That address is incomplete. It should look like 192.168.1.10:4533 or music.example.com.",
    ),
    "addressOther": MessageLookupByLibrary.simpleMessage(
      "That address answers as a different server.",
    ),
    "addressSilent": MessageLookupByLibrary.simpleMessage(
      "That address did not answer.",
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
    "always": MessageLookupByLibrary.simpleMessage("Always"),
    "and": m13,
    "anyOf": MessageLookupByLibrary.simpleMessage("any"),
    "apiAddress": MessageLookupByLibrary.simpleMessage("API address"),
    "apiKey": MessageLookupByLibrary.simpleMessage("API key"),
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
    "asksLrclib": MessageLookupByLibrary.simpleMessage("Asks LRCLIB"),
    "atHome": MessageLookupByLibrary.simpleMessage("At home"),
    "atHomeAnswers": m16,
    "atHost": m17,
    "atLeastMatchNow": m18,
    "atMost": MessageLookupByLibrary.simpleMessage("At most"),
    "atMostMinutes": m19,
    "atMostSongs": m20,
    "awayAnswers": m21,
    "awayFromHome": MessageLookupByLibrary.simpleMessage("Away from home"),
    "awayText": MessageLookupByLibrary.simpleMessage(
      "A second way to the same server: Tailscale, WireGuard or a public address.",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "basedOn": m22,
    "blurHard": MessageLookupByLibrary.simpleMessage("Strong"),
    "blurMedium": MessageLookupByLibrary.simpleMessage("Medium"),
    "blurOff": MessageLookupByLibrary.simpleMessage("None"),
    "byAlbum": MessageLookupByLibrary.simpleMessage("Album"),
    "byPlaysOnServer": MessageLookupByLibrary.simpleMessage(
      "by plays on your server",
    ),
    "byTitle": MessageLookupByLibrary.simpleMessage("Title"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancelDownload": MessageLookupByLibrary.simpleMessage(
      "Cancel the download",
    ),
    "cantReachServer": MessageLookupByLibrary.simpleMessage(
      "Can’t reach your server",
    ),
    "cantReachServerText": MessageLookupByLibrary.simpleMessage(
      "It didn’t answer. Maybe it’s asleep, or you’re out of signal. What’s on this phone still plays.",
    ),
    "cantReachServerTwoText": MessageLookupByLibrary.simpleMessage(
      "It didn’t answer at home or away. Maybe it’s asleep, or you’re out of signal. What’s on this phone still plays.",
    ),
    "certificateExpired": MessageLookupByLibrary.simpleMessage("Expired"),
    "certificateFingerprint": MessageLookupByLibrary.simpleMessage(
      "Fingerprint",
    ),
    "certificateIssuer": MessageLookupByLibrary.simpleMessage("Issued by"),
    "certificateName": MessageLookupByLibrary.simpleMessage("Name"),
    "certificateSelfSigned": m23,
    "certificateTrusted": m24,
    "certificateUnknown": m25,
    "certificateValidUntil": MessageLookupByLibrary.simpleMessage(
      "Valid until",
    ),
    "change": MessageLookupByLibrary.simpleMessage("Change"),
    "changeAwayAddress": MessageLookupByLibrary.simpleMessage(
      "Change the away address",
    ),
    "changeFromHome": MessageLookupByLibrary.simpleMessage(
      "You can change this at any time from Home.",
    ),
    "changeHomeAddress": MessageLookupByLibrary.simpleMessage(
      "Change the home address",
    ),
    "changeRules": MessageLookupByLibrary.simpleMessage("Change the rules"),
    "changeView": MessageLookupByLibrary.simpleMessage("Change"),
    "changesHow": m26,
    "changesLabel": MessageLookupByLibrary.simpleMessage("Changes"),
    "check": MessageLookupByLibrary.simpleMessage("Check"),
    "checkConnection": MessageLookupByLibrary.simpleMessage(
      "Check the connection and try again.",
    ),
    "checkNow": MessageLookupByLibrary.simpleMessage("Check the rules now"),
    "checkedSongs": m27,
    "checking": MessageLookupByLibrary.simpleMessage("Checking your library…"),
    "chipInLast": m28,
    "chipNone": MessageLookupByLibrary.simpleMessage("none"),
    "chipNotInLast": m29,
    "chipOf": m30,
    "chipOver": m31,
    "chipUnder": m32,
    "choose": MessageLookupByLibrary.simpleMessage("Choose"),
    "chosenCount": m33,
    "clear": MessageLookupByLibrary.simpleMessage("Clear"),
    "clearAll": MessageLookupByLibrary.simpleMessage("Clear all"),
    "clearCovers": MessageLookupByLibrary.simpleMessage("Clear covers"),
    "clearCoversQuestion": MessageLookupByLibrary.simpleMessage(
      "Clear the covers?",
    ),
    "clearKept": MessageLookupByLibrary.simpleMessage("Clear all"),
    "clearRecentListening": MessageLookupByLibrary.simpleMessage(
      "Clear recent listening",
    ),
    "clearRecentQuestion": MessageLookupByLibrary.simpleMessage(
      "Clear recent listening?",
    ),
    "clearRecentText": m34,
    "clearRecentTextNone": m35,
    "clearSearch": MessageLookupByLibrary.simpleMessage("Clear search"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closeLyrics": MessageLookupByLibrary.simpleMessage("Close lyrics"),
    "closePlayer": MessageLookupByLibrary.simpleMessage("Close player"),
    "closeSearch": MessageLookupByLibrary.simpleMessage("Close search"),
    "colourNumber": m36,
    "colourTab": MessageLookupByLibrary.simpleMessage("Colour"),
    "coloursFromCover": MessageLookupByLibrary.simpleMessage(
      "Colours from the cover of what plays",
    ),
    "coloursOnIt": MessageLookupByLibrary.simpleMessage("Colours of the cover"),
    "connect": MessageLookupByLibrary.simpleMessage("Connect"),
    "connectLidarr": MessageLookupByLibrary.simpleMessage("Connect Lidarr"),
    "connectMyServer": MessageLookupByLibrary.simpleMessage(
      "Connect my server",
    ),
    "connectService": m37,
    "connected": MessageLookupByLibrary.simpleMessage("Connected"),
    "connectedAs": m38,
    "connectedOnTheWay": m39,
    "connections": MessageLookupByLibrary.simpleMessage("Connections"),
    "connectionsNote": MessageLookupByLibrary.simpleMessage(
      "All optional. Rondo works fully without any of them.",
    ),
    "connectionsSummary": MessageLookupByLibrary.simpleMessage(
      "Octo, Lidarr, ListenBrainz and more",
    ),
    "continueLabel": MessageLookupByLibrary.simpleMessage("Continue"),
    "convertsBeforeSaving": MessageLookupByLibrary.simpleMessage(
      "Your server converts before saving. Counts for what you save from now on.",
    ),
    "convertsOnTheFly": MessageLookupByLibrary.simpleMessage(
      "Your server converts on the fly. The files themselves never change. Counts from the next song.",
    ),
    "copyTo": MessageLookupByLibrary.simpleMessage("Copy to"),
    "copyingToLibrary": MessageLookupByLibrary.simpleMessage(
      "Copying to your library…",
    ),
    "couldNotAdd": m40,
    "couldNotAddTo": m41,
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
    "couldNotPlay": m42,
    "couldNotSaveCover": MessageLookupByLibrary.simpleMessage(
      "Could not save the cover. Try again.",
    ),
    "couldNotSavePlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not save the playlist. Nothing here is lost, try again.",
    ),
    "couldNotSaveRules": MessageLookupByLibrary.simpleMessage(
      "Could not save. Try again.",
    ),
    "couldNotSaveSome": m43,
    "couldNotUpdate": m44,
    "countsWhatYouPlay": MessageLookupByLibrary.simpleMessage(
      "Counts what you play",
    ),
    "coverOf": m45,
    "coverTitle": MessageLookupByLibrary.simpleMessage("Cover"),
    "covers": MessageLookupByLibrary.simpleMessage("Covers"),
    "coversCleared": MessageLookupByLibrary.simpleMessage(
      "The covers are cleared",
    ),
    "coversLoadAgain": MessageLookupByLibrary.simpleMessage(
      "They load again as you browse",
    ),
    "create": MessageLookupByLibrary.simpleMessage("Create"),
    "cutConfirm": MessageLookupByLibrary.simpleMessage("Cut it"),
    "cutEverything": MessageLookupByLibrary.simpleMessage(
      "Cut everything but my server",
    ),
    "cutQuestion": MessageLookupByLibrary.simpleMessage(
      "Cut everything but your server?",
    ),
    "cutText": MessageLookupByLibrary.simpleMessage(
      "Search beyond your library, previews, lyrics from LRCLIB, Octo, Lidarr, counting on ListenBrainz and Last.fm, artist pictures, moving covers and looking for new versions all stop. Nothing you connected is forgotten.",
    ),
    "dateFavourite": MessageLookupByLibrary.simpleMessage("When you marked it"),
    "days": MessageLookupByLibrary.simpleMessage("Days"),
    "daysAgo": m46,
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteNamed": m47,
    "deleteRules": MessageLookupByLibrary.simpleMessage(
      "Its rules are deleted. The songs stay in your library.",
    ),
    "deleteRulesSaved": MessageLookupByLibrary.simpleMessage(
      "Its rules and its songs on this phone are deleted. The songs stay in your library.",
    ),
    "demoText": MessageLookupByLibrary.simpleMessage(
      "Navidrome runs a public demo with free music. Rondo can connect to it for you.",
    ),
    "didYouMean": m48,
    "didntWork": MessageLookupByLibrary.simpleMessage("That didn’t work"),
    "discNumber": m49,
    "discOther": MessageLookupByLibrary.simpleMessage("Other"),
    "discardChangesNote": MessageLookupByLibrary.simpleMessage(
      "Your changes to this playlist are lost.",
    ),
    "discardChangesTitle": MessageLookupByLibrary.simpleMessage(
      "Leave without saving?",
    ),
    "discography": MessageLookupByLibrary.simpleMessage("Discography"),
    "disconnect": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "dismiss": MessageLookupByLibrary.simpleMessage("Dismiss"),
    "doYouUseOcto": MessageLookupByLibrary.simpleMessage("Do you use Octo?"),
    "done": MessageLookupByLibrary.simpleMessage("Done"),
    "dontSave": MessageLookupByLibrary.simpleMessage("Don’t save it"),
    "downloadingUpdate": m50,
    "downloadingVersion": m51,
    "dragToReorder": m52,
    "drawnPicture": MessageLookupByLibrary.simpleMessage("Drawn by Rondo"),
    "editCoverOf": m53,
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
    "evenOutNote": MessageLookupByLibrary.simpleMessage(
      "Per album keeps quiet songs quiet inside an album. Uses ReplayGain from your files, on this phone only, not when casting.",
    ),
    "evenOutVolume": MessageLookupByLibrary.simpleMessage(
      "Even out the volume",
    ),
    "everyDay": MessageLookupByLibrary.simpleMessage("every day"),
    "everyDayLabel": MessageLookupByLibrary.simpleMessage("Every day"),
    "everyMinute": MessageLookupByLibrary.simpleMessage("Every minute"),
    "everyMinutes": m54,
    "everyTimeYouOpen": MessageLookupByLibrary.simpleMessage(
      "every time you open it",
    ),
    "everyTimeYouOpenIt": MessageLookupByLibrary.simpleMessage(
      "Every time you open it",
    ),
    "everyWeek": MessageLookupByLibrary.simpleMessage("every week"),
    "everyWeekLabel": MessageLookupByLibrary.simpleMessage("Every week"),
    "everythingCut": MessageLookupByLibrary.simpleMessage(
      "Only your server hears from Rondo",
    ),
    "everythingSaved": m55,
    "fanartText": MessageLookupByLibrary.simpleMessage(
      "Shows a picture behind artists. Needs your own project key from fanart.tv. A personal key is optional and shows new pictures sooner.",
    ),
    "fansCount": m56,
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
    "fileGone": MessageLookupByLibrary.simpleMessage("The file is gone"),
    "fileLoudness": MessageLookupByLibrary.simpleMessage("Loudness"),
    "fileOnServer": MessageLookupByLibrary.simpleMessage("On your server"),
    "filePlayed": MessageLookupByLibrary.simpleMessage("Played"),
    "filePlaysFrom": MessageLookupByLibrary.simpleMessage(
      "Where it plays from",
    ),
    "fileSize": MessageLookupByLibrary.simpleMessage("Size"),
    "filterAll": m57,
    "findMissingLyrics": MessageLookupByLibrary.simpleMessage(
      "Find missing lyrics",
    ),
    "findsAlbumsYouWant": MessageLookupByLibrary.simpleMessage(
      "Finds albums you ask for",
    ),
    "finishRules": MessageLookupByLibrary.simpleMessage(
      "Finish the rules in red to see which songs match.",
    ),
    "finishesEachSong": MessageLookupByLibrary.simpleMessage(
      "Finishes each song",
    ),
    "firstReleaseIn": m58,
    "folder": MessageLookupByLibrary.simpleMessage("Folder"),
    "forgetIt": MessageLookupByLibrary.simpleMessage("Forget it"),
    "forgetNamed": m59,
    "forkOf": MessageLookupByLibrary.simpleMessage(
      "A fork of JellyBox Player, AGPL-3.0",
    ),
    "fourCovers": MessageLookupByLibrary.simpleMessage("Four covers together"),
    "fromCatalogue": m60,
    "fromNumber": MessageLookupByLibrary.simpleMessage("From"),
    "fromSongsHere": MessageLookupByLibrary.simpleMessage(
      "From songs in this playlist",
    ),
    "frozenDownload": m61,
    "fullListNote": MessageLookupByLibrary.simpleMessage(
      "No analytics, no crash reports, no account. This is the full list.",
    ),
    "genreCount": m62,
    "genreEmpty": m63,
    "genreEmptyNote": MessageLookupByLibrary.simpleMessage(
      "No album in this library has this genre.",
    ),
    "genres": MessageLookupByLibrary.simpleMessage("Genres"),
    "getAllNote": m64,
    "getEverything": MessageLookupByLibrary.simpleMessage("Get everything"),
    "getFanartKeys": MessageLookupByLibrary.simpleMessage(
      "Get keys on fanart.tv",
    ),
    "getLabel": MessageLookupByLibrary.simpleMessage("Get"),
    "getNamed": m65,
    "getTheirNew": MessageLookupByLibrary.simpleMessage(
      "Get their new albums too",
    ),
    "getTheirNewNote": m66,
    "getThisAlbum": MessageLookupByLibrary.simpleMessage("Get this album"),
    "getToken": MessageLookupByLibrary.simpleMessage(
      "Get your token on listenbrainz.org",
    ),
    "glowAroundPlaying": MessageLookupByLibrary.simpleMessage(
      "Glow around what plays",
    ),
    "goOffline": MessageLookupByLibrary.simpleMessage("Go offline"),
    "goOnAnyway": MessageLookupByLibrary.simpleMessage("Go on anyway"),
    "goOnline": MessageLookupByLibrary.simpleMessage("Go online"),
    "goesTo": m67,
    "gotIt": MessageLookupByLibrary.simpleMessage("Got it"),
    "groupHint": m68,
    "groupOfRules": MessageLookupByLibrary.simpleMessage("Group of rules"),
    "groupWith": m69,
    "hearCopy": MessageLookupByLibrary.simpleMessage(
      "You hear a smaller copy.",
    ),
    "hearCopyHint": m70,
    "hearOriginal": MessageLookupByLibrary.simpleMessage(
      "You hear the original.",
    ),
    "hearOriginalHint": MessageLookupByLibrary.simpleMessage(
      "Rondo plays the file as it is, without converting it.",
    ),
    "hideLyrics": MessageLookupByLibrary.simpleMessage("Hide lyrics"),
    "hidePassword": MessageLookupByLibrary.simpleMessage("Hide password"),
    "homeAddress": MessageLookupByLibrary.simpleMessage("Home address"),
    "homeAddressText": MessageLookupByLibrary.simpleMessage(
      "The main address of this server. Change it when the server moved; you stay signed in.",
    ),
    "homeRefreshed": MessageLookupByLibrary.simpleMessage("Home is up to date"),
    "homeSection": MessageLookupByLibrary.simpleMessage("Home"),
    "homeSettingsBrowse": MessageLookupByLibrary.simpleMessage("Library"),
    "homeSummary": MessageLookupByLibrary.simpleMessage(
      "What shows up on Home",
    ),
    "hoursAgo": m71,
    "hoursMinutes": m72,
    "howFarAhead": MessageLookupByLibrary.simpleMessage("How far ahead"),
    "howOftenChanges": MessageLookupByLibrary.simpleMessage(
      "How often should it change?",
    ),
    "howYouListen": MessageLookupByLibrary.simpleMessage("How you listen"),
    "iconOnIt": MessageLookupByLibrary.simpleMessage("Icon"),
    "inMinutes": m73,
    "inMonth": m74,
    "inTheLyrics": MessageLookupByLibrary.simpleMessage("In the lyrics"),
    "inUseNow": m75,
    "inYear": m76,
    "inYourLibrary": MessageLookupByLibrary.simpleMessage("In your library"),
    "inYourLibraryCount": m77,
    "infinitePlayback": MessageLookupByLibrary.simpleMessage(
      "Infinite playback",
    ),
    "infinitePlaybackHint": MessageLookupByLibrary.simpleMessage(
      "Keeps going with songs that fit",
    ),
    "infinitePlaybackText": MessageLookupByLibrary.simpleMessage(
      "Songs that fit, when the queue runs out",
    ),
    "installing": MessageLookupByLibrary.simpleMessage("Installing"),
    "installingUpdate": MessageLookupByLibrary.simpleMessage(
      "Installing. Rondo closes to finish the update.",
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
    "keepDownloadNote": m78,
    "keepDownloadTitle": MessageLookupByLibrary.simpleMessage(
      "Keep the saved songs?",
    ),
    "keepIt": MessageLookupByLibrary.simpleMessage("Keep it"),
    "keepNothing": MessageLookupByLibrary.simpleMessage("Keep nothing"),
    "keepOnHome": MessageLookupByLibrary.simpleMessage("Keep on Home"),
    "keepSaved": MessageLookupByLibrary.simpleMessage("Keep them"),
    "keepScreenOn": MessageLookupByLibrary.simpleMessage("Keep the screen on"),
    "keepUpToDate": MessageLookupByLibrary.simpleMessage(
      "Keep themselves up to date",
    ),
    "keptOf": m79,
    "keptOfLimit": m80,
    "keptOff": m81,
    "keptSongs": m82,
    "kindAlbum": MessageLookupByLibrary.simpleMessage("Album"),
    "kindArtist": MessageLookupByLibrary.simpleMessage("Artist"),
    "kindPlaylist": MessageLookupByLibrary.simpleMessage("Playlist"),
    "kindSong": MessageLookupByLibrary.simpleMessage("Song"),
    "landscapeMotion": MessageLookupByLibrary.simpleMessage(
      "Motion of the landscape player",
    ),
    "lastFmAllow": MessageLookupByLibrary.simpleMessage(
      "Allow Rondo on the page that opened, then come back and tap Done.",
    ),
    "lastFmText": MessageLookupByLibrary.simpleMessage(
      "Needs an API key and shared secret of your own. Leave the callback address and homepage empty when you make them. Rondo then opens last.fm so you can allow it to count what you play.",
    ),
    "lastPlayedWhen": m83,
    "later": MessageLookupByLibrary.simpleMessage("Later"),
    "latestRelease": MessageLookupByLibrary.simpleMessage("Latest release"),
    "launcherIcon": MessageLookupByLibrary.simpleMessage("Launcher icon"),
    "launcherIconNote": MessageLookupByLibrary.simpleMessage(
      "Changes after you leave the app.",
    ),
    "learnFromListening": MessageLookupByLibrary.simpleMessage(
      "Learn from my listening",
    ),
    "learnFromListeningText": MessageLookupByLibrary.simpleMessage(
      "Infinite playback and the mixes follow what you play, like and skip. Worked out on this phone.",
    ),
    "leave": MessageLookupByLibrary.simpleMessage("Leave"),
    "leaveGroup": m84,
    "leaveOfflineMode": MessageLookupByLibrary.simpleMessage(
      "Leave offline mode",
    ),
    "leavesThisPhone": m85,
    "letCoversMove": MessageLookupByLibrary.simpleMessage("Let covers move"),
    "letterIndex": MessageLookupByLibrary.simpleMessage("A to Z index"),
    "letters": MessageLookupByLibrary.simpleMessage("Letters"),
    "lettersBesideLists": MessageLookupByLibrary.simpleMessage(
      "Letters beside sorted lists",
    ),
    "librariesOnServer": MessageLookupByLibrary.simpleMessage(
      "Libraries on this server",
    ),
    "libraryOpensOn": MessageLookupByLibrary.simpleMessage("Library opens on"),
    "licences": MessageLookupByLibrary.simpleMessage("Licences"),
    "lidarrFolder": MessageLookupByLibrary.simpleMessage("Folder"),
    "lidarrFoundOne": MessageLookupByLibrary.simpleMessage("Lidarr found it."),
    "lidarrFoundOthers": MessageLookupByLibrary.simpleMessage(
      "Lidarr isn’t sure. Pick the one you mean.",
    ),
    "lidarrFoundVersions": m86,
    "lidarrGetsIt": MessageLookupByLibrary.simpleMessage(
      "Lidarr is getting it already.",
    ),
    "lidarrHasIt": MessageLookupByLibrary.simpleMessage(
      "Lidarr has it already.",
    ),
    "lidarrKeepsKey": MessageLookupByLibrary.simpleMessage(
      "Rondo keeps only the API key, never your password.",
    ),
    "lidarrKeyText": MessageLookupByLibrary.simpleMessage(
      "The API key is under Settings, General in Lidarr.",
    ),
    "lidarrMetadata": MessageLookupByLibrary.simpleMessage("Metadata profile"),
    "lidarrNoFolder": MessageLookupByLibrary.simpleMessage(
      "Lidarr has no folder for music yet. Choose one in Lidarr first.",
    ),
    "lidarrNotConnected": MessageLookupByLibrary.simpleMessage(
      "Lidarr isn’t connected",
    ),
    "lidarrNotConnectedNote": MessageLookupByLibrary.simpleMessage(
      "Lidarr is a separate program that finds albums and puts them on your server. You need your own.",
    ),
    "lidarrQuality": MessageLookupByLibrary.simpleMessage("Quality profile"),
    "lidarrReadFailed": MessageLookupByLibrary.simpleMessage(
      "Lidarr’s settings can’t be read right now.",
    ),
    "lidarrReading": MessageLookupByLibrary.simpleMessage(
      "Reading Lidarr’s settings",
    ),
    "lidarrSearchNow": MessageLookupByLibrary.simpleMessage(
      "Look for new requests right away",
    ),
    "lidarrSettings": MessageLookupByLibrary.simpleMessage("Lidarr settings"),
    "lidarrShowGet": MessageLookupByLibrary.simpleMessage(
      "Show “Get this album”",
    ),
    "lidarrText": MessageLookupByLibrary.simpleMessage(
      "Lidarr finds albums you ask for and puts them on your server. Sign in like you do on its own page.",
    ),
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
    "lidarrWatchesAlready": m87,
    "likeTheColours": MessageLookupByLibrary.simpleMessage("Like the colours"),
    "listNeedsConnection": MessageLookupByLibrary.simpleMessage(
      "You’re offline, and this list isn’t saved on this phone.",
    ),
    "listenBrainzText": MessageLookupByLibrary.simpleMessage(
      "Counts what you play and picks music for you. Paste the user token from your ListenBrainz settings.",
    ),
    "listeningStats": MessageLookupByLibrary.simpleMessage("Listening stats"),
    "listeningStatsText": MessageLookupByLibrary.simpleMessage(
      "Top artists, albums and songs",
    ),
    "loadFailed": MessageLookupByLibrary.simpleMessage("Couldn’t load this"),
    "loadFailedHint": MessageLookupByLibrary.simpleMessage(
      "The server didn’t answer. Try again.",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "logOutEverywhere": MessageLookupByLibrary.simpleMessage(
      "Log out of every server",
    ),
    "logOutEverywhereQuestion": MessageLookupByLibrary.simpleMessage(
      "Log out of every server?",
    ),
    "logOutEverywhereText": MessageLookupByLibrary.simpleMessage(
      "Your settings go back to how they came. Saved songs stay on this phone for when you sign in again. Nothing on the server changes.",
    ),
    "logOutKeepSongs": MessageLookupByLibrary.simpleMessage(
      "Log out, but keep saved songs",
    ),
    "logOutOf": m88,
    "logOutQuestion": MessageLookupByLibrary.simpleMessage("Log out?"),
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "logout": MessageLookupByLibrary.simpleMessage("Log out"),
    "look": MessageLookupByLibrary.simpleMessage("Look"),
    "look2": MessageLookupByLibrary.simpleMessage("Look"),
    "lookBeyond": MessageLookupByLibrary.simpleMessage(
      "Look beyond my library",
    ),
    "lookBeyondText": MessageLookupByLibrary.simpleMessage(
      "Searches Deezer for music you don’t own",
    ),
    "lookForNewMusic": MessageLookupByLibrary.simpleMessage(
      "Look for new music",
    ),
    "lookForVersion": MessageLookupByLibrary.simpleMessage(
      "Look for a new version",
    ),
    "lookLabel": MessageLookupByLibrary.simpleMessage("Look"),
    "lookSummary": m89,
    "lookingFor": MessageLookupByLibrary.simpleMessage("Looking for"),
    "lookingForDevices": MessageLookupByLibrary.simpleMessage(
      "Looking for devices",
    ),
    "lookingForLyrics": MessageLookupByLibrary.simpleMessage(
      "Looking for lyrics",
    ),
    "lookingForVersion": MessageLookupByLibrary.simpleMessage(
      "Looking for a new version",
    ),
    "looksAroundWifi": MessageLookupByLibrary.simpleMessage(
      "Rondo looks around your Wi-Fi first.",
    ),
    "loudPerAlbum": MessageLookupByLibrary.simpleMessage("Per album"),
    "loudPerSong": MessageLookupByLibrary.simpleMessage("Per song"),
    "love": MessageLookupByLibrary.simpleMessage("Love"),
    "loved": MessageLookupByLibrary.simpleMessage("Loved"),
    "lovedWhen": m90,
    "lyricLine": m91,
    "lyricLineAt": m92,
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
    "lyricsOtherLines": MessageLookupByLibrary.simpleMessage(
      "Blur of the other lines",
    ),
    "lyricsSearchHint": MessageLookupByLibrary.simpleMessage(
      "Searches the lyrics of the songs saved on this phone.",
    ),
    "lyricsSettings": MessageLookupByLibrary.simpleMessage("Lyrics"),
    "lyricsSide": MessageLookupByLibrary.simpleMessage("Side"),
    "lyricsSize": MessageLookupByLibrary.simpleMessage("Size"),
    "madeBy": m93,
    "madeByIn": m94,
    "madeByYou": MessageLookupByLibrary.simpleMessage("Made by you"),
    "madeByYouIn": m95,
    "makeAMix": MessageLookupByLibrary.simpleMessage("Make a mix"),
    "makeLastFmKey": MessageLookupByLibrary.simpleMessage(
      "Make an API key on last.fm",
    ),
    "manage": MessageLookupByLibrary.simpleMessage("Manage"),
    "matchNow": m96,
    "minutesAgo": m97,
    "minutesLabel": MessageLookupByLibrary.simpleMessage("Minutes"),
    "minutesLeft": m98,
    "minutesLong": m99,
    "minutesOf": m100,
    "minutesOnly": m101,
    "minutesWord": m102,
    "missingCount": m103,
    "missingReleases": m104,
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
    "mobileData": MessageLookupByLibrary.simpleMessage("Mobile data"),
    "months": MessageLookupByLibrary.simpleMessage("Months"),
    "moreAlbums": m105,
    "moreFrom": m106,
    "moreLabel": MessageLookupByLibrary.simpleMessage("More"),
    "moreOptions": MessageLookupByLibrary.simpleMessage("More options"),
    "mostPlayedLately": MessageLookupByLibrary.simpleMessage(
      "Most played in the last 30 days",
    ),
    "mostPlayedOnDeezer": MessageLookupByLibrary.simpleMessage(
      "most played on Deezer",
    ),
    "mostPopular": MessageLookupByLibrary.simpleMessage("Most popular"),
    "motionFast": MessageLookupByLibrary.simpleMessage("Fast"),
    "motionMedium": MessageLookupByLibrary.simpleMessage("Medium"),
    "motionNone": MessageLookupByLibrary.simpleMessage("None"),
    "motionSlow": MessageLookupByLibrary.simpleMessage("Slow"),
    "moveSong": m107,
    "mute": MessageLookupByLibrary.simpleMessage("Mute"),
    "nameAndPassword": MessageLookupByLibrary.simpleMessage(
      "Name and password",
    ),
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
    "needsAttention": MessageLookupByLibrary.simpleMessage(
      "Needs you to sign in again",
    ),
    "never": MessageLookupByLibrary.simpleMessage("Never"),
    "neverPlayedRow": MessageLookupByLibrary.simpleMessage("never played"),
    "neverTalked": MessageLookupByLibrary.simpleMessage("never"),
    "newPlaylist": MessageLookupByLibrary.simpleMessage("New playlist"),
    "newRulesPlaylist": MessageLookupByLibrary.simpleMessage("New playlist"),
    "new_": MessageLookupByLibrary.simpleMessage("New"),
    "newestReleases": MessageLookupByLibrary.simpleMessage("Newest first"),
    "newestVersion": MessageLookupByLibrary.simpleMessage(
      "You have the newest version",
    ),
    "nextSongsReady": MessageLookupByLibrary.simpleMessage(
      "Get the next songs ready",
    ),
    "nextSongsReadyText": m108,
    "nextTrack": MessageLookupByLibrary.simpleMessage("Next track"),
    "nextUp": MessageLookupByLibrary.simpleMessage("Next up"),
    "noAnswerNow": MessageLookupByLibrary.simpleMessage("No answer right now"),
    "noDevices": m109,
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
    "notOnServerYet": m110,
    "nothingAdded": MessageLookupByLibrary.simpleMessage("Nothing added"),
    "nothingAnsweredHere": MessageLookupByLibrary.simpleMessage(
      "Nothing answered at this address.",
    ),
    "nothingFound": MessageLookupByLibrary.simpleMessage("Nothing found."),
    "nothingHere": MessageLookupByLibrary.simpleMessage("Nothing here"),
    "nothingInSettings": m111,
    "nothingInSongs": m112,
    "nothingKept": MessageLookupByLibrary.simpleMessage("Nothing is kept yet"),
    "nothingKeptText": MessageLookupByLibrary.simpleMessage(
      "Songs you played and the ones coming up are kept here, so they start without a connection.",
    ),
    "nothingMatches": m113,
    "nothingMatchesFilter": MessageLookupByLibrary.simpleMessage(
      "Nothing in your library fits. Change what the list shows.",
    ),
    "nothingOnServerChanges": MessageLookupByLibrary.simpleMessage(
      "Nothing on the server changes.",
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
    "nothingToAdd": m114,
    "nothingToPlay": m115,
    "nothingToPlayIn": m116,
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
    "octoText": MessageLookupByLibrary.simpleMessage(
      "Streams songs that aren’t in your library. Favourite one and Octo saves it to your server.",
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
    "off": MessageLookupByLibrary.simpleMessage("Off"),
    "offline": MessageLookupByLibrary.simpleMessage("Offline"),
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
    "offlineSwitchOnHome": MessageLookupByLibrary.simpleMessage(
      "Offline switch on Home",
    ),
    "offlineSwitchOnHomeText": MessageLookupByLibrary.simpleMessage(
      "Plays only what’s on this phone while it is on",
    ),
    "oldestReleases": MessageLookupByLibrary.simpleMessage("Oldest first"),
    "onTheClock": MessageLookupByLibrary.simpleMessage("on the clock"),
    "onTheWay": MessageLookupByLibrary.simpleMessage("On the way"),
    "onTheWayNote": MessageLookupByLibrary.simpleMessage(
      "What you asked for, and where it is.",
    ),
    "onTheWayPercent": m117,
    "onThisPhone": MessageLookupByLibrary.simpleMessage("On this phone"),
    "onThisPhoneSize": m118,
    "onWeekday": m119,
    "onWifiOnly": MessageLookupByLibrary.simpleMessage("On Wi-Fi only"),
    "onYourServer": MessageLookupByLibrary.simpleMessage(
      "This one is on your server",
    ),
    "onYourServerText": m120,
    "onYourServerWaiting": m121,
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
    "openLastFm": MessageLookupByLibrary.simpleMessage("Open last.fm"),
    "openLastFmAgain": MessageLookupByLibrary.simpleMessage(
      "Open last.fm again",
    ),
    "openMusicBrainz": MessageLookupByLibrary.simpleMessage("Open MusicBrainz"),
    "openMyLibrary": MessageLookupByLibrary.simpleMessage("Open my library"),
    "openNavidrome": MessageLookupByLibrary.simpleMessage("Open navidrome.org"),
    "openOnSource": m122,
    "openPlayer": MessageLookupByLibrary.simpleMessage("Open player"),
    "optionsFor": m123,
    "optionsForServer": m124,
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
    "orderOf": m125,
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
    "pageDidntLoad": MessageLookupByLibrary.simpleMessage(
      "That page didn’t load",
    ),
    "pageDidntLoadText": MessageLookupByLibrary.simpleMessage(
      "Your server answered, but not with something Rondo could read.",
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
    "perArtist": m126,
    "perSong": MessageLookupByLibrary.simpleMessage("per song"),
    "periodDays": m127,
    "periodMonths": m128,
    "periodWeeks": m129,
    "personalKey": MessageLookupByLibrary.simpleMessage("Personal key"),
    "pickSongsMyself": MessageLookupByLibrary.simpleMessage(
      "Pick songs myself",
    ),
    "pickSongsMyselfNote": MessageLookupByLibrary.simpleMessage(
      "You add, order and remove",
    ),
    "pickYourColors": MessageLookupByLibrary.simpleMessage("Pick your colors"),
    "pictureTab": MessageLookupByLibrary.simpleMessage("Picture"),
    "picturesOfArtists": MessageLookupByLibrary.simpleMessage(
      "Pictures of artists",
    ),
    "pinned": MessageLookupByLibrary.simpleMessage("Pinned"),
    "play": MessageLookupByLibrary.simpleMessage("Play"),
    "playAfterThisSong": MessageLookupByLibrary.simpleMessage(
      "Play after this song",
    ),
    "playAll": MessageLookupByLibrary.simpleMessage("Play all"),
    "playDisc": MessageLookupByLibrary.simpleMessage("Play this disc"),
    "playNamed": m130,
    "playNext": MessageLookupByLibrary.simpleMessage("Play next"),
    "playOn": MessageLookupByLibrary.simpleMessage("Play on"),
    "playOnDevice": MessageLookupByLibrary.simpleMessage(
      "Play on another device",
    ),
    "playOnlySaved": MessageLookupByLibrary.simpleMessage(
      "Play only what’s on this phone",
    ),
    "playPopular": MessageLookupByLibrary.simpleMessage("Play popular tracks"),
    "playPreviews": MessageLookupByLibrary.simpleMessage(
      "Play 30-second previews",
    ),
    "playSomeMusic": MessageLookupByLibrary.simpleMessage(
      "Play some music and it turns up here.",
    ),
    "playSongsCount": m131,
    "playSongsLikeThis": MessageLookupByLibrary.simpleMessage(
      "Play songs like this",
    ),
    "playTheLot": MessageLookupByLibrary.simpleMessage("Play the lot"),
    "playWhatsHere": MessageLookupByLibrary.simpleMessage("Play what’s here"),
    "playedThroughOcto": MessageLookupByLibrary.simpleMessage(
      "played through Octo",
    ),
    "playedWhen": m132,
    "playingFromAlbum": MessageLookupByLibrary.simpleMessage(
      "Playing from album",
    ),
    "playingHere": MessageLookupByLibrary.simpleMessage("Playing here"),
    "playingNow": MessageLookupByLibrary.simpleMessage("Playing now"),
    "playingNowRow": MessageLookupByLibrary.simpleMessage("playing now"),
    "playingOn": MessageLookupByLibrary.simpleMessage("Playing on"),
    "playlistCount": m133,
    "playlistNameHint": MessageLookupByLibrary.simpleMessage("Rainy commute"),
    "playlistOrder": MessageLookupByLibrary.simpleMessage("Playlist order"),
    "playlistSaved": m134,
    "playlists": MessageLookupByLibrary.simpleMessage("Playlists"),
    "playsFromOcto": MessageLookupByLibrary.simpleMessage(
      "Octo, not in your library",
    ),
    "playsFromPhone": MessageLookupByLibrary.simpleMessage(
      "This phone, saved copy",
    ),
    "playsFromServer": MessageLookupByLibrary.simpleMessage("Your server"),
    "playsWhatYouDontOwn": MessageLookupByLibrary.simpleMessage(
      "Plays what you don’t own",
    ),
    "popularTracks": MessageLookupByLibrary.simpleMessage("Popular tracks"),
    "previewNamed": m135,
    "previewsOnly": MessageLookupByLibrary.simpleMessage("30-second previews"),
    "previousTrack": MessageLookupByLibrary.simpleMessage("Previous track"),
    "privacy": MessageLookupByLibrary.simpleMessage("Privacy"),
    "privacyNearby": MessageLookupByLibrary.simpleMessage(
      "Speakers and TVs on your own network are asked for their name while you look for them, and get the address of the song while you play on them. The demo server (demo.navidrome.org) only hears from you when you try it. Links open in your browser, such as www.navidrome.org and musicbrainz.org.",
    ),
    "privacyOnPhone": MessageLookupByLibrary.simpleMessage(
      "The times are kept on this phone only.",
    ),
    "privacySummary": MessageLookupByLibrary.simpleMessage(
      "Every address Rondo talks to",
    ),
    "projectKey": MessageLookupByLibrary.simpleMessage("Project API key"),
    "quality": MessageLookupByLibrary.simpleMessage("Quality"),
    "qualityAndData": MessageLookupByLibrary.simpleMessage("Quality and data"),
    "qualityExcellent": MessageLookupByLibrary.simpleMessage("Excellent"),
    "qualityFair": MessageLookupByLibrary.simpleMessage("Fair"),
    "qualityGood": MessageLookupByLibrary.simpleMessage("Good"),
    "qualityGreat": MessageLookupByLibrary.simpleMessage("Great"),
    "qualityHomeAway": m136,
    "qualityOriginal": MessageLookupByLibrary.simpleMessage("Original"),
    "qualityOriginalText": MessageLookupByLibrary.simpleMessage(
      "The file as it is. FLAC takes about 400 MB an hour",
    ),
    "qualityRate": m137,
    "qualitySame": m138,
    "qualityTight": MessageLookupByLibrary.simpleMessage("Tight"),
    "qualityVeryGood": MessageLookupByLibrary.simpleMessage("Very good"),
    "queue": MessageLookupByLibrary.simpleMessage("Queue"),
    "queueCache": MessageLookupByLibrary.simpleMessage("Kept for playing"),
    "quickConnect": MessageLookupByLibrary.simpleMessage("Quick Connect"),
    "rangeOf": m139,
    "reachedIt": m140,
    "readLess": MessageLookupByLibrary.simpleMessage("Read less"),
    "readMore": MessageLookupByLibrary.simpleMessage("Read more"),
    "readThisAs": MessageLookupByLibrary.simpleMessage("Rondo read this as"),
    "readingListening": MessageLookupByLibrary.simpleMessage(
      "Reading your library and what you played",
    ),
    "rebuildTaste": MessageLookupByLibrary.simpleMessage("Read it again"),
    "recentCleared": MessageLookupByLibrary.simpleMessage(
      "Recent listening is cleared",
    ),
    "recentListening": MessageLookupByLibrary.simpleMessage("Recent listening"),
    "recentlyOpened": MessageLookupByLibrary.simpleMessage("Recently opened"),
    "refreshLabel": MessageLookupByLibrary.simpleMessage("Refresh"),
    "refreshNow": MessageLookupByLibrary.simpleMessage("Refresh now"),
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
    "removeKeys": MessageLookupByLibrary.simpleMessage("Remove keys"),
    "removeRule": MessageLookupByLibrary.simpleMessage("Remove this rule"),
    "removeSaved": MessageLookupByLibrary.simpleMessage(
      "Remove from this phone",
    ),
    "removeSongFromPhone": m141,
    "repeat": MessageLookupByLibrary.simpleMessage("Repeat"),
    "resumeAt": m142,
    "resumeItem": m143,
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "reverseOrder": MessageLookupByLibrary.simpleMessage(
      "Turn the order around",
    ),
    "rondoDownloads": MessageLookupByLibrary.simpleMessage("Rondo downloads"),
    "rule": MessageLookupByLibrary.simpleMessage("Rule"),
    "ruleAddedBefore": m144,
    "ruleAddedInLast": m145,
    "ruleAlbumHas": m146,
    "ruleAlbumHasNot": m147,
    "ruleAlbumsBy": m148,
    "ruleAlbumsByHas": m149,
    "ruleAlbumsByHasNot": m150,
    "ruleAnd": MessageLookupByLibrary.simpleMessage(" and "),
    "ruleArtistHas": m151,
    "ruleArtistHasNot": m152,
    "ruleBy": m153,
    "ruleCycle": MessageLookupByLibrary.simpleMessage(
      "A playlist in these rules already uses this one.",
    ),
    "ruleEverPlayed": MessageLookupByLibrary.simpleMessage("*played before*"),
    "ruleFavourite": MessageLookupByLibrary.simpleMessage(
      "*you marked as favourite*",
    ),
    "ruleFormat": m154,
    "ruleFrom": m155,
    "ruleGenre": m156,
    "ruleGenreHas": m157,
    "ruleGenreHasNot": m158,
    "ruleHasAddedDate": MessageLookupByLibrary.simpleMessage(
      "*with a date added*",
    ),
    "ruleHasRating": MessageLookupByLibrary.simpleMessage("*with a rating*"),
    "ruleHasYear": MessageLookupByLibrary.simpleMessage("*with a year*"),
    "ruleInPlaylist": m159,
    "ruleLasts": m160,
    "ruleLastsBetween": m161,
    "ruleListOr": m162,
    "ruleLonger": m163,
    "ruleLoud": MessageLookupByLibrary.simpleMessage("that are *loud*"),
    "ruleNeverPlayed": MessageLookupByLibrary.simpleMessage("*never played*"),
    "ruleNoAddedDate": MessageLookupByLibrary.simpleMessage(
      "*without a date added*",
    ),
    "ruleNoGenre": MessageLookupByLibrary.simpleMessage("*without a genre*"),
    "ruleNoYear": MessageLookupByLibrary.simpleMessage("*without a year*"),
    "ruleNotAlbumsBy": m164,
    "ruleNotBy": m165,
    "ruleNotFavourite": MessageLookupByLibrary.simpleMessage(
      "*not among your favourites*",
    ),
    "ruleNotFormat": m166,
    "ruleNotFrom": m167,
    "ruleNotGenre": m168,
    "ruleNotInPlaylist": m169,
    "ruleNotPlayedInLast": m170,
    "ruleNotRated": MessageLookupByLibrary.simpleMessage("*without a rating*"),
    "ruleOr": MessageLookupByLibrary.simpleMessage(" or "),
    "rulePlayed": m171,
    "rulePlayedBetween": m172,
    "rulePlayedInLast": m173,
    "rulePlayedOver": m174,
    "rulePlayedUnder": m175,
    "rulePlaysHere": m176,
    "ruleQuiet": MessageLookupByLibrary.simpleMessage("that are *quiet*"),
    "ruleRated": m177,
    "ruleRatedBetween": m178,
    "ruleRatedOver": m179,
    "ruleRatedUnder": m180,
    "ruleShorter": m181,
    "ruleSongs": MessageLookupByLibrary.simpleMessage("Songs"),
    "ruleTitleHas": m182,
    "ruleTitleHasNot": m183,
    "ruleTitleIs": m184,
    "ruleUnfinished": MessageLookupByLibrary.simpleMessage(
      "*a rule that isn’t finished*",
    ),
    "ruleYearAfter": m185,
    "ruleYearBefore": m186,
    "ruleYearBetween": m187,
    "ruleYearIs": m188,
    "rulesIncomplete": MessageLookupByLibrary.simpleMessage(
      "Some rules aren’t finished.",
    ),
    "rulesTruncated": MessageLookupByLibrary.simpleMessage(
      "These rules cover a large part of the library, so only part of it was checked. A narrower rule helps.",
    ),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveAllAlbums": m189,
    "saveAndTest": MessageLookupByLibrary.simpleMessage("Save and test"),
    "saveArtistNote": m190,
    "saveArtistNoteNoSize": m191,
    "saveArtistTitle": m192,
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
    "saveNewSongs": m193,
    "saveOnThisPhone": MessageLookupByLibrary.simpleMessage(
      "Save on this phone",
    ),
    "saveWhenHome": MessageLookupByLibrary.simpleMessage("Save when I’m home"),
    "saved": MessageLookupByLibrary.simpleMessage("Saved"),
    "savedAlbumsStay": MessageLookupByLibrary.simpleMessage(
      "Saved albums stay",
    ),
    "savedByYou": MessageLookupByLibrary.simpleMessage("Saved by you"),
    "savedForLater": m194,
    "savedOnThisPhone": MessageLookupByLibrary.simpleMessage(
      "Saved on this phone",
    ),
    "savedPlaylistsOnMobile": MessageLookupByLibrary.simpleMessage(
      "Keep saved playlists up to date on mobile data",
    ),
    "savedPlaylistsOnMobileText": MessageLookupByLibrary.simpleMessage(
      "Otherwise only on Wi-Fi",
    ),
    "savedServers": MessageLookupByLibrary.simpleMessage("Servers you’ve used"),
    "savedSongs": MessageLookupByLibrary.simpleMessage("Saved songs"),
    "savedStillPlays": MessageLookupByLibrary.simpleMessage(
      "What’s on this phone still plays",
    ),
    "savedToServer": m195,
    "savingAlbums": m196,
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
    "searchFiltersOn": m197,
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
    "searchSettings": MessageLookupByLibrary.simpleMessage("Search settings"),
    "searchSongs": MessageLookupByLibrary.simpleMessage("Search songs"),
    "searchWordsInstead": m198,
    "seeAll": MessageLookupByLibrary.simpleMessage("See all"),
    "selectLibrary": MessageLookupByLibrary.simpleMessage("Select Library"),
    "sendToLidarr": MessageLookupByLibrary.simpleMessage("Send to Lidarr"),
    "sentToLidarr": m199,
    "serverAnswers": m200,
    "serverAt": m201,
    "serverDetails": m202,
    "serverFound": m203,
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
    "servers": MessageLookupByLibrary.simpleMessage("Servers"),
    "serversNote": MessageLookupByLibrary.simpleMessage(
      "Rondo tries the home address first and switches by itself when you go out.",
    ),
    "setRules": MessageLookupByLibrary.simpleMessage("Set rules"),
    "setRulesNote": MessageLookupByLibrary.simpleMessage(
      "Fills itself and stays up to date",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "setupStep": m204,
    "shapeNumber": m205,
    "sharedSecret": MessageLookupByLibrary.simpleMessage("Shared secret"),
    "showArtistPictures": MessageLookupByLibrary.simpleMessage(
      "Show pictures behind artists",
    ),
    "showAs": m206,
    "showIt": MessageLookupByLibrary.simpleMessage("Show"),
    "showMyRatings": MessageLookupByLibrary.simpleMessage(
      "Show my star ratings",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage("Show password"),
    "showQualityOnPlayer": MessageLookupByLibrary.simpleMessage(
      "Show the quality on the player",
    ),
    "shuffle": MessageLookupByLibrary.simpleMessage("Shuffle"),
    "shuffleAll": MessageLookupByLibrary.simpleMessage("Shuffle all"),
    "shuffleEverything": MessageLookupByLibrary.simpleMessage(
      "Shuffle everything",
    ),
    "shufflePopular": MessageLookupByLibrary.simpleMessage(
      "Shuffle popular tracks",
    ),
    "shuffleShapes": MessageLookupByLibrary.simpleMessage("Another one"),
    "sideLeft": MessageLookupByLibrary.simpleMessage("Left"),
    "sideMiddle": MessageLookupByLibrary.simpleMessage("Middle"),
    "sideRight": MessageLookupByLibrary.simpleMessage("Right"),
    "signIn": MessageLookupByLibrary.simpleMessage("Sign in"),
    "signInAgain": MessageLookupByLibrary.simpleMessage("Sign in again"),
    "signInSubtitle": MessageLookupByLibrary.simpleMessage(
      "Navidrome, Subsonic or OpenSubsonic",
    ),
    "signInToRondo": MessageLookupByLibrary.simpleMessage("Sign in to Rondo"),
    "signedOutThere": MessageLookupByLibrary.simpleMessage(
      "You were signed out there",
    ),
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
    "sleepMinutes": m207,
    "sleepSongs": MessageLookupByLibrary.simpleMessage("Songs"),
    "sleepTime": MessageLookupByLibrary.simpleMessage("Time"),
    "sleepTracks": MessageLookupByLibrary.simpleMessage("Tracks"),
    "somethingElse": MessageLookupByLibrary.simpleMessage("Something else"),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Something went wrong. Try again.",
    ),
    "songCount": m208,
    "songOptions": MessageLookupByLibrary.simpleMessage("Song options"),
    "songs": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsLabel": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsPerArtist": MessageLookupByLibrary.simpleMessage("Songs per artist"),
    "songsThatMatch": MessageLookupByLibrary.simpleMessage("Songs that match"),
    "songsWord": m209,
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
    "sound": MessageLookupByLibrary.simpleMessage("Sound"),
    "soundSummary": MessageLookupByLibrary.simpleMessage(
      "Loudness, infinite playback, lyrics",
    ),
    "soundsLike": m210,
    "sourceCode": MessageLookupByLibrary.simpleMessage("Source code"),
    "speakerGroup": MessageLookupByLibrary.simpleMessage("Speaker group"),
    "stageArrived": MessageLookupByLibrary.simpleMessage("In your library"),
    "stageAsked": MessageLookupByLibrary.simpleMessage("Asked"),
    "stageDownloading": MessageLookupByLibrary.simpleMessage("Downloading"),
    "stageFound": MessageLookupByLibrary.simpleMessage("Found"),
    "starsChoice": MessageLookupByLibrary.simpleMessage("Stars"),
    "startFrom": MessageLookupByLibrary.simpleMessage("Start from"),
    "startOn": MessageLookupByLibrary.simpleMessage("Start on"),
    "startTimer": MessageLookupByLibrary.simpleMessage("Start timer"),
    "stay": MessageLookupByLibrary.simpleMessage("Stay"),
    "stillLooking": MessageLookupByLibrary.simpleMessage("Still looking"),
    "stillNothing": MessageLookupByLibrary.simpleMessage("Still nothing?"),
    "stopIn": MessageLookupByLibrary.simpleMessage("Stop in"),
    "stopPreviewNamed": m211,
    "stopSaving": MessageLookupByLibrary.simpleMessage("Stop saving"),
    "stopTimer": MessageLookupByLibrary.simpleMessage("Stop timer"),
    "stopWatching": MessageLookupByLibrary.simpleMessage("Stop watching"),
    "stopsAt": m212,
    "storage": MessageLookupByLibrary.simpleMessage("Storage"),
    "streamsFromDeezer": MessageLookupByLibrary.simpleMessage(
      "Streams from Deezer",
    ),
    "switchBackOn": MessageLookupByLibrary.simpleMessage("Switch it back on"),
    "switchLibrary": m213,
    "switchServer": MessageLookupByLibrary.simpleMessage("Switch server"),
    "switchToServer": MessageLookupByLibrary.simpleMessage("Switch to it"),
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
    "talkCovers": MessageLookupByLibrary.simpleMessage(
      "Covers of music you don’t own",
    ),
    "talkLidarr": MessageLookupByLibrary.simpleMessage("Albums you ask for"),
    "talkLyrics": MessageLookupByLibrary.simpleMessage(
      "Title and artist, for lyrics",
    ),
    "talkMatches": MessageLookupByLibrary.simpleMessage(
      "Matches albums for Lidarr",
    ),
    "talkMoving": MessageLookupByLibrary.simpleMessage("Moving covers"),
    "talkNotConnected": m214,
    "talkOcto": MessageLookupByLibrary.simpleMessage(
      "Songs you play but don’t own",
    ),
    "talkOff": m215,
    "talkPictures": MessageLookupByLibrary.simpleMessage("Pictures of artists"),
    "talkPlays": MessageLookupByLibrary.simpleMessage("What you play"),
    "talkPreviews": MessageLookupByLibrary.simpleMessage("30-second previews"),
    "talkSearch": MessageLookupByLibrary.simpleMessage("What you search for"),
    "talkVersion": MessageLookupByLibrary.simpleMessage(
      "Looks for a new version",
    ),
    "tasteFailed": MessageLookupByLibrary.simpleMessage(
      "Your taste couldn’t be read",
    ),
    "tasteOff": MessageLookupByLibrary.simpleMessage("Nothing to show yet"),
    "tasteOffText": MessageLookupByLibrary.simpleMessage(
      "Recommendations are off, or there is no library yet.",
    ),
    "tellNewVersions": MessageLookupByLibrary.simpleMessage(
      "Tell me about new versions",
    ),
    "tellNewVersionsText": MessageLookupByLibrary.simpleMessage(
      "Looks for one every 15 minutes or so",
    ),
    "testAndConnect": MessageLookupByLibrary.simpleMessage("Test and connect"),
    "text": MessageLookupByLibrary.simpleMessage("Text"),
    "theFile": MessageLookupByLibrary.simpleMessage("The file"),
    "theSong": MessageLookupByLibrary.simpleMessage("The song"),
    "thisDevice": MessageLookupByLibrary.simpleMessage("This device"),
    "thisPhone": MessageLookupByLibrary.simpleMessage("This phone"),
    "thisTablet": MessageLookupByLibrary.simpleMessage("This tablet"),
    "throughTunnel": MessageLookupByLibrary.simpleMessage(
      "Through the app’s own tunnel",
    ),
    "timePeriod": MessageLookupByLibrary.simpleMessage("How long"),
    "timesPlayed": m216,
    "tintAlbums": MessageLookupByLibrary.simpleMessage(
      "Tint album pages with their cover",
    ),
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
    "trackOfCount": m217,
    "tryAgain": MessageLookupByLibrary.simpleMessage("Try again"),
    "tryAnotherWord": MessageLookupByLibrary.simpleMessage("Try another word."),
    "tryTheDemo": MessageLookupByLibrary.simpleMessage("Try the demo"),
    "typeSongs": MessageLookupByLibrary.simpleMessage("How many songs?"),
    "ungroup": MessageLookupByLibrary.simpleMessage("Ungroup"),
    "unmute": MessageLookupByLibrary.simpleMessage("Unmute"),
    "unplayedAlbums": MessageLookupByLibrary.simpleMessage("Unplayed"),
    "unplayedAlbumsNote": m218,
    "upToSize": m219,
    "updateCheckFailed": MessageLookupByLibrary.simpleMessage(
      "Could not look for a new version. Try again later.",
    ),
    "updateIt": MessageLookupByLibrary.simpleMessage("Update"),
    "updateNow": MessageLookupByLibrary.simpleMessage("Update now"),
    "updateText": m220,
    "updatedAgo": m221,
    "updatingTo": m222,
    "use": MessageLookupByLibrary.simpleMessage("Use"),
    "useCoverOf": m223,
    "useOcto": MessageLookupByLibrary.simpleMessage("Use Octo"),
    "useOriginal": MessageLookupByLibrary.simpleMessage(
      "Use the original cover",
    ),
    "userName": MessageLookupByLibrary.simpleMessage("User name"),
    "userNameNeeded": MessageLookupByLibrary.simpleMessage(
      "Type your user name.",
    ),
    "userToken": MessageLookupByLibrary.simpleMessage("User token"),
    "valueStars": m224,
    "valueTimesIn": m225,
    "versionBuild": m226,
    "versionNumber": m227,
    "versionReady": m228,
    "viewCovers": MessageLookupByLibrary.simpleMessage("Covers"),
    "viewList": MessageLookupByLibrary.simpleMessage("List"),
    "viewOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "View on MusicBrainz",
    ),
    "viewWall": MessageLookupByLibrary.simpleMessage("Wall"),
    "volume": MessageLookupByLibrary.simpleMessage("Volume"),
    "volumeOf": m229,
    "wantsPassword": MessageLookupByLibrary.simpleMessage(
      "It wants your password again",
    ),
    "wantsPasswordNotice": m230,
    "watchArtist": MessageLookupByLibrary.simpleMessage("Watch"),
    "watchNote": m231,
    "watchTheirNew": MessageLookupByLibrary.simpleMessage(
      "Get their new albums",
    ),
    "watchingArtist": MessageLookupByLibrary.simpleMessage("Watching"),
    "wayArrived": m232,
    "wayAskedNow": MessageLookupByLibrary.simpleMessage("asked just now"),
    "wayHoursLeft": m233,
    "wayListing": m234,
    "wayMinutesLeft": m235,
    "wayNothingYet": MessageLookupByLibrary.simpleMessage("Nothing found yet"),
    "wayPercent": m236,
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
    "whatChanged": MessageLookupByLibrary.simpleMessage(
      "What changed in each version",
    ),
    "whatIsKept": MessageLookupByLibrary.simpleMessage("What is kept"),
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
    "whileCharging": MessageLookupByLibrary.simpleMessage("While charging"),
    "whoRondoTalksTo": MessageLookupByLibrary.simpleMessage(
      "Who Rondo talks to",
    ),
    "whosListening": MessageLookupByLibrary.simpleMessage("Who’s listening?"),
    "wifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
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
    "yourLidarr": MessageLookupByLibrary.simpleMessage("Your Lidarr"),
    "yourMusic": MessageLookupByLibrary.simpleMessage("Your music"),
    "yourOcto": MessageLookupByLibrary.simpleMessage("Your Octo"),
    "yourOwnKey": MessageLookupByLibrary.simpleMessage("Uses your own key"),
    "yourRating": MessageLookupByLibrary.simpleMessage("Your rating"),
    "yourServer": MessageLookupByLibrary.simpleMessage("Your server"),
    "yourTaste": MessageLookupByLibrary.simpleMessage("Your taste"),
  };
}
