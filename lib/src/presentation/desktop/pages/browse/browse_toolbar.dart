import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The names the boards give the sorts.
String sortLabel(S s, EntityFilter sort) => switch (sort) {
  EntityFilter.sortName => s.sortName,
  EntityFilter.albumArtist => s.sortAlbumArtist,
  EntityFilter.dateCreated => s.sortDateAdded,
  EntityFilter.dateLastContentAdded => s.sortRecentlyUpdated,
  EntityFilter.dateLiked => s.sortDateLiked,
  EntityFilter.random => s.sortRandom,
  EntityFilter.rating => s.sortRating,
};

/// Opens the sort menu of the Browse boards: the sorts, then the order.
void showSortMenu(
  BuildContext anchor, {
  required List<EntityFilter> options,
  required Filter current,
  required ValueChanged<Filter> onSort,
}) {
  final s = S.of(anchor);
  unawaited(
    showDeskMenu(
      anchor,
      position: menuAnchorBelow(anchor),
      entries: [
        DeskMenuHeader(s.sortBy),
        for (final option in options)
          DeskMenuItem(
            label: sortLabel(s, option),
            checked: option == current.orderBy,
            onSelected: () => onSort(
              option == current.orderBy
                  ? current
                  : Filter(orderBy: option, desc: option.defaultDescending),
            ),
          ),
        if (current.orderBy != EntityFilter.random) ...[
          const DeskMenuDivider(),
          DeskMenuHeader(s.order),
          DeskMenuItem(
            label: s.ascending,
            checked: !current.desc,
            onSelected: () => onSort(current.copyWith(desc: false)),
          ),
          DeskMenuItem(
            label: s.descending,
            checked: current.desc,
            onSelected: () => onSort(current.copyWith(desc: true)),
          ),
        ],
      ],
    ),
  );
}

class BrowseToolbar extends ConsumerWidget {
  const BrowseToolbar({
    required this.view,
    required this.downloaded,
    required this.offline,
    required this.layout,
    required this.onSort,
    required this.onDownloaded,
    required this.onLayout,
    required this.onShuffle,
    super.key,
  });

  final ItemList view;
  final bool downloaded;
  final bool offline;
  final BrowseLayout layout;
  final ValueChanged<Filter> onSort;
  final ValueChanged<bool> onDownloaded;
  final ValueChanged<BrowseLayout> onLayout;
  final VoidCallback onShuffle;

