import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/presentation/widgets/song_download_mark.dart';
import 'package:jplayer/src/domain/providers/catalog_downloads_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_preview_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/external_playback_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

class CatalogAlbumPage extends ConsumerStatefulWidget {
  const CatalogAlbumPage({required this.album, super.key});

  final CatalogAlbum album;

  @override
  ConsumerState<CatalogAlbumPage> createState() => _CatalogAlbumPageState();
}

class _CatalogAlbumPageState extends ConsumerState<CatalogAlbumPage> {
  final _scrollController = ScrollController();
  final GlobalKey _titleKey = GlobalKey(debugLabel: 'catalog-album-title');

  late ThemeData _theme;
  late DeviceType _device;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _theme = Theme.of(context);
    _device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  CatalogAlbum get _album => widget.album;

  ImageProvider get _cover => switch (_album.coverUrl) {
    final url? => CachedNetworkImageProvider(url),
    null => const AssetImage(Images.album),
  };

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(catalogAlbumProvider(_album.key));
    final album = detail.valueOrNull?.album ?? _album;
    final tracks = detail.valueOrNull?.tracks ?? const <CatalogTrack>[];
    final edgePadding = _device.isMobile ? 16.0 : 30.0;
    final content = [
      ..._contentSlivers(detail, album, tracks, edgePadding),
      const SliverBarInset(),
    ];

    if (_device.isMobile) {
      return _MobileCatalogAlbum(
        album: album,
        detail: detail,
        controller: _scrollController,
        titleKey: _titleKey,
      );
    }

    return DesktopPageColumn(
      controller: _scrollController,
      titleKey: _titleKey,
      title: album.title,
      previousPageTitle: album.artistName ?? 'Back',
      titleImage: _cover,
      edgePadding: edgePadding,
      slivers: [
        SliverToBoxAdapter(
          child: _DesktopHeader(
            album: album,
            tracks: tracks,
            cover: _cover,
            titleKey: _titleKey,
            device: _device,
            edgePadding: edgePadding,
          ),
        ),
        ...content,
      ],
    );
  }

  List<Widget> _contentSlivers(
    AsyncValue<CatalogAlbumDetail?> detail,
    CatalogAlbum album,
    List<CatalogTrack> tracks,
    double edgePadding,
  ) {
    if (detail.hasError) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(edgePadding, 24, edgePadding, 0),
            child: Text(
              'Could not load this album.',
              style: TextStyle(
                color: _theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ),
        ),
      ];
    }
    if (detail.isLoading) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: SongRowsShimmer(
              device: _device,
              count: 6,
              edgePadding: edgePadding,
            ),
          ),
        ),
      ];
    }

    final preview = ref.watch(catalogPreviewProvider);
    final previews = ref.watch(settingProvider(AppSetting.catalogPreviews));
    final octo = ref.watch(octoProvider).isReady;
    final lookingUp = ref.watch(externalPlaybackProvider);
    final library = octo
        ? ref.watch(ownedTracksProvider(album.key)).valueOrNull
        : null;
    if (octo) ref.watch(preparedAlbumProvider(album.key));
    final ids = octo
        ? ref.watch(catalogTrackIdsProvider(album.key)).valueOrNull
        : null;
    final sections = _discSections(tracks);
    return [
      for (final section in sections) ...[
        if (sections.length > 1)
          SliverToBoxAdapter(
            child: DiscHeader(
              title: section.disc != null ? 'Disc ${section.disc}' : 'Other',
              fontSize: _device.isMobile ? 16 : 18,
              edgePadding: edgePadding,
            ),
          ),
        SliverList.builder(
          itemCount: section.tracks.length,
          itemBuilder: (context, index) {
            final track = section.tracks[index];
            final active = preview.track == track.key;
            return _TrackRow(
              track: track,
              songId: ids?[track.key],
              position: track.trackNumber ?? index + 1,
              external: library != null && library.isExternal(track.key),
              preview: !octo,
              onMenu: octo
                  ? () => unawaited(
                      _openTrackMenu(
                        context,
                        ref,
                        detail.requireValue!,
                        track,
                      ),
                    )
                  : null,
              status: lookingUp == track.key
                  ? _PreviewStatus.loading
                  : !active
                  ? _PreviewStatus.idle
                  : (preview.loading
                        ? _PreviewStatus.loading
                        : _PreviewStatus.playing),
              progress: ref.read(catalogPreviewProvider.notifier).progress,
              device: _device,
              theme: _theme,
              edgePadding: edgePadding,
              dimmed: !octo && previews && !track.hasPreview,
              onTap: octo
                  ? () => unawaited(
                      ref
                          .read(externalPlaybackProvider.notifier)
                          .play(detail.requireValue!, track),
                    )
                  : previews && track.hasPreview
                  ? () => unawaited(
                      ref.read(catalogPreviewProvider.notifier).toggle(track),
                    )
                  : null,
            );
          },
        ),
      ],
    ];
  }

  static List<({int? disc, List<CatalogTrack> tracks})> _discSections(
    List<CatalogTrack> tracks,
  ) {
    final byDisc = <int?, List<CatalogTrack>>{};
    for (final track in tracks) {
      byDisc.putIfAbsent(track.discNumber, () => []).add(track);
    }
    return [
      for (final entry in byDisc.entries)
        (disc: entry.key, tracks: entry.value),
    ];
  }
}

