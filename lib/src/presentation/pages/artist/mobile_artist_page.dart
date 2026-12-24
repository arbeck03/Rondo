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
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_discography_page.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_header.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_parts.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/utils/when_label.dart';
import 'package:jplayer/src/presentation/widgets/cover_row.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// An artist of the library (board `Artist`): a photo with the name over it,
/// Play the lot and Mix, the albums you own, the songs you play most, then
/// what is new, popular tracks, about, and similar artists.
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

  /// [filter] is a [ReleaseGroup] name or [missingFilter]; everything when
  /// null.
  void _openDiscography([String? filter]) => unawaited(
    context.pushNamed(
      branchAwareName(context, Routes.artistDiscography),
      extra: {'artist': widget.artist, 'filter': ?filter},
    ),
  );

  static const _albumsShown = 12;
  static const _singlesShown = 4;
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

    final content = <Widget>[
      if (loaded.isLoading && albums.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 18),
            child: SongRowsShimmer(
              device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
              count: 4,
              edgePadding: 20,
            ),
          ),
        ),
      if (albums.isNotEmpty || missing.isNotEmpty)
        ..._releaseRows(albums, missing),
      ..._mostPlayed(songs ?? const []),
      ...popularTrackSlivers(
        context,
        popular: ref.watch(artistPopularProvider(_key)),
        artist: widget.artist,
        onOpen: _openPopular,
      ),
      if (!TabletLayout.of(context))
        SliverToBoxAdapter(child: _about(p, albums)),
      if (appearsOn.isNotEmpty)
        SliverToBoxAdapter(
          child: CoverRow(
            title: s.appearsOn,
            items: appearsOn,
            size: 140,
            onLike: _onAlbumLike,
          ),
        ),
      SliverToBoxAdapter(
        child: ArtistRow(
          title: s.similarInLibrary,
          artists: known,
          size: 104,
        ),
      ),
      if (unknown.isNotEmpty)
        SliverToBoxAdapter(
          child: SimilarArtistsRow(
            artists: AsyncData(unknown),
            device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
            avatarSize: 104,
            horizontalPadding: 20,
            header: SectionHeader(s.similarElsewhere),
          ),
        ),
    ];

    if (TabletLayout.of(context)) return _tabletLayout(p, albums, content);

    return Scaffold(
      backgroundColor: p.background,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scroll,
            slivers: [
              SliverToBoxAdapter(child: _hero(albums)),
              ...content,
              const SliverBarInset(),
            ],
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

  /// The library's releases and the ones it lacks, together.
  List<Widget> _releaseRows(
    List<LibraryItem> albums,
    List<CatalogAlbum> missing,
  ) {
    final s = S.of(context);
    final all = mergedReleases(albums, missing);
    bool short(ArtistRelease release) =>
        ReleaseGroup.singles ==
        switch (release.missing) {
          final album? => ReleaseGroup.ofCatalog(album),
          null => ReleaseGroup.of(release.owned!),
        };
    final long = [
      for (final release in all)
        if (!short(release)) release,
    ];
    final singles = [
      for (final release in all)
        if (short(release)) release,
    ];
    final cut = long.length > _albumsShown || singles.length > _singlesShown;
    return [
      if (long.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: SectionHeader(
            s.albums,
            actionLabel: s.seeAll,
            onAction: _openDiscography,
          ),
        ),
        _releaseList(long.take(_albumsShown).toList()),
      ],
      if (singles.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: SectionHeader(
            ReleaseGroup.singles.label,
            actionLabel: s.seeAll,
            onAction: () => _openDiscography(ReleaseGroup.singles.name),
          ),
        ),
        _releaseList(singles.take(_singlesShown).toList()),
      ],
      if (cut)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextAction(
                label: s.allReleases(all.length),
                onPressed: _openDiscography,
              ),
            ),
          ),
        ),
    ];
  }

  Widget _releaseList(List<ArtistRelease> releases) => SliverList.builder(
    itemCount: releases.length,
    itemBuilder: (context, index) {
      final release = releases[index];
      return switch (release.missing) {
        final album? => _missingRow(album),
        null => _ownedRow(release.owned!),
      };
    },
  );

  Widget _missingRow(CatalogAlbum album) => ListRow(
    title: album.title,
    subtitle: catalogReleaseMeta(album).replaceAll(' · ', ', '),
    leading: CoverArt(
      size: 64,
      radius: 10,
      image: catalogReleaseImage(ref, album),
    ),
    minHeight: 84,
    onTap: () => openCatalogAlbum(context, album),
    onLongPress: () => showCatalogReleaseMenu(context, ref, album),
  );

  Widget _ownedRow(LibraryItem album) {
    final covers = ref.watch(artistReleaseCoversProvider(_key));
    final playing = ref.watch(barSongProvider.select((song) => song?.albumId));
    final image = releaseImage(ref, album, covers[album.id]);
    return ListRow(
      title: album.name,
      subtitle: _albumLine(S.of(context), album, playing: playing == album.id),
      leading: CoverArt(size: 64, radius: 10, image: image),
      minHeight: 84,
      onTap: () => openArtistAlbum(context, album, artist: widget.artist),
      onLongPress: () => unawaited(
        showLongPressContextMenuSheet(
          context,
          actions: contextMenuActions(
            context,
            ref,
            album,
            scope: ContextMenuScope.browse,
            onLike: _onAlbumLike,
          ),
          header: ContextMenuHeader(
            title: album.name,
            subtitle: releaseMeta(album),
            image: image,
          ),
        ),
      ),
    );
  }

  /// "2019, last played in May", "2025, EP, never played".
  String _albumLine(S s, LibraryItem album, {required bool playing}) {
    final data = album.userData;
    return [
      releaseMeta(album).replaceAll(' · ', ', '),
      if (playing)
        s.playingNowRow
      else if (data.lastPlayed case final date?)
        s.lastPlayedWhen(whenLabel(s, date))
      else if (data.playCount == 0)
        s.neverPlayedRow,
    ].where((part) => part.isNotEmpty).join(', ');
  }

  List<Widget> _mostPlayed(List<LibraryItem> songs) {
    final played = [
      for (final song in songs)
        if (song.userData.playCount > 0) song,
    ]..sort((a, b) => b.userData.playCount.compareTo(a.userData.playCount));
    if (played.isEmpty) return const [];
    return [
      SliverToBoxAdapter(child: SectionHeader(S.of(context).youPlayTheseMost)),
      SongListSliver(
        songs: played,
        limit: _songsShown,
        queue: played,
        showPosition: true,
        showCover: false,
        subtitleOf: (_) => '',
        edgePadding: 20,
        onItemUpdated: (_) =>
            ref.invalidate(artistSongsProvider(widget.artist.id)),
      ),
    ];
  }
}
