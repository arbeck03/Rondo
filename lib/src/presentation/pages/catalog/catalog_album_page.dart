import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/presentation/widgets/song_download_mark.dart';
import 'package:jplayer/src/domain/providers/catalog_downloads_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_preview_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/external_playback_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/widgets/cover_header.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_parts.dart'
    show trackTime;
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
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
              S.of(context).albumDidntLoad,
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
                      _AlbumMark(album: album, tracks: tracks),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 360),
                        child: GetAlbumButtons(album: album),
                      ),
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

/// Whether the library has the album, with an icon. Octo can tell song by
/// song; without it the album was only opened because it is missing.
class _AlbumMark extends ConsumerWidget {
  const _AlbumMark({required this.album, required this.tracks});

  final CatalogAlbum album;
  final List<CatalogTrack> tracks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final owned = ref.watch(octoProvider).isReady
        ? ref.watch(ownedTracksProvider(album.key)).valueOrNull?.owned
        : null;
    final complete =
        owned != null &&
        tracks.isNotEmpty &&
        tracks.every((track) => owned.containsKey(track.key));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RondoIcon(
          complete ? RondoIcons.checkCircle : RondoIcons.cloud,
          size: 22,
          color: p.muted,
        ),
        const SizedBox(height: 6),
        Text(
          complete ? s.inYourLibrary : s.notInLibraryYet,
          style: RondoText.caption.copyWith(height: 1.35, color: p.muted),
        ),
      ],
    );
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

/// Board `CatAlbum`: the header of a playlist with the album's title, artist
/// and details, getting it and remembering it, then its songs.
class _MobileCatalogAlbum extends ConsumerStatefulWidget {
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
  ConsumerState<_MobileCatalogAlbum> createState() =>
      _MobileCatalogAlbumState();
}

class _MobileCatalogAlbumState extends ConsumerState<_MobileCatalogAlbum> {
  final _titleOpacity = ValueNotifier<double>(0);
  var _openingArtist = false;

