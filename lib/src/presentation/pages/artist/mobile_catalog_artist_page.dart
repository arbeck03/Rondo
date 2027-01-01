import 'dart:async';
import 'dart:math';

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
import 'package:jplayer/src/presentation/widgets/strong_pull_to_refresh.dart';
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

  Future<void> _fullRefresh() async {
    if (_key.source == MusicBrainzCatalogSource.sourceId) {
      ref.invalidate(fanartArtistImagesProvider(_key.id));
    }
    await refreshCatalogArtist(ref, _key);
  }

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
          StrongPullToRefresh(
            onRefresh: _fullRefresh,
            child: CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _hero(grouped[ReleaseGroup.albums]!.length),
                ),
                if (latest != null) SliverToBoxAdapter(child: latest),
                ...popularTrackSlivers(
                  context,
                  popular: ref.watch(catalogPopularProvider(_key)),
                  artist: _item,
                  onOpen: _openPopular,
                  actions: _popularActions(),
                ),
                ..._releaseStatus(releases, list),
                for (final group in [
                  ReleaseGroup.albums,
                  ReleaseGroup.singles,
                  ReleaseGroup.other,
                ])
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
                    device: DeviceType.fromScreenSize(
                      MediaQuery.sizeOf(context),
                    ),
                    horizontalPadding: 20,
                    showPlaceholder: true,
                    header: const ArtistSectionTitle('Fans also like'),
                  ),
                ),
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

  // ---- release status ------------------------------------------------------

  List<Widget> _releaseStatus(
    AsyncValue<List<CatalogAlbum>> releases,
    List<CatalogAlbum> list,
  ) {
    final s = S.of(context);
    if (releases.hasError && list.isEmpty) {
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
    if (releases.isLoading && list.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: SectionsShimmer(
              device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
              cardRows: 1,
            ),
          ),
        ),
      ];
    }
    return const [];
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
  /// when Deezer doesn't know the artist.
  Widget? _latest(AsyncValue<List<CatalogAlbum>> releases) {
    final deezer = ref.watch(catalogDeezerReleasesProvider(_key));
    final newest =
        deezer.valueOrNull?.firstOrNull ??
        ([...?releases.valueOrNull]..sort(newestCatalogAlbumFirst)).firstOrNull;
    if (newest != null) {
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
