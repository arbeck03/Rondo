import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/octo/track_matcher.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_preview_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// "3:52", or "1:02:10" past an hour.
String trackTime(Duration value) {
  final minutes = value.inMinutes.remainder(60);
  final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (value.inHours == 0) return '$minutes:$seconds';
  return '${value.inHours}:${minutes.toString().padLeft(2, '0')}:$seconds';
}

/// "3 h 41 min", "42 min".
String totalTime(Duration value) {
  final minutes = value.inMinutes.remainder(60);
  if (value.inHours == 0) return '${value.inMinutes} min';
  return minutes == 0
      ? '${value.inHours} h'
      : '${value.inHours} h $minutes min';
}

/// The release kinds the artist page groups by.
enum ReleaseGroup {
  albums('Albums'),
  singles('Singles and EPs'),
  other('Other releases'),
  appearsOn('Appears on');

  const ReleaseGroup(this.label);

  final String label;

  static ReleaseGroup of(LibraryItem album) {
    final types = [
      for (final type in album.releaseTypes) type.trim().toLowerCase(),
    ];
    if (types.contains('single') || types.contains('ep')) return singles;
    if (types.isEmpty || types.contains('album')) return albums;
    return other;
  }

  static ReleaseGroup ofCatalog(CatalogAlbum album) =>
      switch (album.releaseType) {
        CatalogReleaseType.single || CatalogReleaseType.ep => singles,
        CatalogReleaseType.album || CatalogReleaseType.live => albums,
        CatalogReleaseType.compilation || CatalogReleaseType.other => other,
      };
}

/// When [release] came out: the day when known, else the 1st of January.
DateTime? releaseDateOf(ArtistRelease release) {
  if (release.missing case final album?) return album.releaseDate;
  final owned = release.owned!;
  final year = releaseYear(owned);
  return owned.originalReleaseDate ??
      (year == null || year <= 0 ? null : DateTime(year));
}

/// [owned] and [missing] as one list, newest first.
List<ArtistRelease> mergedReleases(
  Iterable<LibraryItem> owned,
  Iterable<CatalogAlbum> missing,
) {
  final all = <ArtistRelease>[
    for (final album in owned) (owned: album, missing: null),
    for (final album in missing) (owned: null, missing: album),
  ];
  // A stable sort: the server's order stays for releases of one year.
  final order = {for (final (i, release) in all.indexed) release: i};
  return all..sort((a, b) {
    final left = releaseDateOf(a);
    final right = releaseDateOf(b);
    if (left != null && right != null && left != right) {
      return right.compareTo(left);
    }
    if ((left == null) != (right == null)) return left == null ? 1 : -1;
    return order[a]!.compareTo(order[b]!);
  });
}

/// A release of the artist page, the library's or Deezer's.
class ArtistReleaseTile extends StatelessWidget {
  const ArtistReleaseTile({
    required this.release,
    required this.size,
    this.artist,
    this.withArtist = false,
    this.onLike,
    this.cover,
    this.showSource = true,
    this.catalogMenu = false,
    super.key,
  });

  /// A better cover for an owned release; see [ReleaseTile.cover].
  final Uri? cover;

  /// See [CatalogReleaseTile.showSource] and [CatalogReleaseTile.menu].
  final bool showSource;
  final bool catalogMenu;
  final ArtistRelease release;
  final double size;
  final LibraryItem? artist;

  /// Names the album artist under the cover (appears on).
  final bool withArtist;
  final Future<void> Function(LibraryItem album)? onLike;

  @override
  Widget build(BuildContext context) {
    if (release.missing case final album?) {
      return CatalogReleaseTile(
        album: album,
        size: size,
        showSource: showSource,
        menu: catalogMenu,
      );
    }
    final album = release.owned!;
    return ReleaseTile(
      album: album,
      size: size,
      artist: withArtist ? null : artist,
      subtitle: releaseMeta(album, withArtist: withArtist),
      onLike: onLike,
      cover: cover,
    );
  }
}

/// The small source logo in the corner of a cover the library lacks.
class CatalogCoverMark extends StatelessWidget {
  const CatalogCoverMark({required this.source, this.size = 22, super.key});

  final String source;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CatalogSourceBadge(source: source, size: size);
}

