import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_downloads_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/design/stars.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/desk_offline.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_hero.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_parts.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/download_button.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_art.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/disc_sections.dart';
import 'package:jplayer/src/presentation/utils/download_missing_to_server.dart';
import 'package:jplayer/src/presentation/utils/rate_item.dart';
import 'package:jplayer/src/presentation/utils/toggle_favourite.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// An album: its header, its songs by disc, what it's about and more from
/// its artist.
class DeskAlbumPage extends ConsumerStatefulWidget {
  const DeskAlbumPage({required this.album, super.key});

  final LibraryItem album;

  @override
  ConsumerState<DeskAlbumPage> createState() => _DeskAlbumPageState();
}

class _DeskAlbumPageState extends ConsumerState<DeskAlbumPage> {
  late LibraryItem _album = widget.album;
  List<LibraryItem> _songs = const [];
  var _loading = true;
  var _failed = false;
  late bool _favourite = widget.album.userData.isFavorite;

  /// Set while the album is shown whole, with the songs the library lacks
  /// looked up in MusicBrainz or Deezer. The choice is remembered: albums
  /// keep opening whole until "Show only my songs".
  LibraryAlbumKey? get _fullKey {
    if (!ref.read(settingProvider(AppSetting.showFullAlbums)) ||
        _loading ||
        !_canShowFull) {
      return null;
    }
    return libraryAlbumKey(_album, songCount: _songs.length);
  }

