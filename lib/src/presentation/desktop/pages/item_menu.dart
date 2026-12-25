import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/drift/drift_engine.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_toolbar.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/catalog_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/home/tune_drift_dialog.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_art.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/playlist/add_to_playlist_dialog.dart';
import 'package:jplayer/src/presentation/desktop/pages/playlist/cover_editor_dialog.dart';
import 'package:jplayer/src/presentation/desktop/pages/playlist/rules_editor_dialog.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/external_album_actions.dart';

/// The phone's actions, opening desktop pages and desktop notices.
class _DeskHost extends ContextMenuHost {
  const _DeskHost(this.context);

  final BuildContext context;

  @override
  void open(Routes route, Object target) {
    if (!context.mounted) return;
    switch (target) {
      case final LibraryItem item:
        openItem(context, item);
      case final CatalogAlbum album:
        openCatalogueAlbum(context, album);
      case final CatalogArtist artist:
        openCatalogueArtist(context, artist);
    }
  }

  @override
  void notify(String message) {
    if (context.mounted) showDeskToast(context, curlyQuotes(message));
  }

  @override
  Future<List<LibraryItem>?> pickPlaylists(
    BuildContext context,
    LibraryItem item,
  ) => showAddToPlaylistDialog(
    context,
    title: S.of(context).addItemToPlaylist(item.name),
    songIds: item.kind == ItemKind.song ? [item.id] : const [],
  );

  @override
  Future<List<LibraryItem>> songsToAdd(
    WidgetRef ref,
    String playlistId,
    List<LibraryItem> songs,
  ) => skipSongsThere(ref, playlistId, songs);

  @override
  Future<void> editCover(BuildContext context, LibraryItem playlist) =>
      showCoverEditorDialog(context, playlist);

  @override
  Future<void> editSmartRules(
    BuildContext context,
    WidgetRef ref,
    LibraryItem playlist,
  ) async {
    final notifier = ref.read(smartPlaylistsProvider.notifier);
    await notifier.restored;
    final existing = notifier.byId(playlist.id);
    if (existing == null || !context.mounted) return;
    await showRulesEditor(context, existing);
  }

  @override
  Future<void> saveSmartAsPlaylist(
    BuildContext context,
    WidgetRef ref,
    LibraryItem playlist,
  ) => showNewPlaylistDialog(
    context,
    ref,
    name: playlist.name,
    coverOf: playlist.id,
    songs: () => ref.read(playlistSongsSourceProvider).songsOf(playlist.id),
  );

  @override
  Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) => confirmDesk(
    context,
    title: curlyQuotes(title),
    message: curlyQuotes(message),
    confirmLabel: confirmLabel,
    cancelLabel: S.of(context).cancel,
  );
}

/// The shared menus write their messages with straight quotes.
String curlyQuotes(String text) => text.replaceAllMapped(
  RegExp('"([^"]*)"'),
  (match) => '“${match[1]}”',
);

DeskIcons _iconOf(ContextMenuEntry entry, {required bool active}) =>
    switch (entry) {
      ContextMenuEntry.play || ContextMenuEntry.resume => DeskIcons.play,
      ContextMenuEntry.addToPlaylist => DeskIcons.lines,
      ContextMenuEntry.playNext => DeskIcons.playNext,
      ContextMenuEntry.addToQueue => DeskIcons.plus,
      ContextMenuEntry.instantMix || ContextMenuEntry.genreMix => DeskIcons.mix,
      ContextMenuEntry.download =>
        active ? DeskIcons.trash : DeskIcons.download,
      ContextMenuEntry.like => active ? DeskIcons.heartFilled : DeskIcons.heart,
      ContextMenuEntry.goToArtist ||
      ContextMenuEntry.goToAlbum => DeskIcons.external,
      ContextMenuEntry.metadataLinks => DeskIcons.link,
      ContextMenuEntry.pin => DeskIcons.pin,
      ContextMenuEntry.removeFromQueue ||
      ContextMenuEntry.removeFromPlaylist ||
      ContextMenuEntry.deletePlaylist ||
      ContextMenuEntry.removeMix ||
      ContextMenuEntry.deleteSmartPlaylist => DeskIcons.trash,
      ContextMenuEntry.addToLidarr ||
      ContextMenuEntry.addToLibrary => DeskIcons.plus,
      ContextMenuEntry.showFullAlbum => DeskIcons.lines,
      ContextMenuEntry.preview => DeskIcons.play,
      ContextMenuEntry.downloadToServer => DeskIcons.download,
      ContextMenuEntry.deleteFromServer => DeskIcons.trash,
      ContextMenuEntry.editCover => DeskIcons.image,
      ContextMenuEntry.editSmartRules ||
      ContextMenuEntry.saveSmartAsPlaylist => DeskIcons.filter,
    };