  CatalogAlbum get album => widget.album;
  AsyncValue<CatalogAlbumDetail?> get detail => widget.detail;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
  }

  /// The title fades in above as the large one scrolls away.
  void _onScroll() {
    final title =
        widget.titleKey.currentContext?.findRenderObject() as RenderBox?;
    final list =
        widget.controller.position.context.notificationContext
                ?.findRenderObject()
            as RenderBox?;
    if (title == null || list == null || !title.attached) return;
    final bottom =
        title.localToGlobal(Offset.zero, ancestor: list).dy + title.size.height;
    _titleOpacity.value = 1 - (bottom / title.size.height).clamp(0, 1);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    _titleOpacity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final tracks = detail.valueOrNull?.tracks ?? const <CatalogTrack>[];
    final url = album.url;
    final brand = ref.watch(catalogBrandProvider(album.source))?.name;
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ValueListenableBuilder(
              valueListenable: _titleOpacity,
              builder: (context, opacity, _) => BackHeader(
                title: album.title,
                titleOpacity: opacity,
                actions: [
                  if (url != null)
                    RondoIconButton(
                      icon: RondoIcons.external,
                      label: s.openOnSource(brand ?? album.source),
                      color: p.text,
                      onPressed: () => unawaited(
                        launchUrl(url, mode: LaunchMode.externalApplication),
                      ),
                    ),
                  if (ref.watch(octoProvider).isReady)
                    _AlbumMenuButton(album: album),
                ],
              ),
            ),
            Expanded(
              child: CustomScrollView(
                controller: widget.controller,
                slivers: [
                  SliverToBoxAdapter(child: _header(s, p, tracks)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: GetAlbumButtons(album: album),
                    ),
                  ),
                  ..._songs(s, p, tracks),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      child: MusicBrainzLink(
                        barcode: album.upc,
                        artistName: album.artistName,
                      ),
                    ),
                  ),
                  const SliverBarInset(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(S s, AppPalette p, List<CatalogTrack> tracks) {
    final url = album.coverUrl;
    final length = lengthLabel(
      s,
      tracks.fold(Duration.zero, (sum, track) => sum + track.duration),
    );
    final genre = album.additionalData['genre'];
    final details = [
      [
        if (album.releaseDate?.year case final year?) '$year',
        if (genre is String && genre.isNotEmpty) genre,
      ].join(', '),
      [
        if (tracks.isNotEmpty) s.songCount(tracks.length),
        ?length,
      ].join(', '),
    ].where((line) => line.isNotEmpty);
    final artist = album.artistName;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
      child: CoverHeader(
        beside: CoverHeader.fitsBeside(context),
        cover: CoverArt(
          size: CoverHeader.coverSize,
          radius: 14,
          image: url == null ? null : CachedNetworkImageProvider(url),
        ),
        text: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                album.title,
                key: widget.titleKey,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: RondoText.screenTitle.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  height: 1.12,
                  letterSpacing: -0.84,
                  color: p.text,
                ),
              ),
            ),
            if (artist != null && artist.isNotEmpty)
              Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => unawaited(_openArtist(artist)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Text(
                      artist,
                      style: RondoText.body.copyWith(
                        fontSize: 16,
                        height: 1.4,
                        color: p.text,
                      ),
                    ),
                  ),
                ),
              )
            else
              const SizedBox(height: 5),
            for (final line in details)
              Text(
                line,
                style: RondoText.caption.copyWith(height: 1.5, color: p.muted),
              ),
          ],
        ),
      ),
    );
  }

  /// The album only knows its artist's name; the page is looked up.
  Future<void> _openArtist(String name) async {
    if (_openingArtist) return;
    _openingArtist = true;
    try {
      final found = await artistPageNamed(
        ref.read(mediaServerClientProvider),
        ref.read(catalogSourceProvider(album.source)),
        name,
      );
      if (!mounted) return;
      if (found.owned == null && found.catalog == null) {
        return _say(S.of(context).noPageFor(name));
      }
      unawaited(
        context.pushNamed(
          branchAwareName(
            context,
            found.owned != null ? Routes.artist : Routes.catalogArtist,
          ),
          extra: {'artist': found.owned ?? found.catalog},
        ),
      );
    } on Object {
      if (mounted) _say(S.of(context).checkConnection);
    } finally {
      _openingArtist = false;
    }
  }

  void _say(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  List<Widget> _songs(S s, AppPalette p, List<CatalogTrack> tracks) {
    if (detail.hasError) {
      return [
        SliverToBoxAdapter(
          child: SizedBox(
            height: 260,
            child: StateMessage(
              horizontalPadding: 20,
              icon: RondoIcons.album,
              title: s.albumDidntLoad,
              message: s.checkConnection,
              isError: true,
              actionLabel: s.tryAgain,
              onAction: () => ref.invalidate(catalogAlbumProvider(album.key)),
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
    final barSong = octo
        ? ref.watch(barSongProvider.select((song) => song?.id))
        : null;
    final barPlaying = octo && ref.watch(barPlayingProvider);
    final how = octo
        ? s.playedThroughOcto
        : previews && tracks.any((track) => track.hasPreview)
        ? s.previewsOnly
        : null;
    final discs = _CatalogAlbumPageState._discSections(tracks);
    return [
      SliverToBoxAdapter(
        child: Container(
          margin: const EdgeInsets.fromLTRB(20, 22, 20, 0),
          padding: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: p.divider)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Semantics(
                  header: true,
                  child: Text(
                    s.songs,
                    style: RondoText.rowTitle.copyWith(
                      fontSize: 17,
                      color: p.text,
                    ),
                  ),
                ),
              ),
              if (how != null)
                Flexible(
                  flex: 2,
                  child: Text(
                    how,
                    textAlign: TextAlign.end,
                    style: RondoText.caption.copyWith(
                      fontSize: 14,
                      color: p.muted,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      if (detail.isLoading)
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
      for (final disc in discs) ...[
        if (discs.length > 1)
          SliverToBoxAdapter(
            child: DiscHeader(
              title: disc.disc != null ? s.discNumber(disc.disc!) : s.discOther,
              fontSize: 16,
              edgePadding: 20,
            ),
          ),
        SliverList.builder(
          itemCount: disc.tracks.length,
          itemBuilder: (context, index) {
            final track = disc.tracks[index];
            final songId = ids?[track.key];
            final current = octo
                ? songId != null && songId == barSong
                : preview.track == track.key;
            void play() => unawaited(
              octo
                  ? ref
                        .read(externalPlaybackProvider.notifier)
                        .play(detail.requireValue!, track)
                  : ref.read(catalogPreviewProvider.notifier).toggle(track),
            );
            return _MobileTrackRow(
              track: track,
              songId: songId,
              position: track.trackNumber ?? index + 1,
              current: current,
              playing: current && (!octo || barPlaying),
              loading:
                  (current && !octo && preview.loading) ||
                  lookingUp == track.key,
              owned: library != null && !library.isExternal(track.key),
              full: octo,
              onPlay: octo || (previews && track.hasPreview) ? play : null,
              onToggle: octo && current
                  ? () => unawaited(ref.read(barControlsProvider).togglePlay())
                  : null,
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
            );
          },
        ),
      ],
    ];
  }
}

/// One song of a browsed album: number, title, length, and a play button when
/// it can play.
class _MobileTrackRow extends StatelessWidget {
  const _MobileTrackRow({
    required this.track,
    required this.position,
    required this.current,
    required this.playing,
    required this.loading,
    required this.owned,
    required this.full,
    this.onPlay,
    this.onToggle,
    this.onMenu,
    this.songId,
  });

  final CatalogTrack track;
  final int position;

  /// It is what plays, or is paused.
  final bool current;
  final bool playing;
  final bool loading;

  /// The library has it already.
  final bool owned;

  /// Plays whole, not as a preview.
  final bool full;
  final VoidCallback? onPlay;

  /// Pauses and resumes the song that plays whole.
  final VoidCallback? onToggle;
  final VoidCallback? onMenu;
  final String? songId;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final color = current ? p.accent : p.text;
    final press = onToggle ?? onPlay;
    return InkWell(
      onTap: onPlay,
      onLongPress: onMenu,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 8),
          child: Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 22),
                child: current
                    ? RondoIcon(
                        RondoIcons.chart,
                        size: 20,
                        color: p.accent,
                        semanticLabel: s.playingNow,
                      )
                    : Text(
                        '$position',
                        style: RondoText.body.copyWith(
                          fontSize: 15,
                          color: p.muted,
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RondoText.menuRow.copyWith(color: color),
                ),
              ),
              if (songId case final id?) SongDownloadMark(songId: id),
              if (owned)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: RondoIcon(
                    RondoIcons.checkCircle,
                    size: 16,
                    color: p.muted,
                    semanticLabel: s.inYourLibrary,
                  ),
                ),
              if (track.duration > Duration.zero)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(
                    trackTime(track.duration),
                    style: RondoText.label.copyWith(
                      fontWeight: FontWeight.w400,
                      color: p.muted,
                    ),
                  ),
                ),
              if (loading)
                const SizedBox.square(
                  dimension: 48,
                  child: Center(child: WaitingRing(size: 20)),
                )
              else if (press != null)
                RondoIconButton(
                  icon: playing ? RondoIcons.pause : RondoIcons.play,
                  label: playing
                      ? (full ? s.pause : s.stopPreviewNamed(track.title))
                      : full
                      ? s.playNamed(track.title)
                      : s.previewNamed(track.title),
                  size: 20,
                  color: p.text,
                  onPressed: press,
                )
              else
                const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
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
  Widget build(BuildContext context, WidgetRef ref) => RondoIconButton(
    icon: RondoIcons.more,
    label: S.of(context).optionsFor(album.title),
    color: AppPalette.from(context).text,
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