  bool get _canShowFull =>
      !ref.read(deskOfflineProvider) &&
      ref.read(installedCatalogSourcesProvider).isNotEmpty;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(DeskAlbumPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.album.id != widget.album.id) {
      _album = widget.album;
      _favourite = widget.album.userData.isFavorite;
      _songs = const [];
      _loading = true;
      unawaited(_load());
    }
  }

  /// Downloaded songs first, as the phone does, then the server's.
  Future<void> _load() async {
    final id = _album.id;
    try {
      final downloaded = await ref
          .read(downloadDatabaseProvider)
          .getDownloadedSongs(id);
      if (!mounted || id != _album.id) return;
      if (downloaded.isNotEmpty) {
        setState(() {
          _songs = [for (final song in downloaded) song.item]
            ..sort(LibraryItem.compareAlbumOrder);
          _loading = false;
        });
      }
    } on Object {
      // The server's list follows.
    }
    await _fetch(silent: _songs.isNotEmpty);
    unawaited(_refreshAlbum());
  }

  Future<void> _fetch({bool silent = true}) async {
    final id = _album.id;
    if (ref.read(deskOfflineProvider)) {
      if (mounted) {
        setState(() {
          _loading = false;
          if (!silent) _failed = true;
        });
      }
      return;
    }
    try {
      final response = await ref.read(mediaServerClientProvider).getSongs(id);
      if (!mounted || id != _album.id) return;
      setState(() {
        _songs = [...response.items]..sort(LibraryItem.compareAlbumOrder);
        _loading = false;
        _failed = false;
      });
    } on Object {
      if (!mounted) return;
      unawaited(ref.read(connectivityProvider.notifier).refresh());
      setState(() {
        _loading = false;
        if (!silent) _failed = true;
      });
    }
  }

  /// The server's latest word on the album: its description and genres.
  Future<void> _refreshAlbum() async {
    // Runs after the songs load: the page may have closed meanwhile.
    if (!mounted || ref.read(deskOfflineProvider)) return;
    try {
      final fresh = await ref
          .read(mediaServerClientProvider)
          .getItem(_album.id, kind: ItemKind.album);
      if (!mounted) return;
      unawaited(
        ref.read(downloadDatabaseProvider).updateDownloadedAlbum(fresh),
      );
      if (!mounted || fresh.id != _album.id) return;
      setState(() {
        _album = fresh;
        _favourite = fresh.userData.isFavorite;
      });
    } on Object {
      // The album as opened stays.
    }
  }

  void _say(String message) {
    if (mounted) showDeskToast(context, message);
  }

  Future<void> _like() async {
    final next = !_favourite;
    // The page may be closed before the server answers.
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _favourite = next);
    try {
      await ref
          .read(mediaServerClientProvider)
          .setFavorite(_album.id, favorite: next);
      container.read(favouritesChangedProvider.notifier).state++;
      container.invalidate(favouriteAlbumsProvider);
    } on Object {
      if (mounted) setState(() => _favourite = !next);
      _say(S.current.couldNotSaveOnServer);
    }
  }

  Future<void> _rate(int rating) async {
    final before = _album;
    setState(
      () => _album = before.copyWith(
        userData: before.userData.copyWith(rating: rating),
      ),
    );
    try {
      await rateItem(ref, before, rating);
    } on Object {
      if (!mounted) return;
      setState(() => _album = before);
      _say(S.current.couldNotSaveOnServer);
    }
  }

  Future<void> _likeSong(LibraryItem song) async {
    final updated = await toggleFavourite(ref, song);
    if (!mounted) return;
    setState(() {
      _songs = [
        for (final item in _songs)
          if (item.id == updated.id) updated else item,
      ];
    });
  }

  void _menu(LibraryItem item, Offset position, ContextMenuScope scope) =>
      unawaited(
        showItemMenu(
          context,
          ref,
          item,
          position: position,
          scope: scope,
          onLike: item.kind == ItemKind.song ? _likeSong : null,
          extra: [?_fullAlbumEntry(item), ?_downloadMissingEntry(item)],
        ),
      );

  /// "Show full album", or "Show only my songs" while it is shown whole.
  /// None offline or without a catalogue.
  DeskMenuItem? _fullAlbumEntry(LibraryItem item) {
    if (item.kind != ItemKind.album) return null;
    final showing = ref.read(settingProvider(AppSetting.showFullAlbums));
    if (!showing && !_canShowFull) return null;
    return DeskMenuItem(
      label: showing ? S.current.showOnlyMySongs : S.current.showFullAlbum,
      icon: DeskIcons.lines,
      onSelected: () => ref
          .read(appSettingsProvider.notifier)
          .setEnabled(AppSetting.showFullAlbums, value: !showing),
    );
  }

  /// "Download missing songs to server", with Lidarr and Octo set up.
  DeskMenuItem? _downloadMissingEntry(LibraryItem item) {
    if (item.kind != ItemKind.album || !canDownloadMissingToServer(ref)) {
      return null;
    }
    return DeskMenuItem(
      label: S.current.downloadMissingToServer,
      icon: DeskIcons.download,
      onSelected: () => unawaited(
        downloadMissingToServer(
          ref,
          _fullKey ?? libraryAlbumKey(_album, songCount: _songs.length),
          albumName: _album.name,
          say: _say,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    final album = _album;
    final length = _songs.isEmpty
        ? album.duration
        : _songs.fold(Duration.zero, (total, song) => total + song.duration);
    final artist = album.albumArtists.firstOrNull;
    final resume = ref.watch(resumeOfferProvider(album.id));
    final busy = ref.watch(setPlaybackProvider) == album.id;
    final playing = ref.watch(playingFromProvider(album.id));

    final hero = DetailHero(
      title: album.name,
      cover: DeskCover(
        size: 232,
        radius: 18,
        image: images.itemImageOrNull(album, size: 464),
      ),
      above: album.albumArtists.isNotEmpty
          ? Wrap(
              spacing: 6,
              children: [
                for (final (index, name) in album.albumArtists.indexed)
                  HeroLink(
                    label: index == album.albumArtists.length - 1
                        ? name.name
                        : '${name.name},',
                    accent: playing,
                    onPressed: () => openItem(
                      context,
                      LibraryItem(
                        id: name.id,
                        name: name.name,
                        kind: ItemKind.artist,
                      ),
                    ),
                  ),
              ],
            )
          : switch (album.albumArtist) {
              final name? when name.isNotEmpty => Text(
                name,
                style: DeskText.body.copyWith(
                  fontSize: 18,
                  color: palette.text,
                ),
              ),
              _ => null,
            },
      meta: [
        if (album.productionYear case final year?) '$year',
        if (album.genres.isNotEmpty) album.genres.first,
        if (_songs.isNotEmpty) s.songCount(_songs.length),
        if (length > Duration.zero) ItemText.length(s, length),
      ].join(', '),
      actions: [
        HeroPlayButton(
          label: s.playItem(album.name),
          sourceId: album.id,
          busy: busy,
          onPressed: () => unawaited(playItem(context, ref, album)),
        ),
        HeroIconButton(
          label: s.shuffle,
          icon: DeskIcons.shuffle,
          onPressed: () {
            final playback = ref.read(setPlaybackProvider.notifier);
            unawaited(
              playback.shufflePlay(
                album,
                () async =>
                    _songs.isNotEmpty ? _songs : playback.albumSongs(album.id),
              ),
            );
          },
        ),
        HeroIconButton(
          icon: _favourite ? DeskIcons.heartFilled : DeskIcons.heart,
          label: _favourite ? s.removeFromFavourites : s.addToFavourites,
          toggled: _favourite,
          color: _favourite ? palette.favourite : null,
          onPressed: () => unawaited(_like()),
        ),
        CollectionDownloadIcon(
          item: album,
          songs: () async => _songs,
          songsKey: _songs,
        ),
        if (hasItemAction(context, ref, album, ContextMenuEntry.addToPlaylist))
          HeroIconButton(
            icon: DeskIcons.plus,
            label: s.addToPlaylist,
            onPressed: () => runItemAction(
              context,
              ref,
              album,
              ContextMenuEntry.addToPlaylist,
            ),
          ),
        Builder(
          builder: (anchor) => HeroIconButton(
            icon: DeskIcons.more,
            label: s.moreForAlbum,
            // The album's whole menu: the album-page scope lists songs only.
            onPressed: () => _menu(
              album,
              menuAnchorBelow(anchor),
              ContextMenuScope.browse,
            ),
          ),
        ),
        if (resume != null)
          PillButton(
            label: s.resumeSong(
              resume.songName,
              formatDuration(resume.position),
            ),
            icon: DeskIcons.play,
            height: 40,
            onPressed: () => unawaited(_resume(resume)),
          ),
      ],
    );

    final side = <Widget>[
      if (album.overview?.trim() case final about? when about.isNotEmpty)
        AboutSide(about),
      if (ref.watch(ratingsEnabledProvider))
        Transform.translate(
          offset: const Offset(-2, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: DeskStars(
              rating: album.userData.rating,
              onChanged: (rating) => unawaited(_rate(rating)),
            ),
          ),
        ),
      if (artist != null) _MoreFrom(album: album, artist: artist),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final table = _table(s);
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                DeskMetrics.contentSide,
                DeskMetrics.contentTop,
                DeskMetrics.contentSide + DeskMetrics.contentEndExtra,
                DeskMetrics.contentBottom,
              ),
              sliver: SliverList.list(
                children: [
                  hero,
                  const SizedBox(height: 22),
                  if (wide && side.isNotEmpty)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 44,
                      children: [
                        Expanded(child: table),
                        SizedBox(
                          width: 260,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 14,
                            children: side,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    table,
                    for (final card in side) ...[
                      const SizedBox(height: 16),
                      card,
                    ],
                  ],
                  _Suggested(album: album),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _resume(ResumePoint point) async {
    SetPlaybackResult result;
    try {
      result = await ref.read(setPlaybackProvider.notifier).resume(point);
    } on Object {
      result = SetPlaybackResult.empty;
    }
    if (result == SetPlaybackResult.empty && mounted) {
      _say(S.of(context).nothingToResume(point.item.name));
    }
  }

  Widget _table(S s) {
    if (_songs.isEmpty) {
      if (_loading) return const SizedBox(height: 240);
      final offline = ref.watch(deskOfflineProvider);
      if (_failed || offline) {
        return DeskEmptyState(
          icon: offline ? DeskIcons.offline : DeskIcons.warning,
          title: offline ? s.albumNotDownloaded : s.couldNotLoadAlbum,
        );
      }
      return DeskEmptyState(icon: DeskIcons.disc, title: s.noSongsInAlbum);
    }
    ref.watch(settingProvider(AppSetting.showFullAlbums));
    if (_fullKey case final key?) {
      final full = ref.watch(fullAlbumProvider(key));
      if (full.valueOrNull case final detail?) return _fullTable(s, detail);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FullAlbumNotice(
            loading: full.isLoading,
            text: full.isLoading ? s.lookingUpFullAlbum : s.fullAlbumNotFound,
          ),
          _libraryTable(s),
        ],
      );
    }
    return _libraryTable(s);
  }

  Widget _libraryTable(S s) {
    final sections = discSections(_songs);
    final headers = sections.length > 1;
    return SongTableColumns(
      columns: songColumns(s, plays: ItemText.anyPlays(_songs)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SongTableHeader(
            titleLabel: s.title,
            columns: songColumns(s, plays: ItemText.anyPlays(_songs)),
            durationLabel: s.time,
          ),
          for (final section in sections) ...[
            if (headers)
              DiscHeader(
                title:
                    section.title ??
                    (section.discNumber != null
                        ? s.discNumber(section.discNumber!)
                        : s.otherDisc),
                playLabel: s.playDisc,
                onPlay: () {
                  final first = section.songs.firstOrNull;
                  if (first == null) return;
                  unawaited(
                    ref
                        .read(playbackProvider.notifier)
                        .play(
                          first,
                          section.songs,
                          _album,
                          sourceId: _album.id,
                        ),
                  );
                },
              )
            else
              const SizedBox(height: 2),
            for (final song in section.songs)
              _songRow(
                s,
                song,
                '${song.indexNumber == 0 ? '' : song.indexNumber}',
              ),
          ],
        ],
      ),
    );
  }

  Widget _songRow(S s, LibraryItem song, String number) {
    final playing = ref.watch(barSongProvider)?.id;
    return SongRow(
      compact: true,
      playing: song.id == playing,
      data: SongRowData(
        number: number,
        title: song.name,
        artist: _otherArtists(song),
        duration: formatDuration(song.duration),
        values: [ItemText.plays(song), ItemText.format(song)],
        favourite: song.userData.isFavorite,
        downloaded: ref.watch(savedSongIdsProvider).contains(song.id),
      ),
      onPressed: () => unawaited(
        ref
            .read(playbackProvider.notifier)
            .play(song, _songs, _album, sourceId: _album.id),
      ),
      onFavourite: () => unawaited(_likeSong(song)),
      onMenu: (position) => _menu(song, position, ContextMenuScope.albumPage),
      favouriteLabel: song.userData.isFavorite
          ? s.removeFromFavourites
          : s.addToFavourites,
      menuLabel: s.optionsFor(song.name),
    );
  }

  /// Every song of the album in the catalogue's order, the ones the library
  /// lacks among them, looking like the rest; songs only the library lists
  /// follow.
  Widget _fullTable(S s, CatalogAlbumDetail detail) {
    final rows = fullAlbumRows(detail, _songs);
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
    final headers = byDisc.length > 1;
    final source = detail.album.source == MusicBrainzCatalogSource.sourceId
        ? 'MusicBrainz'
        : 'Deezer';
    final octo = ref.watch(octoProvider.select((octo) => octo.isReady));
    if (octo) ref.watch(preparedAlbumProvider(detail.album.key));
    final ids = octo
        ? ref.watch(catalogTrackIdsProvider(detail.album.key)).valueOrNull
        : null;

    List<LibraryItem> songsOf(List<FullAlbumRow> rows) => [
      for (final row in rows) ?row.song,
    ];

    return SongTableColumns(
      columns: songColumns(s, plays: ItemText.anyPlays(_songs)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FullAlbumNotice(
            text: missing == 0
                ? s.haveAllSongs(listed, source)
                : s.haveSomeSongs(listed - missing, listed, source),
          ),
          SongTableHeader(
            titleLabel: s.title,
            columns: songColumns(s, plays: ItemText.anyPlays(_songs)),
            durationLabel: s.time,
          ),
          for (final MapEntry(key: disc, value: discRows)
              in byDisc.entries) ...[
            if (headers)
              DiscHeader(
                title: disc != null ? s.discNumber(disc) : s.otherDisc,
                playLabel: s.playDisc,
                onPlay: () {
                  final songs = songsOf(discRows);
                  if (songs.isEmpty) return;
                  unawaited(
                    ref
                        .read(playbackProvider.notifier)
                        .play(songs.first, songs, _album, sourceId: _album.id),
                  );
                },
              )
            else
              const SizedBox(height: 6),
            for (final (index, row) in discRows.indexed)
              if (row.song case final song?)
                _songRow(s, song, '${row.track!.trackNumber ?? index + 1}')
              else
                _missingRow(
                  s,
                  detail,
                  row.track!,
                  '${row.track!.trackNumber ?? index + 1}',
                  songId: ids?[row.track!.key],
                  octo: octo,
                ),
          ],
          if (extra.isNotEmpty) ...[
            DiscHeader(
              title: s.alsoInYourLibrary,
              playLabel: s.playDisc,
              onPlay: () {
                final songs = songsOf(extra);
                unawaited(
                  ref
                      .read(playbackProvider.notifier)
                      .play(songs.first, songs, _album, sourceId: _album.id),
                );
              },
            ),
            for (final (index, row) in extra.indexed)
              _songRow(s, row.song!, '${index + 1}'),
          ],
        ],
      ),
    );
  }

  /// A song the library lacks. It plays in full through Octo when that is
  /// set up, else as a preview when there is one.
  Widget _missingRow(
    S s,
    CatalogAlbumDetail detail,
    CatalogTrack track,
    String number, {
    required String? songId,
    required bool octo,
  }) {
    final previews = ref.watch(settingProvider(AppSetting.catalogPreviews));
    final preview = ref.watch(catalogPreviewProvider);
    final lookingUp = ref.watch(externalPlaybackProvider);
    final playing = octo
        ? songId != null && ref.watch(barSongProvider)?.id == songId
        : preview.track == track.key;
    final external = ref.read(externalPlaybackProvider.notifier);
    final loading =
        lookingUp == track.key || (!octo && playing && preview.loading);
    final row = SongRow(
      compact: true,
      playing: playing && !loading,
      data: SongRowData(
        number: loading ? '' : number,
        title: track.title,
        artist: '',
        duration: formatDuration(track.duration),
      ),
      onPressed: () {
        if (octo) {
          unawaited(external.play(detail, track));
        } else if (previews && track.hasPreview) {
          unawaited(ref.read(catalogPreviewProvider.notifier).toggle(track));
        } else {
          _say(s.catalogueNoPreview);
        }
      },
      onFavourite: () async {
        if (!octo) return _say(s.notInYourLibrary);
        final item = await external.itemFor(detail, track);
        if (item != null) {
          await ref.read(barControlsProvider).toggleFavourite(item);
        }
      },
      onMenu: (position) {
        if (!octo) return _say(s.notInYourLibrary);
        unawaited(
          showCatalogueTrackMenu(
            context,
            ref,
            detail,
            track,
            position: position,
          ),
        );
      },
      favouriteLabel: s.addToFavourites,
      menuLabel: s.optionsFor(track.title),
    );
    if (!loading) return row;
    return Stack(
      children: [
        row,
        const Positioned(
          left: 18,
          top: 0,
          bottom: 0,
          child: Center(
            child: SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      ],
    );
  }

  /// A song's artists when they aren't the album's: features and splits.
  String _otherArtists(LibraryItem song) {
    final albumArtists = {for (final a in _album.albumArtists) a.id};
    final others = song.artists.where((a) => !albumArtists.contains(a.id));
    if (others.isEmpty) return '';
    return ItemText.artist(song);
  }
}

/// "Disc 1" above its songs, with a button that plays the disc.
class DiscHeader extends StatelessWidget {
  const DiscHeader({
    required this.title,
    required this.playLabel,
    required this.onPlay,
    super.key,
  });

  final String title;
  final String playLabel;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      height: 40,
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        spacing: 8,
        children: [
          DeskIcon(DeskIcons.disc, size: 15, color: palette.muted),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: DeskText.caption.copyWith(color: palette.muted),
              ),
            ),
          ),
          DeskIconButton(
            icon: DeskIcons.play,
            iconSize: 16,
            label: '$playLabel: $title',
            color: palette.muted,
            onPressed: onPlay,
          ),
        ],
      ),
    );
  }
}

