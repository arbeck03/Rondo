import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/media_server_capabilities.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/design/motion.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/desktop_app.dart';
import 'package:jplayer/src/presentation/desktop/navigation/shortcuts.dart';
import 'package:jplayer/src/presentation/desktop/pages/search/search_dropdown.dart';
import 'package:jplayer/src/presentation/desktop/pages/search/search_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_page.dart';
import 'package:jplayer/src/presentation/desktop/shell/now_panel.dart';
import 'package:jplayer/src/presentation/desktop/shell/sidebar.dart';
import 'package:jplayer/src/presentation/desktop/shell/stage_view.dart';
import 'package:jplayer/src/presentation/desktop/window/desktop_window.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/color_scheme_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _MockControls extends Mock implements BarControls {}

class _Volume extends StateNotifier<VolumeState>
    with Mock
    implements VolumeNotifier {
  _Volume() : super(const VolumeState(level: 0.5));

  @override
  Future<void> setLevel(double value, {bool persist = true}) async =>
      state = VolumeState(level: value);
}

class _Pins extends StateNotifier<List<PinnedItem>>
    with Mock
    implements PinsNotifier {
  _Pins([super.state = const []]);

  final removed = <String>[];

  @override
  Future<void> unpin(String itemId) async => removed.add(itemId);
}

class _SignedIn extends AuthNotifier {
  @override
  Future<bool?> build() async => true;
}

class _Library extends CurrentLibraryNotifier {
  @override
  Future<LibraryItem?> build() async =>
      const LibraryItem(id: 'lib', name: 'Music', kind: ItemKind.library);
}

/// No Liked songs in [quietHome]; tests that want it leave this out.
final _noLikedSongs = likedSongsPlaylistProvider.overrideWithValue(null);

/// Home with every row hidden and nothing to resume.
final quietHome = [
  for (final setting in [
    AppSetting.recentlyAddedHidden,
    AppSetting.recentReleasesHidden,
    AppSetting.generatedPlaylistsDisabled,
    AppSetting.recentlyPlayedHidden,
    AppSetting.frequentlyPlayedHidden,
    AppSetting.favouritesHidden,
    AppSetting.homePlaylistsHidden,
  ])
    settingProvider(setting).overrideWithValue(true),
  homePlaylistsProvider.overrideWith((_) async => const []),
  jumpBackInProvider.overrideWithValue(const []),
  onRepeatCardProvider.overrideWith((_) async => null),
  _noLikedSongs,
  isOfflineProvider.overrideWithValue(false),
  serverCapabilitiesProvider.overrideWithValue(const MediaServerCapabilities()),
  itemListProvider.overrideWith(_EmptyList.new),
  searchItemsProvider.overrideWith(_EmptySearch.new),
  letterIndexAvailableProvider.overrideWith((_, _) async => false),
];

/// A Browse view with nothing in it, so no server is asked.
class _EmptyList extends ItemListNotifier {
  @override
  Future<PagedItems> build(ItemList arg) async => PagedItems.of(const []);
}

class _EmptySearch extends SearchItemsNotifier {
  @override
  Future<ItemsPage> build(ItemList arg) async => const ItemsPage();
}

class _Window extends DesktopWindow {
  final calls = <String>[];

  @override
  TitleBarStyleKind get style => TitleBarStyleKind.windows;

  @override
  final maximised = ValueNotifier(false);

  @override
  Future<void> minimise() async => calls.add('minimise');

  @override
  Future<void> toggleMaximise() async => calls.add('maximise');

  @override
  Future<void> close() async => calls.add('close');

  @override
  Future<void> startDragging() async => calls.add('drag');
}

class _LinuxWindow extends _Window {
  @override
  TitleBarStyleKind get style => TitleBarStyleKind.linux;

  @override
  WindowButtons get buttons => const WindowButtons(
    left: [WindowButton.close, WindowButton.minimise],
    right: [],
  );
}

