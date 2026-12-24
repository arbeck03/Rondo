import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/history/comes_back.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/home/comes_back_text.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

void openAlbum(BuildContext context, LibraryItem album) => unawaited(
  context.pushNamed(
    branchAwareName(context, Routes.album),
    extra: {'album': album},
  ),
);

void showAlbumMenu(BuildContext context, WidgetRef ref, LibraryItem album) =>
    unawaited(
      showLongPressContextMenuSheet(
        context,
        actions: contextMenuActions(
          context,
          ref,
          album,
          scope: ContextMenuScope.browse,
        ),
      ),
    );

/// "Comes back" on Home: each album under the reason it is there for.
class ComesBackRow extends ConsumerWidget {
  const ComesBackRow({
    required this.entries,
    this.edge = 20,
    this.cardSize = 166,
    this.offline = false,
    super.key,
  });

  final List<ComeBack> entries;
  final double edge;
  final double cardSize;
  final bool offline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final now = ref.watch(clockProvider)();
    final images = ref.watch(imageServiceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          s.comesBack,
          horizontalPadding: edge,
          actionLabel: s.seeAll,
          onAction: () => unawaited(
            context.pushNamed(branchAwareName(context, Routes.comesBack)),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(edge, 0, edge, 12),
          child: Text(
            offline ? s.comesBackOffline : s.comesBackNote,
            style: RondoText.caption.copyWith(fontSize: 14, color: p.soft),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: edge),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              for (final entry in entries.take(8))
                SizedBox(
                  width: cardSize,
                  child: Semantics(
                    button: true,
                    child: InkWell(
                      onTap: () => openAlbum(context, entry.album),
                      onLongPress: () =>
                          showAlbumMenu(context, ref, entry.album),
                      borderRadius: BorderRadius.circular(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CoverArt(
                            size: cardSize,
                            radius: 14,
                            image: images.itemImage(entry.album),
                          ),
                          const SizedBox(height: 12),
                          TitleLines(
                            title: comeBackTitle(
                              s,
                              entry,
                              short: true,
                              now: now,
                            ),
                            subtitle: [
                              entry.album.name,
                              entry.album.albumArtist ??
                                  entry.album.artistLabel,
                            ].where((part) => part.isNotEmpty).join(', '),
                            titleStyle: RondoText.rowTitle.copyWith(
                              fontSize: 17,
                              height: 1.3,
                            ),
                            titleLines: 2,
                            subtitleLines: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
