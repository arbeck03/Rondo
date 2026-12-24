import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/album/album_page.dart';
import 'package:jplayer/src/presentation/pages/album/album_page_state.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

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
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: p.background,
      body: tinted(
        child: TabletTwoPane(
          side: SingleChildScrollView(
            padding: EdgeInsets.only(top: 12 + top, right: 20, bottom: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BackHeader(actions: [likeAlbumButton(), albumMenuButton()]),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) => CoverArt(
                          size: constraints.maxWidth.clamp(0, 300),
                          radius: 14,
                          image: albumCover,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _titleBlock(p),
                      const SizedBox(height: 18),
                      albumButtons(),
                      const SizedBox(height: 4),
                      TextAction(
                        label: S.of(context).addToQueue,
                        padding: 0,
                        onPressed: songs.isEmpty ? null : _addToQueue,
                      ),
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
              SliverToBoxAdapter(child: SizedBox(height: 24 + top)),
              ...contentSlivers(),
              const SliverBarInset(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titleBlock(AppPalette p) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(
          album.name,
          key: titleKey,
          style: RondoText.screenTitle.copyWith(
            fontSize: 30,
            height: 1.15,
            color: p.text,
          ),
        ),
      ),
      const SizedBox(height: 6),
      albumArtists(RondoText.rowTitle.copyWith(height: 1.35, color: p.text)),
      const SizedBox(height: 6),
      albumDetails(),
      albumGenres(RondoText.body.copyWith(color: p.muted)),
      albumRatingStars(
        size: 22,
        spacing: 4,
        padding: const EdgeInsets.only(top: 8),
      ),
    ],
  );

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
            added
                ? S.of(context).addedToQueue(album.name)
                : S.of(context).nothingAdded,
          ),
        ),
      );
  }
}