class _DesktopHeader extends ConsumerWidget {
  const _DesktopHeader({
    required this.album,
    required this.tracks,
    required this.cover,
    required this.titleKey,
    required this.device,
    required this.edgePadding,
  });

  final CatalogAlbum album;
  final List<CatalogTrack> tracks;
  final ImageProvider cover;
  final GlobalKey titleKey;
  final DeviceType device;
  final double edgePadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const size = 200.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(edgePadding, 8, edgePadding, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image(
              image: cover,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Image.asset(Images.album, width: size, height: size),
            ),
          ),
          const SizedBox(width: 38),
          Expanded(
            child: IconTheme.merge(
              data: const IconThemeData(size: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    album.title,
                    key: titleKey,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                  if (album.artistName case final artist?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        artist,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _AlbumDetails(album: album, tracks: tracks),
                      if (ref.watch(octoProvider).isReady)
                        _AlbumMark(album: album, tracks: tracks),
                      AddToLidarrButton(target: LidarrAlbumTarget(album)),
                      if (ref.watch(octoProvider).isReady)
                        _AlbumMenuButton(album: album),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _Attribution(album: album),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The header's badge, gone once every track turns out to be in the library.
/// Only built with Octo on.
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
    return complete ? const SizedBox.shrink() : const NotInLibraryBadge();
  }
}

class _AlbumDetails extends StatelessWidget {
  const _AlbumDetails({required this.album, required this.tracks});

  final CatalogAlbum album;
  final List<CatalogTrack> tracks;

  @override
  Widget build(BuildContext context) {
    final year = album.releaseDate?.year;
    if (tracks.isEmpty) {
      return year == null
          ? const SizedBox.shrink()
          : Text('$year', style: const TextStyle(fontSize: 14, height: 1.2));
    }
    return AlbumDetailsRow(
      duration: tracks.fold(
        Duration.zero,
        (sum, track) => sum + track.duration,
      ),
      songCount: tracks.length,
      year: year,
    );
  }
}

class _Attribution extends StatelessWidget {
  const _Attribution({required this.album});

  final CatalogAlbum album;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      CatalogAttribution(source: album.source, url: album.url),
      MusicBrainzLink(barcode: album.upc, artistName: album.artistName),
    ],
  );
}

enum _PreviewStatus { idle, loading, playing }

class _TrackRow extends StatefulWidget {
  const _TrackRow({
    required this.track,
    required this.position,
    required this.status,
    required this.progress,
    required this.device,
    required this.theme,
    required this.edgePadding,
    this.dimmed = false,
    this.external = false,
    this.preview = true,
    this.onMenu,
    this.songId,
    this.onTap,
  });

  final CatalogTrack track;
  final int position;
  final _PreviewStatus status;
  final ValueListenable<double> progress;
  final DeviceType device;
  final ThemeData theme;
  final double edgePadding;

  /// Faded: previews are on but this track has none.
  final bool dimmed;

  /// Not in the library.
  final bool external;

  /// Tapping plays the short preview, not the whole track.
  final bool preview;

  /// Opens the menu of a track that plays in full.
  final VoidCallback? onMenu;

  /// The item the track is downloaded as, when known.
  final String? songId;
  final VoidCallback? onTap;