/// The text of a phone action, whose label may be a live widget.
String? _labelOf(
  S s,
  WidgetRef ref,
  LibraryItem item,
  ContextMenuAction action,
) {
  if (action.label case Text(:final data?)) return data;
  return switch (action.entry) {
    ContextMenuEntry.pin =>
      ref.read(pinsProvider.notifier).isPinned(item.id) ? s.unpin : s.pin,
    ContextMenuEntry.download =>
      _downloaded(ref, item) ? s.removeFromComputer : s.saveOnComputer,
    _ => null,
  };
}

bool _downloaded(WidgetRef ref, LibraryItem item) => item.kind == ItemKind.song
    ? ref.read(savedSongIdsProvider).contains(item.id)
    : ref.read(downloadBadgeProvider((item.kind, item.id))) != null;

List<DeskMenuEntry> deskItemMenuEntries(
  BuildContext context,
  WidgetRef ref,
  LibraryItem item, {
  ContextMenuScope scope = ContextMenuScope.browse,
  Future<void> Function(LibraryItem item)? onLike,
  VoidCallback? onDeleted,
}) {
  final actions = contextMenuActions(
    context,
    ref,
    item,
    // The phone leaves Add to playlist out on a playlist's own page; here a
    // song can go on to another one.
    scope: item.kind == ItemKind.song && scope == ContextMenuScope.playlistPage
        ? ContextMenuScope.browse
        : scope,
    onLike: onLike,
    onDeleted: onDeleted,
    host: _DeskHost(context),
  );

  DeskMenuItem? toItem(ContextMenuAction action) {
    final label = _labelOf(S.of(context), ref, item, action);
    if (label == null) return null;
    final active = switch (action.entry) {
      ContextMenuEntry.download => _downloaded(ref, item),
      _ => action.active,
    };
    final run = action.run;
    return DeskMenuItem(
      label: label,
      icon: _iconOf(action.entry, active: active),
      danger: action.isDestructive,
      onSelected: run == null ? null : () => unawaited(run()),
      children: action.isSubmenu
          ? [for (final child in action.children) ?toItem(child)]
          : null,
    );
  }

  // Groups as on the board: playing, keeping, going elsewhere.
  const keeping = {
    ContextMenuEntry.download,
    ContextMenuEntry.like,
    ContextMenuEntry.pin,
  };
  const going = {
    ContextMenuEntry.goToArtist,
    ContextMenuEntry.goToAlbum,
    ContextMenuEntry.metadataLinks,
  };
  int group(ContextMenuEntry entry) => keeping.contains(entry)
      ? 1
      : going.contains(entry)
      ? 2
      : 0;

  final entries = <DeskMenuEntry>[];
  int? last;
  for (final action in actions) {
    final row = toItem(action);
    if (row == null) continue;
    final g = group(action.entry);
    if (last != null && g != last) entries.add(const DeskMenuDivider());
    last = g;
    entries.add(row);
  }
  final artist = item.kind == ItemKind.artist;
  if ((artist || item.kind == ItemKind.song && !item.isRadioStream) &&
      !item.octoExternal &&
      ref.read(driftShownProvider)) {
    final s = S.of(context);
    final divider = entries.indexWhere((entry) => entry is DeskMenuDivider);
    entries.insert(
      divider < 0 ? entries.length : divider,
      DeskMenuItem(
        label: artist ? s.driftFromThisArtist : s.driftFromThisSong,
        icon: DeskIcons.mix,
        onSelected: () => unawaited(
          startDrift(
            context,
            ref,
            artist ? DriftStart.artist : DriftStart.song,
            from: item,
          ),
        ),
      ),
    );
  }
  return entries;
}

