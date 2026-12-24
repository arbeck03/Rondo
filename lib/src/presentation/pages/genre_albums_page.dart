import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/cover_row.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// One genre (board `Genre`): shuffle or mix it, the albums played most, its
/// artists, what was never played, and every album.
class GenreAlbumsPage extends ConsumerWidget {
  const GenreAlbumsPage({required this.genre, super.key});

  final LibraryItem genre;

  /// Below this the rows would only repeat the grid under them.
  static const _enoughForRows = 5;

  Future<void> _shuffle(BuildContext context, WidgetRef ref) async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) =>
        messenger.showSnackBar(SnackBar(content: Text(text)));
    try {
      final result = await ref
          .read(setPlaybackProvider.notifier)
          .playGenre(genre);
      if (result == SetPlaybackResult.empty) say(s.nothingToPlayIn(genre.name));
    } on Object {
      say(s.couldNotPlay(genre.name));
    }
  }

  List<ContextMenuAction> _actions(BuildContext context, WidgetRef ref) =>
      contextMenuActions(context, ref, genre, scope: ContextMenuScope.browse);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final albums = ref.watch(genreAlbumsProvider(genre.id));
    final list = albums.valueOrNull ?? const <LibraryItem>[];
    final count = list.isNotEmpty ? list.length : genre.albumCount ?? 0;
    final songs = genre.songCount ?? 0;
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));

    Future<void> like(LibraryItem album) async {
      final updated = await toggleFavourite(ref, album);
      ref.read(genreAlbumsProvider(genre.id).notifier).updateItem(updated);
    }

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BackHeader(
              actions: [
                ContextMenuButton(
                  color: p.text,
                  header: ContextMenuHeader(
                    title: genre.name,
                    artwork: GenreArt(name: genre.name),
                  ),
                  actionsBuilder: (context) => _actions(context, ref),
                ),
              ],
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: PageTitle(
                      genre.name,
                      large: true,
                      subtitle: [
                        if (count > 0) withThousands(s.albumCount(count)),
                        if (songs > 0) withThousands(s.songCount(songs)),
                      ].join(', '),
                    ),
                  ),
                  ...albums.when(
                    data: (list) => _content(context, ref, list, like),
                    loading: () => [
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverToBoxAdapter(
                          child: SectionsShimmer(device: device, cardRows: 2),
                        ),
                      ),
                    ],
                    error: (_, _) => [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: ref.watch(isOfflineProvider)
                            ? StateMessage(
                                icon: RondoIcons.cloudOff,
                                title: genre.name,
                                message: s.offlineGenre,
                              )
                            : StateMessage(
                                icon: RondoIcons.warning,
                                title: s.couldNotLoadList,
                                isError: true,
                                actionLabel: s.tryAgain,
                                onAction: () => ref.invalidate(
                                  genreAlbumsProvider(genre.id),
                                ),
                              ),
                      ),
                    ],
                  ),
                  const SliverBarInset(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    WidgetRef ref,
    List<LibraryItem> albums,
    Future<void> Function(LibraryItem) like,
  ) {
    final s = S.of(context);
    if (albums.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: StateMessage(
            icon: RondoIcons.disc,
            title: s.genreEmpty(genre.name),
            message: s.genreEmptyNote,
          ),
        ),
      ];
    }
    final rows = albums.length >= _enoughForRows;
    final played = mostPlayedAlbums(albums);
    final unplayed = unplayedAlbums(albums);
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverToBoxAdapter(
          child: ButtonPair(
            first: PrimaryButton(
              label: s.shuffleAll,
              icon: RondoIcons.shuffle,
              busy: ref.watch(setPlaybackProvider) == genre.id,
              onPressed: () => unawaited(_shuffle(context, ref)),
            ),
            second: SecondaryButton(
              label: s.makeAMix,
              icon: RondoIcons.mix,
              expand: true,
              onPressed: () => unawaited(
                _actions(context, ref)
                    .firstWhereOrNull(
                      (action) => action.entry == ContextMenuEntry.genreMix,
                    )
                    ?.run
                    ?.call(),
              ),
            ),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (rows)
              CoverRow(title: s.youPlayTheseMost, items: played, onLike: like),
            ArtistRow(title: s.artists, artists: artistsOfAlbums(albums)),
            // With nothing played at all the row would be the whole genre.
            if (rows && played.isNotEmpty)
              CoverRow(
                title: s.unplayedAlbums,
                note: s.unplayedAlbumsNote(unplayed.length),
                items: unplayed,
                onLike: like,
              ),
            SectionHeader(s.allAlbums),
          ],
        ),
      ),
      CoverGridSliver(items: albums, onLike: like),
    ];
  }
}
