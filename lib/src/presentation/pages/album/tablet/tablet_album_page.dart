import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/album/album_page.dart';
import 'package:jplayer/src/presentation/pages/album/album_page_state.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_parts.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

/// The album on a tablet in landscape (`design/tablet/Album.dc.html`): the
/// cover, title and actions on the left, discs, songs, About and more from
/// the artist on the right.
class TabletAlbumPage extends ConsumerStatefulWidget {
  const TabletAlbumPage({
    required this.album,
    this.testKeys,
    super.key,
  });

  final LibraryItem album;
  final AlbumPageKeys? testKeys;

  @override
  ConsumerState<TabletAlbumPage> createState() => _TabletAlbumPageState();
}

class _TabletAlbumPageState extends ConsumerState<TabletAlbumPage>
    with AlbumPageState {
  @override
  LibraryItem get album => widget.album;

  @override
  AlbumPageKeys? get testKeys => widget.testKeys;

  @override
  double get edgePadding => 24;

  @override
  double get navTitleFontSize => 14;

  @override
  double get discHeaderFontSize => 16;

  @override
  double get sectionTitleFontSize => 20;

  @override
  Color? get playingRowColor =>
      ref.watch(settingProvider(AppSetting.albumArtTint))
      ? AppColors.from(context).subtle(0.1)
      : null;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: p.background,
      body: TabletTwoPane(
        side: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 24 + top, 40, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _topBar(),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) => CoverArt(
                        size: constraints.maxWidth.clamp(0, 300),
                        image: albumCover,
                      ),
                    ),
                    const SizedBox(height: 26),
                    _titleBlock(p),
                    const SizedBox(height: 18),
                    _actionRow(),
                    const SizedBox(height: 14),
                    resumeAlbumButton(),
                  ],
                ),
              ),
            ],
          ),
        ),
        content: CustomScrollView(
          controller: scrollController,
          slivers: [
            SliverToBoxAdapter(child: SizedBox(height: 72 + top)),
            ...contentSlivers(),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  Widget _topBar() => TabletPaneTopBar(
    onBack: () => context.pop(),
    trailing: [
      Builder(
        builder: (context) => IconButton(
          tooltip: 'Album options',
          onPressed: () => unawaited(
            showContextMenuSheet(
              context,
              actions: [
                ?fullAlbumAction(),
                ?downloadMissingAction(),
                ...contextMenuActions(
                  context,
                  ref,
                  album,
                  scope: ContextMenuScope.albumPage,
                ),
              ],
            ),
          ),
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          padding: EdgeInsets.zero,
          icon: RondoIcon(
            RondoIcons.more,
            size: 22,
            color: AppPalette.from(context).text,
          ),
        ),
      ),
    ],
  );

  Widget _titleBlock(AppPalette p) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        album.name,
        key: titleKey,
        style: RondoText.screenTitle.copyWith(
          fontSize: 28,
          color: p.text,
          height: 1.25,
        ),
      ),
      const SizedBox(height: 4),
      albumArtists(
        RondoText.body.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: p.accent,
          height: 1.35,
        ),
      ),
      albumGenres(RondoText.body.copyWith(color: p.muted)),
      albumRatingStars(
        size: 22,
        spacing: 4,
        padding: const EdgeInsets.only(top: 6),
      ),
      const SizedBox(height: 4),
      albumDetails(),
    ],
  );

  /// Like, download and add to queue; shuffle and play on the right.
  Widget _actionRow() => Row(
    children: [
      Transform.translate(
        offset: const Offset(-10, 0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            likeAlbumButton(),
            downloadAlbumButton(),
            IconButton(
              tooltip: 'Add to queue',
              onPressed: songs.isEmpty ? null : _addToQueue,
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              padding: EdgeInsets.zero,
              icon: RondoIcon(
                RondoIcons.queue,
                size: 22,
                color: AppPalette.from(context).text,
              ),
            ),
          ],
        ),
      ),
      const Spacer(),
      RoundIconButton(
        icon: RondoIcons.shuffle,
        tooltip: 'Shuffle',
        onPressed: _shuffle,
      ),
      const SizedBox(width: 12),
      SizedBox.square(dimension: 56, child: playAlbumButton()),
    ],
  );

  void _shuffle() {
    final playback = ref.read(setPlaybackProvider.notifier);
    playback.shufflePlay(album, () async => songs).ignore();
  }

  Future<void> _addToQueue() async {
    final added = await ref
        .read(playbackProvider.notifier)
        .addAllToQueue(songs, set: album);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added ? 'Added "${album.name}" to the queue' : 'Nothing added',
          ),
        ),
      );
  }
}
