import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/exceptions/exceptions.dart';
import 'package:jplayer/src/core/recommendations/library_index.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/core/recommendations/taste_profile.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/play_history_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/song_finder_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../presentation/add_songs/add_songs_harness.dart';
import '../../presentation/design/board_library.dart';
import '../../provider_container.dart';

class _Library extends AutoDisposeAsyncNotifier<LibraryItem?>
    with Mock
    implements CurrentLibraryNotifier {
  @override
  Future<LibraryItem?> build() async => null;
}

class _Client extends BoardClient {
  Object? error;
  List<LibraryItem> hits = [];
  List<LibraryItem> mix = [];
  final mixesOf = <String>[];

  @override
  Future<LibraryPage> searchSongs(SearchQuery query) async =>
      error != null ? throw error! : LibraryPage(items: hits);

  @override
  Future<LibraryPage> searchAlbums(SearchQuery query) async =>
      throw const OfflineException();

  @override
  Future<List<LibraryItem>> getInstantMix(
    String itemId, {
    int limit = 100,
  }) async {
    mixesOf.add(itemId);
    return mix;
  }
}

class _History extends Mock implements PlayHistoryDatabase {
  Map<String, DateTime> plays = {};
  Map<String, LibraryItem> songs = {};

  @override
  Future<Map<String, DateTime>> lastPlays() async => plays;

  @override
  Future<Map<String, LibraryItem>> playedSongsByIds(List<String> ids) async => {
    for (final id in ids)
      if (songs[id] case final song?) id: song,
  };
}

Recommender recommenderOf(List<LibraryItem> songs) {
  final library = LibraryIndex(songs);
  return Recommender(
    library: library,
    profile: TasteProfile.build(
      library: library,
      plays: const [],
      skips: const [],
      starred: const {},
      now: DateTime.utc(2026),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Client client;
  late _History history;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    client = _Client();
    history = _History();
  });

  Future<SongFinder> finder({
    bool offline = false,
    List<LibraryItem>? library,
    Recommender? recommender,
  }) async {
    final container = createProviderContainer(
      overrides: [
        mediaServerClientProvider.overrideWithValue(client),
        playHistoryDatabaseProvider.overrideWithValue(history),
        isOfflineProvider.overrideWithValue(offline),
        currentLibraryProvider.overrideWith(_Library.new),
        librarySongsProvider.overrideWith((_) async => library ?? addLibrary),
        recommenderProvider.overrideWith((_) async => recommender),
      ],
    );
    await container.read(librarySongsProvider.future);
    await container.read(recommenderProvider.future);
    return container.read(songFinderProvider);
  }

  List<String> names(List<LibraryItem> items) => [
    for (final item in items) item.name,
  ];

  test('the server and the phone search together', () async {
    client.hits = [
      boardSong('Harbor Unknown', 'New Band'),
      boardSong('Harbor Stream', 'Octo').copyWith(octoExternal: true),
    ];
    final found = await (await finder()).search('harbor');
    expect(names(found.songs), contains('Harbor Unknown'));
    expect(names(found.songs), contains('Harbor Wall'));
    expect(names(found.songs), isNot(contains('Harbor Stream')));
    expect(found.onPhoneOnly, isFalse);
  });

  test('without the server the phone searches songs and albums', () async {
    client.error = const OfflineException();
    for (final offline in [true, false]) {
      final found = await (await finder(offline: offline)).search('glass har');
      expect(names(found.songs), contains('Glass Harbor'));
      expect(names(found.albums), ['Glass Harbor']);
      expect(found.albums.single.songCount, 3);
      expect(found.onPhoneOnly, isTrue);
    }
  });

  test('without server and library the search fails', () async {
    client.error = const OfflineException();
    final songs = await finder(offline: true, library: const []);
    await expectLater(songs.search('x'), throwsA(isA<OfflineException>()));
  });

  test('suggestions leave out what the playlist has', () async {
    final songs = await finder(recommender: recommenderOf(addLibrary));
    final suggested = await songs.suggestions(insidePlaylist);
    expect(suggested.lately, isFalse);
    expect(suggested.songs, isNotEmpty);
    final inside = {for (final song in insidePlaylist) song.id};
    expect(suggested.songs.any((song) => inside.contains(song.id)), isFalse);
    expect({
      for (final song in suggested.songs) song.id,
    }, hasLength(suggested.songs.length));
  });

  test('without a recommender the server suggests', () async {
    client.mix = [insidePlaylist.first, addSong('Undersea')];
    final suggested = await (await finder()).suggestions(insidePlaylist);
    expect(names(suggested.songs), ['Undersea']);
    expect(suggested.lately, isFalse);
  });

  test('nothing fits: what was played last, newest first', () async {
    final gone = boardSong('Gone', 'Nobody');
    history
      ..plays = {
        addSong('Foghorn').id: DateTime.utc(2026, 1, 3),
        addSong('Undersea').id: DateTime.utc(2026, 1, 9),
        insidePlaylist.first.id: DateTime.utc(2026, 1, 10),
        gone.id: DateTime.utc(2026, 1, 11),
      }
      ..songs = {gone.id: gone};
    final songs = await finder();
    final suggested = await songs.suggestions(insidePlaylist);
    expect(suggested.lately, isTrue);
    expect(names(suggested.songs), ['Undersea', 'Foghorn']);
    expect((await songs.suggestions(const [])).lately, isTrue);
  });

  test('similar songs from the library, none of them known already', () async {
    final songs = await finder(recommender: recommenderOf(addLibrary));
    final found = await songs.similarTo(
      addSong('Cold Quay'),
      exclude: [...insidePlaylist, addSong('Foghorn')],
    );
    expect(names(found), contains('Lamplighter'));
    expect(names(found), isNot(contains('Foghorn')));
    expect(names(found), isNot(contains('Harbour Lights')));
    expect(names(found), isNot(contains('Cold Quay')));
    // Nothing ties them together.
    expect(names(found), isNot(contains('Treeline')));
  });

  test('without a recommender the server knows what is similar', () async {
    client.mix = [
      insidePlaylist.first,
      addSong('Undersea'),
      boardSong('Stream', 'Octo').copyWith(octoExternal: true),
    ];
    final song = addSong('Cold Quay');
    final online = await finder();
    expect(names(await online.similarTo(song, exclude: insidePlaylist)), [
      'Undersea',
    ]);
    final offline = await finder(offline: true);
    expect(await offline.similarTo(song), isEmpty);
  });

  test('a line: the phone first, the server for the rest', () async {
    final songs = await finder();
    client.hits = [boardSong('Снег', 'Новая группа')];
    expect(names((await songs.matchLine('undersea')).songs), ['Undersea']);
    final fresh = await songs.matchLine('новая группа — снег');
    expect(names(fresh.songs), ['Снег']);
    // What the server finds must still be the song of the line.
    final missing = await songs.matchLine('Tide Machine');
    expect(missing.songs, isEmpty);
    expect(missing.sure, isTrue);
    client.error = const OfflineException();
    expect((await songs.matchLine('Tide Machine')).sure, isFalse);
    expect((await songs.matchLine('Undersea')).sure, isTrue);
    final offline = await finder(offline: true);
    expect((await offline.matchLine('Tide Machine')).sure, isTrue);
  });
}