void main() {
  late _MockControls controls;
  late _Window window;
  late ProviderContainer container;

  /// [playing] puts a song in the player bar; [liked] gives Liked songs.
  ProviderContainer build({
    MediaItem? playing,
    LibraryItem? liked,
    StateProvider<MediaItem?>? playingFrom,
    List<Override> extra = const [],
  }) => createProviderContainer(
    overrides: [
      desktopWindowProvider.overrideWithValue(window),
      barControlsProvider.overrideWithValue(controls),
      if (playingFrom != null)
        barMediaItemProvider.overrideWith((ref) => ref.watch(playingFrom))
      else
        barMediaItemProvider.overrideWithValue(playing),
      barSongProvider.overrideWithValue(null),
      barHasQueueProvider.overrideWithValue(true),
      barPlayingProvider.overrideWithValue(false),
      barShuffleProvider.overrideWithValue(false),
      barRepeatProvider.overrideWithValue(LoopMode.off),
      barProgressProvider.overrideWithValue(
        const BarProgress(position: Duration.zero, duration: Duration.zero),
      ),
      volumeProvider.overrideWith((ref) => _Volume()),
      pinsProvider.overrideWith((ref) => _Pins()),
      authProvider.overrideWith(_SignedIn.new),
      currentLibraryProvider.overrideWith(_Library.new),
      for (final override in quietHome)
        if (!identical(override, _noLikedSongs)) override,
      likedSongsPlaylistProvider.overrideWithValue(liked),
      ...extra,
    ],
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    controls = _MockControls();
    window = _Window();
    when(controls.togglePlay).thenAnswer((_) async {});
    when(controls.next).thenAnswer((_) async {});
    container = build();
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    Size size = const Size(1440, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const DesktopApp(backgroundWork: false),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> chord(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
  }

  Finder title(String text) => find.byWidgetPredicate(
    (w) => w is Text && w.data == text && w.style?.fontSize == 36,
  );

  Finder iconButton(String label) => find.byWidgetPredicate(
    (w) => w is DeskIconButton && w.label == label,
  );

  /// The chip of a Library view, on or not.
  Finder tab(String label, {required bool on}) => find.byWidgetPredicate(
    (w) => w is DeskChip && w.label == label && w.pressed == on,
  );

  Finder pressable(String label) => find.byWidgetPredicate(
    (w) => w is DeskPressable && w.label == label,
  );

  testWidgets('the sidebar navigates, and back and forward replay it', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Drift'), findsOneWidget);
    expect(find.text('Artists'), findsNothing);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(title('Library'), findsOneWidget);
    expect(tab('Albums', on: true), findsOneWidget);
    await tester.tap(find.text('Artists'));
    await tester.pumpAndSettle();
    expect(tab('Artists', on: true), findsOneWidget);

    await tester.tap(iconButton('Back'));
    await tester.pumpAndSettle();
    expect(tab('Albums', on: true), findsOneWidget);
    await tester.tap(iconButton('Forward'));
    await tester.pumpAndSettle();
    expect(tab('Artists', on: true), findsOneWidget);
  });

  testWidgets('section, panel and playback shortcuts work', (tester) async {
    await pumpApp(tester);

    await chord(tester, LogicalKeyboardKey.digit5);
    expect(iconButton('Day before'), findsOneWidget);
    await chord(tester, LogicalKeyboardKey.digit4);
    expect(title('On this computer'), findsOneWidget);
    await chord(tester, LogicalKeyboardKey.digit3);
    expect(title('Favourites'), findsOneWidget);
    await chord(tester, LogicalKeyboardKey.digit2);
    expect(title('Library'), findsOneWidget);
    await chord(tester, LogicalKeyboardKey.digit1);
    expect(find.text('Drift'), findsOneWidget);
    await chord(tester, LogicalKeyboardKey.comma);
    expect(title('Settings'), findsOneWidget);
    expect(find.text('Servers'), findsNWidgets(2));

    await chord(tester, LogicalKeyboardKey.keyJ);
    expect(container.read(nowPanelProvider), NowTab.queue);
    await chord(tester, LogicalKeyboardKey.keyL);
    expect(container.read(nowPanelProvider), NowTab.lyrics);
    await chord(tester, LogicalKeyboardKey.keyL);
    expect(container.read(nowPanelProvider), isNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    verify(controls.togglePlay).called(1);
    await chord(tester, LogicalKeyboardKey.arrowRight);
    verify(controls.next).called(1);
    await chord(tester, LogicalKeyboardKey.arrowUp);
    expect(container.read(volumeProvider).level, closeTo(0.55, 0.001));
  });

  setUpAll(
    () => appInfo = PackageInfo(
      appName: 'Rondo',
      packageName: 'org.arbeck03.rondo',
      version: '1.0.0',
      buildNumber: '1',
    ),
  );

  for (final size in const [Size(1440, 900), Size(1120, 700)]) {
    testWidgets('every page of Settings opens at ${size.width.round()}', (
      tester,
    ) async {
      await pumpApp(tester, size: size);
      await chord(tester, LogicalKeyboardKey.comma);
      for (final name in [
        'Sound',
        'Quality and storage',
        'Look',
        'Connections',
        'Desktop',
        'About',
      ]) {
        await tester.tap(find.text(name).first);
        await tester.pumpAndSettle();
        expect(find.text(name), findsNWidgets(2), reason: name);
        expect(tester.takeException(), isNull, reason: name);
      }
    });
  }

  testWidgets('Settings finds a setting and opens its page', (tester) async {
    await pumpApp(tester);
    await chord(tester, LogicalKeyboardKey.comma);
    await tester.enterText(
      find.descendant(
        of: find.byType(DeskSettingsPage),
        matching: find.byType(TextField),
      ),
      'lyr siz',
    );
    await tester.pumpAndSettle();
    expect(find.text('Lyrics text size'), findsOneWidget);
    await tester.tap(find.text('Lyrics text size'));
    await tester.pumpAndSettle();
    expect(find.text('Play through'), findsOneWidget);
  });

  testWidgets('search opens a dropdown, remembers a query and runs it', (
    tester,
  ) async {
    await pumpApp(tester);
    await chord(tester, LogicalKeyboardKey.keyK);
    expect(find.byType(DeskSearchDropdown), findsOneWidget);
    expect(find.text('Search everything'), findsOneWidget);

    container.read(searchHistoryProvider.notifier).addQuery('harbor');
    await tester.pumpAndSettle();
    expect(find.text('harbor'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.byType(DeskSearchPage), findsOneWidget);
    expect(find.byType(DeskSearchDropdown), findsNothing);
  });

  test('the arrows walk the finds, then the earlier searches', () {
    const found = LibraryItem(id: 'a', name: 'Found', kind: ItemKind.album);
    const opened = LibraryItem(id: 'b', name: 'Opened', kind: ItemKind.album);
    const history = SearchHistory(queries: ['tide'], opened: [opened]);
    expect(DeskSearchDropdown.entriesOf([found], const [], history, 'fo'), [
      found,
      'tide',
    ]);
    expect(DeskSearchDropdown.entriesOf(const [], const [], history, ' '), [
      opened,
      'tide',
    ]);
  });

  testWidgets('Escape closes the search dropdown and the field', (
    tester,
  ) async {
    await pumpApp(tester);
    await chord(tester, LogicalKeyboardKey.keyK);
    expect(find.byType(DeskSearchDropdown), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byType(DeskSearchDropdown), findsNothing);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode!.hasFocus, isFalse);
  });

  testWidgets('keys typed into search do not control playback', (tester) async {
    await pumpApp(tester);
    await chord(tester, LogicalKeyboardKey.keyK);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode!.hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await chord(tester, LogicalKeyboardKey.arrowRight);
    verifyNever(controls.togglePlay);
    verifyNever(controls.next);
  });

  testWidgets('Space on a focused button presses that button only', (
    tester,
  ) async {
    await pumpApp(tester);
    // Tab until the queue button has the focus.
    final seen = <String>[];
    for (var i = 0; i < 60; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<DeskIconButton>();
      seen.add(focused?.label ?? '-');
      if (seen.last == 'Queue') break;
    }
    expect(seen, contains('Queue'));
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(container.read(nowPanelProvider), NowTab.queue);
    verifyNever(controls.togglePlay);
  });

  testWidgets('the window buttons act on the window', (tester) async {
    await pumpApp(tester);
    await tester.tap(pressable('Minimise'));
    await tester.tap(pressable('Maximise'));
    await tester.tap(pressable('Close'));
    expect(window.calls, ['minimise', 'maximise', 'close']);
  });

  testWidgets('the shell fits the smallest window', (tester) async {
    await pumpApp(tester, size: const Size(1120, 700));
    await chord(tester, LogicalKeyboardKey.keyJ);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keys still work after the focused control goes away', (
    tester,
  ) async {
    await pumpApp(tester);
    // As when the focused control is disposed: the focus falls back to the
    // route's scope, above the shortcuts.
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    verify(controls.togglePlay).called(1);
    await chord(tester, LogicalKeyboardKey.keyL);
    expect(container.read(nowPanelProvider), NowTab.lyrics);
  });

  testWidgets('a click on the player bar opens Stage view with its panel', (
    tester,
  ) async {
    container = build(
      playing: const MediaItem(id: 's1', title: 'Harbor'),
    );
    await pumpApp(tester);
    await tester.tap(find.text('Harbor'));
    await tester.pumpAndSettle();

    expect(container.read(stageViewProvider), isTrue);
    expect(find.byType(NowTabView), findsOneWidget);
    expect(container.read(stagePanelProvider), NowTab.queue);

    await chord(tester, LogicalKeyboardKey.keyL);
    expect(container.read(stagePanelProvider), NowTab.lyrics);
    expect(container.read(nowPanelProvider), isNull);
    await chord(tester, LogicalKeyboardKey.keyJ);
    expect(container.read(stagePanelProvider), NowTab.queue);
    await chord(tester, LogicalKeyboardKey.keyJ);
    expect(find.byType(NowTabView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('closing Stage fades it out over the window as it was', (
    tester,
  ) async {
    container = build(
      playing: const MediaItem(id: 's1', title: 'Harbor'),
    );
    await pumpApp(tester);
    final sidebar = find.byType(DeskSidebar, skipOffstage: false);
    final before = tester.element(sidebar);

    container.read(stageViewProvider.notifier).state = true;
    await tester.pumpAndSettle();
    expect(find.byType(DeskStageView), findsOneWidget);
    // Its Close and Mini player buttons sit where the logo would be.
    expect(
      find.descendant(
        of: find.byType(DeskStageView),
        matching: find.text('Rondo'),
      ),
      findsNothing,
    );
    // Kept, but hidden while Stage covers the window.
    expect(find.byType(DeskSidebar), findsNothing);

    container.read(stageViewProvider.notifier).state = false;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // Halfway: the window is already there under the fading Stage.
    expect(find.byType(DeskStageView), findsOneWidget);
    expect(find.byType(DeskSidebar), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(DeskStageView), findsNothing);
    // The same window, not one built again.
    expect(tester.element(sidebar), same(before));
    expect(tester.takeException(), isNull);
  });

  testWidgets('keys work in Stage and after it closes', (tester) async {
    container = build(
      playing: const MediaItem(id: 's1', title: 'Harbor'),
    );
    await pumpApp(tester);
    // A window control has the focus when Stage opens.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Harbor'));
    await tester.pumpAndSettle();
    expect(container.read(stageViewProvider), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    verify(controls.togglePlay).called(1);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(container.read(stageViewProvider), isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    verify(controls.togglePlay).called(1);
    await chord(tester, LogicalKeyboardKey.digit5);
    expect(iconButton('Day before'), findsOneWidget);
    await chord(tester, LogicalKeyboardKey.keyL);
    expect(container.read(nowPanelProvider), NowTab.lyrics);
  });

  testWidgets('a skipped title is gone before the next one shows', (
    tester,
  ) async {
    final song = StateProvider<MediaItem?>(
      (ref) => const MediaItem(id: 's1', title: 'Harbor'),
    );
    container = build(playingFrom: song);
    await pumpApp(tester);

    double opacityOf(String text) {
      final found = find.text(text);
      if (found.evaluate().isEmpty) return 0;
      final fades = tester.widgetList<FadeTransition>(
        find.ancestor(of: found, matching: find.byType(FadeTransition)),
      );
      return fades.fold(1, (value, fade) => value * fade.opacity.value);
    }

    container.read(song.notifier).state = const MediaItem(
      id: 's2',
      title: 'Lighthouse',
    );
    await tester.pump();
    var sawNew = false;
    for (var i = 0; i < 30; i++) {
      final old = opacityOf('Harbor');
      final next = opacityOf('Lighthouse');
      expect(old > 0.01 && next > 0.01, isFalse, reason: 'frame $i');
      sawNew |= next > 0.5;
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(sawNew, isTrue);
    await tester.pumpAndSettle();
    expect(opacityOf('Lighthouse'), 1);
  });

  testWidgets('Stage keeps its colour while the next cover loads', (
    tester,
  ) async {
    final first = Uri.parse('https://example.com/a.jpg');
    final second = Uri.parse('https://example.com/b.jpg');
    const red = Color(0xFFCC2020);
    deviceId = 'test-device';
    final pending = Completer<Color?>();
    final song = StateProvider<MediaItem?>(
      (ref) => MediaItem(id: 's1', title: 'Harbor', artUri: first),
    );
    container = build(
      playingFrom: song,
      extra: [
        artworkEdgeColorProvider.overrideWith(
          (ref, art) => art == first ? Future.value(red) : pending.future,
        ),
      ],
    );
    await pumpApp(tester);
    container.read(stageViewProvider.notifier).state = true;
    await tester.pumpAndSettle();

    Color stageColour() =>
        (tester
                    .widget<AnimatedContainer>(
                      find
                          .descendant(
                            of: find.byType(DeskStageView),
                            matching: find.byType(AnimatedContainer),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration)
            .color!;
    final before = stageColour();

    container.read(song.notifier).state = MediaItem(
      id: 's2',
      title: 'Lighthouse',
      artUri: second,
    );
    await tester.pumpAndSettle();
    expect(stageColour(), before);
  });

  testWidgets('a click on a recent search runs it', (tester) async {
    await pumpApp(tester);
    container.read(searchHistoryProvider.notifier).addQuery('harbor');
    await chord(tester, LogicalKeyboardKey.keyK);
    expect(find.text('harbor'), findsOneWidget);

    await tester.tap(find.text('harbor'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(find.byType(DeskSearchPage), findsOneWidget);
  });

  testWidgets('a filter chip leaves the search dropdown open', (tester) async {
    await pumpApp(tester);
    await chord(tester, LogicalKeyboardKey.keyK);
    await tester.tap(find.text('Lossless'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(find.byType(DeskSearchDropdown), findsOneWidget);
    expect(container.read(searchFiltersProvider).lossless, isTrue);
  });

  testWidgets('Liked songs is the first playlist, beside Favourites', (
    tester,
  ) async {
    container = build(liked: likedSongsPlaylistFor('me'));
    await pumpApp(tester);
    expect(find.text('Favourites'), findsOneWidget);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Playlists'));
    await tester.pumpAndSettle();
    expect(find.text('Liked songs'), findsOneWidget);
  });

  testWidgets('a page opened from the keyboard keeps the focus', (
    tester,
  ) async {
    await pumpApp(tester);
    // Something in the sidebar had the focus earlier.
    Focus.of(tester.element(find.text('Journal'))).requestFocus();
    await tester.pump();
    bool inPage() {
      var found = false;
      FocusManager.instance.primaryFocus?.context?.visitAncestorElements((e) {
        found = found || e.widget is DeskEntrance;
        return !found;
      });
      return found || FocusManager.instance.primaryFocus?.debugLabel == 'page';
    }

    for (var i = 0; i < 40 && !inPage(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(inPage(), isTrue);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(inPage(), isTrue);
    // Tab goes on from the page's first control, not from the sidebar.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(inPage(), isTrue);
    expect(FocusManager.instance.primaryFocus?.debugLabel, isNot('page'));
  });

  testWidgets('the search has the focus before the next key', (tester) async {
    await pumpApp(tester);
    tester
        .widget<DeskShortcuts>(find.byType(DeskShortcuts))
        .handlers[DeskAction.search]!();
    // Not a frame later: a busy window handles several keys in one go.
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'search');
    await tester.pumpAndSettle();
  });

  testWidgets('search and page keys leave Stage', (tester) async {
    await pumpApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DeskShortcuts)),
    );
    final handlers = tester
        .widget<DeskShortcuts>(find.byType(DeskShortcuts))
        .handlers;
    final stage = container.read(stageViewProvider.notifier)..state = true;
    await tester.pumpAndSettle();
    handlers[DeskAction.search]!();
    await tester.pumpAndSettle();
    expect(stage.state, isFalse);
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'search');

    stage.state = true;
    await tester.pumpAndSettle();
    handlers[DeskAction.stats]!();
    await tester.pumpAndSettle();
    expect(stage.state, isFalse);
  });

  testWidgets('a mouse click lets go of the keyboard focus', (tester) async {
    await pumpApp(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    int rings() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .where((paint) => paint.foregroundPainter is FocusRingPainter)
        .length;
    expect(rings(), 1);
    await tester.tapAt(const Offset(700, 600), kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(rings(), 0);
    // Keys go to the window again: Space plays and pauses.
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      'DeskShortcuts',
    );
  });

  testWidgets('a small window shows the sidebar as named icons', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(1120, 700));
    expect(tester.getSize(find.byType(DeskSidebar)).width, 72);
    expect(find.text('Library'), findsNothing);
    expect(pressable('Favourites'), findsOneWidget);

    await tester.tap(pressable('Library'));
    await tester.pumpAndSettle();
    expect(title('Library'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a small window unfolds the volume under the pointer', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(1120, 700));
    Finder slider() => find.byWidgetPredicate(
      (w) => w is DeskSlider && w.label == 'Volume',
    );
    expect(slider(), findsNothing);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(iconButton('Mute')));
    await tester.pumpAndSettle();
    expect(slider(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pins open their page and can be taken off', (tester) async {
    final pins = _Pins([
      (
        itemId: 'a1',
        kind: ItemKind.album,
        name: 'Slow Weather',
        imageUrl: null,
        pinnedAt: DateTime(2026),
      ),
    ]);
    container = build(extra: [pinsProvider.overrideWith((ref) => pins)]);
    await pumpApp(tester);

    await tester.tap(find.text('Slow Weather'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unpin'));
    await tester.pumpAndSettle();
    expect(pins.removed, ['a1']);

    await tester.tap(find.text('Slow Weather'));
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.byType(DeskSidebar)));
    expect(router.state.uri.path, '/album/a1');
  });

  testWidgets('Pin something: Escape clears the search, then closes it', (
    tester,
  ) async {
    container = build(
      extra: [
        isOfflineProvider.overrideWithValue(true),
      ],
    );
    await pumpApp(tester);
    await tester.tap(iconButton('Pin something'));
    await tester.pumpAndSettle();
    final field = find.descendant(
      of: find.byType(DeskFilterField),
      matching: find.byType(TextField),
    );
    // It can be typed in at once.
    expect(tester.widget<TextField>(field).autofocus, isTrue);
    await tester.enterText(field, 'gym');
    // The search waits for a pause in the typing.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Nothing found to pin.'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(field, findsNothing);
  });

  testWidgets('the window buttons follow the desktop, left side too', (
    tester,
  ) async {
    window = _LinuxWindow();
    container = build();
    await pumpApp(tester);
    expect(pressable('Maximise'), findsNothing);
    expect(tester.getCenter(pressable('Close')).dx, lessThan(60));
    // The name stays clear of them.
    expect(
      tester.getTopLeft(find.text('Rondo')).dx,
      greaterThan(tester.getTopRight(pressable('Minimise')).dx),
    );
    await tester.tap(pressable('Close'));
    expect(window.calls, ['close']);
  });

  test('a GTK button layout is read, an unusable one is not', () {
    final gnome = WindowButtons.parse("'appmenu:close'\n")!;
    expect(gnome.left, isEmpty);
    expect(gnome.right, [WindowButton.close]);
    final left = WindowButtons.parse('close,minimize,maximize:')!;
    expect(left.left, [
      WindowButton.close,
      WindowButton.minimise,
      WindowButton.maximise,
    ]);
    expect(left.right, isEmpty);
    expect(WindowButtons.parse('icon:minimize'), isNull);
    expect(WindowButtons.parse(''), isNull);
  });
}
