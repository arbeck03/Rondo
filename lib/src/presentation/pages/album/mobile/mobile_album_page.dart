import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/album/album_page.dart';
import 'package:jplayer/src/presentation/pages/album/album_page_state.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/presentation/pages/album/missing_track_row.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/utils/scrolled_away.dart';
import 'package:jplayer/src/presentation/widgets/collection_parts.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

class MobileAlbumPage extends ConsumerStatefulWidget {
  const MobileAlbumPage({
    required this.album,
    this.testKeys,
    super.key,
  });

  final LibraryItem album;
  final AlbumPageKeys? testKeys;

  @override
  ConsumerState<MobileAlbumPage> createState() => _MobileAlbumPageState();
}

class _MobileAlbumPageState extends ConsumerState<MobileAlbumPage>
    with AlbumPageState {
  @override
  LibraryItem get album => widget.album;

  @override
  AlbumPageKeys? get testKeys => widget.testKeys;

  @override
  double get edgePadding => 20;

  @override
  double get navTitleFontSize => 14;

  @override
  double get discHeaderFontSize => 16;

  @override
  double get sectionTitleFontSize => 20;

  /// Board `Album`: the cover, the title, artist and details, the actions with
  /// Play, then discs and songs.
  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    if (inTrouble) {
      return Scaffold(
        backgroundColor: p.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BackHeader(),
              Expanded(child: SingleChildScrollView(child: troubleBody())),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: p.background,
      body: tinted(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ValueListenableBuilder(
                valueListenable: _titleOpacity,
                builder: (context, opacity, _) => BackHeader(
                  title: album.name,
                  titleOpacity: opacity,
                  actions: [albumMenuButton()],
                ),
              ),
              Expanded(
                child: CustomScrollView(
                  controller: scrollController,
                  slivers: [
                    SliverToBoxAdapter(child: _header(p)),
                    SliverToBoxAdapter(
                      child: CollectionActions(
                        play: CollectionPlayButton(
                          id: album.id,
                          name: album.name,
                          onPlay: () => unawaited(onPlayAlbumPressed()),
                        ),
                        children: [likeAlbumButton(), downloadAlbumButton()],
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: resumeAlbumButton(),
                        ),
                      ),
                    ),
                    ...contentSlivers(),
                    const SliverBarInset(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  final _titleOpacity = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    scrollController.addListener(
      () => _titleOpacity.value = scrolledAway(titleKey, scrollController),
    );
  }

  @override
  void dispose() {
    _titleOpacity.dispose();
    super.dispose();
  }

  Widget _header(AppPalette p) {
    final s = S.of(context);
    final year = album.productionYear ?? 0;
    return CollectionHeader(
      cover: CoverArt(
        size: CollectionHeader.coverSize,
        radius: CollectionHeader.coverRadius,
        image: imageService.itemImageOrNull(
          album,
          size: CollectionHeader.coverPixels,
        ),
      ),
      title: album.name,
      titleKey: titleKey,
      details: [
        const SizedBox(height: 3),
        albumArtists(collectionArtistStyle(p)),
        CollectionInfo([
          if (year > 0) '$year',
          ...genres,
          if (songs.isNotEmpty) s.songCount(songs.length),
          longLengthLabel(s, albumLength),
        ]),
        albumRatingStars(
          size: 22,
          spacing: 4,
          padding: const EdgeInsets.only(top: 8),
        ),
      ],
    );
  }

  /// There is no button for it in the row of actions.
  @override
  List<ContextMenuAction> get firstAlbumActions => [
    ContextMenuAction(
      entry: ContextMenuEntry.shuffle,
      icon: const Icon(Icons.shuffle),
      label: Text(S.of(context).shuffle),
      run: () async => shuffleAlbum(),
    ),
  ];

  @override
  Widget songRow(LibraryItem song, int position, {required bool current}) =>
      LibraryCollectionRow(
        song: song,
        number: position,
        current: current,
        onTap: () => playSong(song),
        optionsBuilder: (context) => songActions(context, song),
      );

  @override
  Widget missingRow({
    required CatalogTrack track,
    required int position,
    required double edgePadding,
    required bool fullPlayback,
    required MissingTrackStatus status,
    required VoidCallback? onTap,
  }) => CollectionSongRow(
    leading: SongNumber(position),
    title: track.title,
    artists: track.artistName ?? '',
    length: track.duration,
    onTap: onTap,
    // Only while a song is being fetched or a preview plays.
    button: switch (status) {
      MissingTrackStatus.loading => const SizedBox.square(
        dimension: 48,
        child: Center(child: WaitingRing(size: 16)),
      ),
      MissingTrackStatus.playing when !fullPlayback => SizedBox.square(
        dimension: 48,
        child: Center(
          child: RondoIcon(
            RondoIcons.pause,
            size: 20,
            color: AppPalette.from(context).accent,
          ),
        ),
      ),
      _ => null,
    },
  );
}
