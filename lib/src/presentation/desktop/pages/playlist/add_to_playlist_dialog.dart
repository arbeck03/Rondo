import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The song ids of a playlist, for its row's "18 songs" and "Already has
/// this song". Fetched as each row comes into view, with the same call that
/// opens a playlist.
final AutoDisposeFutureProviderFamily<List<String>, String>
playlistSongIdsProvider = FutureProvider.autoDispose
    .family<List<String>, String>((ref, playlistId) async {
      final page = await ref
          .watch(mediaServerClientProvider)
          .getPlaylistSongs(playlistId);
      return [for (final song in page.items) song.id];
    });

/// Whether a playlist can take songs: smart playlists fill themselves.
bool playlistTakesSongs(LibraryItem playlist) =>
    !playlist.readOnly && !EphemeralPlaylistId.isSmart(playlist.id);

/// `D-AddToPlaylist`: pick one or more playlists, or create one on the spot.
/// Returns the chosen playlists, or null when cancelled. [songIds] is the
/// song being added, when it is one, so rows can say they already have it.
Future<List<LibraryItem>?> showAddToPlaylistDialog(
  BuildContext context, {
  required String title,
  List<String> songIds = const [],
}) => showDeskDialog<List<LibraryItem>>(
  context,
  builder: (context) => AddToPlaylistDialog(title: title, songIds: songIds),
);

class AddToPlaylistDialog extends ConsumerStatefulWidget {
  const AddToPlaylistDialog({
    required this.title,
    this.songIds = const [],
    super.key,
  });

  final String title;
  final List<String> songIds;

  @override
  ConsumerState<AddToPlaylistDialog> createState() =>
      _AddToPlaylistDialogState();
}

class _AddToPlaylistDialogState extends ConsumerState<AddToPlaylistDialog> {
  final _find = TextEditingController();
  final _name = TextEditingController();

  /// Chosen playlists by id, in the order they were ticked.
  final _chosen = <String, LibraryItem>{};

