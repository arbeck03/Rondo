import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/exceptions/exceptions.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/song_finder_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/new_playlist_sheets.dart';

import '../design/board_library.dart';
import '../design/design_harness.dart';
import 'add_songs_harness.dart';

class _Client extends BoardClient {
  final made = <String>[];
  Completer<String?>? answer;
  Object? error;

  @override
  Future<String?> createPlaylist(PlaylistData values) {
    made.add(values.name);
    return answer?.future ?? Future.value('new');
  }

  @override
  Future<void> replacePlaylistItems({
    required String playlistId,
    required List<String> itemIds,
  }) async {
    if (error case final error?) throw error;
    await super.replacePlaylistItems(playlistId: playlistId, itemIds: itemIds);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadDesignFonts);

  late _Client client;
  setUp(() => client = _Client());

  Future<void> start(WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => createPlaylist(context, ref),
              child: const Text('open'),
            ),
          ),
          routes: [
            GoRoute(
              path: 'p',
              name: ShellBranch.of('/').nameOf(Routes.playlist),
              builder: (_, state) => Text(
                'Opened ${((state.extra! as Map)['playlist'] as LibraryItem).name}',
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpBoard(
      tester,
      MaterialApp.router(
        theme: Themes.of(ColorTheme.blackIce),
        localizationsDelegates: const [
          DefaultWidgetsLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
          S.delegate,
        ],
        routerConfig: router,
      ),
      client: client,
      overrides: [
        songFinderProvider.overrideWithValue(FakeFinder()..lately = true),
      ],
    );
    await tester.tap(find.text('open'));
    await tester.steps();
  }

  Future<void> name(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), 'Rain');
    await tester.pump();
    await tester.tap(find.text('Create'));
    await tester.steps();
  }

  bool canCreate(WidgetTester tester) =>
      tester.widget<PrimaryButton>(find.byType(PrimaryButton)).onPressed !=
      null;

  testWidgets('Create waits for a name and makes one playlist', (tester) async {
    client.answer = Completer();
    await start(tester);
    expect(canCreate(tester), isFalse);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(canCreate(tester), isFalse);
    await tester.enterText(find.byType(TextField), 'Rain');
    await tester.pump();
    final create = tester.getCenter(find.byType(PrimaryButton));
    await tester.tapAt(create);
    await tester.pump();
    await tester.tapAt(create);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(client.made, ['Rain']);
    client.answer!.complete('new');
    await tester.steps();
    expect(find.text('Add to Rain'), findsOneWidget);
  });

  testWidgets('with songs', (tester) async {
    await start(tester);
    await name(tester);
    expect(find.text('You played these lately'), findsOneWidget);
    await tester.tick('Undersea');
    await tester.tick('Harbor Wall');
    await tester.tap(find.text('Add 2 songs'));
    await tester.steps();
    expect(client.replaced, ['song-Undersea', 'song-Harbor Wall']);
    expect(find.text('Opened Rain'), findsOneWidget);
  });

  testWidgets('without songs', (tester) async {
    await start(tester);
    await name(tester);
    await tester.tap(find.text('Skip'));
    await tester.steps();
    expect(client.replaced, isNull);
    expect(find.text('Opened Rain'), findsOneWidget);
  });

  testWidgets('going back keeps it, empty', (tester) async {
    await start(tester);
    await name(tester);
    await tester.tap(find.byTooltip('Back'));
    await tester.steps();
    expect(client.made, ['Rain']);
    expect(client.replaced, isNull);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a failed save keeps the ticks and adds them once', (
    tester,
  ) async {
    client.error = const OfflineException();
    await start(tester);
    await name(tester);
    await tester.tick('Undersea');
    await tester.tap(find.text('Add 1 song'));
    await tester.steps();
    expect(find.text('Could not add the songs'), findsOneWidget);
    expect(find.text('Opened Rain'), findsNothing);
    client.error = null;
    await tester.tap(find.text('Try again'));
    await tester.steps();
    expect(client.replaced, ['song-Undersea']);
    expect(client.made, ['Rain']);
    expect(find.text('Opened Rain'), findsOneWidget);
  });
}
