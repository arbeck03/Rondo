import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/playlist_cover/built_in_cover.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/data/storages/playlist_cover_database.dart';
import 'package:jplayer/src/data/storages/playlist_cover_files.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/widgets/bar_messenger.dart';
import 'package:jplayer/src/presentation/widgets/playlist_cover_editor.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

import 'board_library.dart';
import 'design_harness.dart';

class _Database implements PlaylistCoverDatabase {
  final rows = <String, StoredPlaylistCover>{};

  @override
  String get serverId => 'boards';

  @override
  String? get userId => 'me';

  @override
  Future<List<StoredPlaylistCover>> all() async => [...rows.values];

  @override
  Future<void> save(StoredPlaylistCover cover) async =>
      rows[cover.playlistId] = cover;

  @override
  Future<void> delete(String playlistId) async => rows.remove(playlistId);

  @override
  Future<void> deleteAll() async => rows.clear();
}

/// Boards `PhoneHold` to `PhoneDone`: making a cover for a daily mix.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadDesignFonts);

  final mix = LibraryItem(
    id: EphemeralPlaylistId.dailyMix('daily-1', DateTime(2026, 12, 26)),
    name: 'Daily Mix 1',
    kind: ItemKind.playlist,
  );
  final songs = [
    for (final (index, asset) in [
      Images.artistLargeSample,
      Images.coverSample,
      Images.librarySample,
    ].indexed)
      LibraryItem(
        id: 'song-$index',
        name: 'Song $index',
        kind: ItemKind.song,
        albumId: 'album-$index',
        albumName: 'Album $index',
        images: ImageRefs(primary: asset),
      ),
  ];

  late Directory dir;
  late PlaylistCoversNotifier covers;
  late Uint8List? photo;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('Open'));
    await settle(tester);
  }

  Future<void> start(WidgetTester tester) async {
    dir =
        await tester.runAsync(
          () => Directory.systemTemp.createTemp('cover_editor'),
        ) ??
        Directory.systemTemp;
    addTearDown(() => dir.deleteSync(recursive: true));
    covers = PlaylistCoversNotifier(
      _Database(),
      PlaylistCoverFiles(directory: () async => dir),
    );
    photo = null;
    await precacheDesignAssets(tester, [
      BuiltInCover.dailyMix1.asset,
      for (final song in songs) song.images.primary!,
    ]);
    await pumpBoard(
      tester,
      BarMessenger(
        // Above the pages, as in the app.
        child: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => unawaited(
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) =>
                            PlaylistCoverEditor(playlist: mix, songs: songs),
                      ),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
      overrides: [
        playlistCoversProvider.overrideWith((_) => covers),
        coverPhotoPickerProvider.overrideWithValue(() async => photo),
        imageServiceProvider.overrideWith((ref) {
          ref.watch(playlistCoversProvider);
          return _Images(ref);
        }),
      ],
    );
  }

  Finder icon(RondoIcons icon) =>
      find.byWidgetPredicate((w) => w is RondoIcon && w.icon == icon);
  Future<void> save(WidgetTester tester) async {
    await tester.tap(icon(RondoIcons.check).first);
    // Drawing a cover as a PNG takes a while.
    for (
      var i = 0;
      i < 20 && find.byType(PlaylistCoverEditor).evaluate().isNotEmpty;
      i++
    ) {
      await settle(tester);
    }
    expect(find.text('Could not save the cover. Try again.'), findsNothing);
    expect(find.byType(PlaylistCoverEditor), findsNothing);
  }

  testWidgets('an album cover, then Undo', (tester) async {
    await start(tester);
    await open(tester);
    expect(find.textContaining('the cover Rondo draws'), findsOneWidget);
    await tester.tap(find.text('Picture'));
    await settle(tester);
    expect(find.text('From songs in this mix'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Use Album 0'));
    await settle(tester);
    await boardGolden(tester, 'cover_built_in_own');

    await save(tester);
    expect(covers.designOf(mix.id)!.pictures, ['album-0']);
    expect(find.text('Daily Mix 1 keeps this cover'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(covers.state, isEmpty);
    await tester.pump(const Duration(seconds: 7));
  });

  testWidgets('a photo, kept for later, then the default again', (
    tester,
  ) async {
    await start(tester);
    photo = (await rootBundle.load(
      Images.artistLargeSample,
    )).buffer.asUint8List();
    await open(tester);
    await tester.tap(find.text('Picture'));
    await settle(tester);
    await tester.ensureVisible(find.text('Use a photo'));
    await tester.pump();
    await tester.tap(find.text('Use a photo'));
    await settle(tester);
    await save(tester);
    expect(covers.designOf(mix.id)!.photo, isTrue);
    expect(dir.listSync(), hasLength(2));

    // The photo is there for the next change, without picking it again.
    await open(tester);
    await tester.tap(find.text('Words'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Mornings');
    await save(tester);
    expect(covers.designOf(mix.id)!.title, 'Mornings');
    expect(covers.designOf(mix.id)!.photo, isTrue);

    await open(tester);
    await tester.tap(find.text('Default'));
    await settle(tester);
    await save(tester);
    expect(covers.state, isEmpty);
    expect(dir.listSync(), isEmpty);
    expect(
      find.text('Daily Mix 1 has its default cover again'),
      findsOneWidget,
    );
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(covers.designOf(mix.id)!.title, 'Mornings');
    expect(await tester.runAsync(() => covers.backgroundOf(mix.id)), isNotNull);
    await tester.pump(const Duration(seconds: 7));
  });

  testWidgets('a file that is no picture changes nothing', (tester) async {
    await start(tester);
    photo = Uint8List.fromList([1, 2, 3]);
    await open(tester);
    await tester.tap(find.text('Picture'));
    await settle(tester);
    await tester.ensureVisible(find.text('Use a photo'));
    await tester.pump();
    await tester.tap(find.text('Use a photo'));
    await settle(tester);
    expect(
      find.text('That file could not be opened as a picture'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

/// Shows the sample pictures as the songs' covers.
class _Images extends ImageService {
  _Images(Ref ref)
    : super(
        client: BoardClient.new,
        customCover: (id) => ref.read(customPlaylistCoverProvider(id)),
      );

  @override
  ImageProvider itemImage(
    LibraryItem item, {
    ImageKind kind = ImageKind.primary,
    int? size,
    String fallback = Images.album,
  }) => item.kind == ItemKind.song
      ? AssetImage(item.images.primary!)
      : super.itemImage(item, kind: kind, size: size, fallback: fallback);
}
