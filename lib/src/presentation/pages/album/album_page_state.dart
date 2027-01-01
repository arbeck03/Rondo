import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/domain/providers/save_later_provider.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/image_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/album/album_page.dart';
import 'package:jplayer/src/presentation/pages/album/missing_track_row.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/utils/open_artist.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/cover_row.dart';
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

  /// The colours of the cover behind the top of the page, when "Tint album
  /// pages" is on.
  Widget tinted({required Widget child}) {
    final p = AppPalette.from(context);
    final uri = ref.watch(settingProvider(AppSetting.albumArtTint))
        ? imageService.itemUri(album)
        : null;
    final cover = uri == null
        ? null
        : ref.watch(artworkEdgeColorProvider(uri)).valueOrNull;
    if (cover == null) return child;
    final tint = AppColors.from(context).coverTint(cover);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.55],
          colors: [Color.lerp(p.background, tint, 0.6)!, p.background],
        ),
      ),
      child: child,
    );
  }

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
      SnackBar(content: Text(S.of(context).notSavedOnServer)),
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
    builder: (context, songId, other) =>
        songRow(song, position, current: song.id == songId),
  );

  /// One song of the library; a phone draws its own.
  Widget songRow(LibraryItem song, int position, {required bool current}) =>
      SongRowView(
        song: song,
        isPlaying: current,
        onTap: playSong,
        position: position,
        edgePadding: edgePadding,
        onLikePressed: onSongLikePressed,
        onRatingChanged: _onSongRated,
        optionsBuilder: (context) => songActions(context, song),
      );

  void playSong(LibraryItem song) => unawaited(
    ref
        .read(playbackProvider.notifier)
        .play(song, songs, album, sourceId: album.id),
  );

  List<ContextMenuAction> songActions(BuildContext context, LibraryItem song) =>
      contextMenuActions(
        context,
        ref,
        song,
        scope: ContextMenuScope.albumPage,
        onLike: onSongLikePressed,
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
            const WaitingRing(size: 14),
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
              title: disc != null
                  ? S.of(context).discNumber(disc)
                  : S.of(context).discOther,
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
            title: S.of(context).alsoInLibrary,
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
    return missingRow(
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

  /// One song the library lacks; a phone draws its own.
  Widget missingRow({
    required CatalogTrack track,
    required int position,
    required double edgePadding,
    required bool fullPlayback,
    required MissingTrackStatus status,
    required VoidCallback? onTap,
  }) => MissingTrackRow(
    track: track,
    position: position,
    edgePadding: edgePadding,
    fullPlayback: fullPlayback,
    status: status,
    onTap: onTap,
  );

  Widget _discHeader(DiscSection section) {
    final coverArt = section.coverArt;
    return DiscHeader(
      title:
          section.title ??
          (switch (section.discNumber) {
            final number? => S.of(context).discNumber(number),
            null => S.of(context).discOther,
          }),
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
      trailing: RondoIconButton(
        icon: RondoIcons.playOutline,
        label: S.of(context).playDisc,
        size: 20,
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
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: StateMessage(
          icon: RondoIcons.album,
          title: S.of(context).noSongsInAlbum,
        ),
      );
    }

    return troubleBody();
  }

  /// Nothing of the album can be shown, not even its songs.
  bool get inTrouble =>
      songs.isEmpty &&
      !isLoadingSongs &&
      (loadFailed || ref.watch(isOfflineProvider));

  /// `NotSaved` without a connection, else what went wrong.
  Widget troubleBody() {
    if (!ref.watch(isOfflineProvider)) {
      return LoadTrouble(onRetry: () => unawaited(_getSongs(silent: false)));
    }
    final s = S.of(context);
    final waits = ref.watch(saveLaterProvider).containsKey(album.id);
    final later = ref.read(saveLaterProvider.notifier);
    return PageState(
      art: Opacity(
        opacity: 0.55,
        child: CoverArt(
          size: 150,
          radius: 14,
          image: imageService.itemImageOrNull(album),
        ),
      ),
      title: s.onYourServer,
      message: waits
          ? s.onYourServerWaiting(album.name)
          : s.onYourServerText(album.name),
      actions: [
        if (waits)
          SecondaryButton(
            label: s.dontSave,
            onPressed: () => unawaited(later.remove(album.id)),
          )
        else
          PrimaryButton(
            icon: RondoIcons.download,
            label: s.saveWhenHome,
            expand: false,
            onPressed: () => unawaited(later.add(album)),
          ),
        SecondaryButton(
          label: s.somethingElse,
          onPressed: () => context.goNamed(Routes.downloads.name),
        ),
      ],
    );
  }

  Widget albumArtists(TextStyle style) {
    final artists = album.albumArtists;
    if (artists.isEmpty) {
      final fallbackName = (album.albumArtist ?? '').trim();
      if (fallbackName.isEmpty) return Text('', style: style);
      return ClickableWidget(
        onPressed: () => unawaited(
          openArtistProfile(context, ref, artistName: fallbackName),
        ),
        textStyle: style,
        child: Text(fallbackName),
      );
    }
    return Wrap(
      // A name wider than the page goes on in the next line.
      children: artists.indexed.map((entry) {
        final (index, a) = entry;
        final link = ClickableWidget(
          onPressed: () => unawaited(
            openArtistProfile(
              context,
              ref,
              artistId: a.id,
              artistName: a.name,
            ),
          ),
          textStyle: style,
          child: Text(a.name),
        );
        if (index == artists.length - 1) return link;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: link),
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
        style: style,
      ),
    );
  }

  Duration get albumLength => album.duration > Duration.zero
      ? album.duration
      : songs.fold(Duration.zero, (sum, song) => sum + song.duration);

  /// "10 songs, 42 min, 2024".
  Widget albumDetails() {
    final s = S.of(context);
    final length = albumLength;
    return Text(
      [
        if (songs.isNotEmpty) s.songCount(songs.length),
        ?lengthLabel(s, length),
        if (album.productionYear case final year? when year > 0) '$year',
      ].join(', '),
      style: RondoText.body.copyWith(color: AppPalette.from(context).muted),
    );
  }

  Widget resumeAlbumButton() => ResumeSetButton(item: album);

  /// Play and Shuffle, with the download beside them.
  Widget albumButtons() {
    final s = S.of(context);
    final busy = ref.watch(setPlaybackProvider) == album.id;
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: ButtonPair(
            first: PrimaryButton(
              label: s.play,
              icon: RondoIcons.play,
              busy: busy,
              onPressed: () => unawaited(onPlayAlbumPressed()),
            ),
            second: SecondaryButton(
              label: s.shuffle,
              icon: RondoIcons.shuffle,
              expand: true,
              onPressed: busy ? null : shuffleAlbum,
            ),
          ),
        ),
        downloadAlbumButton(),
      ],
    );
  }

  void shuffleAlbum() {
    final playback = ref.read(setPlaybackProvider.notifier);
    playback
        .shufflePlay(
          album,
          () async => songs.isEmpty ? playback.albumSongs(album.id) : songs,
        )
        .ignore();
  }

  /// What the menu of the album starts with.
  List<ContextMenuAction> get firstAlbumActions => const [];

  Widget albumMenuButton() => ContextMenuButton(
    color: AppPalette.from(context).text,
    header: ContextMenuHeader(
      title: album.name,
      subtitle: album.albumArtist,
      image: albumCover,
    ),
    actionsBuilder: (context) => [
      ...firstAlbumActions,
      ?fullAlbumAction(),
      ?downloadMissingAction(),
      ...contextMenuActions(
        context,
        ref,
        album,
        scope: ContextMenuScope.albumPage,
      ),
    ],
  );

  Future<void> onPlayAlbumPressed() async {
    try {
      final result = await ref
          .read(setPlaybackProvider.notifier)
          .playAlbum(album);
      if (result == SetPlaybackResult.empty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).nothingToPlayIn(album.name))),
        );
      }
    } on Object catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).couldNotPlay(album.name))),
        );
      }
    }
  }

  Widget likeAlbumButton() {
    final s = S.of(context);
    return RondoIconButton(
      icon: isFavorite ? RondoIcons.heartFilled : RondoIcons.heart,
      label: isFavorite ? s.removeFromFavourites : s.addToFavourites,
      color: isFavorite ? AppPalette.from(context).favourite : null,
      onPressed: () => unawaited(onLikeAlbumPressed()),
    );
  }

  Widget albumRatingStars({
    required double size,
    required double spacing,
    EdgeInsets padding = const EdgeInsets.only(left: 10),
  }) {
    if (!ref.watch(ratingsEnabledProvider)) return const SizedBox.shrink();
    return Padding(
      padding: padding,
      child: RatingStars(
        rating: albumRating,
        size: size,
        spacing: spacing,
        emptyColor: AppPalette.from(context).track,
        onChanged: _onRateAlbum,
      ),
    );
  }

  Future<void> _onRateAlbum(int rating) async {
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
        child: SectionHeader(
          S.of(context).aboutArtist,
          horizontalPadding: edgePadding,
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
    final p = AppPalette.from(context);
    final style = RondoText.body.copyWith(height: 1.5, color: p.muted);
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
              TextAction(
                label: descriptionExpanded
                    ? S.of(context).readLess
                    : S.of(context).readMore,
                color: p.text,
                padding: 0,
                onPressed: () => setState(
                  () => descriptionExpanded = !descriptionExpanded,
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
      title: S.of(context).moreFrom(album.albumArtists.first.name),
      albums: albums,
      onLike: _onMoreFromArtistLikePressed,
    );
  }

  List<Widget> _suggestedAlbumsSlivers() {
    final albums = ref.watch(similarAlbumsProvider(album.id)).valueOrNull;
    if (albums == null || albums.isEmpty) return const [];
    return _albumRowSlivers(
      title: S.of(context).youMayLike,
      albums: albums,
      onLike: _onSuggestedAlbumLikePressed,
    );
  }

  List<Widget> _albumRowSlivers({
    required String title,
    required List<LibraryItem> albums,
    required Future<void> Function(LibraryItem) onLike,
  }) => [
    SliverToBoxAdapter(
      child: CoverRow(title: title, items: albums, onLike: onLike),
    ),
  ];

  Future<void> _onSuggestedAlbumLikePressed(LibraryItem album) async {
    await toggleFavourite(ref, album);
    ref.invalidate(similarAlbumsProvider(this.album.id));
  }

  Future<void> _onMoreFromArtistLikePressed(LibraryItem album) async {
    await toggleFavourite(ref, album);
    final key = _moreFromArtistKey;
    if (key != null) ref.invalidate(moreFromArtistProvider(key));
  }

  void _showSong(LibraryItem updated) {
    if (!mounted) return;
    setState(
      () => songs = [
        for (final song in songs)
          if (song.id == updated.id) updated else song,
      ],
    );
  }

  Future<void> onSongLikePressed(LibraryItem song) async {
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
    _showSong(
      song.copyWith(
        userData: song.userData.copyWith(
          isFavorite: !song.userData.isFavorite,
        ),
      ),
    );
    unawaited(_getSongs());
  }

  Future<void> _onSongRated(LibraryItem song, int rating) async {
    try {
      _showSong(await rateItem(ref, song, rating));
    } on Object {
      showOfflineSnackBar();
      rethrow;
    }
    unawaited(_getSongs());
  }
}
