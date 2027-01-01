import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/fanart_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_header.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_parts.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/cover_row.dart';
import 'package:jplayer/src/presentation/widgets/strong_pull_to_refresh.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// An artist of the library (board `Artist`): a photo with the name over it,
/// Play the lot and Mix, about, the latest release, popular tracks, lines of
/// releases with the missing ones among them, the songs you play most, and
/// similar artists.
class MobileArtistPage extends ConsumerStatefulWidget {
  const MobileArtistPage({required this.artist, super.key});

  final LibraryItem artist;

  @override
  ConsumerState<MobileArtistPage> createState() => _MobileArtistPageState();
}

class _MobileArtistPageState extends ConsumerState<MobileArtistPage> {
  final _scroll = ScrollController();
  late LibraryItem _artist = widget.artist;
  var _showFullBio = false;

  /// Albums liked or unliked here, ahead of the next reload.
  final _albumEdits = <String, LibraryItem>{};

  LibraryArtistKey get _key => libraryArtistKey(widget.artist);

  @override
  void initState() {
    super.initState();
    unawaited(_refreshArtist());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refreshArtist() async {
    try {
      final fresh = await ref
          .read(mediaServerClientProvider)
          .getItem(widget.artist.id, kind: ItemKind.artist);
      if (mounted) setState(() => _artist = fresh);
    } on Object {
      return;
    }
  }

  Future<void> _fullRefresh() async {
    if (mounted && _albumEdits.isNotEmpty) {
      setState(_albumEdits.clear);
    }
    if (_key.musicBrainzId case final mbid?) {
      ref.invalidate(fanartArtistImagesProvider(mbid));
    }
    await Future.wait([
      _refreshArtist(),
      refreshLibraryArtist(ref, _key),
    ]);
  }

  List<LibraryItem> _edited(List<LibraryItem> albums) => [
    for (final album in albums) _albumEdits[album.id] ?? album,
  ];

  Future<void> _onAlbumLike(LibraryItem album) async {
    final updated = await toggleFavourite(ref, album);
    if (mounted) setState(() => _albumEdits[updated.id] = updated);
  }

  void _say(String text) => ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _play() => _playSet(
    () => ref.read(setPlaybackProvider.notifier).playArtist(widget.artist),
  );

  Future<void> _playSet(Future<SetPlaybackResult> Function() play) async {
    final s = S.of(context);
    try {
      if (await play() == SetPlaybackResult.empty) {
        _say(s.nothingToPlayIn(widget.artist.name));
      }
    } on Object {
      _say(s.couldNotPlay(widget.artist.name));
    }
  }

  Future<void> _toggleFavourite() async {
    try {
      final updated = await toggleFavourite(ref, _artist);
      if (mounted) setState(() => _artist = updated);
    } on Object {
      if (mounted) _say(S.of(context).couldNotUpdate(_artist.name));
    }
  }

  List<ContextMenuAction> _menuActions(BuildContext context) =>
      contextMenuActions(
        context,
        ref,
        _artist.copyWith(albumCount: _albums.length),
        scope: ContextMenuScope.browse,
        onLike: (_) => _toggleFavourite(),
      );

  List<LibraryItem> get _albums =>
      ref.read(artistAlbumsProvider(widget.artist.id)).valueOrNull ?? const [];

  Future<void> _instantMix() async => _menuActions(context)
      .firstWhereOrNull((action) => action.entry == ContextMenuEntry.instantMix)
      ?.run
      ?.call();

  List<Widget> _barActions(AppPalette p) {
    final s = S.of(context);
    final loved = _artist.userData.isFavorite;
    final songs = ref.watch(artistSongsProvider(widget.artist.id)).valueOrNull;
    return [
      RondoIconButton(
        icon: loved ? RondoIcons.heartFilled : RondoIcons.heart,
        label: loved ? s.removeFromFavourites : s.addToFavourites,
        color: loved ? p.favourite : null,
        onPressed: () => unawaited(_toggleFavourite()),
      ),
      ContextMenuButton(
        color: p.text,
        actionsBuilder: _menuActions,
        header: ContextMenuHeader(
          title: _artist.name,
          subtitle: [
            if (_albums.isNotEmpty) s.albumCount(_albums.length),
            if (songs != null && songs.isNotEmpty) s.songCount(songs.length),
          ].join(', '),
          image: ref.read(imageServiceProvider).itemImageOrNull(_artist),
          round: true,
        ),
      ),
    ];
  }

  void _openPopular() => unawaited(
    context.pushNamed(
      branchAwareName(context, Routes.artistPopular),
      extra: {'artist': widget.artist},
    ),
  );

  void _openDiscography(ReleaseGroup group) => unawaited(
    context.pushNamed(
      branchAwareName(context, Routes.artistDiscography),
      extra: {'artist': widget.artist, 'filter': group.name},
    ),
  );

  static const _songsShown = 5;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final loaded = ref.watch(artistAlbumsProvider(widget.artist.id));
    final albums = _edited(loaded.valueOrNull ?? const []);
    final appearsOn = _edited(
      ref.watch(artistAppearsOnProvider(widget.artist.id)).valueOrNull ??
          const [],
    );
    final songs = ref.watch(artistSongsProvider(widget.artist.id)).valueOrNull;
    final discovery = ref.watch(catalogSourcesProvider).isNotEmpty;
    final deezer = discovery
        ? ref.watch(deezerReleasesProvider(_key))
        : const AsyncValue<List<CatalogAlbum>>.data([]);
    // Until the library's releases are in, every Deezer one would look new.
    final missing = loaded.hasValue
        ? releasesOutsideLibrary(deezer.valueOrNull ?? const [], albums)
        : const <CatalogAlbum>[];
    final similar = ref.watch(similarArtistsProvider(_key));
    final known = [
      for (final artist in similar.valueOrNull ?? const <SimilarArtist>[])
        ?artist.owned,
    ];
    final unknown = [
      for (final artist in similar.valueOrNull ?? const <SimilarArtist>[])
        if (artist.owned == null) artist,
    ];
    final latest = _latest(
      deezer,
      albums,
      albumsLoading: loaded.isLoading && !loaded.hasValue,
      songs: songs,
    );
    ref.watch(preparedPopularProvider(_key));

    final content = <Widget>[
      if (!TabletLayout.of(context))
        SliverToBoxAdapter(child: _about(p, albums)),
      SliverToBoxAdapter(
        child: SmoothSlot(
          key: ValueKey('artist-latest:${widget.artist.id}'),
          child: latest,
        ),
      ),
      ...popularTrackSlivers(
        context,
        popular: ref.watch(artistPopularProvider(_key)),
        artist: widget.artist,
        onOpen: _openPopular,
      ),
      if (loaded.isLoading && albums.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: SectionsShimmer(
              device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
              cardRows: 1,
            ),
          ),
        ),
      ..._releaseLines(albums, missing),
      ..._mostPlayed(songs ?? const []),
      SliverToBoxAdapter(
        child: SmoothSlot(
          key: ValueKey('artist-appears:${widget.artist.id}'),
          child: appearsOn.isEmpty
              ? null
              : CoverRow(
                  key: const ValueKey('appears-on'),
                  title: s.appearsOn,
                  items: appearsOn,
                  size: 140,
                  onLike: _onAlbumLike,
                ),
        ),
      ),
      SliverToBoxAdapter(
        child: SmoothSlot(
          key: ValueKey('artist-similar-in:${widget.artist.id}'),
          crossfade: false,
          child: ArtistRow(
            title: s.similarInLibrary,
            artists: known,
            size: 104,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: SmoothSlot(
          key: ValueKey('artist-similar-out:${widget.artist.id}'),
          child: unknown.isEmpty
              ? null
              : SimilarArtistsRow(
                  key: const ValueKey('similar-elsewhere'),
                  artists: AsyncData(unknown),
                  device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
                  avatarSize: 104,
                  horizontalPadding: 20,
                  header: SectionHeader(s.similarElsewhere),
                ),
        ),
      ),
    ];

    if (TabletLayout.of(context)) return _tabletLayout(p, albums, content);

    return Scaffold(
      backgroundColor: p.background,
      body: Stack(
        children: [
          StrongPullToRefresh(
            onRefresh: _fullRefresh,
            child: CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _hero(albums)),
                ...content,
                const SliverBarInset(),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ArtistTopBar(
              scroll: _scroll,
              name: widget.artist.name,
              actions: _barActions(p),
            ),
          ),
        ],
      ),
    );
  }

