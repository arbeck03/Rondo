import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_hero.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_parts.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/release_type_sections.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// An artist: the banner, popular songs, the newest release, what they're
/// about, and their records by kind.
class DeskArtistPage extends ConsumerStatefulWidget {
  const DeskArtistPage({required this.artist, super.key});

  final LibraryItem artist;

  @override
  ConsumerState<DeskArtistPage> createState() => _DeskArtistPageState();
}

class _DeskArtistPageState extends ConsumerState<DeskArtistPage> {
  late LibraryItem _artist = widget.artist;
  List<LibraryItem> _albums = const [];
  List<LibraryItem> _appearsOn = const [];
  List<LibraryItem> _popular = const [];
  var _loaded = false;
  var _morePopular = false;
  final _allOf = <String>{};
  late bool _favourite = widget.artist.userData.isFavorite;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(DeskArtistPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.artist.id != widget.artist.id) {
      _artist = widget.artist;
      _favourite = widget.artist.userData.isFavorite;
      _albums = _appearsOn = _popular = const [];
      _loaded = _morePopular = false;
      _allOf.clear();
      _load();
    }
  }

  void _load() {
    if (ref.read(isOfflineProvider)) {
      setState(() => _loaded = true);
      return;
    }
    final client = ref.read(mediaServerClientProvider);
    final id = _artist.id;
    bool current() => mounted && id == _artist.id;
    unawaited(
      client
          .getAlbums(
            LibraryQuery(
              sort: ItemSort.releaseDate,
              direction: SortDirection.descending,
              artistIds: [id],
            ),
          )
          .then(
            (page) {
              if (current()) {
                setState(() {
                  _albums = page.items;
                  _loaded = true;
                });
              }
            },
            onError: (Object _) {
              if (current()) setState(() => _loaded = true);
            },
          ),
    );
    unawaited(
      client
          .getAlbums(
            LibraryQuery(
              sort: ItemSort.releaseDate,
              direction: SortDirection.descending,
              appearsOnArtistId: id,
            ),
          )
          .then((page) {
            if (current()) setState(() => _appearsOn = page.items);
          }, onError: (Object _) {}),
    );
    unawaited(
      client.getTopSongs(_artist).then((songs) {
        if (current()) setState(() => _popular = songs);
      }, onError: (Object _) {}),
    );
    unawaited(
      client.getItem(id, kind: ItemKind.artist).then((fresh) {
        if (!current()) return;
        setState(() {
          _artist = fresh;
          _favourite = fresh.userData.isFavorite;
        });
      }, onError: (Object _) {}),
    );
  }

  void _say(String message) {
    if (mounted) showDeskToast(context, message);
  }

  Future<void> _like() async {
    final s = S.of(context);
    if (ref.read(isOfflineProvider)) return _say(s.notAvailableOffline);
    final next = !_favourite;
    setState(() => _favourite = next);
    try {
      await ref
          .read(mediaServerClientProvider)
          .setFavorite(_artist.id, favorite: next);
      ref.read(favouritesChangedProvider.notifier).state++;
      ref.invalidate(favouriteArtistsProvider);
    } on Object {
      if (mounted) setState(() => _favourite = !next);
      _say(s.notAvailableOffline);
    }
  }

  Future<void> _likeItem(LibraryItem item) async {
    final updated = await toggleFavourite(ref, item);
    if (!mounted) return;
    LibraryItem swap(LibraryItem old) => old.id == updated.id ? updated : old;
    setState(() {
      _popular = _popular.map(swap).toList();
      _albums = _albums.map(swap).toList();
      _appearsOn = _appearsOn.map(swap).toList();
    });
  }

  void _menu(LibraryItem item, Offset position, {ContextMenuScope? scope}) =>
      unawaited(
        showItemMenu(
          context,
          ref,
          item,
          position: position,
          scope: scope ?? ContextMenuScope.browse,
          onLike: _likeItem,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final genres = <String>{
      for (final album in _albums) ...album.genres,
    }.take(2).toList();
    final newest = _albums.where((album) => album.productionYear != null);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1040;
        final side = [
          if (newest.isNotEmpty) _NewestRelease(album: newest.first),
          if (_artist.overview?.trim() case final about? when about.isNotEmpty)
            DetailCard(
              title: s.about,
              padding: 18,
              child: AboutText(about),
            ),
        ];
        final popular = _popularList(s);
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _ArtistBanner(
                artist: _artist,
                meta: [
                  if (_albums.isNotEmpty) s.albumCount(_albums.length),
                  if (genres.isNotEmpty) genres.join(', '),
                ].join(' · '),
                actions: _actions(s),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                DeskMetrics.contentSide,
                8,
                DeskMetrics.contentSide,
                DeskMetrics.contentBottom,
              ),
              sliver: SliverList.list(
                children: [
                  if (wide && side.isNotEmpty)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 32,
                      children: [
                        Expanded(child: popular),
                        SizedBox(
                          width: 380,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 72),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 16,
                              children: side,
                            ),
                          ),
                        ),
                      ],
                    )
                  else ...[
                    popular,
                    for (final card in side) ...[
                      const SizedBox(height: 16),
                      card,
                    ],
                  ],
                  for (final section in releaseTypeSections(_albums))
                    _covers(s, section.label, section.albums),
                  if (_appearsOn.isNotEmpty)
                    _covers(s, s.appearsOn, _appearsOn, artists: true),
                  if (_loaded && _albums.isEmpty && _popular.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 48),
                      child: DeskEmptyState(
                        icon: ref.watch(isOfflineProvider)
                            ? DeskIcons.offline
                            : DeskIcons.browse,
                        title: ref.watch(isOfflineProvider)
                            ? s.artistOffline
                            : s.nothingHereYet,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _actions(S s) {
    final palette = AppPalette.from(context);
    final artist = _artist;
    return [
      HeroPlayButton(
        label: s.playItem(artist.name),
        busy: ref.watch(setPlaybackProvider) == artist.id,
        onPressed: () => unawaited(playItem(context, ref, artist)),
      ),
      HeroPill(
        label: s.shuffle,
        icon: DeskIcons.shuffle,
        onPressed: () {
          final playback = ref.read(setPlaybackProvider.notifier);
          unawaited(
            playback.shufflePlay(
              artist,
              () => playback.artistSongs(artist.id),
            ),
          );
        },
      ),
      if (hasItemAction(context, ref, artist, ContextMenuEntry.instantMix))
        HeroPill(
          label: s.startArtistMix,
          icon: DeskIcons.mix,
          onPressed: () => runItemAction(
            context,
            ref,
            artist,
            ContextMenuEntry.instantMix,
          ),
        ),
      HeroIconButton(
        icon: _favourite ? DeskIcons.heartFilled : DeskIcons.heart,
        label: _favourite ? s.removeFromFavourites : s.addToFavourites,
        toggled: _favourite,
        onHero: false,
        color: _favourite ? palette.favourite : null,
        onPressed: () => unawaited(_like()),
      ),
      if (hasItemAction(context, ref, artist, ContextMenuEntry.pin))
        HeroIconButton(
          icon: DeskIcons.pin,
          label: ref.watch(isPinnedProvider(artist.id))
              ? s.unpinFromHome
              : s.pinToHome,
          toggled: ref.watch(isPinnedProvider(artist.id)),
          onHero: false,
          color: ref.watch(isPinnedProvider(artist.id)) ? palette.accent : null,
          onPressed: () =>
              runItemAction(context, ref, artist, ContextMenuEntry.pin),
        ),
      Builder(
        builder: (anchor) => HeroIconButton(
          icon: DeskIcons.more,
          label: s.moreForArtist,
          onHero: false,
          onPressed: () => _menu(artist, menuAnchorBelow(anchor)),
        ),
      ),
    ];
  }

  Widget _popularList(S s) {
    if (_popular.isEmpty) return const SizedBox.shrink();
    final images = ref.watch(imageServiceProvider);
    final playing = ref.watch(barSongProvider)?.id;
    final shown = _morePopular ? _popular : _popular.take(5).toList();
    const columns = [SongColumn(label: '', width: 90)];
    return SongTableColumns(
      columns: columns,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetailSectionTitle(
            s.popular,
            action: _popular.length > 5
                ? DeskTextButton(
                    label: _morePopular ? s.seeLess : s.seeMore,
                    onPressed: () =>
                        setState(() => _morePopular = !_morePopular),
                  )
                : null,
          ),
          for (final (index, song) in shown.indexed)
            SongRow(
              minimal: true,
              playing: song.id == playing,
              data: SongRowData(
                number: '${index + 1}',
                title: song.name,
                artist: song.albumName ?? '',
                duration: formatDuration(song.duration),
                image: images.itemImageOrNull(song, size: 80),
                values: [
                  if (song.userData.playCount > 0)
                    s.playCount(song.userData.playCount)
                  else
                    '',
                ],
                favourite: song.userData.isFavorite,
              ),
              onPressed: () => playSong(ref, song, _popular),
              onFavourite: () => unawaited(_likeItem(song)),
              onMenu: (position) => _menu(song, position),
              favouriteLabel: song.userData.isFavorite
                  ? s.removeFromFavourites
                  : s.addToFavourites,
              menuLabel: s.optionsFor(song.name),
            ),
        ],
      ),
    );
  }

  Widget _covers(
    S s,
    String title,
    List<LibraryItem> albums, {
    bool artists = false,
  }) {
    final images = ref.watch(imageServiceProvider);
    final all = _allOf.contains(title);
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetailSectionTitle(
            title,
            action: coversOverflow(constraints.maxWidth, albums.length)
                ? DeskTextButton(
                    label: all ? s.seeLess : s.seeAll,
                    onPressed: () => setState(
                      () => all ? _allOf.remove(title) : _allOf.add(title),
                    ),
                  )
                : null,
          ),
          CoverRow(
            count: albums.length,
            all: all,
            builder: (context, index) {
              final album = albums[index];
              return DeskMediaCard(
                title: album.name,
                subtitle: artists
                    ? ItemText.artist(album)
                    : album.productionYear?.toString() ?? '',
                image: images.itemImageOrNull(album, size: 336),
                onPressed: () => openItem(context, album),
                onSecondaryTap: (position) => _menu(album, position),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// The artist's banner: their backdrop, or their picture on the artwork's
/// colour, under the name and the actions.
class _ArtistBanner extends ConsumerWidget {
  const _ArtistBanner({
    required this.artist,
    required this.meta,
    required this.actions,
  });

  final LibraryItem artist;
  final String meta;
  final List<Widget> actions;

  static const height = 320.0;

  Uri? _backdrop(WidgetRef ref) {
    if (ref.watch(fanartArtistBackgroundsProvider)) {
      final id = fanartArtistId(artist);
      if (id != null) {
        final fanart = ref
            .watch(fanartArtistImagesProvider(id))
            .valueOrNull
            ?.backgrounds
            .firstOrNull
            ?.uri;
        if (fanart != null) return fanart;
      }
    }
    return ref
        .read(imageServiceProvider)
        .itemUri(artist, kind: ImageKind.backdrop);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    final backdrop = _backdrop(ref);
    final portrait = images.itemImageOrNull(artist, size: 400);
    final tint = artworkTint(
      context,
      ref,
      backdrop ?? images.itemUri(artist, size: 64),
    );

    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: tint ?? palette.surface),
          if (backdrop != null)
            ExcludeSemantics(
              child: Image(
                image: images.artworkImage(backdrop),
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                gaplessPlayback: true,
                errorBuilder: (context, error, stack) =>
                    const SizedBox.shrink(),
              ),
            )
          else if (portrait != null)
            Positioned(
              right: 180,
              top: 40,
              width: 160,
              height: 160,
              child: ExcludeSemantics(
                child: DeskCover(size: 160, image: portrait, circle: true),
              ),
            ),
          // Keeps the name readable over any picture.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  palette.background.withValues(alpha: 0),
                  palette.background.withValues(alpha: 0.35),
                  palette.background.withValues(alpha: 0.85),
                ],
                stops: const [0.2, 0.6, 1],
              ),
            ),
          ),
          Positioned(
            left: DeskMetrics.contentSide,
            right: DeskMetrics.contentSide,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeroKind(s.artist),
                const SizedBox(height: 4),
                Semantics(
                  header: true,
                  child: Text(
                    artist.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.pageTitle.copyWith(
                      fontSize: 64,
                      letterSpacing: -1.92,
                      height: 1,
                      color: palette.text,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  meta,
                  style: DeskText.body.copyWith(color: palette.heroSoft),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: actions,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NewestRelease extends ConsumerWidget {
  const _NewestRelease({required this.album});

  final LibraryItem album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    return DetailCard(
      padding: 16,
      child: Row(
        spacing: 16,
        children: [
          DeskPressable(
            label: album.name,
            radius: DeskRadius.cover,
            onPressed: () => openItem(context, album),
            builder: (context, hovered) => Opacity(
              opacity: hovered ? 0.85 : 1,
              child: DeskCover(
                size: 120,
                image: images.itemImageOrNull(album, size: 240),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.newestRelease.toUpperCase(),
                  style: DeskText.overline.copyWith(color: palette.accent),
                ),
                const SizedBox(height: 6),
                Text(
                  album.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.emptyTitle.copyWith(
                    fontSize: 18,
                    color: palette.text,
                  ),
                ),
                Text(
                  [
                    if (album.productionYear case final year?) '$year',
                    ItemText.kind(s, album),
                  ].join(' · '),
                  style: DeskText.menu.copyWith(color: palette.muted),
                ),
                const SizedBox(height: 14),
                PillButton(
                  label: s.play,
                  style: PillStyle.primary,
                  height: 34,
                  onPressed: () => unawaited(playItem(context, ref, album)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
