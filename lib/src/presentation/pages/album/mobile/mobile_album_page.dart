import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/pages/album/album_page.dart';
import 'package:jplayer/src/presentation/pages/album/album_page_state.dart';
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
  double get edgePadding => 16;

  @override
  double get navTitleFontSize => 14;

  @override
  double get discHeaderFontSize => 16;

  @override
  double get sectionTitleFontSize => 20;

  @override
  Color? get playingRowColor =>
      _tintEnabled ? AppColors.from(context).subtle(0.1) : null;

  bool get _tintEnabled => ref.watch(settingProvider(AppSetting.albumArtTint));

  /// `ice-A-Album`: back and options, a centred cover, the title block, the
  /// action row, then discs and songs.
  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: p.background,
      body: CustomScrollView(
        controller: scrollController,
        slivers: [
          SliverToBoxAdapter(child: _topBar(p, top)),
          SliverToBoxAdapter(child: _cover()),
          SliverToBoxAdapter(child: _titleBlock(p)),
          SliverToBoxAdapter(child: _actionRow(p)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 2),
              child: Align(
                alignment: Alignment.centerLeft,
                child: resumeAlbumButton(),
              ),
            ),
          ),
          ...contentSlivers(),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _topBar(AppPalette p, double top) => Padding(
    padding: EdgeInsets.fromLTRB(8, top, 8, 0),
    child: SizedBox(
      height: 52,
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => context.pop(),
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            padding: EdgeInsets.zero,
            icon: RondoIcon(RondoIcons.back, size: 22, color: p.text),
          ),
          const Spacer(),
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
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              padding: EdgeInsets.zero,
              icon: RondoIcon(RondoIcons.more, size: 22, color: p.text),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _cover() => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 8),
    child: Center(
      child: CoverArt(size: 200, image: albumCover),
    ),
  );

  Widget _titleBlock(AppPalette p) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          album.name,
          key: titleKey,
          style: RondoText.screenTitle.copyWith(
            fontSize: 24,
            color: p.text,
            height: 1.3,
          ),
        ),
        albumArtists(
          RondoText.body.copyWith(
            fontSize: 15,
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
    ),
  );

  Widget _actionRow(AppPalette p) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 6, 20, 6),
    child: Row(
      children: [
        likeAlbumButton(),
        downloadAlbumButton(),
        const Spacer(),
        SizedBox.square(dimension: 56, child: playAlbumButton()),
      ],
    ),
  );
}