  @override
  State<_TrackRow> createState() => _TrackRowState();
}

class _TrackRowState extends State<_TrackRow> {
  var _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final isTablet = widget.device.isTablet;
    final playable = widget.onTap != null;
    final previewable = playable && widget.preview;
    final active = widget.status != _PreviewStatus.idle;
    final onPrimary = theme.colorScheme.onSurface;
    final secondary = onPrimary.withValues(alpha: 0.6);
    final artist = widget.track.artistName;
    final menu = widget.onMenu;
    final actions = previewable ? _actions : null;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: CatalogContextMenuRegion(
        actionsBuilder: actions,
        child: GestureDetector(
          onLongPress: menu,
          onSecondaryTap: menu,
          child: SimpleListTile(
            onTap: widget.onTap,
            hoverColor: onPrimary.withValues(alpha: 0.06),
            backgroundColor: active
                ? theme.bottomSheetTheme.backgroundColor?.withValues(
                    alpha: 0.75,
                  )
                : Colors.transparent,
            padding: EdgeInsets.fromLTRB(widget.edgePadding, 8, 4, 8),
            leading: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: SizedBox(width: 22, child: _leading(secondary, playable)),
            ),
            leadingToTitle: widget.device.isMobile ? 12 : 16,
            title: Text(
              widget.track.title,
              maxLines: 1,
              style: TextStyle(
                fontSize: isTablet ? 18 : 14,
                fontWeight: FontWeight.w600,
                height: 1.2,
                overflow: TextOverflow.ellipsis,
                color: widget.dimmed
                    ? onPrimary.withValues(alpha: 0.45)
                    : onPrimary,
              ),
            ),
            subtitle: artist == null && !previewable && !widget.external
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      if (artist != null)
                        Flexible(
                          child: Text(
                            artist,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: isTablet ? 16 : 12,
                              fontWeight: FontWeight.w400,
                              height: 1.2,
                              color: secondary,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      if (widget.external) ...[
                        if (artist != null) const SizedBox(width: 6),
                        NotInLibraryBadge(fontSize: isTablet ? 11 : 9),
                      ],
                      if (previewable) ...[
                        if (artist != null || widget.external)
                          const SizedBox(width: 6),
                        AudioQualityBadge(
                          label: 'Preview',
                          fontSize: isTablet ? 11 : 9,
                          textColor: onPrimary.withValues(alpha: 0.7),
                        ),
                      ],
                    ],
                  ),
            trailing: Wrap(
              spacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _duration(widget.track.duration),
                  style: TextStyle(
                    fontSize: isTablet ? 14 : 12,
                    color: secondary,
                  ),
                ),
                if (widget.songId case final id?)
                  SongDownloadMark(songId: id, size: isTablet ? 16 : 14),
                if (actions != null) ContextMenuButton(actionsBuilder: actions),
                if (menu != null)
                  IconButton(
                    tooltip: 'Track options',
                    icon: const Icon(Icons.more_vert, size: 20),
                    onPressed: menu,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<ContextMenuAction> _actions(BuildContext context) {
    final onTap = widget.onTap;
    final active = widget.status != _PreviewStatus.idle;
    return [
      if (onTap != null)
        ContextMenuAction(
          entry: ContextMenuEntry.preview,
          icon: Icon(active ? Icons.stop_rounded : Icons.play_arrow_rounded),
          label: Text(active ? 'Stop preview' : 'Preview'),
          run: () async => onTap(),
        ),
    ];
  }

  Widget _leading(Color faded, bool playable) {
    const size = 22.0;
    return switch (widget.status) {
      _PreviewStatus.loading => const SizedBox.square(
        dimension: size,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      _PreviewStatus.playing => SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            ValueListenableBuilder<double>(
              valueListenable: widget.progress,
              builder: (context, value, child) =>
                  CircularProgressIndicator(value: value, strokeWidth: 2),
            ),
            const Icon(Icons.stop_rounded, size: 14),
          ],
        ),
      ),
      _PreviewStatus.idle when playable && _hovered => const Icon(
        Icons.play_arrow_rounded,
        size: size,
      ),
      _PreviewStatus.idle => Text(
        '${widget.position}',
        style: TextStyle(color: widget.dimmed ? faded : null),
      ),
    };
  }

  static String _duration(Duration value) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(value.inMinutes.remainder(60));
    final seconds = twoDigits(value.inSeconds.remainder(60));
    final hours = value.inHours > 0 ? '${twoDigits(value.inHours)}:' : '';
    return '$hours$minutes:$seconds';
  }
}

/// `ice-C-Album`: back and "open in the catalogue", a centred cover, the title
/// block, the Lidarr button across the page, then the tracks.
class _MobileCatalogAlbum extends ConsumerWidget {
  const _MobileCatalogAlbum({
    required this.album,
    required this.detail,
    required this.controller,
    required this.titleKey,
  });

