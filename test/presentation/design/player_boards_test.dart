import 'dart:async';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_chrome_cast/flutter_chrome_cast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/core/upnp/av_transport.dart';
import 'package:jplayer/src/core/upnp/upnp_device.dart';
import 'package:jplayer/src/core/upnp/upnp_renderer.dart';
import 'package:jplayer/src/core/upnp/upnp_soap_client.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/playback/control_point_host_provider.dart';
import 'package:jplayer/src/domain/providers/cast_devices_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/speaker_groups_provider.dart';
import 'package:jplayer/src/domain/providers/upnp_renderers_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/about_file_sheet.dart';
import 'package:jplayer/src/presentation/widgets/now_playing_edge.dart';
import 'package:jplayer/src/presentation/widgets/player_controls.dart';
import 'package:jplayer/src/presentation/widgets/position_slider.dart';
import 'package:jplayer/src/presentation/widgets/swipeable_artwork.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:just_audio/just_audio.dart' show LoopMode;
import 'package:mocktail/mocktail.dart';
import 'package:optional_features/upnp_quirks.dart';

import '../../provider_container.dart';
import 'design_harness.dart';

/// The player next to its boards in `design/v2` (`Now`, `Lyrics`,
/// `LyricsNone`, `Queue`, `Sleep`, `SongMenu`, `FileInfo`, `Casting`, `Land`,
/// `LandLyrics`), at their size.
class _FakePlayback extends StateNotifier<PlaybackState>
    with Mock
    implements PlaybackNotifier {
  _FakePlayback(super.state);
}

class _MockClient extends Mock implements MediaServerClient {}

LibraryItem _song(int n, String name, {String artist = 'Marlow Vance'}) =>
    LibraryItem(
      id: 'song-$n',
      name: name,
      kind: ItemKind.song,
      indexNumber: n,
      duration: const Duration(minutes: 4, seconds: 8),
      albumId: 'album-1',
      albumName: 'Low Tide Signals',
      albumArtist: artist,
      artists: [ArtistRef(id: 'artist-$artist', name: artist)],
      path: 'Marlow Vance/Low Tide Signals/0$n $name.flac',
      dateAdded: DateTime(2024, 3, 14, 12),
      userData: const PlaybackUserData(
        isFavorite: true,
        rating: 4,
        playCount: 74,
      ),
      gain: -2.4,
      albumGain: -1.8,
      audioSources: const [
        AudioSourceInfo(
          codec: 'flac',
          bitRate: 1011000,
          sampleRate: 44100,
          bitDepth: 16,
          size: 32715571,
        ),
      ],
      externalIds: const {
        'musicbrainz_recording': '00000000-0000-4000-8000-000000000000',
      },
    );

final _songs = [
  _song(1, 'Breakwater'),
  _song(2, 'Harbour Lights'),
  _song(3, 'Undertow'),
  _song(4, 'Slack Water'),
  _song(5, 'The Long Pier'),
  _song(6, 'Cold Quay'),
  _song(7, 'Lamplighter'),
  _song(8, 'Undersea'),
  _song(9, 'Pilot Boat', artist: 'Juno Pale'),
  _song(10, 'Fern Line', artist: 'Ilse Harrow'),
];

const _lyrics = Lyrics(
  isSynced: true,
  lines: [
    LyricLine(text: 'A line you just heard', start: Duration(seconds: 60)),
    LyricLine(text: 'Another line', start: Duration(seconds: 80)),
    LyricLine(
      text:
          'The line being sung now, large enough to read '
          'across a room',
      start: Duration(seconds: 90),
    ),
    LyricLine(text: 'The next line', start: Duration(seconds: 110)),
    LyricLine(
      text: 'A longer line that wraps on to a second row',
      start: Duration(seconds: 120),
    ),
    LyricLine(text: 'The next line', start: Duration(seconds: 130)),
    LyricLine(text: 'The next line', start: Duration(seconds: 140)),
  ],
);