  /// A tablet held sideways: the picture, name, buttons and about on the
  /// left, everything else on the right.
  Widget _tabletLayout(
    AppPalette p,
    List<LibraryItem> albums,
    List<Widget> content,
  ) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: p.background,
      body: TabletTwoPane(
        side: SingleChildScrollView(
          padding: EdgeInsets.only(top: 12 + top, right: 20, bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BackHeader(actions: _barActions(p)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: CoverArt(
                        size: 220,
                        radius: 110,
                        image: ref
                            .read(imageServiceProvider)
                            .itemImage(widget.artist),
                        placeholderIcon: Icons.person_outline,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Semantics(
                      header: true,
                      child: Text(
                        widget.artist.name,
                        style: RondoText.screenTitle.copyWith(
                          height: 1.15,
                          color: p.text,
                        ),
                      ),
                    ),
                    if (albums.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        S.of(context).albumsInLibrary(albums.length),
                        style: RondoText.body.copyWith(color: p.muted),
                      ),
                    ],
                    const SizedBox(height: 18),
                    _buttons(),
                  ],
                ),
              ),
              _about(p, albums),
            ],
          ),
        ),
        content: CustomScrollView(
          controller: _scroll,
          slivers: [
            SliverToBoxAdapter(child: SizedBox(height: 12 + top)),
            ...content,
            const SliverBarInset(),
          ],
        ),
      ),
    );
  }

  // ---- hero ----------------------------------------------------------------

  Uri? get _heroUri {
    final images = ref.read(imageServiceProvider);
    if (ref.watch(fanartArtistBackgroundsProvider)) {
      final id = fanartArtistId(_artist);
      final fanart = id == null
          ? null
          : ref
                .watch(fanartArtistImagesProvider(id))
                .valueOrNull
                ?.backgrounds
                .firstOrNull
                ?.uri;
      if (fanart != null) return fanart;
    }
    return images.itemUri(widget.artist, kind: ImageKind.backdrop) ??
        images.itemUri(widget.artist);
  }

  Widget _hero(List<LibraryItem> albums) {
    final uri = _heroUri;
    return ArtistHero(
      name: widget.artist.name,
      image: uri == null
          ? null
          : ref.read(imageServiceProvider).artworkImageOrNull(uri),
      stats: albums.isEmpty ? '' : S.of(context).albumsInLibrary(albums.length),
      buttons: _buttons(),
    );
  }

  Widget _buttons() {
    final s = S.of(context);
    return ButtonPair(
      first: PrimaryButton(
        label: s.playTheLot,
        icon: RondoIcons.play,
        busy: ref.watch(setPlaybackProvider) == widget.artist.id,
        onPressed: () => unawaited(_play()),
      ),
      second: SecondaryButton(
        label: s.mix,
        icon: RondoIcons.mix,
        expand: true,
        onPressed: () => unawaited(_instantMix()),
      ),
    );
  }

  // ---- about ---------------------------------------------------------------

  Widget _about(AppPalette p, List<LibraryItem> albums) {
    final counts = <String, int>{};
    for (final album in albums) {
      for (final genre in album.genres) {
        final name = genre.trim();
        if (name.isNotEmpty) counts[name] = (counts[name] ?? 0) + 1;
      }
    }
    final genres =
        (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
            .take(3)
            .map((entry) => entry.key)
            .toList();
    final years = [
      for (final album in albums) ?releaseYear(album),
    ]..removeWhere((year) => year <= 0);
    final since = years.isEmpty ? null : years.reduce(min);
    final bio = _artist.overview?.trim();
    if (genres.isEmpty && since == null && (bio == null || bio.isEmpty)) {
      return const SizedBox.shrink();
    }
    final bioStyle = RondoText.body.copyWith(
      height: 1.5,
      color: p.muted,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(S.of(context).aboutArtist, horizontalPadding: 0),
          if (bio != null && bio.isNotEmpty) _bio(p, bio, bioStyle),
          if (genres.isNotEmpty || since != null)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final genre in genres) _genreChip(genre),
                  if (since != null)
                    Padding(
                      padding: EdgeInsets.zero,
                      child: Text(
                        S.of(context).firstReleaseIn('$since'),
                        style: RondoText.label.copyWith(color: p.muted),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _genreChip(String genre) => RondoChip(
    label: genre,
    onTap: () => openLibraryItem(
      context,
      LibraryItem(id: genre, name: genre, kind: ItemKind.genre),
    ),
  );

  Widget _bio(AppPalette p, String bio, TextStyle style) => LayoutBuilder(
    builder: (context, constraints) {
      final painter = TextPainter(
        text: TextSpan(text: bio, style: style),
        maxLines: 3,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: constraints.maxWidth);
      final overflows = painter.didExceedMaxLines;
      painter.dispose();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            alignment: Alignment.topCenter,
            child: _showFullBio
                ? SelectableText(bio, style: style)
                : Text(
                    bio,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
          ),
          if (overflows || _showFullBio)
            TextButton(
              onPressed: () => setState(() => _showFullBio = !_showFullBio),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(48, 48),
                foregroundColor: p.text,
                textStyle: style.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFamily: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.fontFamily,
                ),
              ),
              child: Text(
                _showFullBio ? S.of(context).readLess : S.of(context).readMore,
              ),
            ),
        ],
      );
    },
  );

  // ---- albums --------------------------------------------------------------

  /// The library's releases and the ones it lacks, by kind, each a line of
  /// covers that scrolls sideways.
  List<Widget> _releaseLines(
    List<LibraryItem> albums,
    List<CatalogAlbum> missing,
  ) {
    final covers = ref.watch(artistReleaseCoversProvider(_key));
    return [
      for (final group in [
        ReleaseGroup.albums,
        ReleaseGroup.singles,
        ReleaseGroup.other,
      ])
        if (mergedReleases(
              albums.where((album) => ReleaseGroup.of(album) == group),
              missing.where((album) => ReleaseGroup.ofCatalog(album) == group),
            )
            case final list when list.isNotEmpty)
          ...releaseRowSlivers(
            title: group.label,
            onOpen: () => _openDiscography(group),
            releases: list,
            size: 150,
            artist: widget.artist,
            onLike: _onAlbumLike,
            covers: covers,
            showSource: false,
            catalogMenu: true,
          ),
    ];
  }

  /// The newest release Deezer lists, with its day; the library's newest
  /// when Deezer has nothing as new.
  Widget? _latest(
    AsyncValue<List<CatalogAlbum>> deezer,
    List<LibraryItem> albums, {
    required bool albumsLoading,
    required List<LibraryItem>? songs,
  }) {
    if (albumsLoading && !deezer.hasValue) {
      return const LatestReleaseFrame(child: SizedBox(height: 88));
    }
    final newest = deezer.valueOrNull?.firstOrNull;
    final album = mergedReleases(albums, const []).firstOrNull?.owned;
    if (album == null && deezer.isLoading) {
      return const LatestReleaseFrame(child: SizedBox(height: 88));
    }
    // Deezer may not know the library's newest.
    final later =
        album != null &&
        (releaseYear(album) ?? 0) > (newest?.releaseDate?.year ?? 0);
    if (newest != null && !later) {
      final owned = libraryCopyOf(newest, albums);
      return owned == null
          ? CatalogLatestReleaseCard(album: newest, showSource: false)
          : _ownedLatestCard(owned, songs, newest: newest);
    }
    return album == null ? null : _ownedLatestCard(album, songs);
  }

  /// The latest release card of a library release; [newest] is Deezer's
  /// record of it, which knows the day it came out.
  Widget _ownedLatestCard(
    LibraryItem album,
    List<LibraryItem>? songs, {
    CatalogAlbum? newest,
  }) {
    final s = S.of(context);
    final date = newest?.releaseDate ?? album.originalReleaseDate;
    final year = releaseYear(album);
    final tracks = [
      for (final song in songs ?? const <LibraryItem>[])
        if (song.albumId == album.id) song,
    ];
    return LatestReleaseFrame(
      onTap: () => openArtistAlbum(context, album, artist: widget.artist),
      child: LatestReleaseRow(
        cover: CoverArt(
          size: 88,
          image: releaseImage(
            ref,
            album,
            ref.watch(artistReleaseCoversProvider(_key))[album.id],
          ),
        ),
        label: date != null
            ? '${releaseNewness(date)} · ${releaseDay(date)}'
            : ['Latest', ?year?.toString()].join(' · '),
        title: newest?.title ?? album.name,
        meta: [
          if (newest != null)
            catalogReleaseKind(newest)
          else if (album.releaseTypes.any((t) => t.toLowerCase() == 'ep'))
            'EP'
          else if (ReleaseGroup.of(album) == ReleaseGroup.singles)
            'Single'
          else
            'Album',
          if (tracks.isNotEmpty) ...[
            s.songCount(tracks.length),
            totalTime(
              tracks.fold(Duration.zero, (sum, song) => sum + song.duration),
            ),
          ],
        ].join(' · '),
        play: ref.watch(setPlaybackProvider) == album.id
            ? const SizedBox.square(
                dimension: 48,
                child: Center(child: WaitingRing(size: 22)),
              )
            : RondoIconButton(
                icon: RondoIcons.play,
                label: s.playNamed(album.name),
                color: AppPalette.from(context).text,
                onPressed: () => unawaited(
                  _playSet(
                    () =>
                        ref.read(setPlaybackProvider.notifier).playAlbum(album),
                  ),
                ),
              ),
      ),
    );
  }

  List<Widget> _mostPlayed(List<LibraryItem> songs) {
    final played = [
      for (final song in songs)
        if (song.userData.playCount > 0) song,
    ]..sort((a, b) => b.userData.playCount.compareTo(a.userData.playCount));
    if (played.isEmpty) return const [];
    return [
      SliverToBoxAdapter(
        child: SectionHeader(
          S.of(context).youPlayTheseMost,
          topMargin: 14,
          minHeight: 44,
        ),
      ),
      SongListSliver(
        songs: played,
        limit: _songsShown,
        queue: played,
        showPosition: true,
        showCover: false,
        compact: true,
        edgePadding: 20,
        onItemUpdated: (_) =>
            ref.invalidate(artistSongsProvider(widget.artist.id)),
      ),
    ];
  }
}
