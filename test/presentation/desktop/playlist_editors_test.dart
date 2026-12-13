import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/item_list_providers.dart';
import 'package:jplayer/src/presentation/desktop/pages/playlist/add_to_playlist_dialog.dart';
import 'package:jplayer/src/presentation/desktop/pages/playlist/cover_editor_dialog.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

class _Client extends Mock implements MediaServerClient {}

const _nightDrive = LibraryItem(
  id: 'night',
  name: 'Night drive',
  kind: ItemKind.playlist,
);
const _sunday = LibraryItem(
  id: 'sunday',
  name: 'Sunday',
  kind: ItemKind.playlist,
);
const _theirs = LibraryItem(
  id: 'theirs',
  name: 'Someone else’s',
  kind: ItemKind.playlist,
  readOnly: true,
);
final _smart = LibraryItem(
  id: EphemeralPlaylistId.smart('never'),
  name: 'Never played',
  kind: ItemKind.playlist,
);

class _Playlists extends ItemListNotifier {
  @override
  Future<PagedItems> build(ItemList arg) async =>
      PagedItems.of([_nightDrive, _sunday, _theirs, _smart]);
}

void main() {
  late _Client client;

  setUpAll(() {
    registerFallbackValue(
      const LibraryItem(id: 'fallback', name: 'Fallback', kind: ItemKind.song),
    );
    registerFallbackValue(ImageKind.primary);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    client = _Client();
    when(
      () => client.imageUri(
        any(),
        kind: any(named: 'kind'),
        size: any(named: 'size'),
      ),
    ).thenReturn(null);
  });

  test('cover icon names read as words', () {
    expect(coverIconName('musicNotes'), 'Music notes');
    expect(coverIconName('heart'), 'Heart');
  });

  test('only the user’s own, ordinary playlists take songs', () {
    expect(playlistTakesSongs(_nightDrive), isTrue);
    expect(playlistTakesSongs(_theirs), isFalse);
    expect(playlistTakesSongs(_smart), isFalse);
  });

  test('a cover saved in Montserrat reads back, and old fonts still do', () {
    final design = PlaylistCoverDesign.initial(
      'Night drive',
    ).copyWith(font: CoverFont.montserrat);
    expect(
      PlaylistCoverDesign.fromJson(design.toJson()).font,
      CoverFont.montserrat,
    );
    expect(
      PlaylistCoverDesign.fromJson({...design.toJson(), 'font': 'onest'}).font,
      CoverFont.onest,
    );
  });

  testWidgets('add to playlist: smart rows are off, ticks count, and the '
      'chosen playlists come back', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = createProviderContainer(
      overrides: [
        mediaServerClientProvider.overrideWith((_) => client),
        itemListProvider.overrideWith(_Playlists.new),
        playlistSongIdsProvider.overrideWith(
          (ref, id) async => id == 'night' ? ['song', 'b'] : ['a'],
        ),
      ],
    );
    List<LibraryItem>? picked;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [S.delegate],
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => picked = await showAddToPlaylistDialog(
                  context,
                  title: 'Add “Harbour Lights” to playlist',
                  songIds: const ['song'],
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Add “Harbour Lights” to playlist'), findsOneWidget);
    expect(find.text('Already has this song'), findsOneWidget);
    expect(find.text('1 song'), findsOneWidget);
    expect(find.text('Smart playlists fill themselves'), findsOneWidget);
    // Someone else's playlist isn't offered, as on the phone.
    expect(find.text('Someone else’s'), findsNothing);
    expect(find.text('Add to playlist'), findsOneWidget);

    await tester.tap(find.text('Never played'));
    await tester.pump();
    expect(find.text('Add to playlist'), findsOneWidget);

    await tester.tap(find.text('Sunday'));
    await tester.pump();
    await tester.tap(find.text('Night drive'));
    await tester.pump();
    expect(find.text('Add to 2 playlists'), findsOneWidget);

    await tester.tap(find.text('Add to 2 playlists'));
    await tester.pumpAndSettle();
    expect(picked?.map((p) => p.id), ['sunday', 'night']);
  });
}
