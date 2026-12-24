import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/album/album_page.dart';
import 'package:jplayer/src/presentation/pages/album/album_page_state.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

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

  /// Back, the heart and options; a centred cover, the title block, Play and
  /// Shuffle, then discs and songs.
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
                  actions: [likeAlbumButton(), albumMenuButton()],
                ),
              ),
              Expanded(
                child: CustomScrollView(
                  controller: scrollController,
                  slivers: [
                    SliverToBoxAdapter(child: _cover()),
                    SliverToBoxAdapter(child: _titleBlock(p)),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                        child: albumButtons(),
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

  static const double _coverSize = 240;

  final _titleOpacity = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    // The title is right under the cover.
    scrollController.addListener(
      () => _titleOpacity.value = ((scrollController.offset - _coverSize) / 60)
          .clamp(0, 1),
    );
  }

  @override
  void dispose() {
    _titleOpacity.dispose();
    super.dispose();
  }

  Widget _cover() => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Center(
      child: CoverArt(size: _coverSize, radius: 14, image: albumCover),
    ),
  );

  Widget _titleBlock(AppPalette p) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
    child: Column(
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
        albumArtists(
          RondoText.rowTitle.copyWith(height: 1.35, color: p.text),
        ),
        const SizedBox(height: 6),
        albumDetails(),
        albumGenres(RondoText.body.copyWith(color: p.muted)),
        albumRatingStars(
          size: 22,
          spacing: 4,
          padding: const EdgeInsets.only(top: 8),
        ),
      ],
    ),
  );
}
