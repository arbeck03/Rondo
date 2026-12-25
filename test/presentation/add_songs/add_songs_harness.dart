import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/playlists/song_lines.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/song_finder_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:mocktail/mocktail.dart';

import '../design/board_library.dart';

/// The songs of the board `AddBasket`; the first eight are in "Night drive".
final addLibrary = [
  for (final (album, title, artist) in const [
    ('Night Ferry', 'Pilot Boat', 'Juno Pale'),
    ('Static Bloom', 'Half Light', 'Vesper Unit'),
    ('Second Light', 'Meridian', 'Kaito Brandt'),
    ('Low Tide Signals', 'Harbour Lights', 'Marlow Vance'),
    ('Tin Cathedral', 'Nave', 'Odd Meridian'),
    ('Salt & Wire', 'Copper', 'Vesper Unit'),
    ('Kite Season', 'Line Out', 'Kaito Brandt'),
    ('Amber Rooms', 'Amber', 'Sela North'),
    ('Glass Harbor', 'Harbor Wall', 'Marlow Vance'),
    ('Glass Harbor', 'Undersea', 'Marlow Vance'),
    ('Glass Harbor', 'Glass Harbor', 'Marlow Vance'),
    ('Low Tide Signals', 'Cold Quay', 'Marlow Vance'),
    ('Low Tide Signals', 'Lamplighter', 'Marlow Vance'),
    ('Low Tide Signals', 'Slack Water', 'Marlow Vance'),
    ('Low Tide Signals', 'Foghorn', 'Marlow Vance'),
    ('Northbound', 'Treeline', 'Ilse Harrow'),
    ('Undergrowth', 'Fern Line', 'Ilse Harrow'),
    ('Undergrowth', 'Charcoal', 'Ilse Harrow'),
    ('Paper Suns', 'Slow Orbit', 'The Quiet Arcade'),
    ('Slow Weather', 'Low Cloud', 'Juno Pale'),
    ('Second Light', 'Afterlight', 'Kaito Brandt'),
    ('Static Bloom', 'Night Bus', 'Vesper Unit'),
    ('Amber Rooms', 'Hallway Light', 'Sela North'),
    ('Kite Season', 'High Wire', 'Kaito Brandt'),
  ])
    boardSong(title, artist, album: album),
];

LibraryItem addSong(String name) =>
    addLibrary.firstWhere((song) => song.name == name);

List<LibraryItem> get insidePlaylist => addLibrary.sublist(0, 8);

/// Finds songs in [addLibrary]; answers when told to with [held].
class FakeFinder extends Mock implements SongFinder {
  List<LibraryItem> fitting = addLibrary.sublist(8, 20);
  bool lately = false;
  Object? searchError;
  bool onPhoneOnly = false;

  /// The songs of every album; the library's own when null.
  List<LibraryItem>? album;
  int suggestionCalls = 0;
  final searches = <String>[];

  /// Searches that wait for their completer.
  final held = <String, Completer<FoundSongs>>{};

  @override
  Future<SuggestedSongs> suggestions(List<LibraryItem> playlist) async {
    suggestionCalls++;
    return (songs: fitting, lately: lately);
  }

  /// What is like a song, by its name; nothing for the others.
  final alike = <String, List<LibraryItem>>{};

  /// Holds back every answer to [similarTo].
  Completer<void>? similarWaits;

  @override
  Future<List<LibraryItem>> similarTo(
    LibraryItem song, {
    Iterable<LibraryItem> exclude = const [],
    int count = 10,
  }) async {
    await similarWaits?.future;
    return alike[song.name] ?? const [];
  }

  /// Lines being looked up now, and the most there ever were.
  int looking = 0;
  int mostLooking = 0;
  final looked = <String>[];
  bool silent = false;
  List<LibraryItem> library = addLibrary;

  @override
  Future<LineMatch> matchLine(String line, {bool askServer = true}) async {
    looked.add(line);
    looking++;
    if (looking > mostLooking) mostLooking = looking;
    await Future<void>.delayed(const Duration(milliseconds: 10));
    looking--;
    final songs = SongLineIndex(library).find(line);
    return (songs: songs, sure: songs.isNotEmpty || !silent);
  }

  FoundSongs found(String term) {
    final word = term.toLowerCase();
    bool fits(LibraryItem song) =>
        '${song.name}|${song.artistLabel}|${song.albumName}'
            .toLowerCase()
            .contains(word);
    final songs = addLibrary.where(fits).toList();
    return (
      songs: songs,
      albums: [
        for (final name in {for (final song in songs) song.albumName!})
          boardAlbum(
            name,
            addLibrary.firstWhere((s) => s.albumName == name).albumArtist!,
            2020,
          ).copyWith(
            songCount: addLibrary.where((s) => s.albumName == name).length,
          ),
      ],
      onPhoneOnly: onPhoneOnly,
    );
  }

  @override
  Future<FoundSongs> search(String term) async {
    searches.add(term);
    if (held[term] case final waiting?) return waiting.future;
    if (searchError case final error?) throw error;
    return found(term);
  }

  @override
  Future<List<LibraryItem>> songsOf(LibraryItem album) async =>
      this.album ??
      [
        for (final song in addLibrary)
          if (song.albumName == album.name) song,
      ];
}

/// The circles of the ticked songs on the screen.
Finder get tickedMarks =>
    find.byWidgetPredicate((w) => w is SelectionMark && w.selected);

extension AddSongsTester on WidgetTester {
  Future<void> look(String words) async {
    await enterText(find.byType(RondoSearchField), words);
    await pump(const Duration(milliseconds: 350));
    await pump(const Duration(milliseconds: 50));
    await pump();
  }

  Future<void> tick(String name) async {
    await tap(find.text(name));
    await pump(const Duration(milliseconds: 50));
    await pump();
  }

  Future<void> steps([int times = 6]) async {
    for (var i = 0; i < times; i++) {
      await pump(const Duration(milliseconds: 100));
    }
  }
}