/// "2023 · Live", "2025 · Single": the year and what kind of release it is,
/// leaving out plain "Album".
String releaseMeta(LibraryItem album, {bool withArtist = false}) {
  final types = [
    for (final type in album.releaseTypes)
      if (type.trim().isNotEmpty && type.trim().toLowerCase() != 'album')
        type.trim().toLowerCase() == 'ep' ? 'EP' : _capital(type.trim()),
  ];
  return [
    if (withArtist) album.albumArtist ?? album.artistLabel,
    ?releaseYear(album)?.toString(),
    if (!withArtist) ...types.take(1),
  ].where((part) => part.isNotEmpty).join(' · ');
}

int? releaseYear(LibraryItem album) =>
    album.originalReleaseDate?.year ?? album.productionYear;

String _capital(String word) =>
    word.isEmpty ? word : word[0].toUpperCase() + word.substring(1);

/// Opens a library album from an artist page.
void openArtistAlbum(
  BuildContext context,
  LibraryItem album, {
  LibraryItem? artist,
}) => unawaited(
  context.pushNamed(
    branchAwareName(context, Routes.album),
    extra: {'album': album, 'artist': ?artist},
  ),
);

void openCatalogAlbum(BuildContext context, CatalogAlbum album) => unawaited(
  context.pushNamed(
    branchAwareName(context, Routes.catalogAlbum),
    extra: {'album': album},
  ),
);

/// The picture of a library release: [better] when given, else its own.
ImageProvider? releaseImage(WidgetRef ref, LibraryItem album, Uri? better) {
  final images = ref.read(imageServiceProvider);
  return (better == null ? null : images.artworkImageOrNull(better)) ??
      images.itemImageOrNull(album);
}

/// A library release as a cover with its title and [subtitle] under it.
class ReleaseTile extends ConsumerWidget {
  const ReleaseTile({
    required this.album,
    required this.size,
    this.subtitle,
    this.artist,
    this.onLike,
    this.cover,
    super.key,
  });

  final LibraryItem album;
  final double size;
  final String? subtitle;

  /// A better cover than the server's for the album, when it has one: see
  /// `artistReleaseCoversProvider`.
  final Uri? cover;

  /// The artist whose page it is on, passed on to the album page.
  final LibraryItem? artist;
  final Future<void> Function(LibraryItem album)? onLike;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CoverTile(
    title: album.name,
    subtitle: subtitle ?? releaseMeta(album),
    size: size,
    image: releaseImage(ref, album, cover),
    onTap: () => openArtistAlbum(context, album, artist: artist),
    onLongPress: () => unawaited(
      showLongPressContextMenuSheet(
        context,
        actions: contextMenuActions(
          context,
          ref,
          album,
          scope: ContextMenuScope.browse,
          onLike: onLike,
        ),
        header: ContextMenuHeader(
          title: album.name,
          subtitle: releaseMeta(album),
          image: releaseImage(ref, album, cover),
        ),
      ),
    ),
  );
}

/// A catalogue album the library lacks, drawn like a [ReleaseTile].
class CatalogReleaseTile extends ConsumerWidget {
  const CatalogReleaseTile({
    required this.album,
    required this.size,
    this.showSource = true,
    this.menu = false,
    super.key,
  });

  final CatalogAlbum album;
  final double size;

  /// Marks the cover with where the release came from.
  final bool showSource;

  /// A long press opens the release's menu: Add to Lidarr, and with Octo
  /// what a library album offers.
  final bool menu;

  List<ContextMenuAction> _actions(BuildContext context, WidgetRef ref) => [
    if (ref.read(octoProvider).isReady)
      ...externalAlbumActions(context, ref, album),
    if (ref.read(lidarrAddVisibleProvider))
      ...catalogItemActions(context, LidarrAlbumTarget(album)),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cover = album.coverUrl;
    final type = switch (album.releaseType) {
      CatalogReleaseType.ep => 'EP',
      CatalogReleaseType.single => 'Single',
      CatalogReleaseType.compilation => 'Compilation',
      CatalogReleaseType.live => 'Live',
      CatalogReleaseType.album || CatalogReleaseType.other => null,
    };
    return Stack(
      children: [
        CoverTile(
          title: album.title,
          subtitle: [?album.releaseDate?.year.toString(), ?type].join(' · '),
          size: size,
          image: cover == null
              ? null
              : ref
                    .read(imageServiceProvider)
                    .artworkImageOrNull(Uri.tryParse(cover)),
          onTap: () => openCatalogAlbum(context, album),
          onLongPress: menu
              ? () {
                  final actions = _actions(context, ref);
                  if (actions.isEmpty) return;
                  unawaited(
                    showLongPressContextMenuSheet(
                      context,
                      actions: actions,
                      header: ContextMenuHeader(
                        title: album.title,
                        subtitle: album.releaseDate?.year.toString(),
                        image: cover == null
                            ? null
                            : ref
                                  .read(imageServiceProvider)
                                  .artworkImageOrNull(Uri.tryParse(cover)),
                      ),
                    ),
                  );
                }
              : null,
        ),
        if (showSource)
          Positioned(
            top: 6,
            right: 6,
            child: CatalogCoverMark(source: album.source),
          ),
      ],
    );
  }
}

