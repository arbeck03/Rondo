import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/data/providers/pending_changes_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/new_playlist_sheets.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/presentation/utils/device_type.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The playlists something can be added to, last changed first.
final AutoDisposeFutureProvider<List<LibraryItem>> editablePlaylistsProvider =
    FutureProvider.autoDispose((ref) async {
      final page = await ref
          .watch(mediaServerClientProvider)
          .getPlaylists(
            const LibraryQuery(
              sort: ItemSort.dateLastContentAdded,
              direction: SortDirection.descending,
              limit: 1000,
            ),
          );
      return [
        for (final playlist in page.items)
          if (!playlist.readOnly) playlist,
      ];
    });

final AutoDisposeFutureProviderFamily<bool, ({String playlist, String song})>
_playlistHasSongProvider = FutureProvider.autoDispose
    .family<bool, ({String playlist, String song})>((ref, key) async {
      final songs = await ref
          .watch(mediaServerClientProvider)
          .getPlaylistSongs(key.playlist);
      return songs.items.any((song) => song.id == key.song);
    });

/// Asks which playlists to add [title] to. With [songId], the playlists that
/// already have that song say so. Null when closed.
Future<List<LibraryItem>?> showPlaylistPicker(
  BuildContext context, {
  required String title,
  String? songId,
}) => showRondoSheet<List<LibraryItem>>(
  context,
  builder: (_) => PlaylistPickerSheet(title: title, songId: songId),
);

class PlaylistPickerSheet extends ConsumerStatefulWidget {
  const PlaylistPickerSheet({required this.title, this.songId, super.key});

  final String title;
  final String? songId;

  @override
  ConsumerState<PlaylistPickerSheet> createState() =>
      _PlaylistPickerSheetState();
}

class _PlaylistPickerSheetState extends ConsumerState<PlaylistPickerSheet> {
  final _chosen = <String, LibraryItem>{};

  Future<void> _onNew() async {
    final made = await showNewPlaylistForm(context);
    if (made == null || !mounted) return;
    ref.invalidate(editablePlaylistsProvider);
    setState(() => _chosen[made.id] = made);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final listed = ref.watch(editablePlaylistsProvider);
    // Without the server: the playlists it had last time.
    final known = [
      for (final playlist in ref.watch(knownPlaylistsProvider))
        if (!playlist.readOnly) playlist,
    ];
    final playlists = listed.hasValue || known.isEmpty
        ? listed
        : AsyncValue.data(known);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 34),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          SheetTitle(s.addToAPlaylist, subtitle: widget.title),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: [
                ListRow(
                  title: s.newPlaylist,
                  minHeight: 72,
                  leading: SizedBox.square(
                    dimension: 52,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.raised,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: RondoIcon(
                          RondoIcons.plus,
                          size: 24,
                          color: p.text,
                        ),
                      ),
                    ),
                  ),
                  onTap: () => unawaited(_onNew()),
                ),
                ...playlists.when(
                  skipLoadingOnRefresh: true,
                  data: (items) => [
                    if (items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                        child: Text(
                          s.noPlaylistsToAddTo,
                          style: RondoText.body.copyWith(color: p.muted),
                        ),
                      ),
                    for (final playlist in items) _row(playlist),
                  ],
                  loading: () => [
                    SongRowsShimmer(
                      device: DeviceType.fromScreenSize(
                        MediaQuery.sizeOf(context),
                      ),
                      count: 3,
                      edgePadding: 20,
                    ),
                  ],
                  error: (_, _) => [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.loadFailed,
                              style: RondoText.body.copyWith(color: p.muted),
                            ),
                          ),
                          TextAction(
                            label: s.tryAgain,
                            onPressed: () =>
                                ref.invalidate(editablePlaylistsProvider),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: PrimaryButton(
              label: s.addToPlaylists(_chosen.length),
              large: true,
              onPressed: _chosen.isEmpty
                  ? null
                  : () => Navigator.of(context).pop([..._chosen.values]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(LibraryItem playlist) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final songId = widget.songId;
    final inside =
        songId != null &&
        (ref
                .watch(
                  _playlistHasSongProvider((
                    playlist: playlist.id,
                    song: songId,
                  )),
                )
                .valueOrNull ??
            false);
    final chosen = inside || _chosen.containsKey(playlist.id);
    final count = playlist.songCount;
    return Semantics(
      checked: chosen,
      enabled: !inside,
      child: ListRow(
        title: playlist.name,
        subtitle: inside
            ? s.alreadyInHere
            : count == null
            ? null
            : s.songCount(count),
        minHeight: 72,
        leading: CoverArt(
          size: 52,
          radius: 10,
          image: ref.watch(imageServiceProvider).itemImage(playlist),
        ),
        trailing: SelectionMark(selected: chosen, color: p.accent),
        onTap: inside
            ? null
            : () => setState(() {
                if (_chosen.remove(playlist.id) == null) {
                  _chosen[playlist.id] = playlist;
                }
              }),
      ),
    );
  }
}
