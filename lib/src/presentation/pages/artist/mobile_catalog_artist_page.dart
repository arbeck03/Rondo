import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/fanart_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_header.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_parts.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The phone page of an artist the library lacks, laid out like a library
/// artist's (`Artist · info and albums`): the photo, Add to Lidarr with play
/// and shuffle of the popular tracks, the latest release, popular tracks from
/// Deezer, the catalogue's releases by kind, and artists their fans like.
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
              SliverToBoxAdapter(child: _hero(list)),
              SliverToBoxAdapter(child: _actions()),
              SliverToBoxAdapter(child: _about(p, list)),
              if (latest != null) SliverToBoxAdapter(child: latest),
              ...popularTrackSlivers(
                context,
                popular: ref.watch(catalogPopularProvider(_key)),
                artist: _item,
                onOpen: _openPopular,
              ),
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
              if (releases.hasError && list.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    child: Text(
                      'Could not load albums.',
                      style: RondoText.body.copyWith(color: p.muted),
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: SimilarArtistsRow(
                  artists: ref.watch(catalogRelatedArtistsProvider(_key)),
                  device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
                  horizontalPadding: 20,
                  showPlaceholder: true,
                  header: const ArtistSectionTitle('Fans also like'),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ArtistTopBar(scroll: _scroll, name: _artist.name),
          ),
        ],
      ),
    );
  }

  // ---- hero ----------------------------------------------------------------

  bool get _streamable => ref.watch(octoProvider).isReady;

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

  Widget _hero(List<CatalogAlbum> releases) {
    final fans = _artist.fans;
    final stats = [
      if (releases.isNotEmpty)
        '${releases.length} ${releases.length == 1 ? 'release' : 'releases'}',
      if (fans > 0) '${_formatFans(fans)} fans',
      // With Octo the badge says it instead.
      if (!_streamable) 'Not in your library',
    ].join(' · ');
    return ArtistHero(
      name: _artist.name,
      image: _heroImage,
      stats: stats,
      badge: _streamable ? const NotInLibraryBadge(fontSize: 11) : null,
    );
  }

  // ---- actions -------------------------------------------------------------

  /// Add to Lidarr across the row; shuffle and play of the popular tracks
  /// beside it when Octo can stream them.
  Widget _actions() {
    final popular = ref.watch(catalogPopularProvider(_key)).valueOrNull;
    final notifier = ref.read(popularPlaybackProvider.notifier);
    final playable = [
      for (final track in popular?.tracks ?? const <PopularTrack>[])
        if (notifier.canPlay(track)) track,
    ];
    final busy = ref.watch(popularPlaybackProvider) != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Row(
        children: [
          Expanded(
            child: AddToLidarrButton(
              target: LidarrArtistTarget(_artist),
              fullWidth: true,
            ),
          ),
          if (playable.isNotEmpty) ...[
            const SizedBox(width: 12),
            RoundIconButton(
              icon: RondoIcons.shuffle,
              tooltip: 'Shuffle popular tracks',
              onPressed: () => unawaited(
                notifier.play(_item, [...playable]..shuffle(), 0),
              ),
            ),
            const SizedBox(width: 8),
            AccentPlayButton(
              tooltip: 'Play popular tracks',
              busy: busy,
              onPressed: () => unawaited(notifier.play(_item, playable, 0)),
            ),
          ],
        ],
      ),
    );
  }

  // ---- about ---------------------------------------------------------------

  /// What the catalogue says about the artist, when they began, and where
  /// it comes from.
  Widget _about(AppPalette p, List<CatalogAlbum> releases) {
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (about.isNotEmpty || since != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final text in about) _chip(p, text),
                  if (since != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Active since $since',
                        style: RondoText.label.copyWith(color: p.muted),
                      ),
                    ),
                ],
              ),
            ),
          CatalogAttribution(source: _artist.source, url: _artist.url),
        ],
      ),
    );
  }

  /// As wide as its text, like the genre chips of a library artist.
  Widget _chip(AppPalette p, String text) => IntrinsicWidth(
    child: Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      constraints: const BoxConstraints(maxWidth: 260),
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