/// A cover painted for the test: one colour, or with [words] at the top.
class _Cover {
  _Cover(this.color, {this.words});

  final Color color;
  final String? words;
  late ui.Image image;

  Future<void> paint() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawRect(const Rect.fromLTWH(0, 0, 420, 420), Paint()..color = color)
      ..drawCircle(
        const Offset(210, 230),
        90,
        Paint()..color = Color.lerp(color, const Color(0xFF808890), 0.5)!,
      );
    if (words case final words?) {
      (TextPainter(
        text: TextSpan(
          text: words,
          style: const TextStyle(
            fontFamily: 'Onest',
            fontSize: 40,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1206),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout()).paint(canvas, const Offset(16, 26));
    }
    image = await recorder.endRecording().toImage(420, 420);
  }
}

class _CoverImage extends ImageProvider<_CoverImage> {
  const _CoverImage(this.image, this.uri);

  final ui.Image image;
  final Uri? uri;

  @override
  Future<_CoverImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_CoverImage key, ImageDecoderCallback _) =>
      OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: image.clone())),
      );

  @override
  bool operator ==(Object other) =>
      other is _CoverImage && other.image == image && other.uri == uri;

  @override
  int get hashCode => Object.hash(image, uri);
}

class _Covers extends ImageService {
  _Covers(MediaServerClient client, this.cover) : super(client: () => client);

  final _Cover cover;

  @override
  Uri? itemUri(
    LibraryItem item, {
    ImageKind kind = ImageKind.primary,
    int? size,
  }) => Uri.parse('cover:${item.images.primary ?? 'album'}');

  @override
  ImageProvider artworkImage(
    Uri? uri, {
    int? size,
    String fallback = Images.album,
  }) => _CoverImage(cover.image, uri);
}

class _FakeInfinitePlay extends StateNotifier<Set<String>>
    with Mock
    implements InfinitePlayNotifier {
  _FakeInfinitePlay(super.state);
}

UpnpRenderer _renderer(String name) {
  final soap = UpnpSoapClient(dio: Dio());
  const type = 'urn:schemas-upnp-org:device:MediaRenderer:1';
  return UpnpRenderer(
    device: UpnpDevice(
      udn: 'uuid:$name',
      friendlyName: name,
      deviceType: type,
      location: Uri.parse('http://10.0.0.9:9197/desc.xml'),
      services: const [],
    ),
    avTransport: AvTransport(
      soap: soap,
      controlUrl: Uri.parse('http://10.0.0.9:9197/ctl'),
    ),
    sinkMimeTypes: const {'audio/mpeg'},
    fingerprint: DeviceFingerprint(
      deviceType: type,
      friendlyName: name,
      actions: const {'Play', 'Stop', 'SetAVTransportURI'},
      sinkMimeTypes: const {'audio/mpeg'},
    ),
  );
}

class _FakeRenderers extends UpnpRenderersNotifier {
  _FakeRenderers() : super(UpnpControlPoint(dio: Dio())) {
    state = UpnpDiscoveryState(
      renderers: [_renderer('Kitchen speaker'), _renderer('Hallway')],
    );
  }

  @override
  Future<void> refresh({Duration timeout = const Duration(seconds: 4)}) async {}
}

class _FakeCast extends CastDevicesNotifier {
  _FakeCast() {
    state = CastDiscoveryState(
      devices: [
        GoogleCastDevice(
          deviceID: 'bedroom',
          friendlyName: 'Bedroom',
          modelName: null,
          statusText: null,
          deviceVersion: '1.0',
          isOnLocalNetwork: true,
          category: '',
          uniqueID: 'bedroom',
        ),
      ],
    );
  }

  @override
  void start() {}

  @override
  void stop() {}

  @override
  void refresh() {}
}

final _kitchen = SpeakerGroupMember(
  id: 'local',
  name: 'Kitchen speaker',
  location: Uri.parse('http://10.0.0.9/'),
);
final _hallway = SpeakerGroupMember(
  id: 'hallway',
  name: 'Hallway',
  location: Uri.parse('http://10.0.0.10/'),
);