class _MoreFrom extends ConsumerWidget {
  const _MoreFrom({required this.album, required this.artist});

  final LibraryItem album;
  final ArtistRef artist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    if (ref.watch(deskOfflineProvider)) return const SizedBox.shrink();
    final albums = ref
        .watch(moreFromArtistProvider((artistId: artist.id, albumId: album.id)))
        .valueOrNull;
    if (albums == null || albums.isEmpty) return const SizedBox.shrink();
    final images = ref.watch(imageServiceProvider);
    return DetailSide(
      title: s.moreFrom(artist.name),
      child: Transform.translate(
        offset: const Offset(-10, 0),
        child: Column(
          children: [
            for (final item in albums.take(4))
              DeskMediaRow(
                title: item.name,
                subtitle: item.productionYear?.toString(),
                image: images.itemImageOrNull(item, size: 132),
                playing: ref.watch(playingFromProvider(item.id)),
                onPressed: () => openItem(context, item),
                onSecondaryTap: (position) => unawaited(
                  showItemMenu(context, ref, item, position: position),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "You may also like": albums the server finds alike, as on the phone.
class _Suggested extends ConsumerWidget {
  const _Suggested({required this.album});

  final LibraryItem album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    if (ref.watch(deskOfflineProvider)) return const SizedBox.shrink();
    final albums = ref.watch(similarAlbumsProvider(album.id)).valueOrNull;
    if (albums == null || albums.isEmpty) return const SizedBox.shrink();
    final images = ref.watch(imageServiceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        DeskSectionHeader(title: s.youMayAlsoLike),
        const SizedBox(height: 6),
        CoverRow(
          count: albums.length,
          builder: (context, index) {
            final item = albums[index];
            return DeskMediaCard(
              title: item.name,
              subtitle: ItemText.cardSubtitle(s, item),
              image: images.itemImageOrNull(item, size: 400),
              playing: ref.watch(playingFromProvider(item.id)),
              onPlay: () => unawaited(playItem(context, ref, item)),
              playLabel: s.playItem(item.name),
              onPressed: () => openItem(context, item),
              onSecondaryTap: (position) => unawaited(
                showItemMenu(context, ref, item, position: position),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// One line above the full album's songs: where they come from, or that the
/// lookup runs or failed.
class _FullAlbumNotice extends StatelessWidget {
  const _FullAlbumNotice({required this.text, this.loading = false});

  final String text;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
      child: Row(
        spacing: 10,
        children: [
          if (loading)
            SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: palette.accent,
              ),
            ),
          Expanded(
            child: Text(
              text,
              style: DeskText.caption.copyWith(color: palette.muted),
            ),
          ),
        ],
      ),
    );
  }
}
