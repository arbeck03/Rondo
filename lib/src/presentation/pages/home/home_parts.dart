import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/lidarr_import_watcher.dart';
import 'package:jplayer/src/domain/providers/on_the_way_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/home/comes_back_row.dart';
import 'package:jplayer/src/presentation/pages/on_the_way_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/widgets/pinned_item_actions.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// "On the way" on Home: the albums Lidarr is getting.
class OnTheWayRows extends ConsumerWidget {
  const OnTheWayRows({required this.requests, this.edge = 20, super.key});

  final List<WantedAlbum> requests;
  final double edge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final progress = ref.watch(onTheWayProgressProvider);
    void all() => unawaited(
      context.pushNamed(branchAwareName(context, Routes.onTheWay)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          s.onTheWay,
          horizontalPadding: edge,
          actionLabel: s.seeAll,
          onAction: all,
        ),
        for (final album in requests.take(3))
          Semantics(
            button: true,
            child: InkWell(
              onTap: all,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: edge, vertical: 8),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 46,
                        child: album.stage == WayStage.downloading
                            ? _Percent(
                                value: progress[album.lidarrId]?.progress ?? 0,
                              )
                            : Center(
                                child: RondoIcon(
                                  album.stage == WayStage.arrived
                                      ? RondoIcons.check
                                      : RondoIcons.clock,
                                  size: 22,
                                  color: p.soft,
                                ),
                              ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: TitleLines(
                          title: album.title,
                          subtitle: [
                            ?album.artist,
                            wayState(s, album, progress[album.lidarrId]),
                          ].join(', '),
                          titleStyle: RondoText.rowTitle,
                          subtitleLines: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Percent extends StatelessWidget {
  const _Percent({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final percent = '${(value * 100).round()}';
    return ProgressRing(
      value: value,
      size: 46,
      semanticLabel: S.of(context).onTheWayPercent(percent),
      child: ExcludeSemantics(
        child: Text(
          percent,
          textScaler: TextScaler.noScaling,
          style: RondoText.caption.copyWith(fontSize: 12, color: p.soft),
        ),
      ),
    );
  }
}

/// "Kept on Home": what was pinned, any kind.
class KeptRow extends ConsumerWidget {
  const KeptRow({required this.pins, this.edge = 20, super.key});

  final List<PinnedItem> pins;
  final double edge;

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    PinnedItem pin,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (pin.kind == ItemKind.song) return _play(context, ref, pin);
    final item = await resolvePinnedItem(ref, pin, messenger: messenger);
    if (item == null || !context.mounted) return;
    final (route, key) = switch (item.kind) {
      ItemKind.artist => (Routes.artist, 'artist'),
      ItemKind.playlist => (Routes.playlist, 'playlist'),
      _ => (Routes.album, 'album'),
    };
    if (item.kind == ItemKind.playlist) {
      ref.read(currentPlaylistProvider.notifier).setPlaylist(item);
    }
    await context.pushNamed(
      branchAwareName(context, route),
      extra: {key: item},
    );
  }

  Future<void> _play(
    BuildContext context,
    WidgetRef ref,
    PinnedItem pin,
  ) async {
    final toggled = toggleQueueSource(ref, pin.itemId);
    if (toggled != null) return toggled;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final item = await resolvePinnedItem(ref, pin, messenger: messenger);
    if (item == null) return;
    await playResolvedPinnedItem(ref, item, messenger: messenger);
  }

  void _menu(BuildContext context, WidgetRef ref, PinnedItem pin) {
    final s = S.of(context);
    unawaited(
      showActionSheet(
        context,
        header: SheetTitle(pin.name),
        actions: [
          SheetAction(
            icon: RondoIcons.play,
            label: s.play,
            onTap: () => unawaited(_play(context, ref, pin)),
          ),
          SheetAction(
            icon: RondoIcons.pin,
            label: s.takeOffHome,
            onTap: () => ref.read(pinsProvider.notifier).unpin(pin.itemId),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    String kind(ItemKind kind) => switch (kind) {
      ItemKind.song => s.kindSong,
      ItemKind.artist => s.kindArtist,
      ItemKind.playlist => s.kindPlaylist,
      _ => s.kindAlbum,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(s.keptOnHome, horizontalPadding: edge),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: edge),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: [
              for (final pin in pins)
                _Card(
                  size: 140,
                  radius: pin.kind == ItemKind.artist ? 70 : 10,
                  image: pinnedItemCover(ref, pin, size: 420),
                  title: pin.name,
                  subtitle: kind(pin.kind),
                  onTap: () => unawaited(_open(context, ref, pin)),
                  onLongPress: () => _menu(context, ref, pin),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.size,
    required this.image,
    required this.title,
    required this.onTap,
    this.radius = 10,
    this.subtitle,
    this.onLongPress,
  });

  final double size;
  final double radius;
  final ImageProvider image;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CoverArt(size: size, radius: radius, image: image),
            const SizedBox(height: 9),
            TitleLines(
              title: title,
              subtitle: subtitle,
              titleStyle: RondoText.button,
            ),
          ],
        ),
      ),
    ),
  );
}

/// The genres with most music.
final AutoDisposeFutureProvider<List<LibraryItem>> homeGenresProvider =
    FutureProvider.autoDispose((ref) async {
      final page = await ref
          .watch(mediaServerClientProvider)
          .getGenres(
            LibraryQuery(
              libraryId: ref.watch(currentLibraryProvider).valueOrNull?.id,
              limit: 500,
            ),
          );
      return ([...page.items]..sort(
            (a, b) => (b.songCount ?? 0).compareTo(a.songCount ?? 0),
          ))
          .take(12)
          .toList();
    });

class GenresRow extends ConsumerWidget {
  const GenresRow({this.edge = 20, super.key});

  final double edge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final genres = ref.watch(homeGenresProvider).valueOrNull ?? const [];
    if (genres.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          s.genres,
          horizontalPadding: edge,
          actionLabel: s.seeAll,
          onAction: () {
            ref.read(browseViewRequestProvider.notifier).state =
                ItemList.genres;
            context.goNamed(Routes.browse.name);
          },
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: edge),
          child: Row(
            spacing: 8,
            children: [
              for (final genre in genres)
                RondoChip(
                  label: genre.name,
                  selected: false,
                  onTap: () => unawaited(
                    context.pushNamed(
                      branchAwareName(context, Routes.genre),
                      extra: {'genre': genre},
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Covers for the first visit: different every time the app starts.
final _anyAlbumsProvider = FutureProvider<List<LibraryItem>>((ref) async {
  final page = await ref
      .watch(mediaServerClientProvider)
      .getAlbums(
        LibraryQuery(
          libraryId: ref.watch(currentLibraryProvider).valueOrNull?.id,
          sort: ItemSort.random,
          limit: 9,
        ),
      );
  return page.items;
});

/// Home before anything was played (board `HomeNew`).
class HomeWelcome extends ConsumerStatefulWidget {
  const HomeWelcome({this.edge = 20, super.key});

  final double edge;

  @override
  ConsumerState<HomeWelcome> createState() => _HomeWelcomeState();
}

class _HomeWelcomeState extends ConsumerState<HomeWelcome> {
  var _busy = false;

  Future<void> _playAnything() async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final library = ref.read(currentLibraryProvider).valueOrNull;
    setState(() => _busy = true);
    try {
      final result = await ref
          .read(setPlaybackProvider.notifier)
          .shufflePlay(
            library ??
                LibraryItem(
                  id: 'anything',
                  name: s.yourMusic,
                  kind: ItemKind.library,
                ),
            () async =>
                (await ref
                        .read(mediaServerClientProvider)
                        .getAllSongs(
                          LibraryQuery(
                            libraryId: library?.id,
                            sort: ItemSort.random,
                            limit: 200,
                          ),
                        ))
                    .items,
          );
      if (result == SetPlaybackResult.empty) {
        messenger.showSnackBar(
          SnackBar(content: Text(s.nothingToPlay(s.songs))),
        );
      }
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(s.couldNotPlay(s.songs))));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final albums = ref.watch(libraryAlbumsProvider).valueOrNull;
    final songs = ref.watch(librarySongsProvider).valueOrNull?.length ?? 0;
    final covers = ref.watch(_anyAlbumsProvider).valueOrNull ?? const [];
    final images = ref.watch(imageServiceProvider);
    final body = RondoText.body.copyWith(
      fontSize: 16,
      height: 1.5,
      color: p.soft,
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: widget.edge),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                albums == null || albums.isEmpty || songs == 0
                    ? s.welcomeTextShort
                    : withThousands(
                        s.homeWelcomeText(
                          s.albumCount(albums.length),
                          s.songCount(songs),
                        ),
                      ),
                style: body,
              ),
              if (covers.isNotEmpty) ...[
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final size = (constraints.maxWidth - 16) / 3;
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final album in covers)
                          Semantics(
                            button: true,
                            label: album.name,
                            child: GestureDetector(
                              onTap: () => openAlbum(context, album),
                              child: CoverArt(
                                size: size,
                                image: images.itemImage(album),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
              const SizedBox(height: 22),
              ButtonPair(
                first: PrimaryButton(
                  label: s.playAnything,
                  busy: _busy,
                  onPressed: () => unawaited(_playAnything()),
                ),
                second: SecondaryButton(
                  label: s.browseMusic,
                  onPressed: () => context.goNamed(Routes.browse.name),
                ),
              ),
              const SizedBox(height: 18),
              Text(s.welcomeFillsUp, style: body.copyWith(fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}