  final CatalogAlbum album;
  final AsyncValue<CatalogAlbumDetail?> detail;
  final ScrollController controller;
  final GlobalKey titleKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final top = MediaQuery.paddingOf(context).top;
    final tracks = detail.valueOrNull?.tracks ?? const <CatalogTrack>[];
    final url = album.url;
    final cover = album.coverUrl;
    return Scaffold(
      backgroundColor: p.background,
      body: CustomScrollView(
        controller: controller,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(8, top, 8, 0),
              child: SizedBox(
                height: 52,
                child: Row(
                  children: [
                    IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onPressed: () => Navigator.of(context).maybePop(),
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                      padding: EdgeInsets.zero,
                      icon: RondoIcon(RondoIcons.back, size: 22, color: p.text),
                    ),
                    const Spacer(),
                    if (url != null)
                      IconButton(
                        tooltip: 'Open on ${_brand(ref, album.source)}',
                        onPressed: () => unawaited(
                          launchUrl(url, mode: LaunchMode.externalApplication),
                        ),
                        constraints: const BoxConstraints.tightFor(
                          width: 44,
                          height: 44,
                        ),
                        padding: EdgeInsets.zero,
                        icon: RondoIcon(
                          RondoIcons.external,
                          size: 22,
                          color: p.text,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: Center(
                child: CoverArt(
                  size: 204,
                  image: cover == null
                      ? null
                      : CachedNetworkImageProvider(cover),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    album.title,
                    key: titleKey,
                    style: RondoText.heroTitle.copyWith(color: p.text),
                  ),
                  if (album.artistName case final artist?)
                    Text(
                      artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RondoText.body.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: p.accent,
                        height: 1.35,
                      ),
                    ),
                  if (ref.watch(octoProvider).isReady)
                    Row(
                      spacing: 8,
                      children: [
                        if (album.releaseDate?.year case final year?)
                          Text(
                            '$year',
                            style: RondoText.caption.copyWith(
                              color: p.muted,
                              height: 1.35,
                            ),
                          ),
                        _AlbumMark(album: album, tracks: tracks),
                      ],
                    )
                  else
                    Text(
                      [
                        if (album.releaseDate?.year case final year?) '$year',
                        'Not in your library',
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RondoText.caption.copyWith(
                        color: p.muted,
                        height: 1.35,
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Row(
                children: [
                  Expanded(
                    child: AddToLidarrButton(
                      target: LidarrAlbumTarget(album),
                      fullWidth: true,
                    ),
                  ),
                  if (ref.watch(octoProvider).isReady)
                    _AlbumMenuButton(album: album),
                ],
              ),
            ),
          ),
          ..._tracks(context, ref, p, tracks),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: _Attribution(album: album),
            ),
          ),
          const SliverBarInset(),
        ],
      ),
    );
  }

  static String _brand(WidgetRef ref, String source) =>
      ref.watch(catalogBrandProvider(source))?.name ?? source;

  List<Widget> _tracks(
    BuildContext context,
    WidgetRef ref,
    AppPalette p,
    List<CatalogTrack> tracks,
  ) {
    if (detail.hasError) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Text(
              'Could not load this album.',
              style: RondoText.body.copyWith(color: p.muted),
            ),
          ),
        ),
      ];
    }
    if (detail.isLoading) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: SongRowsShimmer(
              device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
              count: 6,
              edgePadding: 20,
            ),
          ),
        ),
      ];
    }
    final previews = ref.watch(settingProvider(AppSetting.catalogPreviews));
    final preview = ref.watch(catalogPreviewProvider);
    final octo = ref.watch(octoProvider).isReady;
    final lookingUp = ref.watch(externalPlaybackProvider);
    final library = octo
        ? ref.watch(ownedTracksProvider(album.key)).valueOrNull
        : null;
    if (octo) ref.watch(preparedAlbumProvider(album.key));
    final ids = octo
        ? ref.watch(catalogTrackIdsProvider(album.key)).valueOrNull
        : null;
    final discs = _CatalogAlbumPageState._discSections(tracks);
    return [
      for (final disc in discs) ...[
        if (discs.length > 1)
          SliverToBoxAdapter(
            child: DiscHeader(
              title: disc.disc != null ? 'Disc ${disc.disc}' : 'Other',
              fontSize: 16,
              edgePadding: 20,
            ),
          ),
        SliverList.builder(
          itemCount: disc.tracks.length,
          itemBuilder: (context, index) {
            final track = disc.tracks[index];
            final active = preview.track == track.key;
            return _MobileTrackRow(
              track: track,
              songId: ids?[track.key],
              position: track.trackNumber ?? index + 1,
              active: active,
              loading: (active && preview.loading) || lookingUp == track.key,
              external: library != null && library.isExternal(track.key),
              canPreview: !octo && previews && track.hasPreview,
              onPreview: () => unawaited(
                ref.read(catalogPreviewProvider.notifier).toggle(track),
              ),
              onMenu: octo
                  ? () => unawaited(
                      _openTrackMenu(
                        context,
                        ref,
                        detail.requireValue!,
                        track,
                      ),
                    )
                  : null,
              onPlay: octo
                  ? () => unawaited(
                      ref
                          .read(externalPlaybackProvider.notifier)
                          .play(detail.requireValue!, track),
                    )
                  : null,
            );
          },
        ),
      ],
    ];
  }
}

