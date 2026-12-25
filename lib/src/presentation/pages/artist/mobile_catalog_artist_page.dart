import 'dart:async';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/fanart_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_header.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_parts.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// The phone page of an artist the library lacks (board `CatArtist`): the
/// photo, getting everything or watching for new albums, the albums, then the
/// newest release, popular tracks, the other releases and similar artists.
class MobileCatalogArtistPage extends ConsumerStatefulWidget {
  const MobileCatalogArtistPage({required this.artist, super.key});

  final CatalogArtist artist;

  @override
  ConsumerState<MobileCatalogArtistPage> createState() =>
      _MobileCatalogArtistPageState();
}

class _MobileCatalogArtistPageState
    extends ConsumerState<MobileCatalogArtistPage> {
  final _scroll = ScrollController();

  CatalogKey get _key => widget.artist.key;

  /// The artist as opened, refreshed with the catalogue's full record once
  /// it loads: search results may lack the photo and fan count.
  CatalogArtist get _artist =>
      ref.watch(catalogArtistProvider(_key)).valueOrNull ?? widget.artist;

  /// What the popular tracks play as, and the list pages are opened with.
  LibraryItem get _item => catalogArtistItem(widget.artist);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  CatalogArtist get _loaded =>
      ref.read(catalogArtistProvider(_key)).valueOrNull ?? widget.artist;

  void _openPopular() => unawaited(
    context.pushNamed(
      branchAwareName(context, Routes.artistPopular),
      extra: {'artist': _item, 'catalogArtist': _loaded},
    ),
  );

  void _openDiscography(ReleaseGroup group) => unawaited(
    context.pushNamed(
      branchAwareName(context, Routes.artistDiscography),
      extra: {
        'artist': _item,
        'catalogArtist': _loaded,
        'filter': group.name,
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final releases = ref.watch(catalogArtistReleasesProvider(_key));
    final list = [...?releases.valueOrNull]..sort(newestCatalogAlbumFirst);
    final grouped = <ReleaseGroup, List<ArtistRelease>>{
      for (final group in [
        ReleaseGroup.albums,
        ReleaseGroup.singles,
        ReleaseGroup.other,
      ])
        group: [
          for (final album in list)
            if (ReleaseGroup.ofCatalog(album) == group)
              (owned: null, missing: album),
        ],
    };
    final latest = _latest(releases);
    ref.watch(preparedCatalogPopularProvider(_key));

    return Scaffold(
      backgroundColor: p.background,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scroll,
            slivers: [
              SliverToBoxAdapter(
                child: _hero(grouped[ReleaseGroup.albums]!.length),
              ),
              ..._albums(releases, grouped[ReleaseGroup.albums]!),
              if (latest != null) SliverToBoxAdapter(child: latest),
              ...popularTrackSlivers(
                context,
                popular: ref.watch(catalogPopularProvider(_key)),
                artist: _item,
                onOpen: _openPopular,
                actions: _popularActions(),
              ),
              for (final group in [ReleaseGroup.singles, ReleaseGroup.other])
                if (grouped[group] case final row? when row.isNotEmpty)
                  ...releaseRowSlivers(
                    title: group.label,
                    onOpen: () => _openDiscography(group),
                    releases: row,
                    size: 150,
                    showSource: false,
                    catalogMenu: true,
                  ),
              SliverToBoxAdapter(child: _about(p, list)),
              SliverToBoxAdapter(
                child: SimilarArtistsRow(
                  artists: ref.watch(catalogRelatedArtistsProvider(_key)),
                  device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
                  horizontalPadding: 20,
                  showPlaceholder: true,
                  header: const ArtistSectionTitle('Fans also like'),
                ),
              ),
              const SliverBarInset(),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ArtistTopBar(
              scroll: _scroll,
              name: _artist.name,
              actions: [
                if (_artist.url case final url?)
                  RondoIconButton(
                    icon: RondoIcons.external,
                    label: S.of(context).openOnSource(_brand),
                    color: p.text,
                    onPressed: () => unawaited(
                      launchUrl(url, mode: LaunchMode.externalApplication),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---- hero ----------------------------------------------------------------

  String get _brand =>
      ref.watch(catalogBrandProvider(_key.source))?.name ?? _key.source;

  ImageProvider? get _heroImage {
    final images = ref.read(imageServiceProvider);
    if (ref.watch(fanartArtistBackgroundsProvider) &&
        _key.source == MusicBrainzCatalogSource.sourceId) {
      final fanart = ref
          .watch(fanartArtistImagesProvider(_key.id))
          .valueOrNull
          ?.backgrounds
          .firstOrNull
          ?.uri;
      if (fanart != null) return images.artworkImageOrNull(fanart);
    }
    final url = _artist.pictureUrl;
    return url == null ? null : images.artworkImageOrNull(Uri.tryParse(url));
  }

  Widget _hero(int albums) {
    final s = S.of(context);
    return ArtistHero(
      name: _artist.name,
      image: _heroImage,
      stats: [
        s.notInYourLibraryDot,
        if (albums > 0) s.albumsOnSource(albums, _brand),
      ].join(' '),
      buttons: ref.watch(lidarrAddVisibleProvider)
          ? GetArtistButtons(artist: _artist)
          : null,
    );
  }

  // ---- albums --------------------------------------------------------------

  static const _albumsShown = 6;

  List<Widget> _albums(
    AsyncValue<List<CatalogAlbum>> releases,
    List<ArtistRelease> albums,
  ) {
    final s = S.of(context);
    if (releases.hasError && albums.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: SizedBox(
            height: 260,
            child: StateMessage(
              horizontalPadding: 20,
              icon: RondoIcons.album,
              title: s.albumsDidntLoad,
              message: s.checkConnection,
              isError: true,
              actionLabel: s.tryAgain,
              onAction: () => ref.invalidate(catalogAlbumsProvider(_key)),
            ),
          ),
        ),
      ];
    }
    if (albums.isEmpty && !releases.isLoading) return const [];
    final get = ref.watch(lidarrAddVisibleProvider);
    final statuses = get
        ? ref
                  .watch(lidarrArtistAlbumsProvider(lidarrArtistKey(_artist)))
                  .valueOrNull ??
              const <String, LidarrEntityStatus>{}
        : const <String, LidarrEntityStatus>{};
    final more = albums.length - _albumsShown;
    return [
      SliverToBoxAdapter(child: ArtistSectionTitle(s.albums)),
      if (albums.isEmpty)
        SliverToBoxAdapter(
          child: SongRowsShimmer(
            device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
            count: 4,
            edgePadding: 20,
          ),
        ),
      SliverList.list(
        children: [
          for (final release in albums.take(_albumsShown))
            if (release.missing case final album?)
              _AlbumRow(
                album: album,
                trailing: get
                    ? GetAlbumTrailing(
                        album: album,
                        status: lidarrAlbumMatch(statuses, album),
                      )
                    : null,
              ),
          if (more > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextAction(
                  label: s.moreAlbums(more),
                  padding: 0,
                  onPressed: () => _openDiscography(ReleaseGroup.albums),
                ),
              ),
            ),
        ],
      ),
    ];
  }

  // ---- popular tracks ------------------------------------------------------

  /// Playing them, when Octo or the library can.
  List<Widget> _popularActions() {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final popular = ref.watch(catalogPopularProvider(_key)).valueOrNull;
    final notifier = ref.read(popularPlaybackProvider.notifier);
    final playable = [
      for (final track in popular?.tracks ?? const <PopularTrack>[])
        if (notifier.canPlay(track)) track,
    ];
    if (playable.isEmpty) return const [];
    return [
      RondoIconButton(
        icon: RondoIcons.shuffle,
        label: s.shufflePopular,
        color: p.text,
        onPressed: () => unawaited(
          notifier.play(_item, [...playable]..shuffle(), 0),
        ),
      ),
      if (ref.watch(popularPlaybackProvider) != null)
        const SizedBox.square(
          dimension: 48,
          child: Center(child: WaitingRing(size: 24)),
        )
      else
        RondoIconButton(
          icon: RondoIcons.play,
          label: s.playPopular,
          color: p.text,
          onPressed: () => unawaited(notifier.play(_item, playable, 0)),
        ),
    ];
  }

  // ---- about ---------------------------------------------------------------

  /// What the catalogue says about the artist, how many follow them there and
  /// when they began.
  Widget _about(AppPalette p, List<CatalogAlbum> releases) {
    final s = S.of(context);
    final data = _artist.additionalData;
    final about = [
      if (data['disambiguation'] case final String text when text.isNotEmpty)
        text,
      if (data['type'] case final String text when text.isNotEmpty) text,
      if (data['country'] case final String text when text.isNotEmpty) text,
    ];
    final years = [
      for (final album in releases) ?album.releaseDate?.year,
    ]..removeWhere((year) => year <= 0);
    final since = years.isEmpty ? null : years.reduce(min);
    final facts = [
      if (_artist.fans > 0) s.fansCount(_formatFans(_artist.fans)),
      if (since != null) s.activeSince('$since'),
    ];
    if (about.isEmpty && facts.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final text in about) _chip(p, text),
          if (facts.isNotEmpty)
            Text(
              facts.join(', '),
              style: RondoText.label.copyWith(
                fontWeight: FontWeight.w400,
                color: p.muted,
              ),
            ),
        ],
      ),
    );
  }

  /// As wide as its text, like the genre chips of a library artist.
  Widget _chip(AppPalette p, String text) => IntrinsicWidth(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      alignment: Alignment.center,
      constraints: const BoxConstraints(minHeight: 28, maxWidth: 260),
      decoration: ShapeDecoration(
        color: p.surface,
        shape: StadiumBorder(side: BorderSide(color: p.raised)),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: RondoText.label.copyWith(
          fontWeight: FontWeight.w600,
          color: p.text,
        ),
      ),
    ),
  );

  // ---- latest --------------------------------------------------------------

  /// The newest release Deezer lists, with its day; the catalogue's newest
  /// when Deezer doesn't know the artist. Only one that isn't an album.
  Widget? _latest(AsyncValue<List<CatalogAlbum>> releases) {
    final deezer = ref.watch(catalogDeezerReleasesProvider(_key));
    final newest =
        deezer.valueOrNull?.firstOrNull ??
        ([...?releases.valueOrNull]..sort(newestCatalogAlbumFirst)).firstOrNull;
    // Not a second time under the list that starts with it.
    final listed = (releases.valueOrNull ?? const <CatalogAlbum>[])
        .where((album) => ReleaseGroup.ofCatalog(album) == ReleaseGroup.albums)
        .any(
          (album) =>
              normalizeCatalogName(album.title) ==
              normalizeCatalogName(newest?.title ?? ''),
        );
    if (listed) return null;
    if (newest != null && !deezer.isLoading) {
      return CatalogLatestReleaseCard(album: newest, showSource: false);
    }
    if (deezer.isLoading) {
      return const LatestReleaseFrame(child: SizedBox(height: 88));
    }
    return null;
  }
}

String _formatFans(int value) {
  if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
  if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)}K';
  return '$value';
}

/// An album the library lacks, in a list.
class _AlbumRow extends StatelessWidget {
  const _AlbumRow({required this.album, this.trailing});

  final CatalogAlbum album;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final url = album.coverUrl;
    return CatalogContextMenuRegion(
      target: LidarrAlbumTarget(album),
      child: ListRow(
        title: album.title,
        subtitle: [
          if (album.releaseDate?.year case final year?) '$year',
          if (album.additionalData['tracks'] case final int songs
              when songs > 0)
            s.songCount(songs),
        ].join(', '),
        minHeight: 84,
        leading: CoverArt(
          size: 64,
          radius: 10,
          image: url == null ? null : CachedNetworkImageProvider(url),
        ),
        trailing: trailing,
        onTap: () => openCatalogAlbum(context, album),
      ),
    );
  }
}
