import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/album/album_page.dart';
import 'package:jplayer/src/presentation/pages/album/missing_track_row.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/color_scheme_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

mixin AlbumPageState<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  LibraryItem get album;
  AlbumPageKeys? get testKeys;
  double get edgePadding;
  double get navTitleFontSize;
  double get discHeaderFontSize;
  double get sectionTitleFontSize;
  Color? get playingRowColor => null;

  final GlobalKey titleKey = GlobalKey(debugLabel: 'title');
  final ScrollController scrollController = ScrollController();
  final ValueNotifier<String?> playingSongId = ValueNotifier<String?>(null);
  List<LibraryItem> songs = [];
  bool isLoadingSongs = true;
  bool loadFailed = false;
  String? description;
  bool descriptionExpanded = false;
  late bool isFavorite;
  late int albumRating;
  late List<String> genres;
  late final ImageService imageService;

  /// Set while the album is shown whole, with the songs the library lacks
  /// looked up in MusicBrainz or Deezer. The choice is remembered: albums
  /// keep opening whole until "Show only my songs".
  LibraryAlbumKey? get fullAlbumKey {
    if (!ref.read(settingProvider(AppSetting.showFullAlbums)) ||
        isLoadingSongs ||
        !_canShowFullAlbum) {
      return null;
    }
    return libraryAlbumKey(album, songCount: songs.length);
  }

  bool get _canShowFullAlbum =>
      !ref.read(isOfflineProvider) &&
      ref.read(installedCatalogSourcesProvider).isNotEmpty;
  late ThemeData theme;
  late DeviceType device;

  ImageProvider get albumCover => imageService.itemImage(album);

  @override
  void initState() {
    super.initState();
    isFavorite = album.userData.isFavorite;
    albumRating = album.userData.rating;
    genres = album.genres;
    description = album.overview;
    imageService = ref.read(imageServiceProvider);
    unawaited(_loadSongs());
    unawaited(_loadDescription());
    playingSongId.value = ref.read(barSongProvider)?.id;
    // Songs whose files were just deleted leave at once; the server forgets
    // them at its next scan.
    ref.listenManual<Set<String>>(deletedServerSongsProvider, (_, deleted) {
      if (!mounted || !songs.any((song) => deleted.contains(song.id))) return;
      setState(() {
        songs = [
          for (final song in songs)
            if (!deleted.contains(song.id)) song,
        ];
      });
    });
    ref.listenManual<String?>(barSongProvider.select((song) => song?.id), (
      _,
      songId,
    ) {
      if (!mounted) return;
      playingSongId.value = songId;
      ref.read(imageSchemeProvider.notifier).state = imageService.itemImage(
        album,
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    theme = Theme.of(context);
    device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
  }

  @override
  void dispose() {
    scrollController.dispose();
    playingSongId.dispose();
    super.dispose();
  }

  void showOfflineSnackBar() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Not available offline')),
    );
  }

  Future<void> _loadSongs() async {
    var downloaded = const <DownloadedSong>[];
    try {
      downloaded = await ref
          .read(downloadDatabaseProvider)
          .getDownloadedSongs(album.id);
    } on Object catch (error) {
      debugPrint('[AlbumPage] could not read downloaded songs: $error');
    }
    if (!mounted) return;

    if (downloaded.isNotEmpty) {
      setState(() {
        songs = _sortedByIndex(downloaded.map((s) => s.item).toList());
        isLoadingSongs = false;
      });
    }

    await _getSongs(silent: downloaded.isNotEmpty);
  }

  Future<void> _getSongs({bool silent = true}) async {
    if (ref.read(isOfflineProvider)) {
      if (mounted) {
        setState(() {
          isLoadingSongs = false;
          if (!silent) loadFailed = true;
        });
      }
      return;
    }

    try {
      final response = await ref
          .read(mediaServerClientProvider)
          .getSongs(album.id);
      if (!mounted) return;
      setState(() {
        songs = _sortedByIndex(response.items);
        isLoadingSongs = false;
        loadFailed = false;
      });
    } on Object catch (error) {
      debugPrint('[AlbumPage] could not load songs: $error');
      unawaited(ref.read(connectivityProvider.notifier).refresh());
      if (!mounted) return;
      setState(() {
        isLoadingSongs = false;
        if (!silent) loadFailed = true;
      });
    }
  }

  Future<void> _loadDescription() async {
    if (ref.read(isOfflineProvider)) return;
    final LibraryItem fresh;
    try {
      fresh = await ref
          .read(mediaServerClientProvider)
          .getItem(album.id, kind: ItemKind.album);
    } on Object {
      return;
    }
    unawaited(ref.read(downloadDatabaseProvider).updateDownloadedAlbum(fresh));
    final text = fresh.overview?.trim();
    if (!mounted) return;
    setState(() {
      albumRating = fresh.userData.rating;
      if (fresh.genres.isNotEmpty) genres = fresh.genres;
      if (text != null && text.isNotEmpty) description = text;
    });
  }

  List<LibraryItem> _sortedByIndex(List<LibraryItem> items) =>
      [...items]..sort(LibraryItem.compareAlbumOrder);

  List<Widget> contentSlivers() => [
    if (songs.isEmpty)
      SliverToBoxAdapter(child: _songsPlaceholder())
    else
      ..._songSlivers(),
    ..._descriptionSlivers(),
    ..._moreFromArtistSlivers(),
    ..._suggestedAlbumsSlivers(),
  ];

  List<Widget> _songSlivers() {
    ref.watch(settingProvider(AppSetting.showFullAlbums));
    if (fullAlbumKey case final key?) {
      final full = ref.watch(fullAlbumProvider(key));
      if (full.valueOrNull case final detail?) {
        return _fullAlbumSlivers(detail);
      }
      return [
        SliverToBoxAdapter(
          child: _fullAlbumNotice(
            loading: full.isLoading,
            text: full.isLoading
                ? 'Looking up the full album…'
                : 'Could not find this album on MusicBrainz or Deezer.',
          ),
        ),
        ..._librarySongSlivers(),
      ];
    }
    return _librarySongSlivers();
  }

  List<Widget> _librarySongSlivers() {
    final sections = discSections(songs);
    final showHeaders = sections.length > 1;
    return [
      for (final section in sections) ...[
        if (showHeaders) SliverToBoxAdapter(child: _discHeader(section)),
        SliverList.builder(
          itemBuilder: (context, index) =>
              _songRow(section.songs[index], index + 1),
          itemCount: section.songs.length,
        ),
      ],
    ];
  }

  Widget _songRow(LibraryItem song, int position) => ValueListenableBuilder(
    valueListenable: playingSongId,
    builder: (context, songId, other) => SongRowView(
      song: song,
      isPlaying: song.id == songId,
      onTap: (song) => ref
          .read(playbackProvider.notifier)
          .play(song, songs, album, sourceId: album.id),
      position: position,
      edgePadding: edgePadding,
      playingColor: playingRowColor,
      onLikePressed: onSongLikePressed,
      onRatingChanged: _onSongRated,
      optionsBuilder: (context) => contextMenuActions(
        context,
        ref,
        song,
        scope: ContextMenuScope.albumPage,
        onLike: onSongLikePressed,
      ),
    ),
  );

  /// The "Show full album" entry of the album's menu, or "Show only my
  /// songs" while it is shown whole. None offline or without a catalogue.
  ContextMenuAction? fullAlbumAction() {
    final showing = ref.read(settingProvider(AppSetting.showFullAlbums));
    if (!showing && !_canShowFullAlbum) return null;
    return ContextMenuAction(
      entry: ContextMenuEntry.showFullAlbum,
      icon: const Icon(Icons.library_music_outlined),
      label: Text(showing ? 'Show only my songs' : 'Show full album'),
      run: () async {
        ref
            .read(appSettingsProvider.notifier)
            .setEnabled(AppSetting.showFullAlbums, value: !showing);
      },
    );
  }

  /// "Download missing songs to server": has the server fetch the songs of
  /// the album the library lacks, for Lidarr to pick up. Only with Lidarr
  /// connected and Octo set up.
  ContextMenuAction? downloadMissingAction() {
    if (!ref.read(serverFilesVisibleProvider) ||
        !ref.read(octoProvider).isReady ||
        ref.read(isOfflineProvider) ||
        ref.read(installedCatalogSourcesProvider).isEmpty) {
      return null;
    }
    return ContextMenuAction(
      entry: ContextMenuEntry.downloadToServer,
      icon: const Icon(Icons.cloud_download_outlined),
      label: const Text('Download missing songs to server'),
      run: _downloadMissing,
    );
  }

  Future<void> _downloadMissing() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    void say(String text) => messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
    final key = fullAlbumKey ?? libraryAlbumKey(album, songCount: songs.length);
    say('Looking up the full album…');
    final watch = ref.listenManual(fullAlbumProvider(key), (_, _) {});
    final CatalogAlbumDetail? detail;
    try {
      detail = await ref.read(fullAlbumProvider(key).future);
    } on Object {
      return say('Could not look up "${album.name}"');
    } finally {
      watch.close();
    }
    if (detail == null) {
      return say('Could not find this album on MusicBrainz or Deezer');
    }
    final items = await ref
        .read(externalPlaybackProvider.notifier)
        .albumItems(detail);
    final missing = [
      for (final item in items)
        if (item.octoExternal) item,
    ];
    if (missing.isEmpty) {
      // albumItems has said why when nothing could be found.
      if (items.isNotEmpty) say('You already have every song of this album');
      return;
    }
    final result = await ref.read(serverFilesProvider).downloadSongs(missing);
    say(
      result.started > 0
          ? serverDownloadMessage(result.started, failed: result.failed)
          : 'Could not download the missing songs to the server',
    );
  }

  Widget _fullAlbumNotice({required String text, bool loading = false}) {
    final p = AppPalette.from(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(edgePadding, 8, edgePadding, 8),
      child: Row(
        children: [
          if (loading) ...[
            SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: p.accent,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              text,
              style: RondoText.body.copyWith(fontSize: 13, color: p.muted),
            ),
          ),
        ],
      ),
    );
  }

  /// Every song of the album in the catalogue's order, the ones the library
  /// lacks among them; songs only the library lists follow.
  List<Widget> _fullAlbumSlivers(CatalogAlbumDetail detail) {
    final rows = fullAlbumRows(detail, songs);
    final missing = rows.where((row) => row.song == null).length;
    final listed = rows.where((row) => row.track != null).length;
    final byDisc = <int?, List<FullAlbumRow>>{};
    final extra = <FullAlbumRow>[];
    for (final row in rows) {
      if (row.track case final track?) {
        byDisc.putIfAbsent(track.discNumber, () => []).add(row);
      } else {
        extra.add(row);
      }
    }
    final showHeaders = byDisc.length > 1;
    final source = detail.album.source == MusicBrainzCatalogSource.sourceId
        ? 'MusicBrainz'
        : 'Deezer';
    return [
      SliverToBoxAdapter(
        child: _fullAlbumNotice(
          text: missing == 0
              ? 'You have all $listed songs ($source).'
              : '${listed - missing} of $listed songs in your library '
                    '($source).',
        ),
      ),
      for (final MapEntry(key: disc, value: discRows) in byDisc.entries) ...[
        if (showHeaders)
          SliverToBoxAdapter(
            child: DiscHeader(
              title: disc != null ? 'Disc $disc' : 'Other',
              fontSize: discHeaderFontSize,
              edgePadding: edgePadding,
            ),
          ),
        SliverList.builder(
          itemCount: discRows.length,
          itemBuilder: (context, index) {
            final row = discRows[index];
            final track = row.track!;
            final position = track.trackNumber ?? index + 1;
            if (row.song case final song?) return _songRow(song, position);
            return _missingRow(detail, track, position);
          },
        ),
      ],
      if (extra.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: DiscHeader(
            title: 'Also in your library',
            fontSize: discHeaderFontSize,
            edgePadding: edgePadding,
          ),
        ),
        SliverList.builder(
          itemCount: extra.length,
          itemBuilder: (context, index) =>
              _songRow(extra[index].song!, index + 1),
        ),
      ],
    ];
  }

  Widget _missingRow(
    CatalogAlbumDetail detail,
    CatalogTrack track,
    int position,
  ) {
    final octo = ref.watch(octoProvider.select((octo) => octo.isReady));
    final previews = ref.watch(settingProvider(AppSetting.catalogPreviews));
    final preview = ref.watch(catalogPreviewProvider);
    final lookingUp = ref.watch(externalPlaybackProvider);
    return MissingTrackRow(
      track: track,
      position: position,
      edgePadding: edgePadding,
      fullPlayback: octo,
      status: lookingUp == track.key
          ? MissingTrackStatus.loading
          : preview.track != track.key
          ? MissingTrackStatus.idle
          : preview.loading
          ? MissingTrackStatus.loading
          : MissingTrackStatus.playing,
      onTap: octo
          ? () => unawaited(
              ref.read(externalPlaybackProvider.notifier).play(detail, track),
            )
          : previews && track.hasPreview
          ? () => unawaited(
              ref.read(catalogPreviewProvider.notifier).toggle(track),
            )
          : null,
    );
  }

  Widget _discHeader(DiscSection section) {
    final coverArt = section.coverArt;
    final headerColor = theme.colorScheme.onSurface.withValues(alpha: 0.8);
    return DiscHeader(
      title:
          section.title ??
          (section.discNumber != null ? 'Disc ${section.discNumber}' : 'Other'),
      fontSize: discHeaderFontSize,
      edgePadding: edgePadding,
      leading: coverArt != null && coverArt != album.images.primary
          ? ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image(
                image: _discCoverImage(coverArt),
                width: 32,
                height: 32,
                fit: BoxFit.cover,
              ),
            )
          : null,
      trailing: HoverIconButton(
        icon: const Icon(Icons.play_arrow_outlined),
        tooltip: 'Play disc',
        color: headerColor,
        onPressed: () => _playDisc(section),
      ),
    );
  }

  ImageProvider _discCoverImage(String coverArt) => imageService.itemImage(
    LibraryItem(
      id: coverArt,
      name: '',
      kind: ItemKind.album,
      images: ImageRefs(primary: coverArt),
    ),
    size: 64,
  );

  Future<void> _playDisc(DiscSection section) async {
    final first = section.songs.firstOrNull;
    if (first == null) return;
    await ref
        .read(playbackProvider.notifier)
        .play(first, section.songs, album, sourceId: album.id);
  }

  Widget _songsPlaceholder() {
    if (isLoadingSongs) {
      return SongRowsShimmer(
        device: device,
        count: 6,
        edgePadding: edgePadding,
      );
    }

    if (!loadFailed && !ref.watch(isOfflineProvider)) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: Text('No songs in this album')),
      );
    }

    return OfflineNotice(
      message: ref.watch(isOfflineProvider)
          ? "You're offline and this album isn't downloaded."
          : 'Could not load this album.',
    );
  }

  Widget albumArtists(TextStyle style) {
    final artists = album.albumArtists;
    if (artists.isEmpty) {
      return Text(album.albumArtist ?? '', style: style);
    }
    return Wrap(
      children: artists.indexed.map((entry) {
        final (index, a) = entry;
        final link = ClickableWidget(
          onPressed: () async {
            final item = await ref
                .read(mediaServerClientProvider)
                .getItem(a.id, kind: ItemKind.artist);
            if (!mounted) return;
            await context.pushNamed(
              branchAwareName(context, Routes.artist),
              extra: {'artist': item},
            );
          },
          textStyle: style,
          child: Text(a.name),
        );
        if (index == artists.length - 1) return link;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            link,
            Text(', ', style: style),
          ],
        );
      }).toList(),
    );
  }

  Widget albumGenres(TextStyle style) {
    if (genres.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        genres.join(', '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.normal,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        ),
      ),
    );
  }

  Widget albumDetails() => AlbumDetailsRow(
    duration: album.duration,
    songCount: songs.length,
    year: album.productionYear,
  );

  Widget resumeAlbumButton() => ResumeSetButton(item: album);

  Widget playAlbumButton() => PlayButton(
    isLoading: ref.watch(setPlaybackProvider) == album.id,
    onPressed: onPlayAlbumPressed,
  );

  Future<void> onPlayAlbumPressed() async {
    try {
      final result = await ref
          .read(setPlaybackProvider.notifier)
          .playAlbum(album);
      if (result == SetPlaybackResult.empty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Nothing to play in "${album.name}"')),
        );
      }
    } on Object catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start playing "${album.name}"')),
        );
      }
    }
  }

  Widget likeAlbumButton() => IconButton(
    onPressed: onLikeAlbumPressed,
    tooltip: isFavorite ? 'Remove from favourites' : 'Add to favourites',
    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
    padding: EdgeInsets.zero,
    icon: RondoIcon(
      isFavorite ? RondoIcons.heartFilled : RondoIcons.heart,
      size: 22,
      color: isFavorite
          ? AppPalette.from(context).accent
          : AppPalette.from(context).text,
    ),
  );

  Widget albumRatingStars({
    required double size,
    required double spacing,
    EdgeInsets padding = const EdgeInsets.only(left: 10),
  }) {
    if (!ref.watch(ratingsEnabledProvider)) return const SizedBox.shrink();
    final isOffline = ref.watch(isOfflineProvider);
    return Padding(
      padding: padding,
      child: RatingStars(
        rating: albumRating,
        size: size,
        spacing: spacing,
        color: theme.colorScheme.primary,
        emptyColor: theme.colorScheme.onSurface.withValues(alpha: 0.35),
        onChanged: isOffline ? null : _onRateAlbum,
      ),
    );
  }

  Future<void> _onRateAlbum(int rating) async {
    if (ref.read(isOfflineProvider)) {
      showOfflineSnackBar();
      return;
    }
    final previous = albumRating;
    setState(() => albumRating = rating);
    try {
      await rateItem(ref, album, rating);
    } on Object {
      if (mounted) setState(() => albumRating = previous);
      showOfflineSnackBar();
    }
  }

  Future<void> onLikeAlbumPressed() async {
    if (ref.read(isOfflineProvider)) {
      showOfflineSnackBar();
      return;
    }
    final next = !isFavorite;
    setState(() => isFavorite = next);
    try {
      await ref
          .read(mediaServerClientProvider)
          .setFavorite(album.id, favorite: next);
      ref.read(favouritesChangedProvider.notifier).state++;
    } on Object {
      if (mounted) setState(() => isFavorite = !next);
      showOfflineSnackBar();
      return;
    }
    ref.invalidate(favouriteAlbumsProvider);
  }

  Widget downloadAlbumButton() => CollectionDownloadButton(
    item: album,
    songs: () async => songs,
    songsKey: songs,
    testKeys: switch (testKeys) {
      final keys? => CollectionDownloadButtonKeys(
        download: keys.downloadButton,
        delete: keys.deleteButton,
        confirmationDialog: keys.confirmationDialog,
      ),
      null => null,
    },
  );

  MoreFromArtistKey? get _moreFromArtistKey {
    final artist = album.albumArtists.firstOrNull;
    if (artist == null) return null;
    return (artistId: artist.id, albumId: album.id);
  }

  List<Widget> _descriptionSlivers() {
    final text = description?.trim();
    if (text == null || text.isEmpty) return const [];
    return [
      SliverToBoxAdapter(
        child: SectionHeading(
          label: 'About',
          fontSize: sectionTitleFontSize,
          padding: EdgeInsets.only(
            left: edgePadding,
            right: edgePadding,
            top: 24,
            bottom: 12,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: edgePadding),
          child: _descriptionText(text),
        ),
      ),
    ];
  }

  Widget _descriptionText(String text) {
    final style = TextStyle(
      fontSize: 14,
      height: 1.4,
      color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
    );
    const collapsedLines = 4;
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: collapsedLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: Text(
                text,
                maxLines: descriptionExpanded ? null : collapsedLines,
                overflow: descriptionExpanded
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
                style: style,
              ),
            ),
            if (overflows)
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(
                    () => descriptionExpanded = !descriptionExpanded,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      descriptionExpanded ? 'Show less' : 'Read more',
                      style: style.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  List<Widget> _moreFromArtistSlivers() {
    final key = _moreFromArtistKey;
    if (key == null) return const [];
    final albums = ref.watch(moreFromArtistProvider(key)).valueOrNull;
    if (albums == null || albums.isEmpty) return const [];
    return _albumRowSlivers(
      title: 'More from ${album.albumArtists.first.name}',
      albums: albums,
      onLike: _onMoreFromArtistLikePressed,
    );
  }

  List<Widget> _suggestedAlbumsSlivers() {
    final albums = ref.watch(similarAlbumsProvider(album.id)).valueOrNull;
    if (albums == null || albums.isEmpty) return const [];
    return _albumRowSlivers(
      title: 'You may also like',
      albums: albums,
      onLike: _onSuggestedAlbumLikePressed,
    );
  }

  List<Widget> _albumRowSlivers({
    required String title,
    required List<LibraryItem> albums,
    required Future<void> Function(LibraryItem) onLike,
  }) {
    final cardWidth = AlbumCardMetrics.width(device);
    final cardHeight = AlbumCardMetrics.height(cardWidth);

    return [
      SliverToBoxAdapter(
        child: SectionHeading(
          label: title,
          fontSize: sectionTitleFontSize,
          padding: EdgeInsets.only(
            left: edgePadding,
            right: edgePadding,
            top: 24,
            bottom: 12,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(
          height: cardHeight,
          child: HorizontalScrollRegion(
            controlsHeight: cardWidth,
            controlsInset: edgePadding / 2,
            builder: (context, controller) => ListView.separated(
              controller: controller,
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.only(
                left: edgePadding,
                right: edgePadding,
                bottom: 16,
              ),
              itemBuilder: (context, index) => SizedBox(
                width: cardWidth,
                child: AlbumView(
                  album: albums[index],
                  optionsBuilder: (context) => contextMenuActions(
                    context,
                    ref,
                    albums[index],
                    scope: ContextMenuScope.browse,
                    onLike: onLike,
                  ),
                  onTap: (album) => context.pushNamed(
                    branchAwareName(context, Routes.album),
                    extra: {'album': album},
                  ),
                  onPlayPressed: (album) =>
                      ref.read(setPlaybackProvider.notifier).playAlbum(album),
                ),
              ),
              separatorBuilder: (context, index) =>
                  SizedBox(width: AlbumCardMetrics.crossAxisSpacing(device)),
              itemCount: albums.length,
            ),
          ),
        ),
      ),
    ];
  }

  Future<void> _onSuggestedAlbumLikePressed(LibraryItem album) async {
    await toggleFavourite(ref, album);
    ref.invalidate(similarAlbumsProvider(this.album.id));
  }

  Future<void> _onMoreFromArtistLikePressed(LibraryItem album) async {
    await toggleFavourite(ref, album);
    final key = _moreFromArtistKey;
    if (key != null) ref.invalidate(moreFromArtistProvider(key));
  }

  Future<void> onSongLikePressed(LibraryItem song) async {
    if (ref.read(isOfflineProvider)) {
      showOfflineSnackBar();
      return;
    }
    try {
      await ref
          .read(mediaServerClientProvider)
          .setFavorite(song.id, favorite: !song.userData.isFavorite);
      ref.read(favouritesChangedProvider.notifier).state++;
    } on Object {
      showOfflineSnackBar();
      return;
    }
    ref.invalidate(favouriteSongsProvider);
    unawaited(_getSongs());
  }

  Future<void> _onSongRated(LibraryItem song, int rating) async {
    if (ref.read(isOfflineProvider)) {
      showOfflineSnackBar();
      return;
    }
    try {
      await rateItem(ref, song, rating);
    } on Object {
      showOfflineSnackBar();
      rethrow;
    }
    unawaited(_getSongs());
  }
}
