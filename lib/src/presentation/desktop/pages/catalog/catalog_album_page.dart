import 'dart:async';

import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/album_artist.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/on_the_way.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_parts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/external_playback_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/catalog_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/catalog_widgets.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_hero.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:url_launcher/url_launcher.dart';

/// A catalogue album the library doesn't have, with its previews.
class DeskCatalogueAlbumPage extends ConsumerWidget {
  const DeskCatalogueAlbumPage({
    required this.source,
    required this.id,
    this.initial,
    super.key,
  });

  final String source;
  final String id;
  final CatalogAlbum? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final key = (source: source, id: id);
    final async = ref.watch(catalogAlbumProvider(key));
    final detail = async.valueOrNull;
    final album = detail?.album ?? initial;
    if (album == null) {
      if (async.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      return DeskEmptyState(
        icon: DeskIcons.warning,
        title: s.catalogueCouldNotLoadAlbum,
      );
    }
    final tracks = detail?.tracks ?? const <CatalogTrack>[];
    final length = tracks.fold(
      Duration.zero,
      (sum, track) => sum + track.duration,
    );
    final year = album.releaseDate?.year;
    final brand = catalogueSourceName(ref, album.source);
    final addVisible = ref.watch(lidarrAddVisibleProvider);
    final octo = ref.watch(octoProvider.select((octo) => octo.isReady));
    final url = album.url;
    final cover = album.coverUrl;
    final owned = ref.watch(ownedTracksProvider(album.key)).valueOrNull?.owned;
    final complete =
        octo &&
        owned != null &&
        tracks.isNotEmpty &&
        tracks.every((track) => owned.containsKey(track.key));
    final meta = [
      if (year != null) '$year',
      if (tracks.isNotEmpty) s.songCount(tracks.length),
      if (length > Duration.zero) lengthLabel(s, length),
    ].join(', ');

    final list = async.isLoading && detail == null
        ? const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        : async.hasError
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(
              s.catalogueCouldNotLoadAlbum,
              style: DeskText.menu.copyWith(color: palette.muted),
            ),
          )
        : CatalogueTrackList(tracks: tracks, detail: detail);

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
          DetailHero(
            title: album.title,
            cover: DeskCover(
              size: 232,
              radius: 18,
              image: cover == null ? null : CachedNetworkImageProvider(cover),
            ),
            above: album.artistName == null
                ? null
                : _ArtistLink(album: album, name: album.artistName!),
            meta: [
              if (meta.isNotEmpty) '$meta.',
              if (!complete) '${s.notInYourLibrary}.',
            ].join(' '),
            actions: [
              if (octo && detail != null)
                PillButton(
                  label: s.play,
                  icon: DeskIcons.play,
                  height: 44,
                  style: PillStyle.primary,
                  onPressed: tracks.isEmpty
                      ? null
                      : () => unawaited(
                          ref
                              .read(externalPlaybackProvider.notifier)
                              .play(detail, tracks.first),
                        ),
                ),
              if (addVisible)
                PillButton(
                  label: s.getThisAlbum,
                  icon: DeskIcons.plus,
                  height: 44,
                  style: octo ? PillStyle.neutral : PillStyle.primary,
                  onPressed: () =>
                      showCatalogueLidarr(context, LidarrAlbumTarget(album)),
                ),
              if (url != null)
                DeskIconButton(
                  icon: DeskIcons.external,
                  label: s.openOn(brand),
                  size: 44,
                  iconSize: 20,
                  background: palette.raised,
                  onPressed: () =>
                      launchUrl(url, mode: LaunchMode.externalApplication),
                ),
              if (octo) ExternalAlbumMenuButton(album: album, size: 44),
            ],
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final more = _MoreFromArtist(album: album);
              if (constraints.maxWidth < 860) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 26,
                  children: [list, more],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 44,
                children: [
                  Expanded(child: list),
                  SizedBox(width: 260, child: more),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// The album's artist, who opens once the catalogue knows them.
class _ArtistLink extends ConsumerWidget {
  const _ArtistLink({required this.album, required this.name});

  final CatalogAlbum album;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artist = ref
        .watch(catalogAlbumArtistProvider(albumArtistKey(album)))
        .valueOrNull;
    if (artist == null) {
      return Text(
        name,
        style: DeskText.body.copyWith(
          fontSize: 18,
          color: AppPalette.from(context).text,
        ),
      );
    }
    return HeroLink(
      label: name,
      onPressed: () => openCatalogueArtist(context, artist),
    );
  }
}

/// Other releases of the album's artist, and what Lidarr is doing with them.
class _MoreFromArtist extends ConsumerWidget {
  const _MoreFromArtist({required this.album});

  final CatalogAlbum album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final artist = ref
        .watch(catalogAlbumArtistProvider(albumArtistKey(album)))
        .valueOrNull;
    if (artist == null) return const SizedBox.shrink();
    final releases =
        ref.watch(catalogArtistReleasesProvider(artist.key)).valueOrNull ??
        const <CatalogAlbum>[];
    final own = normalizeCatalogName(album.title);
    final others = [
      for (final release in releases)
        if (normalizeCatalogName(release.title) != own) release,
    ]..sort(newestCatalogAlbumFirst);
    if (others.isEmpty) return const SizedBox.shrink();
    return DetailSide(
      title: s.moreFrom(artist.name),
      child: Column(
        children: [
          for (final release in others.take(6))
            Transform.translate(
              offset: const Offset(-10, 0),
              child: DeskMediaRow(
                title: release.title,
                subtitle: [
                  if (release.releaseDate case final date?) '${date.year}',
                  ?onTheWayLabel(s, ref, release),
                ].join(', '),
                image: release.coverUrl == null
                    ? null
                    : CachedNetworkImageProvider(release.coverUrl!),
                onPressed: () => openCatalogueAlbum(context, release),
              ),
            ),
        ],
      ),
    );
  }
}
