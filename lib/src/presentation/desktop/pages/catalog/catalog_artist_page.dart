import 'package:jplayer/src/presentation/desktop/pages/detail/detail_hero.dart';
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
      padding: const EdgeInsets.fromLTRB(
        DeskMetrics.contentSide,
        DeskMetrics.contentTop,
        DeskMetrics.contentSide + DeskMetrics.contentEndExtra,
        DeskMetrics.contentBottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Hero(artist: artist),
          Padding(
            padding: const EdgeInsets.only(top: 26),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (chosen != null)
                        DeskChips<CatalogReleaseType>(
                          value: chosen,
                          onChanged: (type) => setState(() {
                            _type = type;
                            _albumKey = null;
                          }),
                          options: {
                            for (final type in types)
                              type: _releaseLabel(s, type),
                          },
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
                        spacing: 20,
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
                    width: 380,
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
    final source = catalogueSourceName(ref, artist.source);
    final url = artist.url;
    final picture = artist.pictureUrl;
    return DetailHero(
      title: artist.name,
      cover: DeskCover(
        size: 208,
        circle: true,
        image: picture == null ? null : CachedNetworkImageProvider(picture),
      ),
      above: Text(
        artist.fans > 0
            ? s.catalogueFans(formatFans(artist.fans), source)
            : source,
        style: DeskText.body.copyWith(
          fontWeight: FontWeight.w400,
          color: AppPalette.from(context).muted,
        ),
      ),
      meta: '${s.notInYourLibrary}.',
      actions: [
        if (ref.watch(lidarrAddVisibleProvider))
          PillButton(
            label: s.addToLidarr,
            icon: DeskIcons.plus,
            height: 44,
            style: PillStyle.primary,
            onPressed: () =>
                showCatalogueLidarr(context, LidarrArtistTarget(artist)),
          ),
        if (url != null)
          DeskIconButton(
            icon: DeskIcons.external,
            label: s.openOn(source),
            size: 44,
            iconSize: 20,
            background: AppPalette.from(context).raised,
            onPressed: () =>
                launchUrl(url, mode: LaunchMode.externalApplication),
          ),
      ],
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
                  color: selected ? palette.text : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Opacity(
                opacity: hovered ? 0.85 : 1,
                child: DeskCover(
                  size: 168,
                  image: cover == null
                      ? null
                      : CachedNetworkImageProvider(cover),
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
    ].join(', ');
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(DeskRadius.card),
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
                    if (addVisible || octo) ...[
                      const SizedBox(height: 12),
                      Row(
                        spacing: 8,
                        children: [
                          if (addVisible)
                            PillButton(
                              label: s.getThisAlbum,
                              icon: DeskIcons.plus,
                              height: 36,
                              onPressed: () => showCatalogueLidarr(
                                context,
                                LidarrAlbumTarget(album),
                              ),
                            ),
                          if (octo)
                            ExternalAlbumMenuButton(album: album, size: 36),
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
