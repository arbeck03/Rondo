import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/catalog_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_hero.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_parts.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_parts.dart'
    show mergedReleases, releaseYear;
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/release_type_sections.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';
import 'package:jplayer/src/presentation/widgets/catalog_source_badge.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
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
  var _loaded = false;

  /// The Deezer release being looked up to play, from the newest card.
  CatalogKey? _lookingUp;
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
      _albums = _appearsOn = const [];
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
      _say('Could not save this on the server');
    }
  }

  Future<void> _likeItem(LibraryItem item) async {
    final updated = await toggleFavourite(ref, item);
    if (!mounted) return;
    LibraryItem swap(LibraryItem old) => old.id == updated.id ? updated : old;
    if (item.kind == ItemKind.song) {
      ref.invalidate(artistSongsProvider(_artist.id));
    }
    setState(() {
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

  LibraryArtistKey get _key => libraryArtistKey(_artist);

  /// Plays a release only Deezer has, through Octo, from its first song.
  Future<void> _playExternal(CatalogAlbum album) async {
    setState(() => _lookingUp = album.key);
    try {
      final detail = await ref.read(catalogAlbumProvider(album.key).future);
      final first = detail?.tracks.firstOrNull;
      if (detail == null || first == null) {
        return _say('Could not open "${album.title}"');
      }
      await ref.read(externalPlaybackProvider.notifier).play(detail, first);
    } on Object {
      _say('Could not open "${album.title}"');
    } finally {
      if (mounted) setState(() => _lookingUp = null);
    }
  }

  /// The newest release Deezer lists, with its day; the library's newest
  /// when Deezer can't be asked or doesn't know the artist.
  Widget? _newestCard(
    S s,
    AsyncValue<List<CatalogAlbum>> deezer,
    Map<String, Uri> covers,
  ) {
    final images = ref.watch(imageServiceProvider);
    final octo = ref.watch(octoProvider.select((octo) => octo.isReady));
    if (deezer.valueOrNull?.firstOrNull case final newest?) {
      final owned = _loaded ? libraryCopyOf(newest, _albums) : null;
      final date = newest.releaseDate;
      final cover = newest.coverUrl;
      return _NewestRelease(
        title: newest.title,
        image: owned != null
            ? _ownedImage(owned, covers, size: 240)
            : images.artworkImageOrNull(
                cover == null ? null : Uri.tryParse(cover),
              ),
        label: date == null
            ? s.newestRelease
            : '${_newness(date)} · ${_day(date)}',
        meta: [
          switch (newest.releaseType) {
            CatalogReleaseType.single => 'Single',
            CatalogReleaseType.ep => 'EP',
            CatalogReleaseType.live => 'Live album',
            _ => s.album,
          },
          if (owned != null) 'In your library',
        ].join(' · '),
        mark: owned == null
            ? CatalogSourceBadge(source: newest.source, size: 20)
            : null,
        busy: owned != null
            ? ref.watch(setPlaybackProvider) == owned.id
            : _lookingUp == newest.key,
        onOpen: () => owned != null
            ? openItem(context, owned)
            : openCatalogueAlbum(context, newest),
        onPlay: owned != null
            ? () => unawaited(playItem(context, ref, owned))
            : octo
            ? () => unawaited(_playExternal(newest))
            : null,
      );
    }
    if (deezer.isLoading) return null;
    final album = _albums.where((album) => releaseYear(album) != null);
    if (album.isEmpty) return null;
    final owned = album.first;
    final date = owned.originalReleaseDate;
    return _NewestRelease(
      title: owned.name,
      image: _ownedImage(owned, covers, size: 240),
      label: date == null
          ? s.newestRelease
          : '${_newness(date)} · ${_day(date)}',
      meta: [
        if (date == null) '${releaseYear(owned)}',
        ItemText.kind(s, owned),
      ].join(' · '),
      busy: ref.watch(setPlaybackProvider) == owned.id,
      onOpen: () => openItem(context, owned),
      onPlay: () => unawaited(playItem(context, ref, owned)),
    );
  }

  /// A library release's picture: the better one when the server's is
  /// shared with another release, else its own.
  ImageProvider? _ownedImage(
    LibraryItem album,
    Map<String, Uri> covers, {
    required int size,
  }) {
    final images = ref.read(imageServiceProvider);
    return images.artworkImageOrNull(covers[album.id]) ??
        images.itemImageOrNull(album, size: size);
  }

  /// "New" within a year of coming out, "Coming" before it does.
  static String _newness(DateTime date) {
    final days = DateTime.now().difference(date).inDays;
    if (days < 0) return 'Coming';
    return days <= 365 ? 'New' : 'Latest';
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String _day(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  /// The library's sections with the releases only Deezer has mixed in by
  /// date, each under the section of its kind.
  static List<(String, List<ArtistRelease>)> _sections(
    List<LibraryItem> owned,
    List<CatalogAlbum> missing,
  ) {
    final ownedBy = <String, List<LibraryItem>>{
      for (final section in releaseTypeSections(owned))
        section.label: section.albums,
    };
    final missingBy = <String, List<CatalogAlbum>>{};
    for (final album in missing) {
      final label = switch (album.releaseType) {
        CatalogReleaseType.single => 'Singles',
        CatalogReleaseType.ep => 'EPs',
        CatalogReleaseType.live => 'Albums – Live',
        CatalogReleaseType.compilation => 'Albums – Compilation',
        CatalogReleaseType.album || CatalogReleaseType.other => 'Albums',
      };
      missingBy.putIfAbsent(label, () => []).add(album);
    }
    int rank(String label) => label.startsWith('Album')
        ? 0
        : label.startsWith('EP')
        ? 1
        : label.startsWith('Single')
        ? 2
        : 3;
    final labels = [
      ...ownedBy.keys,
      for (final label in missingBy.keys)
        if (!ownedBy.containsKey(label)) label,
    ];
    final order = {for (final (i, label) in labels.indexed) label: i};
    labels.sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0 ? byRank : order[a]!.compareTo(order[b]!);
    });
    return [
      for (final label in labels)
        (
          label,
          mergedReleases(
            ownedBy[label] ?? const [],
            missingBy[label] ?? const [],
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final genres = <String>{
      for (final album in _albums) ...album.genres,
    }.take(2).toList();
    final key = _key;
    final discovery = ref.watch(catalogSourcesProvider).isNotEmpty;
    final deezer = discovery
        ? ref.watch(deezerReleasesProvider(key))
        : const AsyncValue<List<CatalogAlbum>>.data([]);
    final covers = ref.watch(artistReleaseCoversProvider(key));
    // Until the library's releases are in, every Deezer one would look new.
    final missing = _loaded
        ? releasesOutsideLibrary(deezer.valueOrNull ?? const [], _albums)
        : const <CatalogAlbum>[];
    // A tap on a track the library lacks then starts sooner.
    ref.watch(preparedPopularProvider(key));
    final tracks =
        ref.watch(artistPopularProvider(key)).valueOrNull?.tracks ??
        const <PopularTrack>[];
    final newest = _newestCard(s, deezer, covers);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1040;
        final side = [
          ?newest,
          if (_artist.overview?.trim() case final about? when about.isNotEmpty)
            DetailCard(
              title: s.about,
              padding: 18,
              child: AboutText(about),
            ),
        ];
        final popular = _popularList(s, tracks);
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
                  for (final (label, releases) in _sections(_albums, missing))
                    _covers(s, label, releases, covers: covers),
                  if (_appearsOn.isNotEmpty)
                    _covers(
                      s,
                      s.appearsOn,
                      [
                        for (final album in _appearsOn)
                          (owned: album, missing: null),
                      ],
                      artists: true,
                    ),
                  if (_loaded && _albums.isEmpty && tracks.isEmpty)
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

  /// A popular track's menu: the library song's, or, for one only Deezer
  /// has, the menu of the song Octo finds for it.
  Future<void> _trackMenu(PopularTrack track, Offset position) async {
    if (track.song case final song?) return _menu(song, position);
    if (!ref.read(octoProvider).isReady) {
      return _say('"${track.title}" is not in your library');
    }
    final item = await ref
        .read(popularPlaybackProvider.notifier)
        .externalItemOf(track);
    if (item != null && mounted) _menu(item, position);
  }

  Widget _popularList(S s, List<PopularTrack> tracks) {
    if (tracks.isEmpty) return const SizedBox.shrink();
    final images = ref.watch(imageServiceProvider);
    final playing = ref.watch(barSongProvider)?.id;
    final lookingUp = ref.watch(popularPlaybackProvider);
    final player = ref.read(popularPlaybackProvider.notifier);
    final shown = _morePopular ? tracks : tracks.take(5).toList();
    const columns = [SongColumn(label: '', width: 90)];
    return SongTableColumns(
      columns: columns,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetailSectionTitle(
            s.popular,
            action: tracks.length > 5
                ? DeskTextButton(
                    label: _morePopular ? s.seeLess : s.seeMore,
                    onPressed: () =>
                        setState(() => _morePopular = !_morePopular),
                  )
                : null,
          ),
          for (final (index, track) in shown.indexed)
            SongRow(
              minimal: true,
              playing:
                  lookingUp == track.key ||
                  (track.song != null && track.song!.id == playing),
              data: SongRowData(
                number: '${index + 1}',
                title: track.title,
                artist: track.albumTitle,
                duration: formatDuration(track.duration),
                image: track.song != null
                    ? images.itemImageOrNull(track.song!, size: 80)
                    : images.artworkImageOrNull(
                        switch (track.top?.album.coverUrl) {
                          final url? => Uri.tryParse(url),
                          null => null,
                        },
                      ),
                values: [
                  if ((track.song?.userData.playCount ?? 0) > 0)
                    s.playCount(track.song!.userData.playCount)
                  else
                    '',
                ],
                favourite: track.song?.userData.isFavorite ?? false,
                mark: track.inLibrary
                    ? null
                    : const NotInLibraryBadge(fontSize: 9),
              ),
              onPressed: () => player.canPlay(track)
                  ? unawaited(player.play(_artist, tracks, index))
                  : _say('"${track.title}" is not in your library'),
              onFavourite: () {
                if (track.song case final song?) unawaited(_likeItem(song));
              },
              onMenu: (position) => unawaited(_trackMenu(track, position)),
              favouriteLabel: (track.song?.userData.isFavorite ?? false)
                  ? s.removeFromFavourites
                  : s.addToFavourites,
              menuLabel: s.optionsFor(track.title),
            ),
        ],
      ),
    );
  }

  Widget _covers(
    S s,
    String title,
    List<ArtistRelease> albums, {
    bool artists = false,
    Map<String, Uri> covers = const {},
  }) {
    final images = ref.watch(imageServiceProvider);
    final octo = ref.watch(octoProvider.select((octo) => octo.isReady));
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
              if (albums[index].missing case final album?) {
                // Only Deezer has it: its cover, with Deezer's mark.
                final cover = album.coverUrl;
                return DeskMediaCard(
                  title: album.title,
                  subtitle: album.releaseDate?.year.toString() ?? '',
                  image: images.artworkImageOrNull(
                    cover == null ? null : Uri.tryParse(cover),
                    size: 336,
                  ),
                  mark: CatalogSourceBadge(source: album.source, size: 20),
                  onPressed: () => openCatalogueAlbum(context, album),
                  onSecondaryTap: octo
                      ? (position) => unawaited(
                          showExternalAlbumMenu(
                            context,
                            ref,
                            album,
                            position: position,
                          ),
                        )
                      : null,
                );
              }
              final album = albums[index].owned!;
              return DeskMediaCard(
                title: album.name,
                subtitle: artists
                    ? ItemText.artist(album)
                    : releaseYear(album)?.toString() ?? '',
                image: _ownedImage(album, covers, size: 336),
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

/// The newest release card: the cover, when it came out, its kind, and a
/// play button when it can be played.
class _NewestRelease extends StatelessWidget {
  const _NewestRelease({
    required this.title,
    required this.image,
    required this.label,
    required this.meta,
    required this.onOpen,
    this.onPlay,
    this.mark,
    this.busy = false,
  });

  final String title;
  final ImageProvider? image;

  /// "New · 12 Mar 2025".
  final String label;

  /// "Single · In your library".
  final String meta;
  final VoidCallback onOpen;
  final VoidCallback? onPlay;

  /// The source's logo on a cover the library lacks.
  final Widget? mark;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    return DetailCard(
      padding: 16,
      child: Row(
        spacing: 16,
        children: [
          DeskPressable(
            label: title,
            radius: DeskRadius.cover,
            onPressed: onOpen,
            builder: (context, hovered) => Opacity(
              opacity: hovered ? 0.85 : 1,
              child: Stack(
                children: [
                  DeskCover(size: 120, image: image),
                  if (mark case final mark?)
                    Positioned(top: 6, right: 6, child: mark),
                ],
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: DeskText.overline.copyWith(color: palette.accent),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.emptyTitle.copyWith(
                    fontSize: 18,
                    color: palette.text,
                  ),
                ),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.menu.copyWith(color: palette.muted),
                ),
                if (onPlay != null) ...[
                  const SizedBox(height: 14),
                  PillButton(
                    label: s.play,
                    style: PillStyle.primary,
                    height: 34,
                    // Held while the release is looked up or starting.
                    onPressed: busy ? null : onPlay,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