/// Scroll physics that settle on a multiple of [extent], for carousels of
/// fixed-width columns.
class SnapScrollPhysics extends ScrollPhysics {
  const SnapScrollPhysics({required this.extent, super.parent});

  final double extent;

  @override
  SnapScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      SnapScrollPhysics(extent: extent, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    var page = position.pixels / extent;
    if (velocity < -tolerance.velocity) {
      page = page.floorToDouble();
    } else if (velocity > tolerance.velocity) {
      page = page.ceilToDouble();
    } else {
      page = page.roundToDouble();
    }
    final target = (page * extent).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - position.pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }
}

/// A section title; with [onOpen] it is a link to the whole list, marked
/// with a chevron.
class ArtistSectionTitle extends StatelessWidget {
  const ArtistSectionTitle(this.title, {this.onOpen, super.key});

  final String title;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final text = Text(
      title,
      style: RondoText.sectionTitle.copyWith(
        fontSize: 20,
        letterSpacing: -0.2,
        color: p.text,
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Semantics(
          header: true,
          link: onOpen != null,
          child: onOpen == null
              ? text
              : InkWell(
                  onTap: onOpen,
                  borderRadius: BorderRadius.circular(8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: text),
                        const SizedBox(width: 6),
                        RondoIcon(
                          RondoIcons.chevronRight,
                          size: 20,
                          color: p.text,
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// The top of an artist's list pages: back, the artist's name, and an
/// optional action.
class ArtistSubpageBar extends StatelessWidget {
  const ArtistSubpageBar({required this.artistName, this.action, super.key});

  final String artistName;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(8, MediaQuery.paddingOf(context).top, 8, 0),
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            IconButton(
              tooltip: 'Back to $artistName',
              onPressed: () => context.pop(),
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              padding: EdgeInsets.zero,
              icon: RondoIcon(RondoIcons.back, size: 24, color: p.text),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                artistName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RondoText.body.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: p.muted,
                ),
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}

/// A round 48 px button on the raised colour (mix, shuffle).
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 48,
    this.busy = false,
    super.key,
  });

  final RondoIcons icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return SizedBox.square(
      dimension: size,
      child: IconButton(
        tooltip: tooltip,
        onPressed: busy ? null : onPressed,
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          backgroundColor: p.raised,
          disabledBackgroundColor: p.raised,
          shape: const CircleBorder(),
        ),
        icon: busy
            ? SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: p.text,
                ),
              )
            : RondoIcon(icon, size: 22, color: p.text),
      ),
    );
  }
}

/// The accent play button: 56 px on the artist page, 52 on its lists.
class AccentPlayButton extends StatelessWidget {
  const AccentPlayButton({
    required this.tooltip,
    required this.onPressed,
    this.size = 56,
    this.busy = false,
    super.key,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return SizedBox.square(
      dimension: size,
      child: IconButton(
        tooltip: tooltip,
        onPressed: busy ? null : onPressed,
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          backgroundColor: p.accent,
          disabledBackgroundColor: p.accent,
          shape: const CircleBorder(),
        ),
        icon: busy
            ? SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: p.onAccent,
                ),
              )
            : RondoIcon(RondoIcons.play, size: 24, color: p.onAccent),
      ),
    );
  }
}

/// One popular track: cover, title and album, and the ⋯ menu. The library's
/// copy plays from the server, the rest through Octo, else as a preview.
class PopularTrackRow extends ConsumerWidget {
  const PopularTrackRow({
    required this.artist,
    required this.tracks,
    required this.index,
    this.position,
    this.coverSize = 48,
    this.showTime = false,
    this.horizontalPadding = 0,
    super.key,
  });

  final LibraryItem artist;
  final List<PopularTrack> tracks;
  final int index;

  /// The rank shown before the cover, on the full list.
  final int? position;
  final double coverSize;

  /// Adds the length after the album name.
  final bool showTime;
  final double horizontalPadding;

