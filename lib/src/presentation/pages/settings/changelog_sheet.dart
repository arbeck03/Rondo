import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// One release in the changelog, newest first in [changelog].
class ChangelogRelease {
  const ChangelogRelease(this.version, this.notes);

  final String version;
  final List<String> notes;
}

/// The release notes bundled with the app.
const changelog = [
  ChangelogRelease('2.0.5', [
    'Settings and connection sheets now stay cleanly above the on-screen keyboard',
    'Strong pull-to-refresh on artist pages reloads albums, popular tracks, latest release and similar artists',
    'Fixed artist search returning incomplete profiles instead of the full artist discography',
    'More reliable artist profile navigation from the player, album pages and menus',
    'Fixed playback stalls, silent starts and seeks jumping back to the start of a track',
    'Fixed periodic Search tab freezes when switching back from another tab',
  ]),
  ChangelogRelease('2.0.4', [
    'Share links for albums, songs and Octo catalogue albums via your own rondo-share service under Settings › Connections',
    'Album page menu now includes Share link alongside track and catalogue menus',
  ]),
  ChangelogRelease('2.0.3', [
    'Much faster search: local matching and typo recovery run in the background with a prebuilt index, and Subsonic searches use a single request',
    'Smoother scrolling and fewer freezes on slower phones: resized cover thumbnails, background library indexing, cached download lookups and isolated mini-player updates',
    'Results and sections glide smoothly into place when artists, covers or feeds finish loading',
    'Fuzzy search finds artists, albums and songs despite typos, and ranks results by popularity and the genres you listen to',
    'Share a song or album as a browser link through your own rondo-share service under Settings › Connections',
    'Faster covers, popular tracks and latest releases, with smoother lookahead and skip steering in Drift and Infinite Play',
  ]),
  ChangelogRelease('2.0.2', [
    'Small improvements',
  ]),
  ChangelogRelease('2.0.1', [
    'New covers for Liked songs, On repeat and the mixes made for you',
    'Change the cover of any playlist or mix: hold it and choose Change cover. Use a photo, an album cover, words or a sign; you can undo it, and a daily mix keeps your cover',
    'Popular tracks that are not in your library start much faster',
    'Artist pages leave out releases by other artists with the same name',
    'Recently added is off on the home page until you switch it on under Arrange Home',
  ]),
  ChangelogRelease('2.0.0', [
    'Rondo has a new design on every screen: player, home, library, albums, playlists, artists, search and settings',
    'Drift: press the ring on the home page for music that suits you, without end. Tune it, and see why a song was chosen',
    'Likes, ratings and playlist changes work without the server; it gets them when it is back',
    'Continue on another device: the home page offers what you played last on your other phone, tablet or computer',
    'When a song\'s file is replaced on the server, the new one keeps your like, and playlists offer to put lost songs back',
    'Arrange the rows of the home page as you like, and see everything you played recently or often',
    'Popular tracks start faster, and missing covers and artist photos are filled in or shown plainly',
  ]),
  ChangelogRelease('1.2.6', [
    'Rondo tells you when a new version is out and installs it for you; turn the background check off in Settings › About',
    'Artists that are not in your library open the new artist page, with popular tracks, latest release and Add to Lidarr',
    'Next and previous work at once when you play from Popular tracks, also from the notification and headphones',
    'Tablets in landscape get their own layout: a side rail, two panes for albums, playlists, artists and settings, and a wide player with lyrics and queue',
    'Six true-black colour schemes: Amber, Lilac, Jade, Rose, Volt and Bone',
    'Artist pages show each release with its own cover, even when the server gives many albums the same picture',
  ]),
  ChangelogRelease('1.2.5', [
    'New artist page on phones: a big photo, favourite, pin, download all, mix, shuffle and play, genres and the story of the artist',
    'Popular tracks come from Deezer; the ones you don\'t have play through Octo. Open the full list to play, shuffle, sort or search it',
    'Latest release comes from Deezer, with its date, even when it is not in your library yet',
    'Albums and Singles and EPs include the releases you don\'t have, marked with the Deezer logo; Discography lists them all by kind',
    'With Lidarr connected: delete songs and albums from the server, or download the missing songs of an album to it',
    'Recommendations know a song by its artist and title, so copies in your library and on Octo count as one',
  ]),
  ChangelogRelease('1.2.4', [
    'Search puts first what you are most likely to pick: of two songs with the same title, the one by the artist or genre you listen to',
    'Search orders its sections for each search: an artist\'s name shows the artist first, then their songs and albums; a song title shows songs first',
    'Search learns from what you open, and lists songs from your whole library, not only the server\'s first results',
  ]),
  ChangelogRelease('1.2.3', [
    'Show full album: the songs you lack look like the rest of the album',
  ]),
  ChangelogRelease('1.2.2', [
    'Album menu: "Show full album" lists every song of the album, the ones you lack too; tap one to play it through Octo',
  ]),
  ChangelogRelease('1.2.1', [
    'A downloaded album or playlist that gained songs shows a download button with the number of new songs; it fetches only those',
    'Liked songs loads all your songs while you scroll, without stopping every 100',
    'Each playlist remembers the sort you picked, and so does Liked songs',
  ]),
  ChangelogRelease('1.2.0', [
    'Settings › Servers: enable Octo to play albums and songs that are not in your library',
    'Songs from Octo can be queued, liked, downloaded, added to playlists and added to your library, one at a time or a whole album',
    'ListenBrainz listens from Octo include the album name',
    'Catalogue covers are shown in colour',
    'Messages appear at the top of the screen',
  ]),
  ChangelogRelease('1.1.1', [
    'Search shows your recent searches and recently opened albums, artists, playlists and songs when the field is empty',
    'Search results get tabs: All, Playlists, Albums, Artists and Songs',
    'Filter search results by Downloaded, Favourites, Lossless, genre and release decade',
    'Scrolling search results hides the keyboard instead of closing search',
    'Search filter buttons no longer flicker or stretch',
    'Artists who share a name stay apart in the catalogue, so their albums no longer mix',
    'New On Repeat cover',
    'Downloaded songs show a smaller arrow instead of a green circle',
    'Playback starts sooner and recovers faster after a stall',
    'Downloads are more reliable: if the phone\'s downloader fails, Rondo fetches the song itself, and songs already downloaded are kept',
    'A clearer message when ListenBrainz refuses your account',
    'Stats: artists and songs that are not in your library line up with the rest',
    'Stats finds artists with many joint credits in your library again, so their menu and photo show',
    'Tap the song title in the player to open its album',
  ]),
  ChangelogRelease('1.1.0', [
    'Infinite playback learns what you like: it follows the songs you just played and mixes in about a third you have not heard',
    'New daily playlists: Daily Mix 1–3 by the styles you play most, Discover, Rediscover and ListenBrainz picks',
    'Skipped songs come up less often for a while, without counting against the artist',
    'Settings › Player › Your taste shows what Rondo has learned; a switch turns it off',
    'Stats rank your top artists by time listened instead of play count',
    'With a dark theme the app icon takes the theme colours; it changes after you leave the app',
  ]),
  ChangelogRelease('1.0.1', [
    'Listening stats from ListenBrainz: top artists, albums and songs, and when you listen',
    'Genre covers drawn to match the genre, and a new Liked songs cover',
    'More options in Home and Interface settings, and a changelog in About',
    'Smaller search bar in Browse: results start right under the field',
    'Fixes for scrobbling and downloads',
  ]),
  ChangelogRelease('1.0.0', [
    'Meet Rondo: a Navidrome and Subsonic player for Android phones',
    'New Black & Ice design, nine colour schemes and three fonts',
    'Search also finds artists and albums from the MusicBrainz catalogue',
    'Request missing albums through your own Lidarr',
    'Synced lyrics, sleep timer, downloads and playback on DLNA speakers',
  ]),
];

String _platformNote(String note) {
  if (kIsWeb || !Platform.isIOS) return note;
  return note
      .replaceAll('Android phones', 'iPhone and iPad')
      .replaceAll('Android', 'iOS');
}

/// Opens the changelog sheet (`ice-H-Changelog`).
Future<void> showChangelogSheet(BuildContext context) => showRondoSheet<void>(
  context,
  builder: (_) => const ChangelogSheet(),
);

/// Each release as an accent label over its notes, then "Got it". The
/// newest release is "Rondo x.y.z", older ones "Version x.y.z".
class ChangelogSheet extends StatelessWidget {
  const ChangelogSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          SheetTitle(S.of(context).whatChanged),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, release) in changelog.indexed) ...[
                    GroupLabel(
                      i == 0
                          ? 'Rondo ${release.version}'
                          : 'Version ${release.version}',
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      child: Text(
                        release.notes
                            .map((n) => '• ${_platformNote(n)}')
                            .join('\n'),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                          color: p.text,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: PrimaryButton(
              label: S.of(context).gotIt,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}