  /// A playlist made here, ticked once the list shows it.
  String? _created;
  var _creating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _find.addListener(() => setState(() {}));
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _find.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _name.text.trim();
    if (_creating || name.isEmpty) return;
    setState(() {
      _creating = true;
      _error = null;
    });
    try {
      final id = await ref
          .read(mediaServerClientProvider)
          .createPlaylist(
            PlaylistData(
              name: name,
              userId: ref.read(currentUserProvider)!.userId,
              isPublic: false,
            ),
          );
      ref
        ..invalidate(playlistsProvider)
        ..invalidate(homePlaylistsProvider);
      if (!mounted) return;
      setState(() {
        _creating = false;
        _created = id;
        _name.clear();
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _creating = false;
        _error = S.of(context).couldNotCreatePlaylist;
      });
    }
  }

  void _toggle(LibraryItem playlist) => setState(() {
    if (_chosen.remove(playlist.id) == null) {
      _chosen[playlist.id] = playlist;
    }
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final all = [
      for (final playlist
          in ref.watch(playlistsProvider).valueOrNull?.items ??
              // The server is away: the ones it listed last.
              ref.watch(knownPlaylistsProvider))
        // Other people's playlists can't take songs, as on the phone.
        if (!playlist.readOnly || EphemeralPlaylistId.isSmart(playlist.id))
          playlist,
    ];
    if (_created case final id?) {
      final made = all.where((p) => p.id == id).firstOrNull;
      if (made != null) {
        _chosen[id] = made;
        _created = null;
      }
    }
    final query = _find.text.trim().toLowerCase();
    final shown = query.isEmpty
        ? all
        : all.where((p) => p.name.toLowerCase().contains(query)).toList();
    final loading = ref.watch(playlistsProvider).isLoading && all.isEmpty;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: Center(
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          label: widget.title,
          explicitChildNodes: true,
          child: Container(
            width: 520,
            height: 640,
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(DeskRadius.dialog),
              border: Border.all(color: palette.raised),
              boxShadow: DeskShadow.floating(palette),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DeskText.dialogTitle.copyWith(
                            fontSize: 22,
                            letterSpacing: -0.22,
                            color: palette.text,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      DeskIconButton(
                        icon: DeskIcons.close,
                        label: s.close,
                        size: 34,
                        iconSize: 16,
                        background: palette.raised,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _FindField(controller: _find, hint: s.findPlaylist),
                  const SizedBox(height: 12),
                  _NewPlaylistBox(
                    controller: _name,
                    busy: _creating,
                    onCreate: () => unawaited(_create()),
                  ),
                  if (_error case final error?) ...[
                    const SizedBox(height: 8),
                    DeskErrorLine(error),
                  ],
                  Expanded(
                    child: loading
                        ? const SizedBox.shrink()
                        : shown.isEmpty && query.isNotEmpty
                        ? Center(
                            child: Text(
                              s.noPlaylistMatches(_find.text.trim()),
                              style: DeskText.menu.copyWith(
                                color: palette.muted,
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: shown.length,
                            itemBuilder: (context, index) {
                              final playlist = shown[index];
                              return _PlaylistRow(
                                playlist: playlist,
                                songIds: widget.songIds,
                                chosen: _chosen.containsKey(playlist.id),
                                onToggle: playlistTakesSongs(playlist)
                                    ? () => _toggle(playlist)
                                    : null,
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 10,
                    children: [
                      PillButton(
                        label: s.cancel,
                        height: 40,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      PillButton(
                        label: s.addToPlaylists(_chosen.length),
                        height: 40,
                        style: PillStyle.primary,
                        onPressed: _chosen.isEmpty
                            ? null
                            : () => Navigator.of(
                                context,
                              ).pop(_chosen.values.toList()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FindField extends StatelessWidget {
  const _FindField({required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final style = DeskText.body.copyWith(color: palette.text);
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: palette.raised,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 8,
        children: [
          DeskIcon(DeskIcons.search, size: 16, color: palette.muted),
          Expanded(
            child: Semantics(
              label: hint,
              textField: true,
              child: TextField(
                controller: controller,
                autofocus: true,
                style: style,
                cursorColor: palette.accent,
                decoration: InputDecoration(
                  isCollapsed: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  hintText: hint,
                  hintStyle: style.copyWith(color: palette.muted),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NewPlaylistBox extends StatelessWidget {
  const _NewPlaylistBox({
    required this.controller,
    required this.busy,
    required this.onCreate,
  });

  final TextEditingController controller;
  final bool busy;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final style = DeskText.body.copyWith(color: palette.text);
    final ready = !busy && controller.text.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(DeskRadius.menu),
        border: Border.all(color: palette.raised),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 10,
            children: [
              DeskIcon(DeskIcons.plus, size: 16, color: palette.accent),
              Text(s.newPlaylist, style: DeskText.bodyStrong),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: palette.raised,
                    borderRadius: BorderRadius.circular(DeskRadius.button),
                  ),
                  child: Semantics(
                    label: s.playlistName,
                    textField: true,
                    child: TextField(
                      controller: controller,
                      onSubmitted: (_) => onCreate(),
                      style: style,
                      cursorColor: palette.accent,
                      decoration: InputDecoration(
                        isCollapsed: true,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        hintText: s.playlistName,
                        hintStyle: style.copyWith(color: palette.muted),
                      ),
                    ),
                  ),
                ),
              ),
              PillButton(
                label: s.create,
                height: 38,
                onPressed: ready ? onCreate : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlaylistRow extends ConsumerWidget {
  const _PlaylistRow({
    required this.playlist,
    required this.songIds,
    required this.chosen,
    required this.onToggle,
  });

  final LibraryItem playlist;
  final List<String> songIds;
  final bool chosen;

  /// Null for a smart playlist, which can't take songs.
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final smart = onToggle == null;
    String? subtitle;
    if (smart) {
      subtitle = s.smartPlaylistsFillThemselves;
    } else if (ref.watch(playlistSongIdsProvider(playlist.id)).valueOrNull
        case final ids?) {
      subtitle = songIds.length == 1 && ids.contains(songIds.single)
          ? s.alreadyHasSong
          : s.songCount(ids.length);
    }
    return Opacity(
      opacity: smart ? 0.45 : 1,
      child: DeskPressable(
        onPressed: onToggle,
        label: playlist.name,
        checked: chosen,
        radius: 12,
        builder: (context, hovered) => Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: hovered && !smart ? palette.raised : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            spacing: 12,
            children: [
              DeskCover(
                size: 40,
                radius: 8,
                fallback: smart ? DeskIcons.filter : DeskIcons.lines,
                image: ref
                    .watch(imageServiceProvider)
                    .itemImageOrNull(playlist, size: 80),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      playlist.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.bodyStrong.copyWith(color: palette.text),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DeskText.caption.copyWith(color: palette.muted),
                      ),
                  ],
                ),
              ),
              DeskCheckbox(value: chosen),
            ],
          ),
        ),
      ),
    );
  }
}
