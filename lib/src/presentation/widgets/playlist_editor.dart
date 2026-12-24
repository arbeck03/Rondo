import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_sync_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/playlist_cover_editor.dart';
import 'package:jplayer/src/presentation/widgets/playlist_picker_sheet.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Opens the page to order, copy and take out songs of [playlist]. True when
/// the playlist on the server changed.
Future<bool> showPlaylistEditor(
  BuildContext context,
  LibraryItem playlist,
  List<LibraryItem> songs,
) async =>
    await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => PlaylistEditor(playlist: playlist, songs: songs),
      ),
    ) ??
    false;

/// A song in the list. The same song can be in a playlist twice, so it is
/// told apart by where it was.
typedef _Entry = ({int key, LibraryItem song});

class PlaylistEditor extends ConsumerStatefulWidget {
  const PlaylistEditor({
    required this.playlist,
    required this.songs,
    super.key,
  });

  final LibraryItem playlist;
  final List<LibraryItem> songs;

  @override
  ConsumerState<PlaylistEditor> createState() => _PlaylistEditorState();
}

class _PlaylistEditorState extends ConsumerState<PlaylistEditor> {
  late List<_Entry> _entries = [
    for (final (index, song) in widget.songs.indexed) (key: index, song: song),
  ];
  final _chosen = <int>{};
  var _busy = false;
  var _failed = false;

  bool get _changed {
    if (_entries.length != widget.songs.length) return true;
    for (final (index, entry) in _entries.indexed) {
      if (entry.key != index) return true;
    }
    return false;
  }

  void _toggle(int key) => setState(() {
    if (!_chosen.remove(key)) _chosen.add(key);
  });

  void _move(int from, int to) => setState(() {
    final target = to > from ? to - 1 : to;
    _entries = [..._entries];
    _entries.insert(target, _entries.removeAt(from));
  });

  void _toTheTop() => setState(() {
    _entries = [
      for (final entry in _entries)
        if (_chosen.contains(entry.key)) entry,
      for (final entry in _entries)
        if (!_chosen.contains(entry.key)) entry,
    ];
    _chosen.clear();
  });

  void _takeOut() => setState(() {
    _entries = [
      for (final entry in _entries)
        if (!_chosen.contains(entry.key)) entry,
    ];
    _chosen.clear();
  });