/// The right-click and "more" menu of an album, artist, playlist, genre or
/// song.
Future<void> showItemMenu(
  BuildContext context,
  WidgetRef ref,
  LibraryItem item, {
  required Offset position,
  ContextMenuScope scope = ContextMenuScope.browse,
  Future<void> Function(LibraryItem item)? onLike,
  VoidCallback? onDeleted,
  List<DeskMenuEntry> extra = const [],
}) {
  final entries = [
    ...deskItemMenuEntries(
      context,
      ref,
      item,
      scope: scope,
      onLike:
          onLike ??
          (item) async {
            await toggleFavourite(ref, item);
          },
      onDeleted: onDeleted,
    ),
    if (extra.isNotEmpty) const DeskMenuDivider(),
    ...extra,
  ];
  if (entries.isEmpty) return Future.value();
  return showDeskMenu(
    context,
    position: position,
    entries: entries,
    width: 272,
  );
}

/// Runs one of the item's menu actions from a button of its own, as the
/// header's Start mix or Pin: the same action as the menu row. Returns
/// false when the item has no such action.
bool runItemAction(
  BuildContext context,
  WidgetRef ref,
  LibraryItem item,
  ContextMenuEntry entry, {
  ContextMenuScope scope = ContextMenuScope.browse,
}) {
  final action = contextMenuActions(
    context,
    ref,
    item,
    scope: scope,
    host: _DeskHost(context),
  ).where((action) => action.entry == entry).firstOrNull;
  final run = action?.run;
  if (run == null) return false;
  unawaited(run());
  return true;
}

/// Whether the item's menu has [entry]: the header shows its button only
/// then.
bool hasItemAction(
  BuildContext context,
  WidgetRef ref,
  LibraryItem item,
  ContextMenuEntry entry, {
  ContextMenuScope scope = ContextMenuScope.browse,
}) => contextMenuActions(
  context,
  ref,
  item,
  scope: scope,
  host: _DeskHost(context),
).any((action) => action.entry == entry && action.run != null);

/// The menu of a catalogue album that plays through Octo: what a library
/// album offers, with the desktop's notices and playlist dialog.
Future<void> showExternalAlbumMenu(
  BuildContext context,
  WidgetRef ref,
  CatalogAlbum album, {
  required Offset position,
}) {
  final actions = externalAlbumActions(
    context,
    ref,
    album,
    notify: (message) {
      if (context.mounted) showDeskToast(context, message);
    },
    pickPlaylists: (context) => showAddToPlaylistDialog(
      context,
      title: S.of(context).addItemToPlaylist(album.title),
    ),
  );
  final entries = <DeskMenuEntry>[
    for (final action in actions)
      if (action.label case Text(:final data?))
        DeskMenuItem(
          label: data,
          icon: _iconOf(action.entry, active: false),
          onSelected: action.run == null
              ? null
              : () => unawaited(action.run!()),
        ),
  ];
  return showDeskMenu(
    context,
    position: position,
    entries: entries,
    width: 272,
  );
}

/// The menu of one track of a catalogue album, played through Octo. The track
/// is looked up first, so one the library holds gets the library's menu.
Future<void> showCatalogueTrackMenu(
  BuildContext context,
  WidgetRef ref,
  CatalogAlbumDetail detail,
  CatalogTrack track, {
  required Offset position,
}) async {
  final item = await ref
      .read(externalPlaybackProvider.notifier)
      .itemFor(detail, track);
  if (item == null || !context.mounted) return;
  await showItemMenu(
    context,
    ref,
    item,
    position: position,
    scope: ContextMenuScope.albumPage,
    onLike: (song) async {
      await ref.read(barControlsProvider).toggleFavourite(song);
    },
  );
}
