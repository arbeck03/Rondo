import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/fanart_provider.dart';
import 'package:jplayer/src/domain/providers/external_playback_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/domain/providers/pins_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_parts.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Popular tracks on the artist page: columns of three, four columns.
const _popularRows = 3;
const _popularColumns = 4;
const _popularColumnGap = 12.0;

/// `Artist · info and albums`: a photo hero, the action row, what the artist
/// is about, the latest release, popular tracks from Deezer, the releases by
/// kind, and artists their fans like.
class MobileArtistPage extends ConsumerStatefulWidget {
  const MobileArtistPage({required this.artist, super.key});

  final LibraryItem artist;

  @override
  ConsumerState<MobileArtistPage> createState() => _MobileArtistPageState();
}

class _MobileArtistPageState extends ConsumerState<MobileArtistPage> {
  final _scroll = ScrollController();
  late LibraryItem _artist = widget.artist;
  var _showFullBio = false;
  var _downloading = false;

  /// Albums liked or unliked here, ahead of the next reload.
  final _albumEdits = <String, LibraryItem>{};

  LibraryArtistKey get _key => libraryArtistKey(widget.artist);

  @override
  void initState() {
    super.initState();
    unawaited(_refreshArtist());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refreshArtist() async {
    try {
      final fresh = await ref
          .read(mediaServerClientProvider)
          .getItem(widget.artist.id, kind: ItemKind.artist);
      if (mounted) setState(() => _artist = fresh);
    } on Object {
      return;
    }
  }

  List<LibraryItem> _edited(List<LibraryItem> albums) => [
    for (final album in albums) _albumEdits[album.id] ?? album,
  ];

  Future<void> _onAlbumLike(LibraryItem album) async {
    final updated = await toggleFavourite(ref, album);
    if (mounted) setState(() => _albumEdits[updated.id] = updated);
  }

  void _say(String text) => ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _play() => _playSet(
    () => ref.read(setPlaybackProvider.notifier).playArtist(widget.artist),
  );

  Future<void> _shuffle() {
    final notifier = ref.read(setPlaybackProvider.notifier);
    return _playSet(
      () => notifier.shufflePlay(
        widget.artist,
        () => notifier.artistSongs(widget.artist.id),
      ),
    );
  }

  Future<void> _playSet(Future<SetPlaybackResult> Function() play) async {
    try {
      if (await play() == SetPlaybackResult.empty) {
        _say('Nothing to play by "${widget.artist.name}"');
      }
    } on Object {
      _say('Could not start playing "${widget.artist.name}"');
    }
  }

  Future<void> _toggleFavourite() async {
    try {
      final updated = await toggleFavourite(ref, _artist);
      if (mounted) setState(() => _artist = updated);
    } on Object {
      _say('Could not update "${_artist.name}"');
    }
  }

  ContextMenuAction? _menuAction(ContextMenuEntry entry) => contextMenuActions(
    context,
    ref,
    _artist,
    scope: ContextMenuScope.browse,
  ).firstWhereOrNull((action) => action.entry == entry);

  Future<void> _instantMix() async => _menuAction(
    ContextMenuEntry.instantMix,
  )?.run?.call();

  /// Downloads every release of the artist that isn't downloaded yet.
  Future<void> _downloadAll() async {
    if (ref.read(isOfflineProvider)) {
      return _say('Downloads need a connection to the server');
    }
    final albums = ref.read(artistAlbumsProvider(widget.artist.id)).valueOrNull;
    if (albums == null || albums.isEmpty) return;
    final database = ref.read(downloadDatabaseProvider);
    final missing = [
      for (final album in albums)
        if (!await database.isAlbumDownloaded(album.id)) album,
    ];
    if (!mounted) return;
    if (missing.isEmpty) {
      return _say('Every release of ${widget.artist.name} is downloaded');
    }
    final ok = await showConfirmDialog(
      context,
      title: 'Download ${widget.artist.name}?',
      message: missing.length == 1
          ? '"${missing.single.name}" will be saved on this phone.'
          : '${missing.length} releases will be saved on this phone.',
      confirmLabel: 'Download',
    );
    if (!ok || !mounted) return;
    setState(() => _downloading = true);
    final client = ref.read(mediaServerClientProvider);
    final manager = ref.read(downloadManagerProvider);
    var failed = 0;
    for (final album in missing) {
      try {
        final songs = await client.getSongs(album.id);
        await manager.downloadAlbum(album, songs.items);
      } on Object {
        failed++;
      }
    }
    if (!mounted) return;
    setState(() => _downloading = false);
    _say(
      failed == 0
          ? 'Downloading ${missing.length} '
                '${missing.length == 1 ? 'release' : 'releases'}'
          : 'Could not download $failed of ${missing.length} releases',
    );
  }

  Future<void> _openMenu() => showContextMenuSheet(
    context,
    actions: contextMenuActions(
      context,
      ref,
      _artist,
      scope: ContextMenuScope.browse,
      onLike: (_) => _toggleFavourite(),
    ),
    header: ContextMenuHeader(
      title: _artist.name,
      image: ref.read(imageServiceProvider).itemImageOrNull(_artist),
    ),
  );

  void _openPopular() => unawaited(
    context.pushNamed(
      branchAwareName(context, Routes.artistPopular),
      extra: {'artist': widget.artist},
    ),
  );

  void _openDiscography(ReleaseGroup group) => unawaited(
    context.pushNamed(
      branchAwareName(context, Routes.artistDiscography),
      extra: {'artist': widget.artist, 'filter': group.name},
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final albums = _edited(
      ref.watch(artistAlbumsProvider(widget.artist.id)).valueOrNull ?? const [],
    );
    final appearsOn = _edited(
      ref.watch(artistAppearsOnProvider(widget.artist.id)).valueOrNull ??
          const [],
    );
    final songs = ref.watch(artistSongsProvider(widget.artist.id)).valueOrNull;
    final albumsLoaded = ref
        .watch(artistAlbumsProvider(widget.artist.id))
        .hasValue;
    final discovery = ref.watch(catalogSourcesProvider).isNotEmpty;
    final deezer = discovery
        ? ref.watch(deezerReleasesProvider(_key))
        : const AsyncValue<List<CatalogAlbum>>.data([]);
    // Until the library's releases are in, every Deezer one would look new.
    final missing = albumsLoaded
        ? releasesOutsideLibrary(deezer.valueOrNull ?? const [], albums)
        : const <CatalogAlbum>[];
    final grouped = <ReleaseGroup, List<ArtistRelease>>{};
    for (final group in [
      ReleaseGroup.albums,
      ReleaseGroup.singles,
      ReleaseGroup.other,
    ]) {
      grouped[group] = mergedReleases(
        albums.where((album) => ReleaseGroup.of(album) == group),
        missing.where((album) => ReleaseGroup.ofCatalog(album) == group),
      );
    }
    final latest = _latest(p, deezer, albums, albumsLoaded, songs);
    ref.watch(preparedPopularProvider(_key));

    return Scaffold(
      backgroundColor: p.background,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scroll,
            slivers: [
              SliverToBoxAdapter(child: _hero(p, albums, songs)),
              SliverToBoxAdapter(child: _actions(p)),
              SliverToBoxAdapter(child: _about(p, albums)),
              if (latest != null) SliverToBoxAdapter(child: latest),
              ..._popular(p),
              for (final group in [
                ReleaseGroup.albums,
                ReleaseGroup.singles,
                ReleaseGroup.other,
              ])
                if (grouped[group] case final list? when list.isNotEmpty)
                  ..._releaseRow(group, list, size: 150),
              if (appearsOn.isNotEmpty)
                ..._releaseRow(
                  ReleaseGroup.appearsOn,
                  [
                    for (final album in appearsOn)
                      (owned: album, missing: null),
                  ],
                  size: 132,
                  withArtist: true,
                ),
              SliverToBoxAdapter(
                child: SimilarArtistsRow(
                  artists: ref.watch(similarArtistsProvider(_key)),
                  device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
                  horizontalPadding: 20,
                  showPlaceholder: discovery,
                  header: const ArtistSectionTitle('Fans also like'),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
          Positioned(top: 0, left: 0, right: 0, child: _topBar(p)),
        ],
      ),
    );
  }

  // ---- hero ----------------------------------------------------------------

  Uri? get _heroUri {
    final images = ref.read(imageServiceProvider);
    if (ref.watch(fanartArtistBackgroundsProvider)) {
      final id = fanartArtistId(_artist);
      final fanart = id == null
          ? null
          : ref
                .watch(fanartArtistImagesProvider(id))
                .valueOrNull
                ?.backgrounds
                .firstOrNull
                ?.uri;
      if (fanart != null) return fanart;
    }
    return images.itemUri(widget.artist, kind: ImageKind.backdrop) ??
        images.itemUri(widget.artist);
  }

  double get _heroHeight => 316 + MediaQuery.paddingOf(context).top;

  Widget _hero(
    AppPalette p,
    List<LibraryItem> albums,
    List<LibraryItem>? songs,
  ) {
    final uri = _heroUri;
    final image = uri == null
        ? null
        : ref.read(imageServiceProvider).artworkImageOrNull(uri);
    final stats = [
      if (albums.isNotEmpty)
        '${albums.length} ${albums.length == 1 ? 'release' : 'releases'}',
      if (songs != null && songs.isNotEmpty) ...[
        '${songs.length} ${songs.length == 1 ? 'song' : 'songs'}',
        totalTime(
          songs.fold(Duration.zero, (sum, song) => sum + song.duration),
        ),
      ],
    ].join(' · ');
    return SizedBox(
      height: _heroHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: p.surface),
          if (image != null)
            Image(
              image: image,
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.4),
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 190,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.88],
                  colors: [p.background.withValues(alpha: 0), p.background],
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ARTIST',
                  style: RondoText.label.copyWith(
                    fontSize: 11,
                    letterSpacing: 1.3,
                    color: p.accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.artist.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: RondoText.screenTitle.copyWith(
                    fontSize: 34,
                    letterSpacing: -0.7,
                    height: 1.1,
                    color: p.text,
                  ),
                ),
                if (stats.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    stats,
                    style: RondoText.body.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: p.muted,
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

  /// Back and options over the photo; a bar with the name fades in once the
  /// photo has scrolled away.
  Widget _topBar(AppPalette p) {
    final top = MediaQuery.paddingOf(context).top;
    return ListenableBuilder(
      listenable: _scroll,
      builder: (context, _) {
        final offset = _scroll.hasClients ? _scroll.offset : 0.0;
        final fade = ((offset - (_heroHeight - 140)) / 60).clamp(0.0, 1.0);
        Widget round(Widget child) => DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color.lerp(
              Colors.black.withValues(alpha: 0.55),
              Colors.transparent,
              fade,
            ),
          ),
          child: child,
        );
        return ColoredBox(
          color: p.background.withValues(alpha: fade),
          child: Padding(
            padding: EdgeInsets.fromLTRB(8, top, 8, 4),
            child: SizedBox(
              height: 48,
              child: Row(
                children: [
                  round(
                    IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onPressed: () => context.pop(),
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                      padding: EdgeInsets.zero,
                      icon: RondoIcon(
                        RondoIcons.back,
                        size: 24,
                        color: Color.lerp(Colors.white, p.text, fade),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Opacity(
                      opacity: fade,
                      child: Text(
                        widget.artist.name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RondoText.rowTitleStrong.copyWith(
                          color: p.text,
                        ),
                      ),
                    ),
                  ),
                  round(
                    IconButton(
                      tooltip: 'Artist options',
                      onPressed: () => unawaited(_openMenu()),
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                      padding: EdgeInsets.zero,
                      icon: RondoIcon(
                        RondoIcons.more,
                        size: 22,
                        color: Color.lerp(Colors.white, p.text, fade),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ---- actions -------------------------------------------------------------

  Widget _actions(AppPalette p) {
    final favourite = _artist.userData.isFavorite;
    final canPin =
        ref.watch(settingProvider(AppSetting.pinsEnabled)) &&
        PinsNotifier.canPin(_artist);
    final pinned = ref.watch(
      pinsProvider.select(
        (pins) => pins.any((pin) => pin.itemId == _artist.id),
      ),
    );
    final busy = ref.watch(setPlaybackProvider) == widget.artist.id;
    Widget icon({
      required RondoIcons icon,
      required String tooltip,
      required VoidCallback? onPressed,
      Color? color,
    }) => IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      padding: EdgeInsets.zero,
      icon: RondoIcon(icon, size: 22, color: color ?? p.muted),
    );
    return SizedBox(
      height: 72,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 20, 0),
        child: Row(
          children: [
            icon(
              icon: favourite ? RondoIcons.heartFilled : RondoIcons.heart,
              tooltip: favourite
                  ? 'Remove from favourites'
                  : 'Add to favourites',
              color: favourite ? p.accent : null,
              onPressed: () => unawaited(_toggleFavourite()),
            ),
            const SizedBox(width: 4),
            if (canPin) ...[
              icon(
                icon: RondoIcons.pin,
                tooltip: pinned ? 'Unpin from home' : 'Pin to home',
                color: pinned ? p.accent : null,
                onPressed: () => unawaited(
                  ref.read(pinsProvider.notifier).toggle(_artist),
                ),
              ),
              const SizedBox(width: 4),
            ],
            if (_downloading)
              SizedBox.square(
                dimension: 44,
                child: Center(
                  child: SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: p.muted,
                    ),
                  ),
                ),
              )
            else
              icon(
                icon: RondoIcons.download,
                tooltip: 'Download all',
                onPressed: () => unawaited(_downloadAll()),
              ),
            const Spacer(),
            RoundIconButton(
              icon: RondoIcons.mix,
              tooltip: 'Instant mix',
              onPressed: () => unawaited(_instantMix()),
            ),
            const SizedBox(width: 6),
            RoundIconButton(
              icon: RondoIcons.shuffle,
              tooltip: 'Shuffle',
              onPressed: busy ? null : () => unawaited(_shuffle()),
            ),
            const SizedBox(width: 8),
            AccentPlayButton(
              tooltip: 'Play',
              busy: busy,
              onPressed: () => unawaited(_play()),
            ),
          ],
        ),
      ),
    );
  }

  // ---- about ---------------------------------------------------------------

  Widget _about(AppPalette p, List<LibraryItem> albums) {
    final counts = <String, int>{};
    for (final album in albums) {
      for (final genre in album.genres) {
        final name = genre.trim();
        if (name.isNotEmpty) counts[name] = (counts[name] ?? 0) + 1;
      }
    }
    final genres =
        (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
            .take(3)
            .map((entry) => entry.key)
            .toList();
    final years = [
      for (final album in albums) ?releaseYear(album),
    ]..removeWhere((year) => year <= 0);
    final since = years.isEmpty ? null : years.reduce(min);
    final bio = _artist.overview?.trim();
    if (genres.isEmpty && since == null && (bio == null || bio.isEmpty)) {
      return const SizedBox.shrink();
    }
    final bioStyle = RondoText.body.copyWith(
      fontSize: 14,
      height: 1.5,
      fontWeight: FontWeight.w500,
      color: p.muted,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (genres.isNotEmpty || since != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final genre in genres) _genreChip(p, genre),
                  if (since != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Active since $since',
                        style: RondoText.label.copyWith(color: p.muted),
                      ),
                    ),
                ],
              ),
            ),
          if (bio != null && bio.isNotEmpty) _bio(p, bio, bioStyle),
        ],
      ),
    );
  }

  Widget _genreChip(AppPalette p, String genre) => IntrinsicWidth(
    child: _genreButton(p, genre),
  );

  Widget _genreButton(AppPalette p, String genre) => Material(
    color: p.surface,
    shape: StadiumBorder(side: BorderSide(color: p.raised)),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => unawaited(
        context.pushNamed(
          branchAwareName(context, Routes.genre),
          extra: {
            'genre': LibraryItem(id: genre, name: genre, kind: ItemKind.genre),
          },
        ),
      ),
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        constraints: const BoxConstraints(maxWidth: 240),
        child: Text(
          genre,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: RondoText.label.copyWith(
            fontWeight: FontWeight.w600,
            color: p.text,
          ),
        ),
      ),
    ),
  );

  Widget _bio(AppPalette p, String bio, TextStyle style) => LayoutBuilder(
    builder: (context, constraints) {
      final painter = TextPainter(
        text: TextSpan(text: bio, style: style),
        maxLines: 3,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: constraints.maxWidth);
      final overflows = painter.didExceedMaxLines;
      painter.dispose();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            alignment: Alignment.topCenter,
            child: _showFullBio
                ? SelectableText(bio, style: style)
                : Text(
                    bio,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
          ),
          if (overflows || _showFullBio)
            TextButton(
              onPressed: () => setState(() => _showFullBio = !_showFullBio),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(44, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: p.accent,
                textStyle: style.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFamily: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.fontFamily,
                ),
              ),
              child: Text(_showFullBio ? 'Read less' : 'Read more'),
            ),
        ],
      );
    },
  );

  // ---- popular -------------------------------------------------------------

  List<Widget> _popular(AppPalette p) {
    final popular = ref.watch(artistPopularProvider(_key));
    final tracks = popular.valueOrNull?.tracks ?? const <PopularTrack>[];
    if (popular.isLoading && tracks.isEmpty) {
      return [
        const SliverToBoxAdapter(child: ArtistSectionTitle('Popular tracks')),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 60.0 * _popularRows,
            child: Center(
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: p.muted,
                ),
              ),
            ),
          ),
        ),
      ];
    }
    if (tracks.isEmpty) return const [];
    final shown = tracks.take(_popularRows * _popularColumns).toList();
    final columns = (shown.length / _popularRows).ceil();
    return [
      SliverToBoxAdapter(
        child: ArtistSectionTitle('Popular tracks', onOpen: _openPopular),
      ),
      SliverToBoxAdapter(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = columns == 1
                ? constraints.maxWidth - 40
                : constraints.maxWidth - 74;
            return SizedBox(
              height: 60.0 * min(_popularRows, shown.length),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: SnapScrollPhysics(extent: width + _popularColumnGap),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: columns,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: _popularColumnGap),
                itemBuilder: (context, column) => SizedBox(
                  width: width,
                  child: Column(
                    children: [
                      for (
                        var i = column * _popularRows;
                        i < min((column + 1) * _popularRows, shown.length);
                        i++
                      )
                        PopularTrackRow(
                          artist: widget.artist,
                          tracks: tracks,
                          index: i,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ];
  }

  // ---- releases ------------------------------------------------------------

  /// The newest release Deezer lists, with its day; the library's newest
  /// when Deezer can't be asked or doesn't know the artist.
  Widget? _latest(
    AppPalette p,
    AsyncValue<List<CatalogAlbum>> deezer,
    List<LibraryItem> albums,
    bool albumsLoaded,
    List<LibraryItem>? songs,
  ) {
    final newest = deezer.valueOrNull?.firstOrNull;
    if (newest != null) {
      return _latestCard(
        p,
        newest: newest,
        owned: albumsLoaded ? libraryCopyOf(newest, albums) : null,
        songs: songs,
      );
    }
    if (deezer.isLoading) {
      return _latestFrame(p, child: const SizedBox(height: 88));
    }
    final album = albums.firstOrNull;
    if (album == null) return null;
    return _ownedLatestCard(p, album, songs);
  }

  Widget _latestCard(
    AppPalette p, {
    required CatalogAlbum newest,
    required LibraryItem? owned,
    required List<LibraryItem>? songs,
  }) {
    final date = newest.releaseDate;
    final kind = switch (newest.releaseType) {
      CatalogReleaseType.single => 'Single',
      CatalogReleaseType.ep => 'EP',
      CatalogReleaseType.live => 'Live album',
      _ => 'Album',
    };
    final List<Duration> lengths;
    if (owned != null) {
      lengths = [
        for (final song in songs ?? const <LibraryItem>[])
          if (song.albumId == owned.id) song.duration,
      ];
    } else {
      final detail = ref.watch(catalogAlbumProvider(newest.key)).valueOrNull;
      lengths = [
        for (final track in detail?.tracks ?? const <CatalogTrack>[])
          track.duration,
      ];
    }
    final octo = ref.watch(octoProvider.select((octo) => octo.isReady));
    final lookingUp = _latestLookup == newest.key;
    final cover = newest.coverUrl;
    final images = ref.read(imageServiceProvider);
    return _latestFrame(
      p,
      onTap: () => owned != null
          ? openArtistAlbum(context, owned, artist: widget.artist)
          : openCatalogAlbum(context, newest),
      child: _latestRow(
        p,
        cover: Stack(
          children: [
            CoverArt(
              size: 88,
              image:
                  (owned == null
                      ? null
                      : releaseImage(
                          ref,
                          owned,
                          ref.watch(
                            artistReleaseCoversProvider(_key),
                          )[owned.id],
                        )) ??
                  (cover == null
                      ? null
                      : images.artworkImageOrNull(Uri.tryParse(cover))),
            ),
            if (owned == null)
              Positioned(
                top: 4,
                right: 4,
                child: CatalogCoverMark(source: newest.source, size: 18),
              ),
          ],
        ),
        label: date == null ? 'Latest' : '${_newness(date)} · ${_day(date)}',
        title: newest.title,
        meta: [
          kind,
          if (lengths.isNotEmpty) ...[
            '${lengths.length} ${lengths.length == 1 ? 'song' : 'songs'}',
            totalTime(lengths.fold(Duration.zero, (sum, l) => sum + l)),
          ],
          if (owned != null) 'In your library',
        ].join(' · '),
        play: owned != null
            ? _ownedPlayButton(owned)
            : octo
            ? RoundIconButton(
                icon: RondoIcons.play,
                tooltip: 'Play ${newest.title}',
                size: 44,
                busy: lookingUp,
                onPressed: () => unawaited(_playExternal(newest)),
              )
            : null,
      ),
    );
  }

  CatalogKey? _latestLookup;

  /// Plays a release only Deezer has, through Octo, from its first song.
  Future<void> _playExternal(CatalogAlbum album) async {
    setState(() => _latestLookup = album.key);
    try {
      final detail = await ref.read(catalogAlbumProvider(album.key).future);
      final first = detail?.tracks.firstOrNull;
      if (detail == null || first == null) {
        return _say('Could not open "${album.title}"');
      }
      await ref.read(externalPlaybackProvider.notifier).play(detail, first);
    } on Object {
      _say('Could not open "${album.title}"');
    } finally {
      if (mounted) setState(() => _latestLookup = null);
    }
  }

  Widget _ownedLatestCard(
    AppPalette p,
    LibraryItem album,
    List<LibraryItem>? songs,
  ) {
    final date = album.originalReleaseDate;
    final year = releaseYear(album);
    final tracks = songs?.where((song) => song.albumId == album.id).toList();
    final kind = switch (ReleaseGroup.of(album)) {
      ReleaseGroup.singles =>
        album.releaseTypes.any((t) => t.toLowerCase() == 'ep')
            ? 'EP'
            : 'Single',
      _ => 'Album',
    };
    return _latestFrame(
      p,
      onTap: () => openArtistAlbum(context, album, artist: widget.artist),
      child: _latestRow(
        p,
        cover: CoverArt(
          size: 88,
          image: releaseImage(
            ref,
            album,
            ref.watch(artistReleaseCoversProvider(_key))[album.id],
          ),
        ),
        label: date != null
            ? '${_newness(date)} · ${_day(date)}'
            : ['Latest', ?year?.toString()].join(' · '),
        title: album.name,
        meta: [
          kind,
          if (tracks != null && tracks.isNotEmpty) ...[
            '${tracks.length} ${tracks.length == 1 ? 'song' : 'songs'}',
            totalTime(tracks.fold(Duration.zero, (sum, s) => sum + s.duration)),
          ],
        ].join(' · '),
        play: _ownedPlayButton(album),
      ),
    );
  }

  Widget _ownedPlayButton(LibraryItem album) => RoundIconButton(
    icon: RondoIcons.play,
    tooltip: 'Play ${album.name}',
    size: 44,
    busy: ref.watch(setPlaybackProvider) == album.id,
    onPressed: () => unawaited(
      _playSet(() => ref.read(setPlaybackProvider.notifier).playAlbum(album)),
    ),
  );

  /// "New" within a year of coming out, "Coming" before it does.
  static String _newness(DateTime date) {
    final days = DateTime.now().difference(date).inDays;
    if (days < 0) return 'Coming';
    return days <= 365 ? 'New' : 'Latest';
  }

  static String _day(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  Widget _latestFrame(
    AppPalette p, {
    required Widget child,
    VoidCallback? onTap,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const ArtistSectionTitle('Latest release'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Material(
          color: p.surface,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: const EdgeInsets.all(12), child: child),
          ),
        ),
      ),
    ],
  );

  Widget _latestRow(
    AppPalette p, {
    required Widget cover,
    required String label,
    required String title,
    required String meta,
    required Widget? play,
  }) => Row(
    children: [
      cover,
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              style: RondoText.label.copyWith(
                fontSize: 11,
                letterSpacing: 0.9,
                color: p.accent,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: RondoText.heroTitle.copyWith(
                fontSize: 17,
                letterSpacing: 0,
                color: p.text,
              ),
            ),
            const SizedBox(height: 2),
            Text(meta, style: RondoText.caption.copyWith(color: p.muted)),
          ],
        ),
      ),
      ?play,
    ],
  );

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  List<Widget> _releaseRow(
    ReleaseGroup group,
    List<ArtistRelease> releases, {
    required double size,
    bool withArtist = false,
  }) {
    final covers = ref.watch(artistReleaseCoversProvider(_key));
    return [
      SliverToBoxAdapter(
        child: ArtistSectionTitle(
          group.label,
          onOpen: () => _openDiscography(group),
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(
          height: size + 62,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: releases.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) => ArtistReleaseTile(
              release: releases[index],
              size: size,
              artist: widget.artist,
              withArtist: withArtist,
              onLike: _onAlbumLike,
              cover: withArtist ? null : covers[releases[index].owned?.id],
            ),
          ),
        ),
      ),
    ];
  }
}