  Future<void> _copyTo() async {
    final s = S.of(context);
    final songs = [
      for (final entry in _entries)
        if (_chosen.contains(entry.key)) entry.song,
    ];
    final playlists = await showPlaylistPicker(
      context,
      title: songs.length == 1 ? songs.single.name : s.songCount(songs.length),
      songId: songs.length == 1 ? songs.single.id : null,
    );
    if (playlists == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      for (final playlist in playlists) {
        await ref
            .read(mediaServerClientProvider)
            .addPlaylistItems(
              playlistId: playlist.id,
              itemIds: [for (final song in songs) song.id],
            );
        ref.read(downloadSyncProvider).syncPlaylist(playlist.id);
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(addedToPlaylistsMessage(songs.length, playlists)),
        ),
      );
      if (mounted) setState(_chosen.clear);
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(s.somethingWentWrong)));
    }
  }

  Future<void> _cancel() async {
    if (_changed) {
      final s = S.of(context);
      final leave = await showConfirmDialog(
        context,
        title: s.discardChangesTitle,
        message: s.discardChangesNote,
        confirmLabel: s.leave,
        cancelLabel: s.stay,
        destructive: true,
      );
      if (!leave) return;
    }
    if (mounted) Navigator.of(context).pop(false);
  }

  Future<void> _save() async {
    if (_busy) return;
    if (!_changed) {
      Navigator.of(context).pop(false);
      return;
    }
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await ref
          .read(mediaServerClientProvider)
          .replacePlaylistItems(
            playlistId: widget.playlist.id,
            itemIds: [for (final entry in _entries) entry.song.id],
          );
      ref.read(downloadSyncProvider).syncPlaylist(widget.playlist.id);
      if (mounted) Navigator.of(context).pop(true);
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    return PopScope(
      canPop: !_changed && !_busy,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !_busy) unawaited(_cancel());
      },
      child: Scaffold(
        backgroundColor: p.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              EditHeader(
                title: s.chosenCount(_chosen.length),
                onCancel: _busy ? null : () => unawaited(_cancel()),
                doneLabel: s.done,
                busy: _busy,
                onDone: () => unawaited(_save()),
              ),
              if (_failed)
                NoticeBanner(
                  icon: RondoIcons.warning,
                  title: s.couldNotSavePlaylist,
                  isError: true,
                ),
              Expanded(
                child: ReorderableListView.builder(
                  buildDefaultDragHandles: false,
                  padding: EdgeInsets.only(
                    bottom: 110 + MediaQuery.paddingOf(context).bottom,
                  ),
                  header: _cover(context),
                  proxyDecorator: (child, _, _) =>
                      Material(color: p.surface, child: child),
                  itemCount: _entries.length,
                  onReorder: _busy ? (_, _) {} : _move,
                  itemBuilder: (context, index) => _row(context, index),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _chosen.isEmpty ? null : _actions(context),
        extendBody: true,
      ),
    );
  }

  Widget _cover(BuildContext context) {
    final p = AppPalette.from(context);
    final canChange = PlaylistCoversNotifier.canCustomize(widget.playlist.id);
    return Column(
      children: [
        InkWell(
          onTap: canChange
              ? () => unawaited(
                  showPlaylistCoverEditor(
                    context,
                    widget.playlist,
                    songs: widget.songs,
                  ),
                )
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                CoverArt(
                  size: 72,
                  radius: 12,
                  image: ref
                      .watch(imageServiceProvider)
                      .itemImage(widget.playlist),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    widget.playlist.name,
                    style: RondoText.sheetTitle.copyWith(color: p.text),
                  ),
                ),
                if (canChange)
                  RondoIcon(
                    RondoIcons.edit,
                    size: 20,
                    color: p.muted,
                    semanticLabel: S
                        .of(context)
                        .editCoverOf(widget.playlist.name),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Divider(height: 1, thickness: 1, color: p.divider),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, int index) {
    final p = AppPalette.from(context);
    final (:key, :song) = _entries[index];
    final chosen = _chosen.contains(key);
    return Semantics(
      key: ValueKey(key),
      container: true,
      selected: chosen,
      child: InkWell(
        onTap: () => _toggle(key),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.only(left: 20, right: 10),
            child: Row(
              children: [
                SelectionMark(selected: chosen),
                const SizedBox(width: 14),
                CoverArt(
                  size: 46,
                  radius: 8,
                  image: ref.watch(imageServiceProvider).itemImage(song),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: TitleLines(
                    title: song.name,
                    subtitle: song.artistLabel,
                  ),
                ),
                ReorderableDragStartListener(
                  index: index,
                  child: SizedBox.square(
                    dimension: 48,
                    child: Center(
                      child: RondoIcon(
                        RondoIcons.dragHandle,
                        color: p.placeholder,
                        semanticLabel: S.of(context).moveSong(song.name),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _actions(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        12,
        0,
        12,
        MediaQuery.paddingOf(context).bottom + 22,
      ),
      child: Material(
        color: p.surface,
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 66),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _action(RondoIcons.chevronUp, s.toTheTop, p.text, _toTheTop),
                _action(
                  RondoIcons.plus,
                  s.copyTo,
                  p.text,
                  () => unawaited(_copyTo()),
                ),
                _action(RondoIcons.trash, s.takeOut, p.error, _takeOut),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _action(
    RondoIcons icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) => Expanded(
    child: InkWell(
      onTap: _busy ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RondoIcon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: RondoText.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// "Cancel", a title and "Done" above a page that changes something.
class EditHeader extends StatelessWidget {
  const EditHeader({
    required this.onCancel,
    required this.doneLabel,
    required this.onDone,
    this.title,
    this.busy = false,
    super.key,
  });

  final VoidCallback? onCancel;
  final String? title;
  final String doneLabel;
  final VoidCallback? onDone;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            TextAction(
              label: S.of(context).cancel,
              color: p.muted,
              onPressed: onCancel,
            ),
            Expanded(
              child: title == null
                  ? const SizedBox.shrink()
                  : Text(
                      title!,
                      textAlign: TextAlign.center,
                      style: RondoText.button.copyWith(color: p.text),
                    ),
            ),
            if (busy)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: WaitingRing(size: 20, color: p.text),
              )
            else
              TextAction(
                label: doneLabel,
                color: onDone == null ? p.placeholder : p.text,
                onPressed: onDone,
              ),
          ],
        ),
      ),
    );
  }
}
