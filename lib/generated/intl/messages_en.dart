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

  static String m1(name) => "Add all songs from ${name}";

  static String m2(count) =>
      "${Intl.plural(count, one: 'Add 1 song', other: 'Add ${count} songs')}";

  static String m3(count) => "Add ${count} more";

  static String m4(name) => "Add to ${name}";

  static String m5(count) =>
      "${Intl.plural(count, zero: 'Add', one: 'Add to 1 playlist', other: 'Add to ${count} playlists')}";

  static String m6(year) => "added ${year}";

  static String m7(added, total, playlist) =>
      "${added} of ${total} songs added to ${playlist}";

  static String m8(songs, where) => "${songs} added to ${where}";

  static String m9(name) => "Added “${name}” to the queue";

  static String m10(count) =>
      "${Intl.plural(count, one: 'a day', other: '${count} days')}";

  static String m11(count) =>
      "${Intl.plural(count, one: 'a month', other: '${count} months')}";

  static String m12(count) =>
      "${Intl.plural(count, one: 'a week', other: '${count} weeks')}";

  static String m13(count) =>
      "${Intl.plural(count, one: '1 album', other: '${count} albums')}";

  static String m14(albums, songs) => "${albums}, ${songs}";

  static String m15(good, total) =>
      "${good} of ${total} albums have everything they need.";

  static String m16(count) =>
      "${Intl.plural(count, one: '1 album in your library', other: '${count} albums in your library')}";

  static String m17(count, source) =>
      "${Intl.plural(count, one: '1 album on ${source}.', other: '${count} albums on ${source}.')}";

  static String m18(count) =>
      "${Intl.plural(count, one: '1 album on this phone still plays', other: '${count} albums on this phone still play')}";

  static String m19(count) => "All ${count} songs";

  static String m20(count) =>
      "${Intl.plural(count, one: '1 release', other: 'All ${count} releases')}";

  static String m21(count) =>
      "${Intl.plural(count, one: '1 song', other: 'All ${count} songs')}";

  static String m22(genre) => "${genre}, like what you play today";

  static String m23(first, second) => "${first} and ${second}";

  static String m24(line) => "Another match for ${line}";

  static String m25(artist, year) => "${artist}, added ${year}";

  static String m26(count) =>
      "${Intl.plural(count, one: '1 artist', other: '${count} artists')}";

  static String m27(number) => "At home, answers in ${number} ms";

  static String m28(server, host) => "*${server}* at ${host}";

  static String m29(count) => "At least ${count} songs match now";

  static String m30(count) => "At most ${count} min";

  static String m31(count) =>
      "${Intl.plural(count, one: 'At most 1 song', other: 'At most ${count} songs')}";

  static String m32(count) => "${count} autumns so far";

  static String m33(number) => "Away from home, answers in ${number} ms";

  static String m34(name) => "Based on ${name}";

  static String m35(count, month) => "${count} times in ${month}, then never";

  static String m36(count, month) => "${count} times in ${month}, not since";

  static String m37(host) =>
      "${host} signed its own certificate, so nobody else can vouch for it. That’s normal at home. It isn’t in a café.";

  static String m38(host) =>
      "Rondo trusts ${host} from then on, even if its certificate changes.";

  static String m39(host) =>
      "${host} uses a certificate that this phone can’t check.";

  static String m40(how) => "Changes ${how}";

  static String m41(count) => "Checked ${count} songs…";

  static String m42(value) => "in the last ${value}";

  static String m43(value) => "not in the last ${value}";

  static String m44(field, value) => "${field}: ${value}";

  static String m45(value) => "over ${value}";

  static String m46(value) => "under ${value}";

  static String m47(count) =>
      "${Intl.plural(count, zero: 'Choose songs', other: '${count} chosen')}";

  static String m48(size, count) =>
      "Frees ${size}. The ${Intl.plural(count, one: 'song', other: '${count} songs')} you saved stay where they are.";

  static String m49(size) => "Frees ${size}.";

  static String m50(number) => "Colours ${number}";

  static String m51(name) => "Connect ${name}";

  static String m52(name) => "Connected as ${name}";

  static String m53(count) => "Connected, ${count} on the way";

  static String m54(device) => "Continue from ${device}";

  static String m55(name) => "Could not add “${name}”";

  static String m56(name, playlist) => "Could not add “${name}” to ${playlist}";

  static String m57(name) => "Could not start playing “${name}”";

  static String m58(failed, total) =>
      "Could not save ${failed} of ${total} albums";

  static String m59(name) => "Could not update “${name}”";

  static String m60(count) => "${count} not found";

  static String m61(count) =>
      "${Intl.plural(count, one: '1 without a cover', other: '${count} without a cover')}";

  static String m62(date) => "Counted since ${date}.";

  static String m63(name) => "${name} has a cover now";

  static String m64(name) => "Cover for ${name}";

  static String m65(name) => "${name} has its default cover again";

  static String m66(name) => "${name} keeps this cover";

  static String m67(title, artist) => "${title}, ${artist}";

  static String m68(done, total) => "Looking at covers, ${done} of ${total}";

  static String m69(time) =>
      "Listening through the day on a 24 hour ring: ${time}";

  static String m70(count) => "${count} days ago";

  static String m71(name) =>
      "This is the cover Rondo draws for ${name}. Pick Picture, Words or Colour to make your own. You can always come back here.";

  static String m72(name) =>
      "This is the cover ${name} has without one of your own. Pick Picture, Words or Colour to make one. You can always come back here.";

  static String m73(name) => "Delete ${name}?";

  static String m74(name) => "Did you mean *${name}*?";

  static String m75(number) => "Disc ${number}";

  static String m76(percent, size) => "Downloading, ${percent} % of ${size}";

  static String m77(version) => "Downloading Rondo ${version}";

  static String m78(name) => "Move ${name}";

  static String m79(title) => "Goes on from “${title}”";

  static String m80(name) => "Less ${name} today";

  static String m81(name) => "Less ${name} until tomorrow morning";

  static String m82(title) => "Drift stays close to “${title}”";

  static String m83(title) => "“${title}” won’t play in Drift";

  static String m84(query) => "Nothing called “${query}”";

  static String m85(name) => "Play ${name}";

  static String m86(name) => "You often play ${name}";

  static String m87(count) => "${count} plays in half a year";

  static String m88(name, other) => "You play ${name} along with ${other}";

  static String m89(genre, name) => "${genre}, like ${name}";

  static String m90(month) => "You haven’t played it since ${month}";

  static String m91(count) => "You’ve played it ${count} times";

  static String m92(name) => "You rarely skip ${name}";

  static String m93(name) => "Same artist as ${name}";

  static String m94(name, other) => "${name} is like ${other}";

  static String m95(skips, plays) =>
      "${Intl.plural(skips, zero: 'No skips', one: '1 skip', other: '${skips} skips')} in ${plays} plays";

  static String m96(name) => "It sounds like ${name}";

  static String m97(name) => "You’ve played it close to ${name}";

  static String m98(mood, known) => "${mood}, ${known}";

  static String m99(name) => "Edit the cover of ${name}";

  static String m100(hours) =>
      "enough for ${Intl.plural(hours, one: '1 hour', other: '${hours} hours')}";

  static String m101(minutes) => "enough for ${minutes} min";

  static String m102(number) => "Every ${number} minutes";

  static String m103(name) => "Everything by ${name} is already on this phone";

  static String m104(amount) => "${amount} fans";

  static String m105(number) => "All ${number}";

  static String m106(year) => "First release here in ${year}";

  static String m107(name) => "Forget ${name}";

  static String m108(first, second) =>
      "${first} and ${second} next to each other";

  static String m109(found, count) => "Found ${found} of ${count}";

  static String m110(size) =>
      "Frees ${size}. It stays in your library and on your server, and plays whenever you’re connected.";

  static String m111(name) =>
      "From ${name}’s catalogue. Your search text was sent there. You can turn this off in Settings.";

  static String m112(date) =>
      "The saved songs stay as they were on ${date}, because this playlist changes every time you open it.";

  static String m113(count) =>
      "${Intl.plural(count, one: '1 genre', other: '${count} genres')}";

  static String m114(name) => "Nothing in ${name} here";

  static String m115(name) => "Lidarr gets every album it knows by ${name}.";

  static String m116(name) => "Get ${name}";

  static String m117(name) => "Lidarr will watch ${name} from now on";

  static String m118(folder) => "Goes to ${folder} on your server";

  static String m119(count) =>
      "${Intl.plural(count, two: 'Both play the same thing. Move the top slider and they change together.', other: 'They all play the same thing. Move the top slider and they change together.')}";

  static String m120(name) => "Group with ${name}";

  static String m121(quality) =>
      "Your server converts it to ${quality} on the way.";

  static String m122(albums) => "Home again: ${albums} from the bag removed";

  static String m123(albums, songs) =>
      "Rondo has read your library: ${albums}, ${songs}. It doesn’t know what you like yet, so here it is, as it is.";

  static String m124(count) => "${count} h ago";

  static String m125(hours, minutes) => "${hours} h ${minutes}";

  static String m126(hours, minutes) => "${hours} h ${minutes} min";

  static String m127(hours) => "${hours} h";

  static String m128(time) => "In ${time}";

  static String m129(month) => "in ${month}";

  static String m130(where) => "${where}, in use now";

  static String m131(year) => "in ${year}";

  static String m132(number) => "${number} in your library";

  static String m133(name) =>
      "“${name}” will change every time you open it, so its saved songs can’t follow. You can keep the ones that are on this phone now, or remove them.";

  static String m134(count) => "${count} of them make it into the list.";

  static String m135(used, limit) => "${used} of ${limit}";

  static String m136(used) => "${used}, and nothing new is kept";

  static String m137(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m138(when) => "last played ${when}";

  static String m139(name) => "Take ${name} out of the group";

  static String m140(count, size) =>
      "${Intl.plural(count, one: '1 song saved from it (${size}) leaves this phone.', other: '${count} songs saved from it (${size}) leave this phone.')} Nothing on the server changes.";

  static String m141(count) =>
      "${Intl.plural(count, two: 'Lidarr found two versions. Pick the one you want.', other: 'Lidarr found ${count} versions. Pick the one you want.')}";

  static String m142(name) =>
      "Lidarr is watching for new albums by ${name} already.";

  static String m143(title) => "Like ${title}";

  static String m144(count) =>
      "${Intl.plural(count, one: 'A liked song was replaced on the server. The new file has your like.', other: '${count} liked songs were replaced on the server. The new files have your likes.')}";

  static String m145(name) => "Log out of ${name}?";

  static String m146(colours, font) => "${colours}, ${font}";

  static String m147(when) => "loved ${when}";

  static String m148(line) => "“${line}”";

  static String m149(line, time) => "“${line}” at ${time}";

  static String m150(name) => "Made by ${name}";

  static String m151(name, year) => "Made by ${name} in ${year}";

  static String m152(year) => "Made by you in ${year}";

  static String m153(count) =>
      "${Intl.plural(count, zero: 'No songs match now', one: '1 song matches now', other: '${count} songs match now')}";

  static String m154(number, count) => "${number} of ${count}";

  static String m155(count) => "${count} min ago";

  static String m156(time) => "${time} left";

  static String m157(minutes) =>
      "About ${Intl.plural(minutes, one: '1 minute', other: '${minutes} minutes')} left";

  static String m158(minutes) =>
      "About ${Intl.plural(minutes, one: '1 minute', other: '${minutes} minutes')} left on this Wi-Fi";

  static String m159(number) => "${number} minutes";

  static String m160(value) => "${value} min";

  static String m161(minutes) => "${minutes} min";

  static String m162(count) =>
      "${Intl.plural(count, one: 'minute', other: 'minutes')}";

  static String m163(number) => "Missing ${number}";

  static String m164(number) => "Missing ${number}";

  static String m165(songs) =>
      "${songs} from your library, because it’s afternoon and this is what you play then.";

  static String m166(songs) =>
      "${songs} from your library, because it’s evening and this is what you play then.";

  static String m167(songs) =>
      "${songs} from your library, because it’s morning and this is what you play then.";

  static String m168(songs) =>
      "${songs} from your library, because it’s late and this is what you play then.";

  static String m169(songs, about) => "${songs}. ${about}";

  static String m170(songs, genre) =>
      "${songs} from your library. You skip ${genre} less than anything else.";

  static String m171(songs) =>
      "${songs} from your library that you have never played.";

  static String m172(count) =>
      "${Intl.plural(count, one: '1 more album', other: '${count} more albums')}";

  static String m173(name) => "More from ${name}";

  static String m174(name) => "Move ${name}";

  static String m175(name) => "Move ${name} down";

  static String m176(name) => "Move ${name} up";

  static String m177(name) => "Move ${name}";

  static String m178(title) => "Next: ${title}";

  static String m179(number) =>
      "${number} minutes ahead, so gaps in signal don’t matter";

  static String m180(cast) =>
      "${Intl.select(cast, {'yes': 'No Cast or DLNA devices found on this network.', 'other': 'No DLNA devices found on this network.'})}";

  static String m181(name) => "No page for “${name}”";

  static String m182(name) => "Take ${name} out of this mix";

  static String m183(name) =>
      "Your server hasn’t added ${name} yet. Try again in a few minutes.";

  static String m184(when) => "Not since ${when}";

  static String m185(query) => "Nothing found for “${query}”.";

  static String m186(query) => "Nothing in Settings is called “${query}”.";

  static String m187(count, query, songs) =>
      "${Intl.plural(count, one: 'Nothing in 1 song matches “${query}”.', other: 'Nothing in ${songs} songs matches “${query}”.')}";

  static String m188(query) => "Nothing matches “${query}”.";

  static String m189(action) =>
      "Nothing pinned yet. Choose “${action}” in the menu of an album, artist, playlist or song.";

  static String m190(name) => "Nothing to add from “${name}”";

  static String m191(name) => "Nothing to play in “${name}”";

  static String m192(name) => "Nothing to play in “${name}”";

  static String m193(percent) => "On the way, ${percent} percent";

  static String m194(size) => "${size} on this phone";

  static String m195(day) => "on ${day}";

  static String m196(name) =>
      "You’re offline and ${name} isn’t saved here. Rondo can save it the next time you’re home.";

  static String m197(name) =>
      "You’re offline and ${name} isn’t saved here. Rondo saves it the next time you’re home.";

  static String m198(count) =>
      "The list is too long. Only the first ${count} lines are used.";

  static String m199(source) => "Open on ${source}";

  static String m200(name) => "Options for ${name}";

  static String m201(name) => "Options for ${name}";

  static String m202(what) => "Order ${what}";

  static String m203(size, free) => "${size}, only ${free} free";

  static String m204(length) => "Lasts ${length}, there is no more to pack";

  static String m205(size, limit) => "${size}, over your limit of ${limit}";

  static String m206(size, free) => "${size}, ${free} free";

  static String m207(albums, size) => "${albums}, ${size}";

  static String m208(count) =>
      "${Intl.plural(count, one: 'At most 1 song per artist', other: 'At most ${count} songs per artist')}";

  static String m209(count) =>
      "${Intl.plural(count, one: 'day', other: '${count} days')}";

  static String m210(count) =>
      "${Intl.plural(count, one: 'month', other: '${count} months')}";

  static String m211(count) =>
      "${Intl.plural(count, one: 'week', other: '${count} weeks')}";

  static String m212(name) => "Play ${name}";

  static String m213(count) =>
      "${Intl.plural(count, one: 'Play 1 song', other: 'Play ${count} songs')}";

  static String m214(date) => "You played it on ${date}";

  static String m215(count) =>
      "${Intl.plural(count, one: 'Played through once', other: 'Played through ${count} times')}";

  static String m216(count) => "You played it ${count} times that day";

  static String m217(size, when) => "${size}, played ${when}";

  static String m218(count) =>
      "${Intl.plural(count, one: '1 playlist', other: '${count} playlists')}";

  static String m219(songs) => "${songs}, saved";

  static String m220(songs) => "Playlist, ${songs}";

  static String m221(count) => "${count} plays before that";

  static String m222(name) => "Preview ${name}";

  static String m223(wifi, mobile) => "${wifi} on Wi-Fi, ${mobile} outside";

  static String m224(rate, size) => "${rate} kbps, about ${size} MB an hour";

  static String m225(quality) => "${quality} everywhere";

  static String m226(low, high) => "${low} to ${high}";

  static String m227(number) => "Reached it. Same library, ${number} ms.";

  static String m228(size) => "Up to ${size}, oldest leaves first";

  static String m229(date) => "Released ${date}";

  static String m230(name) => "Remove ${name}";

  static String m231(albums) =>
      "Removes the ${albums} Rondo packed. What you saved yourself stays.";

  static String m232(name) => "Remove ${name} from this phone?";

  static String m233(name) => "Removed ${name} from this phone";

  static String m234(song, time) => "Go on with ${song}, ${time}";

  static String m235(name) => "Resume ${name}";

  static String m236(period) => "added *more than ${period} ago*";

  static String m237(period) => "added *in the last ${period}*";

  static String m238(value) => "from albums with *${value}* in the title";

  static String m239(value) => "not from albums with *${value}* in the title";

  static String m240(value) => "on albums by *${value}*";

  static String m241(value) =>
      "on albums by someone with *${value}* in the name";

  static String m242(value) =>
      "not on albums by anyone with *${value}* in the name";

  static String m243(value) => "by someone with *${value}* in the name";

  static String m244(value) => "not by anyone with *${value}* in the name";

  static String m245(value) => "by *${value}*";

  static String m246(value) => "saved as *${value}*";

  static String m247(value) => "from *${value}*";

  static String m248(value) => "in *${value}*";

  static String m249(value) => "in genres with *${value}* in the name";

  static String m250(value) => "except genres with *${value}* in the name";

  static String m251(value) => "in the playlist *${value}*";

  static String m252(value) => "that last *${value} min*";

  static String m253(low, high) => "that last *${low} to ${high} min*";

  static String m254(list, last) => "${list} or ${last}";

  static String m255(value) => "*longer than ${value} min*";

  static String m256(value) => "not on albums by *${value}*";

  static String m257(value) => "not by *${value}*";

  static String m258(value) => "not saved as *${value}*";

  static String m259(value) => "not from *${value}*";

  static String m260(value) => "except *${value}*";

  static String m261(value) => "not in the playlist *${value}*";

  static String m262(period) => "*not played in the last ${period}*";

  static String m263(count) =>
      "${Intl.plural(count, zero: '*played 0 times*', one: '*played once*', other: '*played ${count} times*')}";

  static String m264(low, high) => "*played ${low} to ${high} times*";

  static String m265(period) => "played *in the last ${period}*";

  static String m266(count) =>
      "${Intl.plural(count, zero: '*played at least once*', one: '*played more than once*', other: '*played more than ${count} times*')}";

  static String m267(count) =>
      "${Intl.plural(count, one: '*never played*', other: '*played less than ${count} times*')}";

  static String m268(plays, period) => "${plays} here in the last ${period}";

  static String m269(value) => "rated *${value} stars*";

  static String m270(low, high) => "rated *${low} to ${high} stars*";

  static String m271(value) => "rated *more than ${value} stars*";

  static String m272(value) => "rated *less than ${value} stars*";

  static String m273(value) => "*shorter than ${value} min*";

  static String m274(value) => "with *${value}* in the title";

  static String m275(value) => "without *${value}* in the title";

  static String m276(value) => "called *${value}*";

  static String m277(value) => "from *after ${value}*";

  static String m278(value) => "from *before ${value}*";

  static String m279(low, high) => "from *${low} to ${high}*";

  static String m280(value) => "from *${value}*";

  static String m281(count) =>
      "Same artist, ${Intl.plural(count, one: 'a year', other: '${count} years')} earlier";

  static String m282(count) =>
      "Same artist, ${Intl.plural(count, one: 'a year', other: '${count} years')} later";

  static String m283(count) =>
      "${Intl.plural(count, one: 'Save the album', other: 'Save all ${count} albums')}";

  static String m284(albums, size) =>
      "${albums}, ${size}, will be saved on this phone.";

  static String m285(albums) => "${albums} will be saved on this phone.";

  static String m286(name) => "Save ${name}?";

  static String m287(count) =>
      "${Intl.plural(count, one: 'Save 1 new song', other: 'Save ${count} new songs')}";

  static String m288(reason) =>
      "Your server refused the change (${reason}). Nothing you chose is lost.";

  static String m289(name) => "Saving ${name} now";

  static String m290(number, count) => "${number} of ${count}";

  static String m291(name) => "Saved “${name}” to your server";

  static String m292(count) =>
      "${Intl.plural(count, one: 'Saving 1 album', other: 'Saving ${count} albums')}";

  static String m293(count) => "Filters, ${count}";

  static String m294(query) => "Search for “${query}” instead";

  static String m295(name) => "${name} is sent to Lidarr";

  static String m296(type, address, number) =>
      "${type}, ${address}, answers in ${number} ms";

  static String m297(type, address) => "${type}, ${address}";

  static String m298(user, type) => "${user}, ${type}";

  static String m299(server) => "${server} server found";

  static String m300(number, count) => "Step ${number} of ${count}";

  static String m301(number) => "Picture ${number}";

  static String m302(what) => "Show ${what} as";

  static String m303(size, total) => "${size} of ${total}";

  static String m304(count) => "${count} min";

  static String m305(count, total) => "${count} of ${total} songs";

  static String m306(count) =>
      "${Intl.plural(count, one: '1 song', other: '${count} songs')}";

  static String m307(number, total) => "Song ${number} of ${total}";

  static String m308(songs, rate) => "${songs} at ${rate} kbps";

  static String m309(count, numbers) =>
      "${Intl.plural(count, one: 'Number ${numbers} is missing', other: 'Numbers ${numbers} are missing')}";

  static String m310(count) =>
      "${Intl.plural(count, one: 'A song left when its file was replaced on the server.', other: '${count} songs left when their files were replaced on the server.')}";

  static String m311(count) =>
      "${Intl.plural(count, one: 'song', other: 'songs')}";

  static String m312(query) => "Sounds like “${query}”";

  static String m313(time) => "Hours listened: ${time}";

  static String m314(count) => "${count} springs so far";

  static String m315(name) => "Stop the preview of ${name}";

  static String m316(number) => "You stopped at song ${number}";

  static String m317(time) => "Stops at ${time}";

  static String m318(count) => "${count} summers so far";

  static String m319(name) => "Switch library, now ${name}";

  static String m320(what) => "${what}, not connected";

  static String m321(what) => "${what}, off";

  static String m322(count) => "${count} times, always in the evening";

  static String m323(count) =>
      "${Intl.plural(count, zero: 'Not yet', one: 'Once', other: '${count} times')}";

  static String m324(index, count) => "Track ${index} of ${count}";

  static String m325(name) => "Take ${name} off Home";

  static String m326(count) =>
      "${Intl.plural(count, one: '1 album you own and haven’t heard.', other: '${count} albums you own and haven’t heard.')}";

  static String m327(size) => "Up to ${size}";

  static String m328(size) =>
      "${size}. Installs over this version and keeps your downloads, servers and queue. The music stops while it installs.";

  static String m329(when, how) => "Checked ${when}, changes ${how}";

  static String m330(version) => "Updating to Rondo ${version}";

  static String m331(name) => "Use ${name}";

  static String m332(count) =>
      "${Intl.plural(count, one: '1 star', other: '${count} stars')}";

  static String m333(value, period) => "${value} in ${period}";

  static String m334(version, build) => "${version}, build ${build}";

  static String m335(version) => "Version ${version}";

  static String m336(version) => "Rondo ${version} is ready";

  static String m337(name) => "Volume of ${name}";

  static String m338(name) => "${name} wants your password again";

  static String m339(name) =>
      "Lidarr gets what ${name} releases from now on. Older albums stay as they are.";

  static String m340(when) => "arrived ${when}";

  static String m341(hours) => "about ${hours} h left";

  static String m342(name) => "Looking up the albums of ${name}";

  static String m343(minutes) => "about ${minutes} min left";

  static String m344(percent) => "${percent}%";

  static String m345(name) => "You play a lot of ${name}";

  static String m346(name) => "Close to ${name}";

  static String m347(count) => "Loved, but not for ${count} months";

  static String m348(count) => "Not for ${count} months";

  static String m349(count) => "You played it ${count} times";

  static String m350(count) => "${count} winters so far";

  static String m351(count) => "${count} years ago this week";

  static String m352(count) => "${count} years ago today";

  static String m353(year) => "My ${year} in Rondo";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About"),
    "aboutArtist": MessageLookupByLibrary.simpleMessage("About"),
    "aboutThisFile": MessageLookupByLibrary.simpleMessage("About this file"),
    "activeSince": m0,
    "addAServer": MessageLookupByLibrary.simpleMessage("Add a server"),
    "addAllFrom": m1,
    "addAwayAddress": MessageLookupByLibrary.simpleMessage(
      "Add an address for away",
    ),
    "addCountSongs": m2,
    "addFavourite": MessageLookupByLibrary.simpleMessage("Add to favourites"),
    "addRestOfAlbum": m3,
    "addRuleFirst": MessageLookupByLibrary.simpleMessage(
      "Add a rule to see which songs match.",
    ),
    "addSongs": MessageLookupByLibrary.simpleMessage("Add songs"),
    "addSongsHint": MessageLookupByLibrary.simpleMessage(
      "Songs, albums, artists",
    ),
    "addTo": MessageLookupByLibrary.simpleMessage("Add to"),
    "addToAPlaylist": MessageLookupByLibrary.simpleMessage("Add to a playlist"),
    "addToFavourites": MessageLookupByLibrary.simpleMessage(
      "Add to favourites",
    ),
    "addToNamed": m4,
    "addToPlaylists": m5,
    "addToQueue": MessageLookupByLibrary.simpleMessage("Add to queue"),
    "addWholeAlbum": MessageLookupByLibrary.simpleMessage("Add all"),
    "addedIn": m6,
    "addedSomeToPlaylist": m7,
    "addedToPlaylists": m8,
    "addedToQueue": m9,
    "addedWaiting": MessageLookupByLibrary.simpleMessage(
      "Added. The server gets it when it is back.",
    ),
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
    "agoDays": m10,
    "agoMonths": m11,
    "agoWeeks": m12,
    "albumArtistsOnly": MessageLookupByLibrary.simpleMessage("Album artists"),
    "albumCount": m13,
    "albumDidntLoad": MessageLookupByLibrary.simpleMessage(
      "This album didn’t load",
    ),
    "albumLabel": MessageLookupByLibrary.simpleMessage("Album"),
    "albumNotSaved": MessageLookupByLibrary.simpleMessage(
      "You’re offline and this album isn’t on this phone.",
    ),
    "albums": MessageLookupByLibrary.simpleMessage("Albums"),
    "albumsAndSongs": m14,
    "albumsDidntLoad": MessageLookupByLibrary.simpleMessage(
      "The albums didn’t load",
    ),
    "albumsHaveAll": m15,
    "albumsInLibrary": m16,
    "albumsOnSource": m17,
    "albumsStillPlay": m18,
    "allAlbums": MessageLookupByLibrary.simpleMessage("All albums"),
    "allArtists": MessageLookupByLibrary.simpleMessage("All artists"),
    "allFoundSongs": m19,
    "allInOrder": MessageLookupByLibrary.simpleMessage(
      "Everything is in order",
    ),
    "allLinesFound": MessageLookupByLibrary.simpleMessage("All found"),
    "allOf": MessageLookupByLibrary.simpleMessage("all"),
    "allReleases": m20,
    "allSaved": MessageLookupByLibrary.simpleMessage(
      "All of it is on this phone",
    ),
    "allSongsCount": m21,
    "alreadyIn": MessageLookupByLibrary.simpleMessage("Already in"),
    "alreadyInHere": MessageLookupByLibrary.simpleMessage("Already in here"),
    "alsoGenre": m22,
    "alsoInLibrary": MessageLookupByLibrary.simpleMessage(
      "Also in your library",
    ),
    "always": MessageLookupByLibrary.simpleMessage("Always"),
    "alwaysInAutumn": MessageLookupByLibrary.simpleMessage(
      "You always play it in autumn",
    ),
    "alwaysInSpring": MessageLookupByLibrary.simpleMessage(
      "You always play it in spring",
    ),
    "alwaysInSummer": MessageLookupByLibrary.simpleMessage(
      "You always play it in summer",
    ),
    "alwaysInWinter": MessageLookupByLibrary.simpleMessage(
      "You always play it in winter",
    ),
    "and": m23,
    "anotherMatch": m24,
    "anyOf": MessageLookupByLibrary.simpleMessage("any"),
    "apiAddress": MessageLookupByLibrary.simpleMessage("API address"),
    "apiKey": MessageLookupByLibrary.simpleMessage("API key"),
    "appLog": MessageLookupByLibrary.simpleMessage("The app log"),
    "appearsOn": MessageLookupByLibrary.simpleMessage("Appears on"),
    "arrangeHome": MessageLookupByLibrary.simpleMessage("Arrange Home"),
    "artistAdded": m25,
    "artistCount": m26,
    "artists": MessageLookupByLibrary.simpleMessage("Artists"),
    "asTextFile": MessageLookupByLibrary.simpleMessage("As a text file"),
    "askingAboutAlbum": MessageLookupByLibrary.simpleMessage(
      "Asking Lidarr about this album",
    ),
    "askingAboutArtist": MessageLookupByLibrary.simpleMessage(
      "Asking Lidarr about this artist",
    ),
    "asksLrclib": MessageLookupByLibrary.simpleMessage("Asks LRCLIB"),
    "atHome": MessageLookupByLibrary.simpleMessage("At home"),
    "atHomeAnswers": m27,
    "atHost": m28,
    "atLeastMatchNow": m29,
    "atMost": MessageLookupByLibrary.simpleMessage("At most"),
    "atMostMinutes": m30,
    "atMostSongs": m31,
    "autumnsSoFar": m32,
    "awayAnswers": m33,
    "awayFromHome": MessageLookupByLibrary.simpleMessage("Away from home"),
    "awayText": MessageLookupByLibrary.simpleMessage(
      "A second way to the same server: Tailscale, WireGuard or a public address.",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "basedOn": m34,
    "blurHard": MessageLookupByLibrary.simpleMessage("Strong"),
    "blurMedium": MessageLookupByLibrary.simpleMessage("Medium"),
    "blurOff": MessageLookupByLibrary.simpleMessage("None"),
    "browseMusic": MessageLookupByLibrary.simpleMessage("Browse"),
    "burstLong": m35,
    "burstNote": MessageLookupByLibrary.simpleMessage(
      "Too much, or just enough?",
    ),
    "burstShort": m36,
    "byAlbum": MessageLookupByLibrary.simpleMessage("Album"),
    "byPlaysOnServer": MessageLookupByLibrary.simpleMessage(
      "by plays on your server",
    ),
    "byTitle": MessageLookupByLibrary.simpleMessage("Title"),
    "cameBackMost": MessageLookupByLibrary.simpleMessage("Came back most"),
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
    "carryOnPlaying": MessageLookupByLibrary.simpleMessage("Carry on playing"),
    "certificateExpired": MessageLookupByLibrary.simpleMessage("Expired"),
    "certificateFingerprint": MessageLookupByLibrary.simpleMessage(
      "Fingerprint",
    ),
    "certificateIssuer": MessageLookupByLibrary.simpleMessage("Issued by"),
    "certificateName": MessageLookupByLibrary.simpleMessage("Name"),
    "certificateSelfSigned": m37,
    "certificateTrusted": m38,
    "certificateUnknown": m39,
    "certificateValidUntil": MessageLookupByLibrary.simpleMessage(
      "Valid until",
    ),
    "change": MessageLookupByLibrary.simpleMessage("Change"),
    "changeAwayAddress": MessageLookupByLibrary.simpleMessage(
      "Change the away address",
    ),
    "changeCover": MessageLookupByLibrary.simpleMessage("Change cover"),
    "changeFromHome": MessageLookupByLibrary.simpleMessage(
      "You can change this at any time from Home.",
    ),
    "changeHomeAddress": MessageLookupByLibrary.simpleMessage(
      "Change the home address",
    ),
    "changeRules": MessageLookupByLibrary.simpleMessage("Change the rules"),
    "changeView": MessageLookupByLibrary.simpleMessage("Change"),
    "changesHow": m40,
    "changesLabel": MessageLookupByLibrary.simpleMessage("Changes"),
    "check": MessageLookupByLibrary.simpleMessage("Check"),
    "checkConnection": MessageLookupByLibrary.simpleMessage(
      "Check the connection and try again.",
    ),
    "checkNow": MessageLookupByLibrary.simpleMessage("Check the rules now"),
    "checkUp": MessageLookupByLibrary.simpleMessage("Library check-up"),
    "checkUpNoLibrary": MessageLookupByLibrary.simpleMessage(
      "Rondo hasn’t read your library yet",
    ),
    "checkUpNoLibraryText": MessageLookupByLibrary.simpleMessage(
      "It needs your server for that once.",
    ),
    "checkUpSummary": MessageLookupByLibrary.simpleMessage(
      "Missing covers, gaps and doubles",
    ),
    "checkedSongs": m41,
    "checking": MessageLookupByLibrary.simpleMessage("Checking your library…"),
    "chipInLast": m42,
    "chipNone": MessageLookupByLibrary.simpleMessage("none"),
    "chipNotInLast": m43,
    "chipOf": m44,
    "chipOver": m45,
    "chipUnder": m46,
    "choose": MessageLookupByLibrary.simpleMessage("Choose"),
    "chosenCount": m47,
    "chosenTapToLeaveOut": MessageLookupByLibrary.simpleMessage(
      "Chosen, tap to leave out",
    ),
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
    "clearRecentText": m48,
    "clearRecentTextNone": m49,
    "clearSearch": MessageLookupByLibrary.simpleMessage("Clear search"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "closeLyrics": MessageLookupByLibrary.simpleMessage("Close lyrics"),
    "closePlayer": MessageLookupByLibrary.simpleMessage("Close player"),
    "closeSearch": MessageLookupByLibrary.simpleMessage("Close search"),
    "colourNumber": m50,
    "colourTab": MessageLookupByLibrary.simpleMessage("Colour"),
    "coloursFromCover": MessageLookupByLibrary.simpleMessage(
      "Colours from the cover of what plays",
    ),
    "coloursOnIt": MessageLookupByLibrary.simpleMessage("Colours of the cover"),
    "comesBack": MessageLookupByLibrary.simpleMessage("Comes back"),
    "comesBackEmpty": MessageLookupByLibrary.simpleMessage(
      "Nothing is due yet",
    ),
    "comesBackEmptyText": MessageLookupByLibrary.simpleMessage(
      "This fills up as you listen: albums from a year ago, albums you stopped halfway, albums you used to play a lot.",
    ),
    "comesBackNote": MessageLookupByLibrary.simpleMessage(
      "Albums from your library that are due another listen.",
    ),
    "comesBackOffline": MessageLookupByLibrary.simpleMessage(
      "Only albums you can play right now.",
    ),
    "comesBackPageNote": MessageLookupByLibrary.simpleMessage(
      "Worked out on this phone, from what you played and when.",
    ),
    "connect": MessageLookupByLibrary.simpleMessage("Connect"),
    "connectLidarr": MessageLookupByLibrary.simpleMessage("Connect Lidarr"),
    "connectMyServer": MessageLookupByLibrary.simpleMessage(
      "Connect my server",
    ),
    "connectService": m51,
    "connected": MessageLookupByLibrary.simpleMessage("Connected"),
    "connectedAs": m52,
    "connectedOnTheWay": m53,
    "connections": MessageLookupByLibrary.simpleMessage("Connections"),
    "connectionsNote": MessageLookupByLibrary.simpleMessage(
      "All optional. Rondo works fully without any of them.",
    ),
    "connectionsSummary": MessageLookupByLibrary.simpleMessage(
      "Octo, Lidarr, ListenBrainz and more",
    ),
    "continueElsewhere": MessageLookupByLibrary.simpleMessage(
      "Continue on another device",
    ),
    "continueElsewhereNote": MessageLookupByLibrary.simpleMessage(
      "Saves what you play on your server. Rondo on your other devices offers to go on from there.",
    ),
    "continueFrom": m54,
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
    "couldNotAdd": m55,
    "couldNotAddSongs": MessageLookupByLibrary.simpleMessage(
      "Could not add the songs",
    ),
    "couldNotAddTo": m56,
    "couldNotChangePlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not change the playlist",
    ),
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
    "couldNotPlay": m57,
    "couldNotSaveCover": MessageLookupByLibrary.simpleMessage(
      "Could not save the cover. Try again.",
    ),
    "couldNotSavePlaylist": MessageLookupByLibrary.simpleMessage(
      "Could not save the playlist",
    ),
    "couldNotSaveRules": MessageLookupByLibrary.simpleMessage(
      "Could not save. Try again.",
    ),
    "couldNotSaveSome": m58,
    "couldNotShare": MessageLookupByLibrary.simpleMessage(
      "Couldn’t make the picture",
    ),
    "couldNotUpdate": m59,
    "countNotFound": m60,
    "countWithoutCover": m61,
    "countedSince": m62,
    "countsWhatYouPlay": MessageLookupByLibrary.simpleMessage(
      "Counts what you play",
    ),
    "coverChosen": m63,
    "coverFor": m64,
    "coverIsDefault": m65,
    "coverKept": m66,
    "coverNotSaved": MessageLookupByLibrary.simpleMessage(
      "That cover couldn’t be fetched",
    ),
    "coverOf": m67,
    "coverSearchFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn’t look now",
    ),
    "coverUndo": MessageLookupByLibrary.simpleMessage("Undo"),
    "covers": MessageLookupByLibrary.simpleMessage("Covers"),
    "coversCleared": MessageLookupByLibrary.simpleMessage(
      "The covers are cleared",
    ),
    "coversLoadAgain": MessageLookupByLibrary.simpleMessage(
      "They load again as you browse",
    ),
    "coversLooked": m68,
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
    "dayColours": MessageLookupByLibrary.simpleMessage(
      "Each day takes its colour from the album you played most.",
    ),
    "dayRingLabel": m69,
    "days": MessageLookupByLibrary.simpleMessage("Days"),
    "daysAgo": m70,
    "defaultCoverDrawn": m71,
    "defaultCoverOther": m72,
    "defaultTab": MessageLookupByLibrary.simpleMessage("Default"),
    "delete": MessageLookupByLibrary.simpleMessage("Delete"),
    "deleteNamed": m73,
    "deleteRules": MessageLookupByLibrary.simpleMessage(
      "Its rules are deleted. The songs stay in your library.",
    ),
    "deleteRulesSaved": MessageLookupByLibrary.simpleMessage(
      "Its rules and its songs on this phone are deleted. The songs stay in your library.",
    ),
    "demoText": MessageLookupByLibrary.simpleMessage(
      "Navidrome runs a public demo with free music. Rondo can connect to it for you.",
    ),
    "didYouMean": m74,
    "didntWork": MessageLookupByLibrary.simpleMessage("That didn’t work"),
    "discNumber": m75,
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
    "downloadingUpdate": m76,
    "downloadingVersion": m77,
    "dragToReorder": m78,
    "drawnPicture": MessageLookupByLibrary.simpleMessage("Drawn by Rondo"),
    "drift": MessageLookupByLibrary.simpleMessage("Drift"),
    "driftASong": MessageLookupByLibrary.simpleMessage("A song"),
    "driftAnArtist": MessageLookupByLibrary.simpleMessage("An artist"),
    "driftAnyMood": MessageLookupByLibrary.simpleMessage("Any mood"),
    "driftArtistText": MessageLookupByLibrary.simpleMessage(
      "Drift begins with what you like most by them and carries on with music that fits.",
    ),
    "driftArtistTitle": MessageLookupByLibrary.simpleMessage(
      "Start from an artist",
    ),
    "driftCalm": MessageLookupByLibrary.simpleMessage("Calm"),
    "driftCalmer": MessageLookupByLibrary.simpleMessage("Calmer"),
    "driftEverything": MessageLookupByLibrary.simpleMessage("Everything"),
    "driftExplore": MessageLookupByLibrary.simpleMessage("Explore"),
    "driftFocus": MessageLookupByLibrary.simpleMessage("Focus"),
    "driftForgotten": MessageLookupByLibrary.simpleMessage("Forgotten"),
    "driftGoesOnFrom": m79,
    "driftIntro": MessageLookupByLibrary.simpleMessage(
      "Music that suits you, without end",
    ),
    "driftKnown": MessageLookupByLibrary.simpleMessage("Known"),
    "driftLess": m80,
    "driftLessDone": m81,
    "driftLessNote": MessageLookupByLibrary.simpleMessage(
      "Back to normal tomorrow",
    ),
    "driftLoud": MessageLookupByLibrary.simpleMessage("Loud"),
    "driftLouder": MessageLookupByLibrary.simpleMessage("Louder"),
    "driftMixed": MessageLookupByLibrary.simpleMessage("known and new, mixed"),
    "driftMoreLike": MessageLookupByLibrary.simpleMessage("More like this"),
    "driftMoreLikeDone": m82,
    "driftMoreLikeNote": MessageLookupByLibrary.simpleMessage(
      "For the rest of this session",
    ),
    "driftMostlyKnown": MessageLookupByLibrary.simpleMessage(
      "mostly songs you know",
    ),
    "driftMostlyNew": MessageLookupByLibrary.simpleMessage("mostly new to you"),
    "driftNever": MessageLookupByLibrary.simpleMessage(
      "Never play this song in Drift",
    ),
    "driftNeverDone": m83,
    "driftNeverNote": MessageLookupByLibrary.simpleMessage(
      "It stays in your library",
    ),
    "driftNeverPlayed": MessageLookupByLibrary.simpleMessage("Never played"),
    "driftNew": MessageLookupByLibrary.simpleMessage("New"),
    "driftNotFound": m84,
    "driftNothing": MessageLookupByLibrary.simpleMessage(
      "No songs for this yet",
    ),
    "driftOnHome": MessageLookupByLibrary.simpleMessage("Drift"),
    "driftOnHomeNote": MessageLookupByLibrary.simpleMessage(
      "The ring that plays music that suits you, without end",
    ),
    "driftOnNow": MessageLookupByLibrary.simpleMessage("On now"),
    "driftParty": MessageLookupByLibrary.simpleMessage("Party"),
    "driftPlay": m85,
    "driftPlayedLately": MessageLookupByLibrary.simpleMessage("Played lately"),
    "driftPlayedMost": MessageLookupByLibrary.simpleMessage("Played most"),
    "driftSavedOnly": MessageLookupByLibrary.simpleMessage(
      "Only what’s on this phone",
    ),
    "driftSavedOnlyNote": MessageLookupByLibrary.simpleMessage(
      "For flights and bad signal",
    ),
    "driftSearchArtists": MessageLookupByLibrary.simpleMessage(
      "Search artists",
    ),
    "driftSongText": MessageLookupByLibrary.simpleMessage(
      "Drift begins with it and carries on with music that fits.",
    ),
    "driftSongTitle": MessageLookupByLibrary.simpleMessage("Start from a song"),
    "driftStartFrom": MessageLookupByLibrary.simpleMessage("Start from"),
    "driftTune": MessageLookupByLibrary.simpleMessage("Tune"),
    "driftTuneResets": MessageLookupByLibrary.simpleMessage(
      "Goes back to usual tomorrow morning.",
    ),
    "driftTuneText": MessageLookupByLibrary.simpleMessage(
      "Drag the ring. The next songs change right away.",
    ),
    "driftTuneTitle": MessageLookupByLibrary.simpleMessage(
      "What’s it like today?",
    ),
    "driftUnavailable": MessageLookupByLibrary.simpleMessage(
      "Your library isn’t ready yet. Try again in a moment.",
    ),
    "driftUndo": MessageLookupByLibrary.simpleMessage("Undo"),
    "driftUsual": MessageLookupByLibrary.simpleMessage("Usual"),
    "driftWalk": MessageLookupByLibrary.simpleMessage("Walk"),
    "driftWhatsNext": MessageLookupByLibrary.simpleMessage(
      "See what comes next",
    ),
    "driftWhy": MessageLookupByLibrary.simpleMessage("Why it’s playing"),
    "driftWhyArtistPlayed": m86,
    "driftWhyArtistPlays": m87,
    "driftWhyArtistTogether": m88,
    "driftWhyCalm": MessageLookupByLibrary.simpleMessage(
      "One of your calmer songs",
    ),
    "driftWhyGenre": m89,
    "driftWhyLoud": MessageLookupByLibrary.simpleMessage(
      "One of your louder songs",
    ),
    "driftWhyLoved": MessageLookupByLibrary.simpleMessage(
      "It’s in your favourites",
    ),
    "driftWhyNeverPlayed": MessageLookupByLibrary.simpleMessage("New to you"),
    "driftWhyNotSince": m90,
    "driftWhyPlayed": m91,
    "driftWhyRarelySkipped": m92,
    "driftWhySameArtist": m93,
    "driftWhySimilarArtist": m94,
    "driftWhySimilarArtistNote": MessageLookupByLibrary.simpleMessage(
      "Other listeners play both",
    ),
    "driftWhySkipsInPlays": m95,
    "driftWhySound": m96,
    "driftWhySoundTaste": MessageLookupByLibrary.simpleMessage(
      "It sounds like much of what you like",
    ),
    "driftWhyStart": MessageLookupByLibrary.simpleMessage(
      "You started from this song",
    ),
    "driftWhyTogether": m97,
    "driftWord": m98,
    "editCoverOf": m99,
    "editPlaylist": MessageLookupByLibrary.simpleMessage("Edit playlist"),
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
    "enoughForHours": m100,
    "enoughForMinutes": m101,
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
    "everyMinutes": m102,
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
    "everythingSaved": m103,
    "fanartText": MessageLookupByLibrary.simpleMessage(
      "Shows a picture behind artists. Needs your own project key from fanart.tv. A personal key is optional and shows new pictures sooner.",
    ),
    "fansCount": m104,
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
    "filterAll": m105,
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
    "firstReleaseIn": m106,
    "firstThingPlayed": MessageLookupByLibrary.simpleMessage(
      "First thing you played",
    ),
    "folder": MessageLookupByLibrary.simpleMessage("Folder"),
    "forgetIt": MessageLookupByLibrary.simpleMessage("Forget it"),
    "forgetNamed": m107,
    "forkOf": MessageLookupByLibrary.simpleMessage(
      "A fork of JellyBox Player, AGPL-3.0",
    ),
    "formatsNextToEachOther": m108,
    "foundOfLines": m109,
    "fourCovers": MessageLookupByLibrary.simpleMessage("Four covers together"),
    "freesText": m110,
    "frequentlyPlayedRow": MessageLookupByLibrary.simpleMessage(
      "Frequently played",
    ),
    "fromCatalogue": m111,
    "fromNumber": MessageLookupByLibrary.simpleMessage("From"),
    "fromSongsHere": MessageLookupByLibrary.simpleMessage(
      "From songs in this playlist",
    ),
    "fromSongsInMix": MessageLookupByLibrary.simpleMessage(
      "From songs in this mix",
    ),
    "frozenDownload": m112,
    "fullListNote": MessageLookupByLibrary.simpleMessage(
      "No analytics, no crash reports, no account. This is the full list.",
    ),
    "genreCount": m113,
    "genreEmpty": m114,
    "genreEmptyNote": MessageLookupByLibrary.simpleMessage(
      "No album in this library has this genre.",
    ),
    "genres": MessageLookupByLibrary.simpleMessage("Genres"),
    "getAllNote": m115,
    "getEverything": MessageLookupByLibrary.simpleMessage("Get everything"),
    "getFanartKeys": MessageLookupByLibrary.simpleMessage(
      "Get keys on fanart.tv",
    ),
    "getLabel": MessageLookupByLibrary.simpleMessage("Get"),
    "getNamed": m116,
    "getTheirNew": MessageLookupByLibrary.simpleMessage(
      "Get their new albums too",
    ),
    "getTheirNewNote": m117,
    "getThisAlbum": MessageLookupByLibrary.simpleMessage("Get this album"),
    "getToken": MessageLookupByLibrary.simpleMessage(
      "Get your token on listenbrainz.org",
    ),
    "glowAroundPlaying": MessageLookupByLibrary.simpleMessage(
      "Glow around what plays",
    ),
    "goOffline": MessageLookupByLibrary.simpleMessage("Go offline"),
    "goOn": MessageLookupByLibrary.simpleMessage("Go on"),
    "goOnAnyway": MessageLookupByLibrary.simpleMessage("Go on anyway"),
    "goOnline": MessageLookupByLibrary.simpleMessage("Go online"),
    "goWellWithPlaylist": MessageLookupByLibrary.simpleMessage(
      "Go well with this playlist",
    ),
    "goesTo": m118,
    "goesWithToday": MessageLookupByLibrary.simpleMessage(
      "Goes with what’s on now",
    ),
    "gotIt": MessageLookupByLibrary.simpleMessage("Got it"),
    "groupHint": m119,
    "groupOfRules": MessageLookupByLibrary.simpleMessage("Group of rules"),
    "groupWith": m120,
    "haltNoRoom": MessageLookupByLibrary.simpleMessage(
      "There is no room left on this phone",
    ),
    "haltNoWifi": MessageLookupByLibrary.simpleMessage("Waiting for Wi-Fi"),
    "haltOffline": MessageLookupByLibrary.simpleMessage(
      "Waiting for your server",
    ),
    "haltPaused": MessageLookupByLibrary.simpleMessage("Paused"),
    "hearCopy": MessageLookupByLibrary.simpleMessage(
      "You hear a smaller copy.",
    ),
    "hearCopyHint": m121,
    "hearOriginal": MessageLookupByLibrary.simpleMessage(
      "You hear the original.",
    ),
    "hearOriginalHint": MessageLookupByLibrary.simpleMessage(
      "Rondo plays the file as it is, without converting it.",
    ),
    "hearThem": MessageLookupByLibrary.simpleMessage("Hear them"),
    "hideLyrics": MessageLookupByLibrary.simpleMessage("Hide lyrics"),
    "hidePassword": MessageLookupByLibrary.simpleMessage("Hide password"),
    "homeAddress": MessageLookupByLibrary.simpleMessage("Home address"),
    "homeAddressText": MessageLookupByLibrary.simpleMessage(
      "The main address of this server. Change it when the server moved; you stay signed in.",
    ),
    "homeAgain": m122,
    "homeButtons": MessageLookupByLibrary.simpleMessage("Buttons at the top"),
    "homeRefreshed": MessageLookupByLibrary.simpleMessage("Home is up to date"),
    "homeRowsNote": MessageLookupByLibrary.simpleMessage(
      "Drag to change the order. Switch off what you don’t need.",
    ),
    "homeSection": MessageLookupByLibrary.simpleMessage("Home"),
    "homeSettingsBrowse": MessageLookupByLibrary.simpleMessage("Library"),
    "homeSummary": MessageLookupByLibrary.simpleMessage(
      "What shows up on Home",
    ),
    "homeWelcomeText": m123,
    "hourAway": MessageLookupByLibrary.simpleMessage("hour away"),
    "hoursAgo": m124,
    "hoursAway": MessageLookupByLibrary.simpleMessage("hours away"),
    "hoursAwaySlider": MessageLookupByLibrary.simpleMessage("Hours away"),
    "hoursMinutes": m125,
    "hoursMinutesLong": m126,
    "hoursOnly": m127,
    "howFarAhead": MessageLookupByLibrary.simpleMessage("How far ahead"),
    "howOftenChanges": MessageLookupByLibrary.simpleMessage(
      "How often should it change?",
    ),
    "howYouListen": MessageLookupByLibrary.simpleMessage("How you listen"),
    "ignore": MessageLookupByLibrary.simpleMessage("Ignore"),
    "inGoodShape": MessageLookupByLibrary.simpleMessage("In good shape"),
    "inMinutes": m128,
    "inMonth": m129,
    "inTheLyrics": MessageLookupByLibrary.simpleMessage("In the lyrics"),
    "inUseNow": m130,
    "inYear": m131,
    "inYourLibrary": MessageLookupByLibrary.simpleMessage("In your library"),
    "inYourLibraryCount": m132,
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
    "journal": MessageLookupByLibrary.simpleMessage("Journal"),
    "justLookAround": MessageLookupByLibrary.simpleMessage(
      "Just want to look around?",
    ),
    "justNow": MessageLookupByLibrary.simpleMessage("just now"),
    "keepAsPlaylist": MessageLookupByLibrary.simpleMessage("Keep as playlist"),
    "keepDownloadNote": m133,
    "keepDownloadTitle": MessageLookupByLibrary.simpleMessage(
      "Keep the saved songs?",
    ),
    "keepForGood": MessageLookupByLibrary.simpleMessage("Keep it for good"),
    "keepIt": MessageLookupByLibrary.simpleMessage("Keep it"),
    "keepLikes": MessageLookupByLibrary.simpleMessage(
      "Keep likes when files are replaced",
    ),
    "keepLikesNote": MessageLookupByLibrary.simpleMessage(
      "When a better file takes the place of a song on your server, the new one gets your like. Playlists that lost songs this way offer to put them back.",
    ),
    "keepNothing": MessageLookupByLibrary.simpleMessage("Keep nothing"),
    "keepOnHome": MessageLookupByLibrary.simpleMessage("Keep on Home"),
    "keepPack": MessageLookupByLibrary.simpleMessage("Keep it all"),
    "keepRecentListening": MessageLookupByLibrary.simpleMessage(
      "Keep recent listening",
    ),
    "keepSaved": MessageLookupByLibrary.simpleMessage("Keep them"),
    "keepScreenOn": MessageLookupByLibrary.simpleMessage("Keep the screen on"),
    "keepUpToDate": MessageLookupByLibrary.simpleMessage(
      "Keep themselves up to date",
    ),
    "keptForTrip": MessageLookupByLibrary.simpleMessage("Packed for the trip"),
    "keptFromRecent": MessageLookupByLibrary.simpleMessage(
      "Kept from recent listening",
    ),
    "keptOf": m134,
    "keptOfLimit": m135,
    "keptOff": m136,
    "keptOnHome": MessageLookupByLibrary.simpleMessage("Kept on Home"),
    "keptSongs": m137,
    "keptUntilFinished": MessageLookupByLibrary.simpleMessage(
      "Until you finish it",
    ),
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
    "lastPlayedWhen": m138,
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
    "leaveGroup": m139,
    "leaveOfflineMode": MessageLookupByLibrary.simpleMessage(
      "Leave offline mode",
    ),
    "leaveWithoutAdding": MessageLookupByLibrary.simpleMessage(
      "Leave without adding?",
    ),
    "leaveWithoutAddingNote": MessageLookupByLibrary.simpleMessage(
      "The songs you chose won’t be in the playlist.",
    ),
    "leavesThisPhone": m140,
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
    "lidarrFoundVersions": m141,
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
    "lidarrWatchesAlready": m142,
    "likeSong": m143,
    "likeTheColours": MessageLookupByLibrary.simpleMessage("Like the colours"),
    "likesMoved": m144,
    "lineNotLookedUp": MessageLookupByLibrary.simpleMessage(
      "Couldn’t look it up",
    ),
    "listNeedsConnection": MessageLookupByLibrary.simpleMessage(
      "You’re offline, and this list isn’t saved on this phone.",
    ),
    "listenBrainzStatistics": MessageLookupByLibrary.simpleMessage(
      "ListenBrainz statistics",
    ),
    "listenBrainzStatisticsNote": MessageLookupByLibrary.simpleMessage(
      "What you played everywhere",
    ),
    "listenBrainzText": MessageLookupByLibrary.simpleMessage(
      "Counts what you play and picks music for you. Paste the user token from your ListenBrainz settings.",
    ),
    "listened": MessageLookupByLibrary.simpleMessage("listened"),
    "listeningStats": MessageLookupByLibrary.simpleMessage("Listening stats"),
    "listeningStatsText": MessageLookupByLibrary.simpleMessage(
      "Top artists, albums and songs",
    ),
    "loadFailed": MessageLookupByLibrary.simpleMessage("Couldn’t load this"),
    "loadFailedHint": MessageLookupByLibrary.simpleMessage(
      "The server didn’t answer. Try again.",
    ),
    "loading": MessageLookupByLibrary.simpleMessage("Loading…"),
    "logEmpty": MessageLookupByLibrary.simpleMessage(
      "There is nothing in the log yet",
    ),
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
    "logOutOf": m145,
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
    "lookSummary": m146,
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
    "lookingUpLines": MessageLookupByLibrary.simpleMessage("Searching…"),
    "looksAroundWifi": MessageLookupByLibrary.simpleMessage(
      "Rondo looks around your Wi-Fi first.",
    ),
    "loudPerAlbum": MessageLookupByLibrary.simpleMessage("Per album"),
    "loudPerSong": MessageLookupByLibrary.simpleMessage("Per song"),
    "love": MessageLookupByLibrary.simpleMessage("Love"),
    "loved": MessageLookupByLibrary.simpleMessage("Loved"),
    "lovedWhen": m147,
    "lowQuality": MessageLookupByLibrary.simpleMessage("Low quality"),
    "lowQualityText": MessageLookupByLibrary.simpleMessage("Under 192 kbps"),
    "lyricLine": m148,
    "lyricLineAt": m149,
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
    "madeBy": m150,
    "madeByIn": m151,
    "madeByYou": MessageLookupByLibrary.simpleMessage("Made by you"),
    "madeByYouIn": m152,
    "madeForYouRow": MessageLookupByLibrary.simpleMessage("Made for you"),
    "makeAMix": MessageLookupByLibrary.simpleMessage("Make a mix"),
    "makeLastFmKey": MessageLookupByLibrary.simpleMessage(
      "Make an API key on last.fm",
    ),
    "manage": MessageLookupByLibrary.simpleMessage("Manage"),
    "matchNow": m153,
    "matchOfMatches": m154,
    "middleText": MessageLookupByLibrary.simpleMessage(
      "Goes away again when you finish",
    ),
    "minutesAgo": m155,
    "minutesLabel": MessageLookupByLibrary.simpleMessage("Minutes"),
    "minutesLeft": m156,
    "minutesLeftMobile": m157,
    "minutesLeftWifi": m158,
    "minutesLong": m159,
    "minutesOf": m160,
    "minutesOnly": m161,
    "minutesWord": m162,
    "missingCount": m163,
    "missingReleases": m164,
    "mix": MessageLookupByLibrary.simpleMessage("Mix"),
    "mixCalm": MessageLookupByLibrary.simpleMessage("Calm"),
    "mixCalmSlider": MessageLookupByLibrary.simpleMessage("Calm to Loud"),
    "mixForgotten": MessageLookupByLibrary.simpleMessage("Forgotten"),
    "mixFromArtist": MessageLookupByLibrary.simpleMessage(
      "Mix from this artist",
    ),
    "mixFromListenBrainz": MessageLookupByLibrary.simpleMessage(
      "From ListenBrainz",
    ),
    "mixGone": MessageLookupByLibrary.simpleMessage(
      "This mix is no longer available",
    ),
    "mixGoneNote": MessageLookupByLibrary.simpleMessage(
      "Make a new one from any song, album or artist.",
    ),
    "mixIntroAfternoon": m165,
    "mixIntroEvening": m166,
    "mixIntroMorning": m167,
    "mixIntroNight": m168,
    "mixIntroOther": m169,
    "mixIntroSteady": m170,
    "mixIntroWaiting": m171,
    "mixKnown": MessageLookupByLibrary.simpleMessage("Known"),
    "mixKnownSlider": MessageLookupByLibrary.simpleMessage(
      "Known to Forgotten",
    ),
    "mixLoud": MessageLookupByLibrary.simpleMessage("Loud"),
    "mixNeverHeard": MessageLookupByLibrary.simpleMessage(
      "You never played these",
    ),
    "mixNotLately": MessageLookupByLibrary.simpleMessage(
      "Not played for 3 months",
    ),
    "mixOrder": MessageLookupByLibrary.simpleMessage("Mix order"),
    "mobileData": MessageLookupByLibrary.simpleMessage("Mobile data"),
    "monthColours": MessageLookupByLibrary.simpleMessage(
      "Each month takes its colour from the album you played most.",
    ),
    "months": MessageLookupByLibrary.simpleMessage("Months"),
    "moreAlbums": m172,
    "moreFrom": m173,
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
    "moveRow": m174,
    "moveRowDown": m175,
    "moveRowUp": m176,
    "moveSong": m177,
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
    "neverFinished": MessageLookupByLibrary.simpleMessage("Never finished"),
    "neverMoreThan": MessageLookupByLibrary.simpleMessage(
      "Never use more than",
    ),
    "neverPlayedRow": MessageLookupByLibrary.simpleMessage("never played"),
    "neverTalked": MessageLookupByLibrary.simpleMessage("never"),
    "newFavourites": MessageLookupByLibrary.simpleMessage("New favourites"),
    "newFavouritesText": MessageLookupByLibrary.simpleMessage(
      "From now on, songs and albums",
    ),
    "newPlaylist": MessageLookupByLibrary.simpleMessage("New playlist"),
    "newRulesPlaylist": MessageLookupByLibrary.simpleMessage("New playlist"),
    "new_": MessageLookupByLibrary.simpleMessage("New"),
    "newestReleases": MessageLookupByLibrary.simpleMessage("Newest first"),
    "newestVersion": MessageLookupByLibrary.simpleMessage(
      "You have the newest version",
    ),
    "nextSongIs": m178,
    "nextSongsReady": MessageLookupByLibrary.simpleMessage(
      "Get the next songs ready",
    ),
    "nextSongsReadyText": m179,
    "nextTrack": MessageLookupByLibrary.simpleMessage("Next track"),
    "nextUp": MessageLookupByLibrary.simpleMessage("Next up"),
    "noAnswerNow": MessageLookupByLibrary.simpleMessage("No answer right now"),
    "noCoverFound": MessageLookupByLibrary.simpleMessage(
      "MusicBrainz has none for it",
    ),
    "noDevices": m180,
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
    "noGenre": MessageLookupByLibrary.simpleMessage("No genre"),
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
    "noPageFor": m181,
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
    "noSign": MessageLookupByLibrary.simpleMessage("No sign"),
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
    "noYear": MessageLookupByLibrary.simpleMessage("No year"),
    "noYearNoGenre": MessageLookupByLibrary.simpleMessage("No year, no genre"),
    "noYearOrGenre": MessageLookupByLibrary.simpleMessage("No year or genre"),
    "noYearOrGenreText": MessageLookupByLibrary.simpleMessage(
      "They get lost in sorting",
    ),
    "notInLibrary": MessageLookupByLibrary.simpleMessage("Not in library"),
    "notInLibraryHint": MessageLookupByLibrary.simpleMessage(
      "This item is not hosted in your Navidrome library. It streams on demand.",
    ),
    "notInLibraryYet": MessageLookupByLibrary.simpleMessage(
      "Not in your library yet",
    ),
    "notInThisMix": m182,
    "notInYourLibrary": MessageLookupByLibrary.simpleMessage(
      "Not in your library",
    ),
    "notInYourLibraryDot": MessageLookupByLibrary.simpleMessage(
      "Not in your library.",
    ),
    "notOffline": MessageLookupByLibrary.simpleMessage("Not available offline"),
    "notOnServerYet": m183,
    "notSavedOnServer": MessageLookupByLibrary.simpleMessage(
      "Could not save this on the server",
    ),
    "notSince": m184,
    "nothingAdded": MessageLookupByLibrary.simpleMessage("Nothing added"),
    "nothingAnsweredHere": MessageLookupByLibrary.simpleMessage(
      "Nothing answered at this address.",
    ),
    "nothingFound": MessageLookupByLibrary.simpleMessage("Nothing found."),
    "nothingFoundFor": m185,
    "nothingHere": MessageLookupByLibrary.simpleMessage("Nothing here"),
    "nothingInSettings": m186,
    "nothingInSongs": m187,
    "nothingKept": MessageLookupByLibrary.simpleMessage("Nothing is kept yet"),
    "nothingKeptText": MessageLookupByLibrary.simpleMessage(
      "Songs you played and the ones coming up are kept here, so they start without a connection.",
    ),
    "nothingLeftHere": MessageLookupByLibrary.simpleMessage(
      "Nothing left here",
    ),
    "nothingMatches": m188,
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
    "nothingPinned": m189,
    "nothingPlayedLately": MessageLookupByLibrary.simpleMessage(
      "Nothing played in the last 30 days",
    ),
    "nothingPlayedThen": MessageLookupByLibrary.simpleMessage("Nothing played"),
    "nothingPlayedThenText": MessageLookupByLibrary.simpleMessage(
      "The journal fills itself: play something and it is here.",
    ),
    "nothingSavedText": MessageLookupByLibrary.simpleMessage(
      "Save an album and it plays in tunnels, on planes and when your server is asleep.",
    ),
    "nothingSavedTitle": MessageLookupByLibrary.simpleMessage(
      "Nothing on this phone yet",
    ),
    "nothingSaving": MessageLookupByLibrary.simpleMessage(
      "Nothing is being saved",
    ),
    "nothingSavingText": MessageLookupByLibrary.simpleMessage(
      "Albums you save show up here while they arrive.",
    ),
    "nothingToAdd": m190,
    "nothingToDownload": MessageLookupByLibrary.simpleMessage(
      "Nothing to save here",
    ),
    "nothingToPlay": m191,
    "nothingToPlayIn": m192,
    "number": MessageLookupByLibrary.simpleMessage("Number"),
    "numberGaps": MessageLookupByLibrary.simpleMessage("Gaps in the numbering"),
    "numberGapsText": MessageLookupByLibrary.simpleMessage(
      "A song seems to be missing",
    ),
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
    "offlineButton": MessageLookupByLibrary.simpleMessage("Offline button"),
    "offlineButtonNote": MessageLookupByLibrary.simpleMessage(
      "Goes offline and back with one tap",
    ),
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
    "offlineSearchNote": MessageLookupByLibrary.simpleMessage(
      "You’re offline. Only songs this phone knows are found.",
    ),
    "offlineSwitchOnHome": MessageLookupByLibrary.simpleMessage(
      "Offline switch on Home",
    ),
    "offlineSwitchOnHomeText": MessageLookupByLibrary.simpleMessage(
      "Plays only what’s on this phone while it is on",
    ),
    "oldestReleases": MessageLookupByLibrary.simpleMessage("Oldest first"),
    "onNow": MessageLookupByLibrary.simpleMessage("On now"),
    "onRepeatNote": MessageLookupByLibrary.simpleMessage("What you play most"),
    "onTheClock": MessageLookupByLibrary.simpleMessage("on the clock"),
    "onTheWay": MessageLookupByLibrary.simpleMessage("On the way"),
    "onTheWayNote": MessageLookupByLibrary.simpleMessage(
      "What you asked for, and where it is.",
    ),
    "onTheWayPercent": m193,
    "onThisPhone": MessageLookupByLibrary.simpleMessage("On this phone"),
    "onThisPhoneSize": m194,
    "onWeekday": m195,
    "onWifiOnly": MessageLookupByLibrary.simpleMessage("On Wi-Fi only"),
    "onYourServer": MessageLookupByLibrary.simpleMessage(
      "This one is on your server",
    ),
    "onYourServerText": m196,
    "onYourServerWaiting": m197,
    "oneSongPerLine": MessageLookupByLibrary.simpleMessage(
      "One song per line. You can paste a list.",
    ),
    "onlyFirstLines": m198,
    "onlyOnThisPhone": MessageLookupByLibrary.simpleMessage(
      "Only what’s on this phone",
    ),
    "onlyOnWifi": MessageLookupByLibrary.simpleMessage("Only on Wi-Fi"),
    "onlyPointsOut": MessageLookupByLibrary.simpleMessage(
      "Rondo only points these out. Files change on your server, by you.",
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
    "openOnSource": m199,
    "openPlayer": MessageLookupByLibrary.simpleMessage("Open player"),
    "optionsFor": m200,
    "optionsForServer": m201,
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
    "orderOf": m202,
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
    "otherApps": MessageLookupByLibrary.simpleMessage("Other apps"),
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
    "packDue": MessageLookupByLibrary.simpleMessage("Things that are due back"),
    "packForTrip": MessageLookupByLibrary.simpleMessage("Pack for a trip"),
    "packForTripText": MessageLookupByLibrary.simpleMessage(
      "Say how long, Rondo fills the bag",
    ),
    "packIt": MessageLookupByLibrary.simpleMessage("Pack it"),
    "packMiddle": MessageLookupByLibrary.simpleMessage(
      "Albums I’m in the middle of",
    ),
    "packNew": MessageLookupByLibrary.simpleMessage(
      "Something I’ve never played",
    ),
    "packNoRoom": m203,
    "packNotEnough": m204,
    "packNothing": MessageLookupByLibrary.simpleMessage("Nothing to pack"),
    "packNothingText": MessageLookupByLibrary.simpleMessage(
      "Choose something above, or it is all on this phone already",
    ),
    "packOverLimit": m205,
    "packReading": MessageLookupByLibrary.simpleMessage(
      "Looking through your library",
    ),
    "packRemove": MessageLookupByLibrary.simpleMessage(
      "Remove it all when I’m home",
    ),
    "packRemoveText": MessageLookupByLibrary.simpleMessage(
      "Only what this pack brings. What you saved yourself stays.",
    ),
    "packSize": m206,
    "packedFlight": MessageLookupByLibrary.simpleMessage(
      "Packed for the flight",
    ),
    "packedLonger": MessageLookupByLibrary.simpleMessage("Packed for the trip"),
    "packedText": m207,
    "packedTrain": MessageLookupByLibrary.simpleMessage("Packed for the train"),
    "packedWeekend": MessageLookupByLibrary.simpleMessage(
      "Packed for the weekend",
    ),
    "pageDidntLoad": MessageLookupByLibrary.simpleMessage(
      "That page didn’t load",
    ),
    "pageDidntLoadText": MessageLookupByLibrary.simpleMessage(
      "Your server answered, but not with something Rondo could read. If it keeps happening, the app log says why.",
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
    "pasteList": MessageLookupByLibrary.simpleMessage("Paste a list"),
    "pause": MessageLookupByLibrary.simpleMessage("Pause"),
    "perAlbum": MessageLookupByLibrary.simpleMessage("per album"),
    "perArtist": m208,
    "perSong": MessageLookupByLibrary.simpleMessage("per song"),
    "periodDays": m209,
    "periodMonths": m210,
    "periodWeeks": m211,
    "personalKey": MessageLookupByLibrary.simpleMessage("Personal key"),
    "photoUnreadable": MessageLookupByLibrary.simpleMessage(
      "That file could not be opened as a picture",
    ),
    "pickADay": MessageLookupByLibrary.simpleMessage("Pick a day"),
    "pickAlbums": MessageLookupByLibrary.simpleMessage("Pick albums"),
    "pickCoverText": MessageLookupByLibrary.simpleMessage(
      "Tap the right one. It shows in Rondo; your files stay untouched.",
    ),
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
    "pinnedButton": MessageLookupByLibrary.simpleMessage("Pinned items"),
    "play": MessageLookupByLibrary.simpleMessage("Play"),
    "playAfterThisSong": MessageLookupByLibrary.simpleMessage(
      "Play after this song",
    ),
    "playAll": MessageLookupByLibrary.simpleMessage("Play all"),
    "playAnything": MessageLookupByLibrary.simpleMessage("Play anything"),
    "playDisc": MessageLookupByLibrary.simpleMessage("Play this disc"),
    "playNamed": m212,
    "playNext": MessageLookupByLibrary.simpleMessage("Play next"),
    "playOn": MessageLookupByLibrary.simpleMessage("Play on"),
    "playOnDevice": MessageLookupByLibrary.simpleMessage(
      "Play on another device",
    ),
    "playOneAtRandom": MessageLookupByLibrary.simpleMessage(
      "Play one of these at random",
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
    "playSongsCount": m213,
    "playSongsLikeThis": MessageLookupByLibrary.simpleMessage(
      "Play songs like this",
    ),
    "playTheLot": MessageLookupByLibrary.simpleMessage("Play the lot"),
    "playWhatsHere": MessageLookupByLibrary.simpleMessage("Play what’s here"),
    "playedItOn": m214,
    "playedTheseLately": MessageLookupByLibrary.simpleMessage(
      "You played these lately",
    ),
    "playedThroughOcto": MessageLookupByLibrary.simpleMessage(
      "played through Octo",
    ),
    "playedThroughTimes": m215,
    "playedTimesThatDay": m216,
    "playedTwiceThatEvening": MessageLookupByLibrary.simpleMessage(
      "You played it twice in one evening",
    ),
    "playedWhen": m217,
    "playingFromAlbum": MessageLookupByLibrary.simpleMessage(
      "Playing from album",
    ),
    "playingHere": MessageLookupByLibrary.simpleMessage("Playing here"),
    "playingNow": MessageLookupByLibrary.simpleMessage("Playing now"),
    "playingNowRow": MessageLookupByLibrary.simpleMessage("playing now"),
    "playingOn": MessageLookupByLibrary.simpleMessage("Playing on"),
    "playlistCount": m218,
    "playlistNameHint": MessageLookupByLibrary.simpleMessage("Rainy commute"),
    "playlistOne": MessageLookupByLibrary.simpleMessage("Playlist"),
    "playlistOrder": MessageLookupByLibrary.simpleMessage("Playlist order"),
    "playlistSaved": m219,
    "playlistWithSongs": m220,
    "playlists": MessageLookupByLibrary.simpleMessage("Playlists"),
    "playsBeforeThat": m221,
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
    "previewNamed": m222,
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
    "putBack": MessageLookupByLibrary.simpleMessage("Put back"),
    "quality": MessageLookupByLibrary.simpleMessage("Quality"),
    "qualityAndData": MessageLookupByLibrary.simpleMessage("Quality and data"),
    "qualityExcellent": MessageLookupByLibrary.simpleMessage("Excellent"),
    "qualityFair": MessageLookupByLibrary.simpleMessage("Fair"),
    "qualityGood": MessageLookupByLibrary.simpleMessage("Good"),
    "qualityGreat": MessageLookupByLibrary.simpleMessage("Great"),
    "qualityHomeAway": m223,
    "qualityOriginal": MessageLookupByLibrary.simpleMessage("Original"),
    "qualityOriginalText": MessageLookupByLibrary.simpleMessage(
      "The file as it is. FLAC takes about 400 MB an hour",
    ),
    "qualityRate": m224,
    "qualitySame": m225,
    "qualityTight": MessageLookupByLibrary.simpleMessage("Tight"),
    "qualityVeryGood": MessageLookupByLibrary.simpleMessage("Very good"),
    "queue": MessageLookupByLibrary.simpleMessage("Queue"),
    "queueCache": MessageLookupByLibrary.simpleMessage("Kept for playing"),
    "quickConnect": MessageLookupByLibrary.simpleMessage("Quick Connect"),
    "rangeOf": m226,
    "reachedIt": m227,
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
    "recentOff": MessageLookupByLibrary.simpleMessage(
      "So it plays without a connection",
    ),
    "recentReleases": MessageLookupByLibrary.simpleMessage("Recent releases"),
    "recentUpTo": m228,
    "recentlyAddedRow": MessageLookupByLibrary.simpleMessage("Recently added"),
    "recentlyOpened": MessageLookupByLibrary.simpleMessage("Recently opened"),
    "recentlyPlayedRow": MessageLookupByLibrary.simpleMessage(
      "Recently played",
    ),
    "refreshLabel": MessageLookupByLibrary.simpleMessage("Refresh"),
    "refreshNow": MessageLookupByLibrary.simpleMessage("Refresh now"),
    "releasedOn": m229,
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
    "removeFromThisPhone": MessageLookupByLibrary.simpleMessage(
      "Remove from this phone",
    ),
    "removeGroup": MessageLookupByLibrary.simpleMessage("Remove this group"),
    "removeKeys": MessageLookupByLibrary.simpleMessage("Remove keys"),
    "removeNamed": m230,
    "removePack": MessageLookupByLibrary.simpleMessage("Remove it now"),
    "removePackQuestion": MessageLookupByLibrary.simpleMessage(
      "Empty the bag?",
    ),
    "removePackText": m231,
    "removeRule": MessageLookupByLibrary.simpleMessage("Remove this rule"),
    "removeSaved": MessageLookupByLibrary.simpleMessage(
      "Remove from this phone",
    ),
    "removeSongFromPhone": m232,
    "removedFromPhone": m233,
    "repeat": MessageLookupByLibrary.simpleMessage("Repeat"),
    "resumeAt": m234,
    "resumeItem": m235,
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "reverseOrder": MessageLookupByLibrary.simpleMessage(
      "Turn the order around",
    ),
    "rondoDownloads": MessageLookupByLibrary.simpleMessage("Rondo downloads"),
    "rowComesBackNote": MessageLookupByLibrary.simpleMessage(
      "Albums due another listen",
    ),
    "rowKeptNote": MessageLookupByLibrary.simpleMessage("What you pinned"),
    "rowLeftOffNote": MessageLookupByLibrary.simpleMessage(
      "Albums you stopped halfway",
    ),
    "rowMixesNote": MessageLookupByLibrary.simpleMessage("Redone daily"),
    "rowOnTheWayNote": MessageLookupByLibrary.simpleMessage(
      "Only when something is",
    ),
    "rowReleasesNote": MessageLookupByLibrary.simpleMessage(
      "By release year, so new music stays in sight",
    ),
    "rule": MessageLookupByLibrary.simpleMessage("Rule"),
    "ruleAddedBefore": m236,
    "ruleAddedInLast": m237,
    "ruleAlbumHas": m238,
    "ruleAlbumHasNot": m239,
    "ruleAlbumsBy": m240,
    "ruleAlbumsByHas": m241,
    "ruleAlbumsByHasNot": m242,
    "ruleAnd": MessageLookupByLibrary.simpleMessage(" and "),
    "ruleArtistHas": m243,
    "ruleArtistHasNot": m244,
    "ruleBy": m245,
    "ruleCycle": MessageLookupByLibrary.simpleMessage(
      "A playlist in these rules already uses this one.",
    ),
    "ruleEverPlayed": MessageLookupByLibrary.simpleMessage("*played before*"),
    "ruleFavourite": MessageLookupByLibrary.simpleMessage(
      "*you marked as favourite*",
    ),
    "ruleFormat": m246,
    "ruleFrom": m247,
    "ruleGenre": m248,
    "ruleGenreHas": m249,
    "ruleGenreHasNot": m250,
    "ruleHasAddedDate": MessageLookupByLibrary.simpleMessage(
      "*with a date added*",
    ),
    "ruleHasRating": MessageLookupByLibrary.simpleMessage("*with a rating*"),
    "ruleHasYear": MessageLookupByLibrary.simpleMessage("*with a year*"),
    "ruleInPlaylist": m251,
    "ruleLasts": m252,
    "ruleLastsBetween": m253,
    "ruleListOr": m254,
    "ruleLonger": m255,
    "ruleLoud": MessageLookupByLibrary.simpleMessage("that are *loud*"),
    "ruleNeverPlayed": MessageLookupByLibrary.simpleMessage("*never played*"),
    "ruleNoAddedDate": MessageLookupByLibrary.simpleMessage(
      "*without a date added*",
    ),
    "ruleNoGenre": MessageLookupByLibrary.simpleMessage("*without a genre*"),
    "ruleNoYear": MessageLookupByLibrary.simpleMessage("*without a year*"),
    "ruleNotAlbumsBy": m256,
    "ruleNotBy": m257,
    "ruleNotFavourite": MessageLookupByLibrary.simpleMessage(
      "*not among your favourites*",
    ),
    "ruleNotFormat": m258,
    "ruleNotFrom": m259,
    "ruleNotGenre": m260,
    "ruleNotInPlaylist": m261,
    "ruleNotPlayedInLast": m262,
    "ruleNotRated": MessageLookupByLibrary.simpleMessage("*without a rating*"),
    "ruleOr": MessageLookupByLibrary.simpleMessage(" or "),
    "rulePlayed": m263,
    "rulePlayedBetween": m264,
    "rulePlayedInLast": m265,
    "rulePlayedOver": m266,
    "rulePlayedUnder": m267,
    "rulePlaysHere": m268,
    "ruleQuiet": MessageLookupByLibrary.simpleMessage("that are *quiet*"),
    "ruleRated": m269,
    "ruleRatedBetween": m270,
    "ruleRatedOver": m271,
    "ruleRatedUnder": m272,
    "ruleShorter": m273,
    "ruleSongs": MessageLookupByLibrary.simpleMessage("Songs"),
    "ruleTitleHas": m274,
    "ruleTitleHasNot": m275,
    "ruleTitleIs": m276,
    "ruleUnfinished": MessageLookupByLibrary.simpleMessage(
      "*a rule that isn’t finished*",
    ),
    "ruleYearAfter": m277,
    "ruleYearBefore": m278,
    "ruleYearBetween": m279,
    "ruleYearIs": m280,
    "rulesIncomplete": MessageLookupByLibrary.simpleMessage(
      "Some rules aren’t finished.",
    ),
    "rulesTruncated": MessageLookupByLibrary.simpleMessage(
      "These rules cover a large part of the library, so only part of it was checked. A narrower rule helps.",
    ),
    "sameAlbumTwice": MessageLookupByLibrary.simpleMessage("Same album twice"),
    "sameAlbumTwiceText": MessageLookupByLibrary.simpleMessage(
      "Two copies next to each other",
    ),
    "sameArtist": MessageLookupByLibrary.simpleMessage("Same artist"),
    "sameArtistEarlier": m281,
    "sameArtistLater": m282,
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "saveAllAlbums": m283,
    "saveAndTest": MessageLookupByLibrary.simpleMessage("Save and test"),
    "saveArtistNote": m284,
    "saveArtistNoteNoSize": m285,
    "saveArtistTitle": m286,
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
    "saveNewSongs": m287,
    "saveNotAllowed": MessageLookupByLibrary.simpleMessage(
      "Your account isn’t allowed to change this playlist.",
    ),
    "saveOnThisPhone": MessageLookupByLibrary.simpleMessage(
      "Save on this phone",
    ),
    "saveServerRefused": MessageLookupByLibrary.simpleMessage(
      "Your server refused the change. Nothing you chose is lost.",
    ),
    "saveServerRefusedBecause": m288,
    "saveServerSilent": MessageLookupByLibrary.simpleMessage(
      "Your server didn’t answer. Nothing you chose is lost.",
    ),
    "saveWhenHome": MessageLookupByLibrary.simpleMessage("Save when I’m home"),
    "saveWithoutAsking": MessageLookupByLibrary.simpleMessage(
      "Save without asking",
    ),
    "saved": MessageLookupByLibrary.simpleMessage("Saved"),
    "savedAlbumsStay": MessageLookupByLibrary.simpleMessage(
      "Saved albums stay",
    ),
    "savedByYou": MessageLookupByLibrary.simpleMessage("Saved by you"),
    "savedForLater": m289,
    "savedList": MessageLookupByLibrary.simpleMessage("Saved"),
    "savedMusicUnreadable": MessageLookupByLibrary.simpleMessage(
      "Rondo can’t read what is saved",
    ),
    "savedOf": m290,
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
    "savedToServer": m291,
    "savingAlbums": m292,
    "savingFlight": MessageLookupByLibrary.simpleMessage(
      "Packing for the flight",
    ),
    "savingLonger": MessageLookupByLibrary.simpleMessage(
      "Packing for the trip",
    ),
    "savingNeedsServer": MessageLookupByLibrary.simpleMessage(
      "Saving needs a connection to the server",
    ),
    "savingNow": MessageLookupByLibrary.simpleMessage("Saving now"),
    "savingRules": MessageLookupByLibrary.simpleMessage("Rules"),
    "savingTrain": MessageLookupByLibrary.simpleMessage(
      "Packing for the train",
    ),
    "savingWeekend": MessageLookupByLibrary.simpleMessage(
      "Packing for the weekend",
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
    "searchFiltersOn": m293,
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
    "searchToAdd": MessageLookupByLibrary.simpleMessage(
      "Look for a song, an album or an artist.",
    ),
    "searchWordsInstead": m294,
    "seeAll": MessageLookupByLibrary.simpleMessage("See all"),
    "seeLog": MessageLookupByLibrary.simpleMessage("See the log"),
    "selectLibrary": MessageLookupByLibrary.simpleMessage("Select Library"),
    "sendAppLog": MessageLookupByLibrary.simpleMessage("Send the app log"),
    "sendAppLogText": MessageLookupByLibrary.simpleMessage(
      "You choose where it goes. It contains song titles and server addresses.",
    ),
    "sendList": MessageLookupByLibrary.simpleMessage(
      "Send the list to my computer",
    ),
    "sendToLidarr": MessageLookupByLibrary.simpleMessage("Send to Lidarr"),
    "sentToLidarr": m295,
    "serverAnswers": m296,
    "serverAt": m297,
    "serverDetails": m298,
    "serverFound": m299,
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
    "setupStep": m300,
    "shapeNumber": m301,
    "shareAsPicture": MessageLookupByLibrary.simpleMessage(
      "Share as a picture",
    ),
    "sharedSecret": MessageLookupByLibrary.simpleMessage("Shared secret"),
    "showArtistPictures": MessageLookupByLibrary.simpleMessage(
      "Show pictures behind artists",
    ),
    "showAs": m302,
    "showChosenSongs": MessageLookupByLibrary.simpleMessage(
      "Show chosen songs",
    ),
    "showIt": MessageLookupByLibrary.simpleMessage("Show"),
    "showMyRatings": MessageLookupByLibrary.simpleMessage(
      "Show my star ratings",
    ),
    "showOnHome": MessageLookupByLibrary.simpleMessage("Show on Home"),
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
    "signOnIt": MessageLookupByLibrary.simpleMessage("Sign"),
    "signedOutThere": MessageLookupByLibrary.simpleMessage(
      "You were signed out there",
    ),
    "silentSearchNote": MessageLookupByLibrary.simpleMessage(
      "Your server didn’t answer. Only songs this phone knows are found.",
    ),
    "similarElsewhere": MessageLookupByLibrary.simpleMessage(
      "Similar, not in your library",
    ),
    "similarInLibrary": MessageLookupByLibrary.simpleMessage(
      "Similar, in your library",
    ),
    "sizeOfSize": m303,
    "skip": MessageLookupByLibrary.simpleMessage("Skip"),
    "skipCover": MessageLookupByLibrary.simpleMessage("Skip"),
    "skipForNow": MessageLookupByLibrary.simpleMessage("Skip for now"),
    "sleep": MessageLookupByLibrary.simpleMessage("Sleep"),
    "sleepAmount": MessageLookupByLibrary.simpleMessage("Amount"),
    "sleepClock": MessageLookupByLibrary.simpleMessage("Clock"),
    "sleepMinutes": m304,
    "sleepSongs": MessageLookupByLibrary.simpleMessage("Songs"),
    "sleepTime": MessageLookupByLibrary.simpleMessage("Time"),
    "sleepTracks": MessageLookupByLibrary.simpleMessage("Tracks"),
    "someOfSongs": m305,
    "someWorkToDo": MessageLookupByLibrary.simpleMessage("Some work to do"),
    "somethingElse": MessageLookupByLibrary.simpleMessage("Something else"),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Something went wrong. Try again.",
    ),
    "songCount": m306,
    "songLineHint": MessageLookupByLibrary.simpleMessage(
      "Song, or song and artist",
    ),
    "songOfSongs": m307,
    "songOptions": MessageLookupByLibrary.simpleMessage("Song options"),
    "songs": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsLabel": MessageLookupByLibrary.simpleMessage("Songs"),
    "songsLow": m308,
    "songsMissing": m309,
    "songsPerArtist": MessageLookupByLibrary.simpleMessage("Songs per artist"),
    "songsReplaced": m310,
    "songsThatMatch": MessageLookupByLibrary.simpleMessage("Songs that match"),
    "songsWord": m311,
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
    "soundsLike": m312,
    "sourceCode": MessageLookupByLibrary.simpleMessage("Source code"),
    "spanDay": MessageLookupByLibrary.simpleMessage("Day"),
    "spanMonth": MessageLookupByLibrary.simpleMessage("Month"),
    "spanRingLabel": m313,
    "spanWeek": MessageLookupByLibrary.simpleMessage("Week"),
    "spanYear": MessageLookupByLibrary.simpleMessage("Year"),
    "speakerGroup": MessageLookupByLibrary.simpleMessage("Speaker group"),
    "springsSoFar": m314,
    "stageArrived": MessageLookupByLibrary.simpleMessage("In your library"),
    "stageAsked": MessageLookupByLibrary.simpleMessage("Asked"),
    "stageDownloading": MessageLookupByLibrary.simpleMessage("Downloading"),
    "stageFound": MessageLookupByLibrary.simpleMessage("Found"),
    "starsChoice": MessageLookupByLibrary.simpleMessage("Stars"),
    "startFrom": MessageLookupByLibrary.simpleMessage("Start from"),
    "startOn": MessageLookupByLibrary.simpleMessage("Start on"),
    "startTimer": MessageLookupByLibrary.simpleMessage("Start timer"),
    "startToFinish": MessageLookupByLibrary.simpleMessage("Start to finish"),
    "stay": MessageLookupByLibrary.simpleMessage("Stay"),
    "stillLooking": MessageLookupByLibrary.simpleMessage("Still looking"),
    "stillNothing": MessageLookupByLibrary.simpleMessage("Still nothing?"),
    "stillUnopened": MessageLookupByLibrary.simpleMessage("Still unopened"),
    "stopIn": MessageLookupByLibrary.simpleMessage("Stop in"),
    "stopPreviewNamed": m315,
    "stopSaving": MessageLookupByLibrary.simpleMessage("Stop saving"),
    "stopTimer": MessageLookupByLibrary.simpleMessage("Stop timer"),
    "stopWatching": MessageLookupByLibrary.simpleMessage("Stop watching"),
    "stoppedAtSong": m316,
    "stopsAt": m317,
    "storage": MessageLookupByLibrary.simpleMessage("Storage"),
    "streamsFromDeezer": MessageLookupByLibrary.simpleMessage(
      "Streams from Deezer",
    ),
    "summersSoFar": m318,
    "switchBackOn": MessageLookupByLibrary.simpleMessage("Switch it back on"),
    "switchLibrary": m319,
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
    "takenOutWaiting": MessageLookupByLibrary.simpleMessage(
      "Taken out. The server gets it when it is back.",
    ),
    "talkCovers": MessageLookupByLibrary.simpleMessage(
      "Covers of music you don’t own",
    ),
    "talkLidarr": MessageLookupByLibrary.simpleMessage("Albums you ask for"),
    "talkLyrics": MessageLookupByLibrary.simpleMessage(
      "Title and artist, for lyrics",
    ),
    "talkMatches": MessageLookupByLibrary.simpleMessage(
      "Matches albums for Lidarr, finds covers in the check-up",
    ),
    "talkMoving": MessageLookupByLibrary.simpleMessage("Moving covers"),
    "talkNotConnected": m320,
    "talkOcto": MessageLookupByLibrary.simpleMessage(
      "Songs you play but don’t own",
    ),
    "talkOff": m321,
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
    "timesInTheEvening": m322,
    "timesPlayed": m323,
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
    "trackOfCount": m324,
    "tripFlight": MessageLookupByLibrary.simpleMessage("Flight"),
    "tripLonger": MessageLookupByLibrary.simpleMessage("Longer"),
    "tripTrain": MessageLookupByLibrary.simpleMessage("Train"),
    "tripWeekend": MessageLookupByLibrary.simpleMessage("Weekend"),
    "tryAgain": MessageLookupByLibrary.simpleMessage("Try again"),
    "tryAnotherWord": MessageLookupByLibrary.simpleMessage("Try another word."),
    "tryTheDemo": MessageLookupByLibrary.simpleMessage("Try the demo"),
    "typeSongs": MessageLookupByLibrary.simpleMessage("How many songs?"),
    "uiSize": MessageLookupByLibrary.simpleMessage("Size of everything"),
    "ungroup": MessageLookupByLibrary.simpleMessage("Ungroup"),
    "unmute": MessageLookupByLibrary.simpleMessage("Unmute"),
    "unpinNamed": m325,
    "unplayedAlbums": MessageLookupByLibrary.simpleMessage("Unplayed"),
    "unplayedAlbumsNote": m326,
    "upToSize": m327,
    "updateCheckFailed": MessageLookupByLibrary.simpleMessage(
      "Could not look for a new version. Try again later.",
    ),
    "updateIt": MessageLookupByLibrary.simpleMessage("Update"),
    "updateNow": MessageLookupByLibrary.simpleMessage("Update now"),
    "updateText": m328,
    "updatedAgo": m329,
    "updatesItself": MessageLookupByLibrary.simpleMessage("Updates itself"),
    "updatingTo": m330,
    "use": MessageLookupByLibrary.simpleMessage("Use"),
    "useAPhoto": MessageLookupByLibrary.simpleMessage("Use a photo"),
    "useCoverOf": m331,
    "useOcto": MessageLookupByLibrary.simpleMessage("Use Octo"),
    "useThisCover": MessageLookupByLibrary.simpleMessage("Use this cover"),
    "userName": MessageLookupByLibrary.simpleMessage("User name"),
    "userNameNeeded": MessageLookupByLibrary.simpleMessage(
      "Type your user name.",
    ),
    "userToken": MessageLookupByLibrary.simpleMessage("User token"),
    "valueStars": m332,
    "valueTimesIn": m333,
    "versionBuild": m334,
    "versionNumber": m335,
    "versionReady": m336,
    "viewCovers": MessageLookupByLibrary.simpleMessage("Covers"),
    "viewList": MessageLookupByLibrary.simpleMessage("List"),
    "viewOnMusicBrainz": MessageLookupByLibrary.simpleMessage(
      "View on MusicBrainz",
    ),
    "viewWall": MessageLookupByLibrary.simpleMessage("Wall"),
    "volume": MessageLookupByLibrary.simpleMessage("Volume"),
    "volumeOf": m337,
    "waiting": MessageLookupByLibrary.simpleMessage("Waiting"),
    "wantsPassword": MessageLookupByLibrary.simpleMessage(
      "It wants your password again",
    ),
    "wantsPasswordNotice": m338,
    "watchArtist": MessageLookupByLibrary.simpleMessage("Watch"),
    "watchNote": m339,
    "watchTheirNew": MessageLookupByLibrary.simpleMessage(
      "Get their new albums",
    ),
    "watchingArtist": MessageLookupByLibrary.simpleMessage("Watching"),
    "wayArrived": m340,
    "wayAskedNow": MessageLookupByLibrary.simpleMessage("asked just now"),
    "wayHoursLeft": m341,
    "wayListing": m342,
    "wayMinutesLeft": m343,
    "wayNothingYet": MessageLookupByLibrary.simpleMessage("Nothing found yet"),
    "wayPercent": m344,
    "wayProblem": MessageLookupByLibrary.simpleMessage(
      "Stopped. Have a look in Lidarr.",
    ),
    "wayWaiting": MessageLookupByLibrary.simpleMessage("waiting to start"),
    "weeks": MessageLookupByLibrary.simpleMessage("Weeks"),
    "welcome": MessageLookupByLibrary.simpleMessage("Welcome"),
    "welcomeFillsUp": MessageLookupByLibrary.simpleMessage(
      "After a few evenings this page fills up: what you left halfway, what you haven’t heard for a while, what goes together.",
    ),
    "welcomeText": MessageLookupByLibrary.simpleMessage(
      "Rondo plays the library on your own server: Navidrome, or anything that speaks Subsonic.",
    ),
    "welcomeTextShort": MessageLookupByLibrary.simpleMessage(
      "Rondo doesn’t know what you like yet, so here is your library, as it is.",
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
    "whatThisUses": MessageLookupByLibrary.simpleMessage("What this uses"),
    "whereMusicLives": MessageLookupByLibrary.simpleMessage(
      "Where does your music live?",
    ),
    "whereYouLeftOff": MessageLookupByLibrary.simpleMessage(
      "Where you left off",
    ),
    "whichArtists": MessageLookupByLibrary.simpleMessage("Which artists"),
    "whileCharging": MessageLookupByLibrary.simpleMessage("While charging"),
    "whoRondoTalksTo": MessageLookupByLibrary.simpleMessage(
      "Who Rondo talks to",
    ),
    "wholeAlbumAdded": MessageLookupByLibrary.simpleMessage("Added"),
    "wholeAlbums": MessageLookupByLibrary.simpleMessage("Whole albums"),
    "whosListening": MessageLookupByLibrary.simpleMessage("Who’s listening?"),
    "whyAfternoon": MessageLookupByLibrary.simpleMessage(
      "You play it in the afternoon",
    ),
    "whyArtist": MessageLookupByLibrary.simpleMessage(
      "You play a lot by this artist",
    ),
    "whyEvening": MessageLookupByLibrary.simpleMessage(
      "You play it in the evening",
    ),
    "whyGenre": m345,
    "whyLikeArtist": m346,
    "whyLoved": MessageLookupByLibrary.simpleMessage("You love this one"),
    "whyLovedLongAgo": m347,
    "whyMorning": MessageLookupByLibrary.simpleMessage(
      "You play it in the morning",
    ),
    "whyNeverPlayed": MessageLookupByLibrary.simpleMessage("Never played"),
    "whyNight": MessageLookupByLibrary.simpleMessage(
      "You play it late at night",
    ),
    "whyNotForLong": m348,
    "whyPlayed": m349,
    "wifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "wintersSoFar": m350,
    "withoutCover": MessageLookupByLibrary.simpleMessage(
      "Albums without a cover",
    ),
    "withoutCoverText": MessageLookupByLibrary.simpleMessage(
      "Pick one from MusicBrainz",
    ),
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
    "yearAgoThisWeek": MessageLookupByLibrary.simpleMessage(
      "A year ago this week",
    ),
    "yearAgoToday": MessageLookupByLibrary.simpleMessage("A year ago today"),
    "yearsAgoThisWeek": m351,
    "yearsAgoToday": m352,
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
    "yourYear": m353,
  };
}
