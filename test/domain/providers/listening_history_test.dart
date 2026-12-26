import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/history/comes_back.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/play_history_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _Plays extends Mock implements PlayHistoryDatabase {
  List<({String songId, DateTime playedAt})> rows = [];
  Map<String, LibraryItem> copies = {};
  int reads = 0;

  @override
  Future<List<({String songId, DateTime playedAt})>> playsSince(
    DateTime since,
  ) async {
    reads++;
    return rows;
  }

  @override
  Future<Map<String, LibraryItem>> playedSongsByIds(List<String> ids) async => {
    for (final id in ids) id: ?copies[id],
  };
}

List<LibraryItem> _album(String id) => [
  for (var i = 1; i <= 10; i++)
    LibraryItem(
      id: '$id-$i',
      name: '$id song $i',
      kind: ItemKind.song,
      albumId: id,
      albumName: id,
      albumArtist: 'Marlow Vance',
      artists: const [ArtistRef(id: 'm', name: 'Marlow Vance')],
      indexNumber: i,
      duration: const Duration(minutes: 4),
    ),
];

void main() {
  final now = DateTime(2026, 12, 22, 20);
  late _Plays plays;

  Future<ProviderContainer> make({
    bool offline = false,
    List<DownloadedSong> saved = const [],
  }) async => createProviderContainer(
    overrides: [
      currentUserProvider.overrideWith(
        (_) => const User(userId: 'u', token: 't'),
      ),
      currentServerIdProvider.overrideWith((_) => 's'),
      isOfflineProvider.overrideWithValue(offline),
      clockProvider.overrideWithValue(() => now),
      librarySongsProvider.overrideWith((_) async => _album('a') + _album('b')),
      playHistoryDatabaseProvider.overrideWithValue(plays),
      downloadedSongsProvider.overrideWith((_) async => saved),
    ],
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    plays = _Plays()
      ..rows = [
        for (final id in ['a', 'b'])
          for (var i = 1; i <= 10; i++)
            (
              songId: '$id-$i',
              playedAt: DateTime(2025, 12, 22, 19, 4 * i).toUtc(),
            ),
      ];
  });

  test(
    'plays of a replaced file count for the song that is there now',
    () async {
      plays
        ..rows = [(songId: 'old', playedAt: DateTime(2026, 5).toUtc())]
        ..copies = {'old': _album('a').first.copyWith(id: 'old')};
      final history = await (await make()).read(
        listeningHistoryProvider.future,
      );
      expect(history.plays.single.song.id, 'a-1');
    },
  );

  test('the list is made once a day and then kept', () async {
    final first = await (await make()).read(comesBackProvider.future);
    expect(first.map((e) => e.kind), everyElement(ComeBackKind.yearAgo));
    expect(first, hasLength(2));

    plays.rows = [];
    final again = await (await make()).read(comesBackProvider.future);
    expect(
      [for (final entry in again) entry.album.id],
      [for (final entry in first) entry.album.id],
    );
  });

  test('offline only albums that are here from first song to last', () async {
    final container = await make(
      offline: true,
      saved: [
        for (final song in [..._album('a'), _album('b').first])
          DownloadedSong(
            item: song,
            filePath: '',
            sizeInBytes: 0,
            downloadDate: now,
          ),
      ],
    );
    final list = await container.read(comesBackProvider.future);
    expect(list.map((entry) => entry.album.id), ['a']);
  });

  group('the order of Home', () {
    test('is the usual one when nothing was stored', () {
      expect(HomeRow.parse(''), HomeRow.values);
    });

    test(
      'starts with the rows of version 1, Recently added and the others off',
      () {
        const usual = [
          HomeRow.recentlyAdded,
          HomeRow.recentReleases,
          HomeRow.madeForYou,
          HomeRow.recentlyPlayed,
          HomeRow.favourites,
          HomeRow.playlists,
          HomeRow.frequentlyPlayed,
        ];
        expect(HomeRow.values.take(usual.length), usual);
        for (final row in HomeRow.values) {
          expect(
            row.hidden.defaultValue,
            row == HomeRow.recentlyAdded || !usual.contains(row),
            reason: row.name,
          );
        }
      },
    );

    test('keeps a chosen order and finds a place for new rows', () {
      final order = HomeRow.parse('madeForYou,nonsense,leftOff,recentlyAdded');
      expect(order.take(3), [
        HomeRow.madeForYou,
        HomeRow.recentlyPlayed,
        HomeRow.favourites,
      ]);
      expect(
        order.indexOf(HomeRow.recentReleases),
        order.indexOf(HomeRow.recentlyAdded) + 1,
      );
      expect(order.toSet(), HomeRow.values.toSet());
      expect(order, hasLength(HomeRow.values.length));
    });
  });
}
