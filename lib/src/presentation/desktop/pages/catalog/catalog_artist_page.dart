import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/catalog_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/catalog_widgets.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
import 'package:url_launcher/url_launcher.dart';

/// `D-Catalogue`: an artist the library doesn't have, their releases and the
/// selected album with its previews.
class DeskCatalogueArtistPage extends ConsumerStatefulWidget {
  const DeskCatalogueArtistPage({
    required this.source,
    required this.id,
    this.initial,
    super.key,
  });

  final String source;
  final String id;
  final CatalogArtist? initial;

  @override
  ConsumerState<DeskCatalogueArtistPage> createState() =>
      _DeskCatalogueArtistPageState();
}

class _DeskCatalogueArtistPageState
    extends ConsumerState<DeskCatalogueArtistPage> {
  CatalogReleaseType? _type;
  CatalogKey? _albumKey;

  CatalogKey get _key => (source: widget.source, id: widget.id);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final full = ref.watch(catalogArtistProvider(_key));
    final artist = full.valueOrNull ?? widget.initial;
    if (artist == null) {
      if (full.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      return DeskEmptyState(
        icon: DeskIcons.warning,
        title: s.catalogueCouldNotLoad,
      );
    }
    final albums =
        ref.watch(catalogArtistReleasesProvider(_key)).valueOrNull ??
        const <CatalogAlbum>[];
    final grouped = {
      for (final type in CatalogReleaseType.values)
        type: [
          for (final album in albums)
            if (album.releaseType == type) album,
        ]..sort(newestCatalogAlbumFirst),
    };
    final types = [
      for (final type in CatalogReleaseType.values)
        if (grouped[type]!.isNotEmpty) type,
    ];
    final chosen = types.contains(_type) ? _type : types.firstOrNull;
    final releases = chosen == null ? const <CatalogAlbum>[] : grouped[chosen]!;
    final selected =
        releases.where((album) => album.key == _albumKey).firstOrNull ??
        releases.firstOrNull;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: DeskMetrics.contentBottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Hero(artist: artist),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DeskMetrics.contentSide,
              24,
              DeskMetrics.contentSide,
              0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (types.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final type in types)
                              _ReleaseTab(
                                label: _releaseLabel(s, type),
                                selected: type == chosen,
                                onPressed: () => setState(() {
                                  _type = type;
                                  _albumKey = null;
                                }),
                              ),
                          ],
                        ),
                      const SizedBox(height: 20),
                      if (selected == null && albums.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Text(
                            s.notInYourLibrary,
                            style: DeskText.menu.copyWith(color: palette.muted),
                          ),
                        ),
                      Wrap(
                        spacing: 24,
                        runSpacing: 24,
                        children: [
                          for (final album in releases)
                            _ReleaseCard(
                              album: album,
                              selected: album.key == selected?.key,
                              onPressed: () =>
                                  setState(() => _albumKey = album.key),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (selected != null) ...[
                  const SizedBox(width: 24),
                  SizedBox(
                    width: 424,
                    child: _AlbumPanel(
                      album: selected,
                      key: ValueKey(selected.key),
                    ),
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

String _releaseLabel(S s, CatalogReleaseType type) => switch (type) {
  CatalogReleaseType.album => s.albums,
  CatalogReleaseType.ep => s.eps,
  CatalogReleaseType.single => s.singles,
  CatalogReleaseType.compilation => s.compilations,
  CatalogReleaseType.live => s.liveReleases,
  CatalogReleaseType.other => s.otherReleases,
};

class _Hero extends ConsumerWidget {
  const _Hero({required this.artist});

  final CatalogArtist artist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final source = catalogueSourceName(ref, artist.source);
    final url = artist.url;
    final addVisible = ref.watch(lidarrAddVisibleProvider);
    return SizedBox(
      height: 276,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.alphaBlend(
                    palette.accent.withValues(alpha: 0.28),
                    palette.background,
                  ),
                  palette.background,
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _RingsPainter(palette.accent.withValues(alpha: 0.45)),
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                DeskMetrics.contentSide,
                34,
                DeskMetrics.contentSide,
                28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  DeskBadge(s.notInYourLibrary.toUpperCase(), onArt: true),
                  const SizedBox(height: 10),
                  Text(
                    artist.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.4,
                      height: 1.1,
                    ).copyWith(color: palette.text),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    artist.fans > 0
                        ? s.catalogueFans(formatFans(artist.fans), source)
                        : source,
                    style: DeskText.menu.copyWith(
                      color: palette.text.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    spacing: 10,
                    children: [
                      if (addVisible)
                        PillButton(
                          label: s.addToLidarr,
                          icon: DeskIcons.plus,
                          height: 40,
                          style: PillStyle.primary,
                          onPressed: () => showCatalogueLidarr(
                            context,
                            LidarrArtistTarget(artist),
                          ),
                        ),
                      if (url != null)
                        PillButton(
                          label: s.openOn(source),
                          icon: DeskIcons.external,
                          height: 40,
                          onPressed: () => launchUrl(
                            url,
                            mode: LaunchMode.externalApplication,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  const _RingsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.84, size.height * 0.5);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(center, i * size.height / 7, paint);
    }
  }

  @override
  bool shouldRepaint(_RingsPainter oldDelegate) => oldDelegate.color != color;
}

class _ReleaseTab extends StatelessWidget {
  const _ReleaseTab({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      onPressed: onPressed,
      selected: selected,
      radius: 18,
      builder: (context, hovered) => Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected
              ? palette.accent
              : hovered
              ? hoverFill(palette)
              : palette.raised,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: DeskText.chip.copyWith(
              color: selected ? palette.onAccent : palette.text,
            ),
          ),
        ),
      ),
    );
  }
}

class _ReleaseCard extends StatelessWidget {
  const _ReleaseCard({
    required this.album,
    required this.selected,
    required this.onPressed,
  });

  final CatalogAlbum album;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final cover = album.coverUrl;
    final year = album.releaseDate?.year;
    return SizedBox(
      width: 168,
      child: DeskPressable(
        onPressed: onPressed,
        selected: selected,
        radius: DeskRadius.cover,
        label: album.title,
        builder: (context, hovered) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(DeskRadius.cover + 2),
                border: Border.all(
                  color: selected ? palette.accent : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Opacity(
                opacity: hovered ? 0.85 : 1,
                child: Stack(
                  children: [
                    DeskCover(
                      size: 168,
                      image: cover == null
                          ? null
                          : CachedNetworkImageProvider(cover),
                    ),
                    const Positioned(
                      left: 8,
                      bottom: 8,
                      child: CatalogNotInLibraryBadge(onCover: true),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              album.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DeskText.bodyStrong.copyWith(color: palette.text),
            ),
            if (year != null)
              Text(
                '$year',
                style: DeskText.caption.copyWith(color: palette.muted),
              ),
          ],
        ),
      ),
    );
  }
}

/// The right panel of `D-Catalogue`: the chosen release and its previews.
class _AlbumPanel extends ConsumerWidget {
  const _AlbumPanel({required this.album, super.key});

  final CatalogAlbum album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final cover = album.coverUrl;
    final detail = ref.watch(catalogAlbumProvider(album.key));
    final tracks = detail.valueOrNull?.tracks ?? const <CatalogTrack>[];
    final addVisible = ref.watch(lidarrAddVisibleProvider);
    final octo = ref.watch(octoProvider.select((octo) => octo.isReady));
    final year = album.releaseDate?.year;
    final subtitle = [
      ?album.artistName,
      if (year != null) '$year',
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.raised),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              DeskCover(
                size: 104,
                image: cover == null ? null : CachedNetworkImageProvider(cover),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      album.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.sectionTitle.copyWith(
                        color: palette.text,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DeskText.caption.copyWith(color: palette.muted),
                      ),
                    ],
                    if (octo) ...[
                      const SizedBox(height: 6),
                      const NotInLibraryBadge(),
                    ],
                    if (addVisible || octo) ...[
                      const SizedBox(height: 12),
                      Row(
                        spacing: 8,
                        children: [
                          if (addVisible)
                            PillButton(
                              label: s.addToLidarr,
                              icon: DeskIcons.plus,
                              height: 32,
                              onPressed: () => showCatalogueLidarr(
                                context,
                                LidarrAlbumTarget(album),
                              ),
                            ),
                          if (octo)
                            ExternalAlbumMenuButton(album: album, size: 32),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (detail.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (detail.hasError)
            Text(
              s.catalogueCouldNotLoadAlbum,
              style: DeskText.menu.copyWith(color: palette.muted),
            )
          else
            CatalogueTrackList(tracks: tracks, detail: detail.valueOrNull),
        ],
      ),
    );
  }
}
