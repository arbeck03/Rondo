import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/desk_offline.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Opens a pin's page. A song's page is its album, which only the server
/// knows.
Future<void> openPin(
  BuildContext context,
  WidgetRef ref,
  PinnedItem pin,
) async {
  if (pin.kind != ItemKind.song) {
    openItem(
      context,
      LibraryItem(id: pin.itemId, name: pin.name, kind: pin.kind),
    );
    return;
  }
  try {
    final song = await ref
        .read(mediaServerClientProvider)
        .getItem(pin.itemId, kind: pin.kind);
    if (context.mounted) openItem(context, song);
  } on Object {
    if (!context.mounted) return;
    showDeskToast(context, S.of(context).couldNotOpen(pin.name), problem: true);
  }
}

/// "Pin something": what was opened last and the playlists, or a search of
/// the library.
Future<void> showPinPicker(BuildContext context) =>
    showDeskDialog<void>(context, builder: (_) => const _PinPicker());

class _PinPicker extends ConsumerStatefulWidget {
  const _PinPicker();

  @override
  ConsumerState<_PinPicker> createState() => _PinPickerState();
}

class _PinPickerState extends ConsumerState<_PinPicker> {
  final _query = TextEditingController();
  Timer? _wait;
  var _asked = 0;

  /// What the server found; null while the field is empty.
  List<LibraryItem>? _found;

  /// What this computer knows, as last drawn; offline, the search is in here.
  List<LibraryItem> _known = const [];

  @override
  void dispose() {
    _wait?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _wait?.cancel();
    final term = text.trim();
    final asked = ++_asked;
    if (term.isEmpty) {
      setState(() => _found = null);
      return;
    }
    _wait = Timer(
      const Duration(milliseconds: 250),
      () => unawaited(_search(term, asked)),
    );
  }

  Future<void> _search(String term, int asked) async {
    if (ref.read(deskOfflineProvider)) {
      final lower = term.toLowerCase();
      setState(
        () => _found = [
          for (final item in _known)
            if (item.name.toLowerCase().contains(lower)) item,
        ],
      );
      return;
    }
    final client = ref.read(mediaServerClientProvider);
    final query = SearchQuery(
      term: term,
      libraryId: ref.read(currentLibraryProvider).valueOrNull?.id,
      limit: 8,
    );
    // One kind that fails leaves the others.
    Future<List<LibraryItem>> of(Future<LibraryPage> page) async {
      try {
        return (await page).items;
      } on Object {
        return const [];
      }
    }

    final found = await Future.wait([
      of(client.searchArtists(query)),
      of(client.searchAlbums(query)),
      of(client.searchPlaylists(query)),
    ]);
    if (!mounted || asked != _asked) return;
    setState(() => _found = [for (final list in found) ...list]);
  }

  List<LibraryItem> _suggestions() {
    final seen = <String>{};
    return [
      for (final item in [
        ...ref.watch(searchHistoryProvider).opened,
        ...ref.watch(playlistsProvider).valueOrNull?.items ??
            ref.watch(knownPlaylistsProvider),
      ])
        if (item.kind != ItemKind.song && seen.add(item.id)) item,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    _known = _suggestions();
    final items = [
      for (final item in _found ?? _known)
        if (PinsNotifier.canPin(item)) item,
    ];
    return DeskDialog(
      title: s.pinSomething,
      width: 480,
      actions: [
        PillButton(
          label: s.close,
          height: 44,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          DeskFilterField(
            hint: s.findToPin,
            controller: _query,
            onChanged: _onChanged,
            width: double.infinity,
            autofocus: true,
          ),
          SizedBox(
            height: 320,
            child: items.isEmpty
                ? Center(
                    child: Text(
                      _found == null ? s.typeToPin : s.nothingToPin,
                      style: DeskText.menu.copyWith(color: palette.muted),
                    ),
                  )
                : ListView(
                    children: [for (final item in items) _PinChoice(item)],
                  ),
          ),
        ],
      ),
    );
  }
}

class _PinChoice extends ConsumerWidget {
  const _PinChoice(this.item);

  final LibraryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final pinned = ref.watch(isPinnedProvider(item.id));
    final kind = switch (item.kind) {
      ItemKind.artist => s.pinnedArtist,
      ItemKind.playlist => s.pinnedPlaylist,
      _ => s.pinnedAlbum,
    };
    return DeskPressable(
      checked: pinned,
      onPressed: () => unawaited(ref.read(pinsProvider.notifier).toggle(item)),
      builder: (context, hovered) => Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: hovered ? palette.raised : null,
          borderRadius: BorderRadius.circular(DeskRadius.button),
        ),
        child: Row(
          spacing: 12,
          children: [
            DeskCover(
              size: 40,
              radius: DeskRadius.smallCover,
              circle: item.kind == ItemKind.artist,
              image: ref
                  .watch(imageServiceProvider)
                  .itemImageOrNull(
                    item,
                    size: (40 * MediaQuery.devicePixelRatioOf(context)).round(),
                  ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.body.copyWith(color: palette.text),
                  ),
                  Text(
                    [
                      kind,
                      if (item.kind == ItemKind.album) ?item.albumArtist,
                    ].join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.caption.copyWith(color: palette.muted),
                  ),
                ],
              ),
            ),
            DeskCheckbox(value: pinned),
          ],
        ),
      ),
    );
  }
}