  PopularTrack get track => tracks[index];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final octo = ref.watch(octoProvider.select((octo) => octo.isReady));
    final lookingUp = ref.watch(popularPlaybackProvider) == track.key;
    final preview = ref.watch(catalogPreviewProvider);
    final catalogTrack = track.top?.track;
    final previewing =
        catalogTrack != null && preview.track == catalogTrack.key;
    final playing = _isPlaying(ref.watch(currentSongProvider)) || previewing;
    final canPreview =
        catalogTrack != null &&
        catalogTrack.hasPreview &&
        ref.watch(settingProvider(AppSetting.catalogPreviews));

    final VoidCallback? onTap = track.inLibrary || octo
        ? () => unawaited(
            ref
                .read(popularPlaybackProvider.notifier)
                .play(
                  artist,
                  tracks,
                  index,
                ),
          )
        : canPreview
        ? () => unawaited(
            ref.read(catalogPreviewProvider.notifier).toggle(catalogTrack),
          )
        : null;

    final subtitle = [
      track.albumTitle,
      if (showTime && track.duration > Duration.zero) trackTime(track.duration),
    ].where((part) => part.isNotEmpty).join(' · ');

    return InkWell(
      onTap: onTap,
      onLongPress: () => unawaited(_openMenu(context, ref)),
      child: SizedBox(
        height: 60,
        child: Padding(
          padding: EdgeInsets.only(left: horizontalPadding),
          child: Row(
            children: [
              if (position case final position?) ...[
                SizedBox(
                  width: 22,
                  child: Text(
                    '$position',
                    textAlign: TextAlign.end,
                    style: RondoText.body.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: playing ? p.accent : p.muted,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Stack(
                alignment: Alignment.center,
                children: [
                  CoverArt(size: coverSize, image: _cover(ref)),
                  if (lookingUp || (previewing && preview.loading))
                    SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: p.accent,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TitleLines(
                  title: track.title,
                  subtitle: subtitle,
                  titleStyle: RondoText.rowTitle.copyWith(fontSize: 15),
                  titleColor: playing ? p.accent : p.text,
                ),
              ),
              SizedBox(
                width: 44,
                height: 44,
                child: IconButton(
                  tooltip: 'Options for ${track.title}',
                  onPressed: () => unawaited(_openMenu(context, ref)),
                  padding: EdgeInsets.zero,
                  icon: RotatedBox(
                    quarterTurns: 1,
                    child: RondoIcon(RondoIcons.more, size: 20, color: p.muted),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isPlaying(LibraryItem? current) {
    if (current == null) return false;
    if (track.song case final song?) return current.id == song.id;
    final top = track.top;
    if (top == null || !current.octoExternal) return false;
    return sameTitle(current.name, top.track.title) &&
        sameAlbum(current.albumName ?? '', top.album.title);
  }

  ImageProvider? _cover(WidgetRef ref) {
    final images = ref.read(imageServiceProvider);
    if (track.song case final song?) {
      final own = images.itemImageOrNull(song);
      if (own != null) return own;
    }
    final url = track.top?.album.coverUrl;
    return url == null ? null : images.artworkImageOrNull(Uri.tryParse(url));
  }

  Future<void> _openMenu(BuildContext context, WidgetRef ref) async {
    final header = ContextMenuHeader(
      title: track.title,
      subtitle: track.albumTitle,
      image: _cover(ref),
    );
    final song = track.song;
    if (song != null) {
      return showLongPressContextMenuSheet(
        context,
        actions: contextMenuActions(
          context,
          ref,
          song,
          scope: ContextMenuScope.browse,
        ),
        header: header,
      );
    }
    final top = track.top!;
    final goToAlbum = ContextMenuAction(
      entry: ContextMenuEntry.goToAlbum,
      icon: const RondoIcon(RondoIcons.album),
      label: const Text('Go to album'),
      run: () async => openCatalogAlbum(context, top.album),
    );
    if (!ref.read(octoProvider).isReady) {
      return showLongPressContextMenuSheet(
        context,
        actions: [goToAlbum],
        header: header,
      );
    }
    // Octo knows the song by an ID of its own, found only now.
    final item = await ref
        .read(popularPlaybackProvider.notifier)
        .externalItemOf(track);
    if (item == null || !context.mounted) return;
    final actions = contextMenuActions(
      context,
      ref,
      item,
      scope: ContextMenuScope.browse,
    );
    return showLongPressContextMenuSheet(
      context,
      actions: [
        ...actions,
        if (!actions.any((a) => a.entry == ContextMenuEntry.goToAlbum))
          goToAlbum,
      ],
      header: header,
    );
  }
}
