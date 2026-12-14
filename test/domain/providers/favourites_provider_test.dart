import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../provider_container.dart';

class MockMediaServerClient extends Mock implements MediaServerClient {}

const _playlist = LibraryItem(
  id: 'p1',
  name: 'Road Trip',
  kind: ItemKind.playlist,
);

void main() {
  late MockMediaServerClient client;

  setUpAll(() => registerFallbackValue(const LibraryQuery()));

  setUp(() {
    client = MockMediaServerClient();
    when(() => client.getPlaylists(any())).thenAnswer(
      (_) async => const LibraryPage(items: [_playlist], totalRecordCount: 1),
    );
  });

  ProviderContainer containerWith(
    MediaServerCapabilities capabilities, {
    List<Override> overrides = const [],
  }) {
    when(() => client.capabilities).thenReturn(capabilities);
    return createProviderContainer(
      overrides: [
        mediaServerClientProvider.overrideWithValue(client),
        currentUserProvider.overrideWith(
          (_) => const User(userId: 'user-1', token: 't'),
        ),
        isOfflineProvider.overrideWithValue(false),
        ...overrides,
      ],
    );
  }

  group('favouritePlaylistsProvider', () {
    test('- asks the server for favourite playlists only', () async {
      final container = containerWith(const MediaServerCapabilities());

      final playlists = await container.read(
        favouritePlaylistsProvider.future,
      );

      expect(playlists, [_playlist]);
      final query =
          verify(() => client.getPlaylists(captureAny())).captured.single
              as LibraryQuery;
      expect(query.filters, {ItemFilterFlag.favorite});
    });

    test(
      '- skips the server when it cannot list favourite playlists',
      () async {
        final container = containerWith(
          const MediaServerCapabilities(playlistFavourites: false),
        );

        final playlists = await container.read(
          favouritePlaylistsProvider.future,
        );

        expect(playlists, isEmpty);
        verifyNever(() => client.getPlaylists(any()));
      },
    );
  });

  group('homeFavouritesProvider', () {
    test('- lists favourite playlists ahead of favourite albums', () async {
      const album = LibraryItem(id: 'a1', name: 'Album', kind: ItemKind.album);
      final container = containerWith(
        const MediaServerCapabilities(),
        overrides: [
          favouriteAlbumsProvider.overrideWith((_) async => const [album]),
        ],
      );

      final sub = container.listen(homeFavouritesProvider, (_, _) {});
      await container.read(favouriteAlbumsProvider.future);
      await container.read(favouritePlaylistsProvider.future);

      expect(sub.read().value, [_playlist, album]);
    });

    test('- keeps showing the list while a refresh is loading', () async {
      const album = LibraryItem(id: 'a1', name: 'Album', kind: ItemKind.album);
      when(() => client.getAlbums(any())).thenAnswer(
        (_) async => const LibraryPage(items: [album], totalRecordCount: 1),
      );
      final container = containerWith(const MediaServerCapabilities());
      final states = <AsyncValue<List<LibraryItem>>>[];
      container.listen(
        homeFavouritesProvider,
        (_, next) => states.add(next),
        fireImmediately: true,
      );
      await pumpEventQueue();
      states.clear();

      container
        ..invalidate(favouriteAlbumsProvider)
        ..invalidate(favouritePlaylistsProvider);
      await pumpEventQueue();

      final shown = [
        for (final state in states)
          state.when(
            data: (_) => 'list',
            error: (_, _) => 'error',
            loading: () => 'placeholder',
          ),
      ];
      expect(shown, everyElement('list'));
      expect(container.read(homeFavouritesProvider).value, [_playlist, album]);
    });

    test('- reports a failed load', () async {
      when(() => client.getAlbums(any())).thenThrow(Exception('down'));
      final container = containerWith(const MediaServerCapabilities());
      final sub = container.listen(homeFavouritesProvider, (_, _) {});
      await expectLater(
        container.read(favouriteAlbumsProvider.future),
        throwsException,
      );

      expect(sub.read().hasError, isTrue);
    });
  });

  group('liked songs order', () {
    test('- defaults to newest liked when the server knows like times', () {
      final filter = defaultLikedSongsFilter(
        const MediaServerCapabilities(likedTimestamp: true),
      );
      expect(filter.orderBy, EntityFilter.dateLiked);
      expect(filter.desc, isTrue);
    });

    test('- falls back to newest added when it does not', () {
      final filter = defaultLikedSongsFilter(const MediaServerCapabilities());
      expect(filter.orderBy, EntityFilter.dateCreated);
      expect(filter.desc, isTrue);
    });

    for (final (likedTimestamp, expected) in [
      (true, ItemSort.dateLiked),
      (false, ItemSort.dateCreated),
    ]) {
      test(
        '- fetching every liked song uses the default order '
        '(like times known: $likedTimestamp)',
        () async {
          when(() => client.capabilities).thenReturn(
            MediaServerCapabilities(likedTimestamp: likedTimestamp),
          );
          when(() => client.getAllSongs(any())).thenAnswer(
            (_) async => const LibraryPage(),
          );

          await fetchAllFavouriteSongs(client);

          final query =
              verify(() => client.getAllSongs(captureAny())).captured.single
                  as LibraryQuery;
          expect(query.sort, expected);
          expect(query.direction, SortDirection.descending);
        },
      );
    }
  });

  group('favouriteSongsListProvider', () {
    List<LibraryItem> likedSongs(int count) => [
      for (var i = 0; i < count; i++)
        LibraryItem(id: 's$i', name: 'Song $i', kind: ItemKind.song),
    ];

    void serve(List<LibraryItem> all) {
      when(() => client.getAllSongs(any())).thenAnswer((invocation) async {
        final query = invocation.positionalArguments.single as LibraryQuery;
        final end = (query.startIndex + query.limit).clamp(0, all.length);
        return LibraryPage(
          items: all.sublist(query.startIndex.clamp(0, end), end),
          totalRecordCount: all.length,
        );
      });
    }

    const filter = Filter(orderBy: EntityFilter.sortName);

    test('- shows the first page, then loads the rest by itself', () async {
      serve(likedSongs(730));
      final container = containerWith(const MediaServerCapabilities());
      final sub = container.listen(
        favouriteSongsListProvider(filter),
        (_, _) {},
      );

      final first = await container.read(
        favouriteSongsListProvider(filter).future,
      );
      expect(first.items, hasLength(FavouriteSongsNotifier.firstPageSize));
      expect(first.complete, isFalse);

      for (var i = 0; i < 20 && !sub.read().requireValue.complete; i++) {
        await pumpEventQueue();
      }
      final last = sub.read().requireValue;
      expect(last.items, hasLength(730));
      expect(last.items.map((s) => s.id).toSet(), hasLength(730));
      expect(last.complete, isTrue);
    });

    test('- is complete at once when everything fits the first page', () async {
      serve(likedSongs(40));
      final container = containerWith(const MediaServerCapabilities());
      container.listen(favouriteSongsListProvider(filter), (_, _) {});

      final page = await container.read(
        favouriteSongsListProvider(filter).future,
      );
      expect(page.items, hasLength(40));
      expect(page.complete, isTrue);
      await pumpEventQueue();
      final queries = verify(
        () => client.getAllSongs(captureAny()),
      ).captured.cast<LibraryQuery>();
      expect(queries.map((q) => q.startIndex), everyElement(0));
    });
  });
}
