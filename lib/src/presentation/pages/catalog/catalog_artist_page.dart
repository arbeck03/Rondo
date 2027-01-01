import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/presentation/pages/artist/mobile_catalog_artist_page.dart';
import 'package:jplayer/src/presentation/pages/artist_page.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

/// An artist the library lacks: on phones laid out like a library artist's
/// page, the wide layout elsewhere.
class CatalogArtistPage extends StatelessWidget {
  const CatalogArtistPage({required this.artist, super.key});

  final CatalogArtist artist;

  @override
  Widget build(BuildContext context) =>
      DeviceType.fromScreenSize(MediaQuery.sizeOf(context)).isMobile
      ? MobileCatalogArtistPage(artist: artist)
      : WideCatalogArtistPage(artist: artist);
}

class WideCatalogArtistPage extends ConsumerStatefulWidget {
  const WideCatalogArtistPage({required this.artist, super.key});

  final CatalogArtist artist;

  @override
  ConsumerState<WideCatalogArtistPage> createState() =>
      _WideCatalogArtistPageState();
}

class _WideCatalogArtistPageState extends ConsumerState<WideCatalogArtistPage> {
  static const Map<CatalogReleaseType, String> _sectionLabels = {
    CatalogReleaseType.album: 'Albums',
    CatalogReleaseType.ep: 'EPs',
    CatalogReleaseType.single: 'Singles',
    CatalogReleaseType.compilation: 'Compilations',
    CatalogReleaseType.live: 'Live',
    CatalogReleaseType.other: 'Other releases',
  };

  final _scrollController = ScrollController();
  final GlobalKey _titleKey = GlobalKey(debugLabel: 'catalog-artist-title');
  late final _titleFade = ScrollTitleFade(
    controller: _scrollController,
    titleKey: _titleKey,
  );

  late Size _screenSize;
  late ThemeData _theme;
  late DeviceType _device;

  /// The artist as opened, refreshed with the catalogue's full record once
  /// it loads: search results may lack the photo and fan count.
  CatalogArtist get _artist =>
      ref.watch(catalogArtistProvider(widget.artist.key)).valueOrNull ??
      widget.artist;

  ImageProvider get _picture => switch (_artist.pictureUrl) {
    final url? => ArtworkCache.imageProvider(url, maxPixels: 500),
    null => const AssetImage(Images.artist),
  };

  double get _horizontalPadding => 16;

  double get _headerHeight =>
      _device.isMobile ? 250 : (_device.isTablet ? 340 : 360);

  double get _backdropHeight => _screenSize.width / heroAspectRatio;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _screenSize = MediaQuery.sizeOf(context);
    _theme = Theme.of(context);
    _device = DeviceType.fromScreenSize(_screenSize);
  }

  @override
  void dispose() {
    _titleFade.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final albums = ref.watch(catalogArtistReleasesProvider(widget.artist.key));
    final header = artistHeaderBars(
      context,
      controller: _scrollController,
      fade: _titleFade,
      name: _artist.name,
      image: _picture,
    );
    return ScrollablePageScaffold(
      controller: _scrollController,
      barOpacity: _titleFade,
      navigationBar: header.navigationBar,
      background: _artist.pictureUrl == null
          ? null
          : Opacity(
              opacity: 0.35,
              child: BlurredCoverArt(
                image: _picture,
                width: _screenSize.width,
                height: _backdropHeight,
                blurStart: 0,
              ),
            ),
      slivers: [
        ?header.sliver,
        ArtistHeaderBody(
          image: ClipOval(
            child: Image(image: _picture, fit: BoxFit.cover),
          ),
          headerHeight: _headerHeight,
          horizontalPadding: _horizontalPadding,
          isMobile: _device.isMobile,
          panel: _headerPanel(),
        ),
        ...albums.when(
          data: (list) => [
            for (final type in CatalogReleaseType.values)
              ..._section(
                type,
                [
                  for (final album in list)
                    if (album.releaseType == type) album,
                ]..sort(newestCatalogAlbumFirst),
              ),
          ],
          error: (error, stackTrace) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  _horizontalPadding,
                  24,
                  _horizontalPadding,
                  0,
                ),
                child: Text(
                  'Could not load albums.',
                  style: TextStyle(
                    color: _theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
          ],
          loading: () => [
            SliverToBoxAdapter(
              child: Padding(
                padding: _headingPadding,
                child: SectionHeaderShimmer(
                  height: _device.isMobile ? 20 : 24,
                ),
              ),
            ),
            SliverPadding(
              padding: _gridPadding,
              sliver: AlbumCardsGridShimmer(
                device: _device,
                gridDelegate: _gridDelegate,
              ),
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: SimilarArtistsRow(
            artists: ref.watch(
              catalogRelatedArtistsProvider(widget.artist.key),
            ),
            device: _device,
            horizontalPadding: _horizontalPadding,
            showPlaceholder: true,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 30)),
      ],
    );
  }

  String get _subtitle => [
    if (_artist.additionalData['disambiguation'] case final String about) about,
    if (_artist.fans > 0) '${_formatFans(_artist.fans)} fans',
    // With Octo the badge says it instead.
    if (!_streamable) 'Not in your library',
  ].join(' · ');

  bool get _streamable => ref.watch(octoProvider).isReady;

  Widget _headerPanel() {
    final faded = _theme.colorScheme.onSurface.withValues(alpha: 0.7);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                _artist.name,
                key: _titleKey,
                style: TextStyle(
                  fontSize: _device.isMobile ? 18 : 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: GetArtistButtons(artist: _artist),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_subtitle.isNotEmpty) ...[
          Text(
            _subtitle,
            style: TextStyle(
              fontSize: _device.isMobile ? 14 : 16,
              color: faded,
            ),
          ),
          if (_streamable) const SizedBox(height: 6),
        ],
        if (_streamable) const NotInLibraryBadge(fontSize: 12),
        const SizedBox(height: 10),
        CatalogAttribution(source: _artist.source, url: _artist.url),
      ],
    );
  }

  EdgeInsets get _headingPadding => EdgeInsets.only(
    left: _device.isMobile ? 8 : _horizontalPadding,
    top: 8,
  );

  EdgeInsets get _gridPadding => EdgeInsets.only(
    top: 16,
    right: _device.isMobile ? 16 : _horizontalPadding,
    left: _device.isMobile ? 16 : _horizontalPadding,
    bottom: 16,
  );

  SliverGridDelegate get _gridDelegate =>
      SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: _device.isMobile ? 200 : 160,
        mainAxisSpacing: 12,
        crossAxisSpacing: _device.isMobile ? 8 : 16,
        childAspectRatio: _device.isMobile ? 175 / 225 : 120 / 163,
      );

  List<Widget> _section(CatalogReleaseType type, List<CatalogAlbum> albums) {
    if (albums.isEmpty) return const [];
    return [
      SliverToBoxAdapter(
        child: SectionHeading(
          label: _sectionLabels[type]!,
          fontSize: _device.isMobile ? 20 : 24,
          padding: _headingPadding,
        ),
      ),
      SliverPadding(
        padding: _gridPadding,
        sliver: SliverGrid.builder(
          gridDelegate: _gridDelegate,
          itemCount: albums.length,
          itemBuilder: (context, index) => CatalogAlbumCard(
            album: albums[index],
            onTap: () => context.pushNamed(
              branchAwareName(context, Routes.catalogAlbum),
              extra: {'album': albums[index]},
            ),
          ),
        ),
      ),
    ];
  }
}

String _formatFans(int value) {
  if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
  if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)}K';
  return '$value';
}