/// Two speakers playing together.
class _FakeGroups extends StateNotifier<SpeakerGroupsState>
    with Mock
    implements SpeakerGroupsNotifier {
  _FakeGroups()
    : super(
        SpeakerGroupsState(
          topology: SpeakerTopology([
            SpeakerGroup(
              id: 'group',
              coordinatorId: 'local',
              members: [_kitchen, _hallway],
            ),
          ]),
          volumes: const {'local': 60, 'hallway': 44},
          loaded: true,
        ),
      );
}

void main() {
  setUpAll(() async {
    registerFallbackValue(Duration.zero);
    await loadDesignFonts();
  });

  setUp(() => allowTinyGoldenDifference('player_boards_test.dart'));

  late ProviderContainer container;
  late _FakePlayback playback;

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(411, 854),
    double textScale = 1,
    FutureOr<Lyrics?> Function()? lyrics,
    ActiveDevice? device,
    Map<String, Object> prefs = const {},
    Widget? page,
    List<LibraryItem>? songs,
    int index = 1,
    bool shuffle = false,
    LoopMode repeat = LoopMode.off,
    _Cover? cover,
    ColorTheme theme = ColorTheme.blackIce,
    bool still = false,
    double top = 36,
  }) async {
    useWindow(tester, size.width, size.height);
    if (size.height > size.width) {
      tester.view
        ..padding = FakeViewPadding(top: top)
        ..viewPadding = FakeViewPadding(top: top);
    }
    stubScreenPlugins(prefs);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: still);
    addTearDown(
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
    final client = _MockClient();
    when(() => client.capabilities).thenReturn(const MediaServerCapabilities());
    final queue = songs ?? _songs;
    if (cover != null) await tester.runAsync(cover.paint);
    playback = _FakePlayback(
      PlaybackState(
        album: null,
        songs: queue,
        shuffleEnabled: shuffle,
        status: PlaybackStatus.playing,
        position: const Duration(seconds: 94),
        totalDuration: const Duration(minutes: 4, seconds: 8),
        cacheProgress: const Duration(seconds: 94),
        currentMediaIndex: index,
      ),
    );
    container = createProviderContainer(
      overrides: [
        playbackProvider.overrideWith((_) => playback),
        barRepeatProvider.overrideWithValue(repeat),
        if (cover != null)
          imageServiceProvider.overrideWithValue(_Covers(client, cover)),
        infinitePlayProvider.overrideWith(
          (_) => _FakeInfinitePlay({'song-8', 'song-9', 'song-10'}),
        ),
        mediaServerClientProvider.overrideWith((_) => client),
        isSongDownloadedProvider.overrideWith((_, _) => true),
        ratingsEnabledProvider.overrideWithValue(true),
        upnpRenderersProvider.overrideWith((_) => _FakeRenderers()),
        castDevicesProvider.overrideWith((_) => _FakeCast()),
        speakerGroupsProvider.overrideWith((_) => _FakeGroups()),
        controlPointHostProvider.overrideWithValue(ControlPointHost.sustained),
        isOfflineProvider.overrideWithValue(false),
        activeDeviceProvider.overrideWithValue(device),
        lyricsProvider.overrideWith(
          (_, _) async => lyrics == null ? _lyrics : await lyrics(),
        ),
      ],
    );
    // The stored settings arrive a moment after the first read.
    container.read(appSettingsProvider);
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: designApp(
          page ??
              const Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [BottomPlayer()],
              ),
          textScale: textScale,
          theme: theme,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    if (page == null) {
      await tester.tap(find.byType(MiniPlayer));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
    // The covers fail to load off the test's clock.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> golden(WidgetTester tester, String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/v2_$name.png'),
  );

  Rect coverRect(WidgetTester tester) => tester.getRect(find.byType(EdgeCover));
  Finder next(String title) =>
      find.descendant(of: find.byType(NextSongRow), matching: find.text(title));
  LibraryItem titled(String title) => _songs[1].copyWith(name: title);

  testWidgets('NowEdge', (tester) async {
    await open(tester);
    expect(find.text('FLAC 1011 kbps'), findsOneWidget);
    expect(find.text('Playing from album'), findsNothing);
    expect(next('Next: Undertow'), findsOneWidget);
    await golden(tester, 'now');
  });

  testWidgets('NowEdge: the measures of the board', (tester) async {
    await open(tester);
    final cover = coverRect(tester);
    expect(cover.topLeft, Offset.zero);
    expect(cover.width, 411);
    expect(cover.height, closeTo(455, 3));
    final title = tester.getRect(find.byKey(const ValueKey('player-title')));
    expect(title.top - cover.bottom, closeTo(12, 1));
    expect(title.left, 28);
    final row = tester.getRect(find.byType(NextSongRow));
    expect(row.height, 48);
    expect(tester.getTopLeft(find.byType(PlayerDeck)).dy + 10 - row.bottom, 26);
    final bar = tester.getRect(
      find
          .ancestor(of: find.text('Queue'), matching: find.byType(Material))
          .first,
    );
    expect(bar.height, 60);
    expect(854 - bar.bottom, 22);
    expect(bar.top - tester.getBottomLeft(find.byType(PlayerDeck)).dy, 14);
    for (final (name, size) in [
      ('Pause', 64.0),
      ('Next track', 56.0),
      ('Shuffle', 48.0),
      ('Repeat', 48.0),
      ('Close player', 48.0),
      ('Song options', 48.0),
      ('Remove from favourites', 48.0),
    ]) {
      expect(tester.getSize(find.byTooltip(name).last), Size.square(size));
    }
    expect(tester.getSize(find.byType(PositionSlider)).height, 48);
  });

  for (final (name, cover) in [
    ('dark', _Cover(const Color(0xFF14202B))),
    ('white', _Cover(const Color(0xFFFFFFFF))),
    ('words', _Cover(const Color(0xFFE8C547), words: 'LOW TIDE SIGNALS')),
  ]) {
    testWidgets('NowEdge over a $name cover', (tester) async {
      await open(tester, cover: cover);
      await golden(tester, 'now_$name');
    });
  }

  testWidgets('NowEdge: a long title goes up over the fade', (tester) async {
    await open(
      tester,
      cover: _Cover(const Color(0xFFFFFFFF)),
      songs: [
        _songs[0],
        titled('Everything the Harbour Left').copyWith(
          artists: const [
            ArtistRef(id: '1', name: 'Marlow Vance'),
            ArtistRef(id: '2', name: 'Sela North'),
            ArtistRef(id: '3', name: 'Juno Pale'),
          ],
        ),
        _songs[2],
      ],
    );
    expect(coverRect(tester).height, closeTo(455, 3));
    expect(find.text('Marlow Vance, Sela North, Juno Pale'), findsNWidgets(2));
    final title = find.descendant(
      of: find.byKey(const ValueKey('player-title')),
      matching: find.byType(Text),
    );
    expect(tester.widget<Text>(title).style!.fontSize, 36);
    expect(tester.getSize(title).height, greaterThan(60));
    await golden(tester, 'now_long');
  });

  testWidgets('NowEdge: a longer title is smaller, then cut off', (
    tester,
  ) async {
    await open(
      tester,
      songs: [
        titled(
          'Everything the Harbour Left Behind When the Last of the Boats '
          'Went Out Again',
        ),
      ],
      index: 0,
    );
    final title = find.descendant(
      of: find.byKey(const ValueKey('player-title')),
      matching: find.byType(Text),
    );
    expect(tester.widget<Text>(title).style!.fontSize, 28);
    expect(tester.widget<Text>(title).maxLines, 2);
    await golden(tester, 'now_longer');
  });

  testWidgets('NowEdge: after the last song nothing is next', (tester) async {
    await open(tester);
    final before = coverRect(tester);
    playback.state = playback.state.copyWith(currentMediaIndex: 9);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(NextSongRow), findsNothing);
    expect(coverRect(tester), before);
    // Endless play adds a song.
    playback.state = playback.state.copyWith(
      songs: [..._songs, titled('Found for You')],
    );
    await tester.pump();
    expect(next('Next: Found for You'), findsOneWidget);
  });

  for (final (repeat, title) in [
    (LoopMode.all, 'Next: Breakwater'),
    (LoopMode.one, 'Next: Fern Line'),
  ]) {
    testWidgets('NowEdge: next with $repeat', (tester) async {
      await open(tester, index: 9, repeat: repeat);
      expect(next(title), findsOneWidget);
    });
  }

  testWidgets('NowEdge: a speaker does not repeat', (tester) async {
    await open(
      tester,
      index: 9,
      repeat: LoopMode.all,
      device: (name: 'Kitchen speaker', icon: Icons.speaker),
    );
    expect(find.byType(NextSongRow), findsNothing);
  });

  testWidgets('NowEdge: shuffled, the next one is that of the new order', (
    tester,
  ) async {
    await open(tester);
    playback.state = playback.state.copyWith(
      songs: [_songs[1], _songs[6], ..._songs.skip(2).take(4), _songs[0]],
      currentMediaIndex: 0,
      shuffleEnabled: true,
    );
    await tester.pump();
    expect(next('Next: Lamplighter'), findsOneWidget);
  });

  testWidgets('NowEdge: the next song opens the queue', (tester) async {
    await open(tester);
    await tap(tester, find.byType(NextSongRow));
    expect(find.byType(NowPlayingQueueView), findsOneWidget);
  });

  testWidgets('NowEdge: a swipe on the cover skips', (tester) async {
    await open(tester);
    when(
      () => playback.skipTo(any(), autoPlay: any(named: 'autoPlay')),
    ).thenAnswer((_) async {});
    await tester.fling(find.byType(EdgeCover), const Offset(-200, 0), 900);
    verify(() => playback.skipTo(2, autoPlay: false)).called(1);
    await tester.fling(find.byType(EdgeCover), const Offset(200, 0), 900);
    verify(() => playback.skipTo(0, autoPlay: false)).called(1);
    await tester.pump(const Duration(seconds: 1));
  });

  for (final still in [false, true]) {
    testWidgets('NowEdge: covers ${still ? 'switch' : 'cross-fade'}', (
      tester,
    ) async {
      await open(
        tester,
        cover: _Cover(const Color(0xFF14202B)),
        still: still,
      );
      playback.state = playback.state.copyWith(
        songs: [
          for (final song in _songs)
            song.copyWith(images: ImageRefs(primary: song.id)),
        ],
        currentMediaIndex: 2,
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      final pictures = find.descendant(
        of: find.byType(EdgeCover),
        matching: find.byType(FadeTransition),
      );
      expect(pictures, findsNWidgets(still ? 1 : 2));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(pictures, findsOneWidget);
    });
  }

  testWidgets('NowEdge: the lyrics move nothing below them', (tester) async {
    await open(tester);
    final deck = tester.getRect(find.byType(PlayerDeck));
    final element = tester.element(find.byType(PlayerDeck));
    await tap(tester, find.text('Lyrics'));
    expect(tester.getRect(find.byType(PlayerDeck)), deck);
    expect(tester.element(find.byType(PlayerDeck)), element);
    expect(
      tester
          .widget<AnimatedOpacity>(
            find.ancestor(
              of: find.byType(EdgeCover),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .opacity,
      0,
    );
  });

  testWidgets('NowEdge: light icons over the cover only', (tester) async {
    await open(tester, theme: ColorTheme.paperCobalt);
    SystemUiOverlayStyle style() => tester
        .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.byType(AnnotatedRegion<SystemUiOverlayStyle>).last,
        )
        .value;
    expect(style().statusBarIconBrightness, Brightness.light);
    await tap(tester, find.text('Lyrics'));
    expect(style().statusBarIconBrightness, Brightness.dark);
  });

  for (final (name, size, scale, casting) in [
    ('small', const Size(360, 640), 1.0, false),
    ('small_130', const Size(360, 640), 1.3, false),
    ('130', const Size(411, 854), 1.3, false),
    ('small_casting', const Size(360, 640), 1.3, true),
    ('tall', const Size(411, 960), 1.0, false),
  ]) {
    testWidgets('NowEdge: $name', (tester) async {
      await open(
        tester,
        size: size,
        textScale: scale,
        top: 24,
        cover: _Cover(const Color(0xFFFFFFFF)),
        songs: [_songs[0], titled('Everything the Harbour Left'), _songs[2]],
        device: casting ? (name: 'Kitchen speaker', icon: Icons.speaker) : null,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byTooltip('Pause').last),
        const Size.square(64),
      );
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('player-title'))).dy,
        greaterThan(tester.getBottomLeft(find.byTooltip('Close player')).dy),
      );
      expect(
        find.byType(NextSongRow),
        size.height > 640 ? findsOneWidget : findsNothing,
      );
      await golden(tester, 'now_$name');
    });
  }

  for (final theme in ColorTheme.values) {
    testWidgets('NowEdge in ${theme.name}', (tester) async {
      await open(
        tester,
        theme: theme,
        cover: _Cover(const Color(0xFF6C8CA8)),
      );
      final p = AppPalette.of(theme);
      final fade = tester.widget<DecoratedBox>(
        find.byKey(const ValueKey('cover-fade')),
      );
      final colors =
          ((fade.decoration as BoxDecoration).gradient! as LinearGradient)
              .colors;
      expect(colors.last, p.background);
      await golden(tester, 'now_theme_${theme.name}');
    });
  }

  testWidgets('a tablet held upright keeps its player', (tester) async {
    await open(tester, size: const Size(800, 1100));
    expect(find.byType(EdgeCover), findsNothing);
    expect(find.byType(SwipeableArtwork), findsOneWidget);
    expect(find.text('Playing from album'), findsOneWidget);
  });

  testWidgets('Now at 200% text', (tester) async {
    await open(tester, textScale: 2);
    await golden(tester, 'now_200');
  });

  testWidgets('Now fits a page made narrow by a larger size', (
    tester,
  ) async {
    await open(tester, size: const Size(300, 624));
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byTooltip('Repeat')).right,
      lessThanOrEqualTo(300),
    );
    await golden(tester, 'now_300');
  });

  testWidgets('Casting', (tester) async {
    await open(tester, device: (name: 'Kitchen speaker', icon: Icons.speaker));
    expect(find.text('Playing on'), findsOneWidget);
    await golden(tester, 'casting');
  });

  testWidgets('Lyrics', (tester) async {
    await open(tester);
    await tap(tester, find.text('Lyrics'));
    await golden(tester, 'lyrics');
  });

  for (final (name, answer) in <(String, FutureOr<Lyrics?> Function())>[
    ('loading', () => Completer<Lyrics?>().future),
    ('none', () => null),
    ('instrumental', () => const Lyrics(instrumental: true)),
    ('error', () => throw StateError('no answer')),
  ]) {
    testWidgets('LyricsNone: $name', (tester) async {
      await open(tester, lyrics: answer);
      await tap(tester, find.text('Lyrics'));
      await golden(tester, 'lyrics_$name');
    });
  }

  testWidgets('Queue', (tester) async {
    await open(tester);
    await tap(tester, find.text('Queue'));
    expect(find.text('10 songs, 37 min left'), findsOneWidget);
    await golden(tester, 'queue');
  });

  testWidgets('Queue at 200% text', (tester) async {
    await open(tester, textScale: 2);
    await tap(tester, find.text('Queue'));
    await golden(tester, 'queue_200');
  });

  testWidgets('holding a song in the queue opens its menu', (tester) async {
    await open(tester);
    await tap(tester, find.text('Queue'));
    await tester.longPress(find.text('Undertow'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Remove from queue'), findsOneWidget);
  });

  testWidgets('SongMenu', (tester) async {
    await open(tester);
    await tap(tester, find.byTooltip('Song options'));
    await golden(tester, 'song_menu');
  });

  testWidgets('FileInfo', (tester) async {
    await open(
      tester,
      prefs: {'app_settings': '{"volume_normalization":"album"}'},
    );
    await tap(tester, find.text('FLAC 1011 kbps'));
    expect(find.byType(AboutFileSheet), findsOneWidget);
    expect(find.text('FLAC, 16 bit, 44.1 kHz'), findsOneWidget);
    expect(find.text('74 times'), findsOneWidget);
    await golden(tester, 'file_info');
  });

  testWidgets('PlayOn', (tester) async {
    await open(tester);
    await tap(tester, find.text('Play on'));
    await golden(tester, 'play_on');
  });

  testWidgets('Group', (tester) async {
    await open(tester, page: const SpeakerGroupSheet());
    expect(find.text('Kitchen speaker and Hallway'), findsOneWidget);
    await golden(tester, 'group');
  });

  for (final (name, last, label) in [
    ('time', 'minutes:30', 'Start timer'),
    ('songs', 'tracks:3', 'Finishes each song'),
    ('clock', 'time:23:45', 'on the clock'),
  ]) {
    testWidgets('Sleep: $name', (tester) async {
      await open(
        tester,
        prefs: {'app_settings': '{"sleep_timer_last":"$last"}'},
        page: SleepTimerForm(now: () => DateTime(2026, 5, 4, 22, 41)),
      );
      expect(find.text(label), findsOneWidget);
      await golden(tester, 'sleep_$name');
    });
  }

  testWidgets('the sleep dial follows a finger and stops at the top', (
    tester,
  ) async {
    await open(
      tester,
      prefs: {'app_settings': '{"sleep_timer_last":"minutes:30"}'},
      page: SleepTimerForm(now: () => DateTime(2026, 5, 4, 22, 41)),
    );
    final centre = tester.getCenter(find.byType(SleepDial));
    // From the bottom (30 minutes) to nine o'clock (45 minutes).
    final gesture = await tester.startGesture(centre + const Offset(0, 118));
    await gesture.moveTo(centre + const Offset(-83, 83));
    await gesture.moveTo(centre + const Offset(-118, 0));
    await tester.pump();
    expect(find.text('45'), findsOneWidget);
    // Past the top it stays at the most, an hour.
    await gesture.moveTo(centre + const Offset(-30, -114));
    await gesture.moveTo(centre + const Offset(40, -111));
    await tester.pump();
    expect(find.text('60'), findsOneWidget);
    await gesture.up();
  });

  testWidgets('Land', (tester) async {
    await open(
      tester,
      size: const Size(854, 411),
      page: const LandscapePlayer(),
    );
    await golden(tester, 'land');
  });

  testWidgets('LandLyrics', (tester) async {
    await open(
      tester,
      size: const Size(854, 411),
      page: const LandscapePlayer(),
    );
    await tap(tester, find.byTooltip('Lyrics'));
    await golden(tester, 'land_lyrics');
  });

  testWidgets('nothing sits behind the transport buttons', (tester) async {
    await open(tester);
    for (final name in ['Pause', 'Next track', 'Previous track']) {
      final button = find.byTooltip(name);
      final box = find.descendant(
        of: button,
        matching: find.byWidgetPredicate(
          (widget) =>
              (widget is DecoratedBox) ||
              (widget is ColoredBox && widget.color.a > 0) ||
              (widget is Material && (widget.color?.a ?? 0) > 0),
        ),
      );
      expect(box, findsNothing, reason: name);
    }
    expect(find.byType(RondoIcon), findsWidgets);
  });
}
