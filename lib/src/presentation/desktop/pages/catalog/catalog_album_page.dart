import 'dart:async';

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
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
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
    final subtitle = [
      ?album.artistName,
      if (year != null) '$year',
      if (tracks.isNotEmpty) s.songCount(tracks.length),
      if (length > Duration.zero) lengthLabel(s, length),
    ].join(' · ');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        DeskMetrics.contentSide,
        DeskMetrics.contentTop,
        DeskMetrics.contentSide,
        DeskMetrics.contentBottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (octo)
            Align(
              alignment: Alignment.centerLeft,
              child: _AlbumMark(album: album, tracks: tracks),
            )
          else
            Text(
              s.notInYourLibrary.toUpperCase(),
              style: DeskText.overline.copyWith(color: palette.muted),
            ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 28,
            children: [
              DeskCover(
                size: 220,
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
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                        height: 1.12,
                      ).copyWith(color: palette.text),
                    ),
                    const SizedBox(height: 8),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: DeskText.menu.copyWith(
                          color: palette.muted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    const SizedBox(height: 20),
                    Row(
                      spacing: 10,
                      children: [
                        if (octo && detail != null)
                          PillButton(
                            label: s.play,
                            icon: DeskIcons.play,
                            height: 40,
                            style: PillStyle.primary,
                            onPressed: tracks.isEmpty
                                ? null
                                : () => unawaited(
                                    ref
                                        .read(
                                          externalPlaybackProvider.notifier,
                                        )
                                        .play(detail, tracks.first),
                                  ),
                          ),
                        if (addVisible)
                          PillButton(
                            label: s.addToLidarr,
                            icon: DeskIcons.plus,
                            height: 40,
                            style: octo
                                ? PillStyle.neutral
                                : PillStyle.primary,
                            onPressed: () => showCatalogueLidarr(
                              context,
                              LidarrAlbumTarget(album),
                            ),
                          ),
                        if (url != null)
                          PillButton(
                            label: s.openOn(brand),
                            icon: DeskIcons.external,
                            height: 40,
                            onPressed: () => launchUrl(
                              url,
                              mode: LaunchMode.externalApplication,
                            ),
                          ),
                        if (octo) ExternalAlbumMenuButton(album: album),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.raised,
              borderRadius: BorderRadius.circular(DeskRadius.card),
            ),
            child: async.isLoading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : CatalogueTrackList(
                    tracks: tracks,
                    detail: detail,
                    showArtist: true,
                  ),
          ),
        ],
      ),
    );
  }
}

/// "Not in library", gone once every track turns out to be in the library.
class _AlbumMark extends ConsumerWidget {
  const _AlbumMark({required this.album, required this.tracks});

  final CatalogAlbum album;
  final List<CatalogTrack> tracks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owned = ref.watch(ownedTracksProvider(album.key)).valueOrNull?.owned;
    final complete =
        owned != null &&
        tracks.isNotEmpty &&
        tracks.every((track) => owned.containsKey(track.key));
    return complete
        ? const SizedBox(height: 18)
        : const NotInLibraryBadge(fontSize: 11);
  }
}