/// One `ice-C-Album` track: number, title over length, and a preview button
/// when previews are on.
class _MobileTrackRow extends StatelessWidget {
  const _MobileTrackRow({
    required this.track,
    required this.position,
    required this.active,
    required this.loading,
    required this.canPreview,
    required this.onPreview,
    this.external = false,
    this.onMenu,
    this.songId,
    this.onPlay,
  });

  final CatalogTrack track;
  final int position;
  final bool active;
  final bool loading;
  final bool canPreview;
  final VoidCallback onPreview;
  final bool external;

  /// Plays the whole track; replaces the preview when set.
  final VoidCallback? onPlay;
  final VoidCallback? onMenu;
  final String? songId;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final highlight = active ? p.accent : null;
    final menu = onMenu;
    return InkWell(
      onTap: onPlay ?? (canPreview ? onPreview : null),
      onLongPress: menu,
      child: SizedBox(
        height: 54,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
          child: Row(
            children: [
              SizedBox(
                width: 20,
                child: Text(
                  '$position',
                  style: RondoText.label.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: highlight ?? p.muted,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RondoText.rowTitle.copyWith(
                        color: highlight ?? p.text,
                      ),
                    ),
                    Row(
                      spacing: 8,
                      children: [
                        Text(
                          _length(track.duration),
                          style: RondoText.caption.copyWith(color: p.muted),
                        ),
                        if (external) const NotInLibraryBadge(fontSize: 9),
                      ],
                    ),
                  ],
                ),
              ),
              if (songId case final id?) SongDownloadMark(songId: id),
              if (canPreview)
                SizedBox.square(
                  dimension: 44,
                  child: loading
                      ? Padding(
                          padding: const EdgeInsets.all(13),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: p.accent,
                          ),
                        )
                      : IconButton(
                          tooltip: active ? 'Stop preview' : 'Preview',
                          onPressed: onPreview,
                          padding: EdgeInsets.zero,
                          icon: RondoIcon(
                            active ? RondoIcons.pause : RondoIcons.play,
                            size: 18,
                            color: highlight ?? p.muted,
                          ),
                        ),
                )
              else if (loading)
                SizedBox.square(
                  dimension: 44,
                  child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: p.accent,
                    ),
                  ),
                )
              else if (menu != null)
                IconButton(
                  tooltip: 'Track options',
                  icon: const Icon(Icons.more_vert, size: 20),
                  onPressed: menu,
                )
              else
                const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }

  static String _length(Duration value) {
    final minutes = value.inMinutes;
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

/// Opens the menu a library song has, for one track of a browsed album. The
/// track is looked up first, so an owned one gets the whole library menu.
Future<void> _openTrackMenu(
  BuildContext context,
  WidgetRef ref,
  CatalogAlbumDetail detail,
  CatalogTrack track,
) async {
  final item = await ref
      .read(externalPlaybackProvider.notifier)
      .itemFor(detail, track);
  if (item == null || !context.mounted) return;
  await showContextMenuSheet(
    context,
    actions: contextMenuActions(
      context,
      ref,
      item,
      scope: ContextMenuScope.albumPage,
      onLike: (song) async {
        await ref.read(barControlsProvider).toggleFavourite(song);
      },
    ),
    header: ContextMenuHeader(
      title: item.name,
      subtitle: item.artistLabel,
      image: ref.read(imageServiceProvider).itemImage(item),
    ),
  );
}

/// The browsed album's own menu, beside its Lidarr button.
class _AlbumMenuButton extends ConsumerWidget {
  const _AlbumMenuButton({required this.album});

  final CatalogAlbum album;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: 'Album options',
    icon: const Icon(Icons.more_vert),
    onPressed: () => unawaited(
      showContextMenuSheet(
        context,
        actions: externalAlbumActions(context, ref, album),
        header: ContextMenuHeader(
          title: album.title,
          subtitle: album.artistName,
        ),
      ),
    ),
  );
}