  bool get _genres =>
      view == ItemList.albums ||
      view == ItemList.artists ||
      view == ItemList.songs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final filter = ref.watch(filterProvider);
    final capabilities = ref.watch(serverCapabilitiesProvider);
    final options = view.sortOptions(
      albumRatingSort: capabilities.albumRatingSort,
    );
    final scopes = capabilities.artistScopes;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        if (options.length > 1)
          Builder(
            builder: (anchor) => PillButton(
              label: sortLabel(s, filter.orderBy),
              icon: DeskIcons.sort,
              onPressed: () => showSortMenu(
                anchor,
                options: options,
                current: filter,
                onSort: onSort,
              ),
            ),
          ),
        if (view == ItemList.artists && scopes.length > 1)
          _ArtistScope(scopes: scopes),
        if (_genres && !offline) const _GenrePicker(),
        if (view != ItemList.genres)
          DeskChip(
            label: s.downloaded,
            icon: DeskIcons.checkCircle,
            pressed: downloaded || offline,
            onPressed: offline ? null : () => onDownloaded(!downloaded),
          ),
        if (view != ItemList.songs)
          DeskSegmented<BrowseLayout>(
            segments: {
              BrowseLayout.cards: view == ItemList.genres ? s.tiles : s.cards,
              BrowseLayout.rows: s.rows,
            },
            value: layout,
            onChanged: onLayout,
          ),
        if (view == ItemList.playlists)
          Builder(
            builder: (anchor) => PillButton(
              label: s.newLabel,
              icon: DeskIcons.plus,
              style: PillStyle.primary,
              onPressed: offline
                  ? null
                  : () => unawaited(
                      showDeskMenu(
                        anchor,
                        position: menuAnchorBelowEnd(anchor, width: 220),
                        entries: [
                          DeskMenuItem(
                            label: s.newPlaylist,
                            icon: DeskIcons.lines,
                            onSelected: () => unawaited(
                              showNewPlaylistDialog(anchor, ref),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          )
        else if (view != ItemList.genres)
          PillButton(
            label: s.shuffle,
            icon: DeskIcons.shuffle,
            style: PillStyle.primary,
            onPressed: onShuffle,
          ),
      ],
    );
  }
}

/// "All genres": opens the albums of the genre picked.
class _GenrePicker extends ConsumerWidget {
  const _GenrePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    // Loaded with the toolbar so the menu opens at once.
    final genres = [
      ...?ref.watch(genresProvider).valueOrNull?.items,
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return Builder(
      builder: (anchor) => DeskSelect(
        label: s.allGenres,
        onPressed: genres.isEmpty
            ? null
            : () => unawaited(
                showDeskMenu(
                  anchor,
                  position: menuAnchorBelow(anchor),
                  entries: [
                    DeskMenuItem(
                      label: s.allGenres,
                      checked: true,
                      onSelected: () {},
                    ),
                    const DeskMenuDivider(),
                    for (final genre in genres)
                      DeskMenuItem(
                        label: genre.name,
                        checked: false,
                        onSelected: () => openItem(anchor, genre),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ArtistScope extends ConsumerWidget {
  const _ArtistScope({required this.scopes});

  final Set<ArtistScope> scopes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final scope = ref.watch(effectiveArtistScopeProvider);
    String label(ArtistScope value) => switch (value) {
      ArtistScope.albumArtists => s.albumArtists,
      ArtistScope.allArtists => s.allArtists,
    };
    return Builder(
      builder: (anchor) => DeskSelect(
        label: label(scope),
        onPressed: () => unawaited(
          showDeskMenu(
            anchor,
            position: menuAnchorBelow(anchor),
            width: 200,
            entries: [
              for (final value in ArtistScope.values)
                if (scopes.contains(value))
                  DeskMenuItem(
                    label: label(value),
                    checked: value == scope,
                    onSelected: () => ref
                        .read(appSettingsProvider.notifier)
                        .setValue(AppSetting.artistBrowseScope, value.name),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// New playlist: a name and whether others on the server see it, as on the
/// phone. With [songIds] it saves those songs into it, as "Save as playlist"
/// does with the queue.
Future<void> showNewPlaylistDialog(
  BuildContext context,
  WidgetRef ref, {
  List<String> songIds = const [],
}) => showDeskDialog<void>(
  context,
  builder: (context) => _NewPlaylistDialog(songIds: songIds),
);

class _NewPlaylistDialog extends ConsumerStatefulWidget {
  const _NewPlaylistDialog({required this.songIds});

  final List<String> songIds;

  @override
  ConsumerState<_NewPlaylistDialog> createState() => _NewPlaylistDialogState();
}

class _NewPlaylistDialogState extends ConsumerState<_NewPlaylistDialog> {
  final _name = TextEditingController();
  var _public = false;
  var _submitting = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _name.text.trim();
    if (_submitting || name.isEmpty) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final client = ref.read(mediaServerClientProvider);
      final id = await client.createPlaylist(
        PlaylistData(
          name: name,
          userId: ref.read(currentUserProvider)!.userId,
          isPublic: _public,
        ),
      );
      if (id != null && widget.songIds.isNotEmpty) {
        await client.addPlaylistItems(
          playlistId: id,
          itemIds: widget.songIds,
        );
      }
      ref
        ..invalidate(playlistsProvider)
        ..invalidate(homePlaylistsProvider);
      if (mounted) Navigator.of(context).pop();
    } on Object {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = S.of(context).couldNotCreatePlaylist;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    return DeskDialog(
      width: 400,
      title: widget.songIds.isEmpty ? s.newPlaylist : s.saveAsPlaylist,
      actions: [
        PillButton(
          label: s.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        PillButton(
          label: s.create,
          style: PillStyle.primary,
          onPressed: _submitting ? null : () => unawaited(_create()),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 14,
        children: [
          DeskTextField(
            label: s.playlistName,
            controller: _name,
            autofocus: true,
            onSubmitted: (_) => unawaited(_create()),
          ),
          Row(
            spacing: 10,
            children: [
              DeskSwitch(
                value: _public,
                label: s.publicPlaylist,
                onChanged: (value) => setState(() => _public = value),
              ),
              ExcludeSemantics(
                child: Text(
                  s.publicPlaylist,
                  style: DeskText.menu.copyWith(color: palette.muted),
                ),
              ),
            ],
          ),
          if (_error != null) DeskErrorLine(_error!),
        ],
      ),
    );
  }
}
