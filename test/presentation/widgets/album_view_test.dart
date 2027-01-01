import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:faker_dart/faker_dart.dart';
import 'package:file/local.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/data/services/server_cover_image.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../app_wrapper.dart';
import '../../provider_container.dart';
import '../design/design_harness.dart';

class _Cache extends Mock implements BaseCacheManager {}

/// An image service whose cover is one image provider, whatever is asked.
class _OneImageService extends ImageService {
  _OneImageService(this._image)
    : super(client: () => throw StateError('no client in this test'));

  final ImageProvider _image;

  @override
  ImageProvider itemImage(
    LibraryItem item, {
    ImageKind kind = ImageKind.primary,
    int? size,
    String fallback = Images.album,
  }) => _image;
}

/// Navidrome's placeholder logo: RIFF/WEBP, VP8X with alpha, 1024×1024.
Uint8List _placeholderHeader() {
  final bytes = Uint8List(40);
  bytes.setAll(0, ascii.encode('RIFF'));
  bytes.setAll(8, ascii.encode('WEBP'));
  bytes.setAll(12, ascii.encode('VP8X'));
  bytes[20] = 0x10;
  for (final at in [24, 27]) {
    bytes[at] = 0xFF;
    bytes[at + 1] = 0x03;
    bytes[at + 2] = 0;
  }
  return bytes;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final faker = Faker.instance;
  final mockAlbum = LibraryItem(
    id: faker.datatype.uuid(),
    name: faker.lorem.sentence(),
    kind: ItemKind.album,
    albumArtist: faker.name.fullName(),
  );

  Widget getWidgetUT({
    Future<void> Function(LibraryItem)? onPlayPressed,
    void Function(LibraryItem)? onTap,
  }) {
    return createTestApp(
      providerContainer: createProviderContainer(),
      home: Center(
        child: SizedBox(
          width: 200,
          height: 260,
          child: AlbumView(
            album: mockAlbum,
            onTap: onTap,
            onPlayPressed: onPlayPressed,
          ),
        ),
      ),
    );
  }

  double playButtonOpacity(WidgetTester tester) => tester
      .widget<AnimatedOpacity>(
        find.ancestor(
          of: find.byType(IconButton),
          matching: find.byType(AnimatedOpacity),
        ),
      )
      .opacity;

  double playButtonScale(WidgetTester tester) => tester
      .widget<AnimatedScale>(
        find.descendant(
          of: find.byType(CirclePlayButton),
          matching: find.byType(AnimatedScale),
        ),
      )
      .scale;

  double cardScale(WidgetTester tester) => tester
      .widget<AnimatedScale>(
        find
            .descendant(
              of: find.byType(AlbumView),
              matching: find.byType(AnimatedScale),
            )
            .first,
      )
      .scale;

  Future<TestGesture> hoverOverCard(WidgetTester tester) async {
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.byType(AlbumView)));
    await tester.pumpAndSettle();
    return gesture;
  }

  group('AlbumView', () {
    testWidgets(
      '- has no play button when onPlayPressed is not set',
      (widgetTester) async {
        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        expect(find.byType(MaterialButton), findsNothing);
      },
    );

    testWidgets(
      '- shows the grey disc while a cover is still loading',
      (tester) async {
        stubScreenPlugins();
        PaintingBinding.instance.imageCache
          ..clear()
          ..clearLiveImages();
        final dir = Directory.systemTemp.createTempSync('album-view-cover');
        addTearDown(() => dir.deleteSync(recursive: true));
        final cache = _Cache();
        const url = 'http://server/rest/getCoverArt?id=al-1_pic&size=420';
        when(
          () => cache.getSingleFile(any(), key: any(named: 'key')),
        ).thenAnswer((_) async {
          final path = '${dir.path}/placeholder.webp';
          File(path).writeAsBytesSync(_placeholderHeader());
          return const LocalFileSystem().file(path);
        });
        final pending = ServerCoverImage(
          url,
          cacheKey: url,
          cacheManager: cache,
          // The Deezer lookup behind a missing cover may take its time.
          replacement: () => Completer<Uri?>().future,
        );
        final service = _OneImageService(pending);
        await tester.runAsync(() async {
          await tester.pumpWidget(
            createTestApp(
              providerContainer: createProviderContainer(
                overrides: [imageServiceProvider.overrideWithValue(service)],
              ),
              home: Center(
                child: SizedBox(
                  width: 200,
                  height: 260,
                  child: AlbumView(album: mockAlbum),
                ),
              ),
            ),
          );
          await tester.pump();
          await Future<void>.delayed(const Duration(milliseconds: 300));
          await tester.pump();
        });
        expect(
          find.descendant(
            of: find.byType(AlbumView),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Image &&
                  widget.image is AssetImage &&
                  (widget.image as AssetImage).assetName == Images.album,
            ),
          ),
          findsOneWidget,
          reason: 'a loading cover shows the grey disc, not a black tile',
        );
      },
    );

    testWidgets(
      '- keeps the play button hidden until the card is hovered',
      (widgetTester) async {
        await widgetTester.pumpWidget(getWidgetUT(onPlayPressed: (_) async {}));
        await widgetTester.pump(Duration.zero);
        expect(playButtonOpacity(widgetTester), 0);

        await hoverOverCard(widgetTester);
        expect(playButtonOpacity(widgetTester), 1);
      },
    );

    testWidgets(
      '- zooms the play button while it is hovered itself',
      (widgetTester) async {
        await widgetTester.pumpWidget(getWidgetUT(onPlayPressed: (_) async {}));
        await widgetTester.pump(Duration.zero);

        final gesture = await hoverOverCard(widgetTester);
        expect(playButtonScale(widgetTester), 1);

        await gesture.moveTo(
          widgetTester.getCenter(find.byIcon(Icons.play_arrow_outlined)),
        );
        await widgetTester.pumpAndSettle();
        expect(playButtonScale(widgetTester), greaterThan(1));

        await gesture.moveTo(widgetTester.getTopLeft(find.byType(AlbumView)));
        await widgetTester.pumpAndSettle();
        expect(playButtonScale(widgetTester), 1);
      },
    );

    testWidgets(
      '- reports the album on play press without triggering onTap',
      (widgetTester) async {
        final played = <LibraryItem>[];
        var tapCounter = 0;
        await widgetTester.pumpWidget(
          getWidgetUT(
            onPlayPressed: (album) async => played.add(album),
            onTap: (_) => tapCounter++,
          ),
        );
        await widgetTester.pump(Duration.zero);
        await hoverOverCard(widgetTester);

        await widgetTester.tap(find.byIcon(Icons.play_arrow_outlined));
        await widgetTester.pumpAndSettle();

        expect(played, [mockAlbum]);
        expect(tapCounter, 0);
      },
    );
  });

  group('AlbumView hover zoom', () {
    testWidgets('- zooms the card slightly while hovered', (tester) async {
      await tester.pumpWidget(getWidgetUT(onPlayPressed: (_) async {}));
      expect(cardScale(tester), 1.0);

      final gesture = await hoverOverCard(tester);
      expect(cardScale(tester), greaterThan(1.0));
      expect(cardScale(tester), lessThan(1.1));

      await gesture.moveTo(const Offset(-100, -100));
      await tester.pumpAndSettle();
      expect(cardScale(tester), 1.0);
    });

    testWidgets('- zooms even without a play handler', (tester) async {
      await tester.pumpWidget(getWidgetUT());
      expect(cardScale(tester), 1.0);

      await hoverOverCard(tester);

      expect(cardScale(tester), greaterThan(1.0));
    });
  });
}
