import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// A cover without text. Its name is spoken, and stands at the top of the
/// menu that holding it opens.
class WallCover extends ConsumerWidget {
  const WallCover({
    required this.item,
    required this.onTap,
    required this.actionsBuilder,
    super.key,
  });

  final LibraryItem item;
  final VoidCallback onTap;
  final List<ContextMenuAction> Function(BuildContext) actionsBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artist = item.albumArtist ?? '';
    final image = ref.watch(imageServiceProvider).itemImage(item);
    void openMenu() => unawaited(
      showLongPressContextMenuSheet(
        context,
        actions: actionsBuilder(context),
        header: ContextMenuHeader(
          title: item.name,
          subtitle: artist.isEmpty ? null : artist,
          image: image,
        ),
      ),
    );
    return Semantics(
      button: true,
      image: true,
      label: artist.isEmpty
          ? item.name
          : S.of(context).coverOf(item.name, artist),
      onLongPress: openMenu,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final radius = item.kind == ItemKind.artist
              ? constraints.maxWidth / 2
              : 6.0;
          return InkWell(
            borderRadius: BorderRadius.circular(radius),
            onTap: onTap,
            onLongPress: openMenu,
            onSecondaryTapUp: (details) => showContextMenu(
              context,
              position: details.globalPosition,
              actions: actionsBuilder(context),
            ),
            child: CoverArt(
              size: constraints.maxWidth,
              radius: radius,
              image: image,
            ),
          );
        },
      ),
    );
  }
}

/// A grid of square covers with [textExtent] of text under each, so the
/// covers stay square at every width and text size.
class CoverGridDelegate extends SliverGridDelegateWithMaxCrossAxisExtent {
  const CoverGridDelegate({
    required double maxExtent,
    required this.textExtent,
    super.mainAxisSpacing,
    super.crossAxisSpacing,
  }) : super(maxCrossAxisExtent: maxExtent);

  final double textExtent;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final count =
        (constraints.crossAxisExtent / (maxCrossAxisExtent + crossAxisSpacing))
            .ceil()
            .clamp(1, 100);
    final width =
        (constraints.crossAxisExtent - crossAxisSpacing * (count - 1)) / count;
    final height = width + textExtent;
    return SliverGridRegularTileLayout(
      crossAxisCount: count,
      mainAxisStride: height + mainAxisSpacing,
      crossAxisStride: width + crossAxisSpacing,
      childMainAxisExtent: height,
      childCrossAxisExtent: width,
      reverseCrossAxis: axisDirectionIsReversed(constraints.crossAxisDirection),
    );
  }

  @override
  bool shouldRelayout(SliverGridDelegateWithMaxCrossAxisExtent oldDelegate) =>
      oldDelegate is! CoverGridDelegate ||
      oldDelegate.textExtent != textExtent ||
      super.shouldRelayout(oldDelegate);
}
