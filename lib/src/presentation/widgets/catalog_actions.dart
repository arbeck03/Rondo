import 'dart:async';

import 'package:jplayer/src/presentation/widgets/external_album_actions.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/adaptive_dialog_action.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/lidarr_add_sheet.dart';
import 'package:optional_features/lidarr.dart';

export 'package:jplayer/src/domain/providers/lidarr_provider.dart'
    show LidarrAlbumTarget, LidarrArtistTarget, LidarrTarget;

List<ContextMenuAction> catalogItemActions(
  BuildContext context,
  LidarrTarget target,
) => [
  ContextMenuAction(
    entry: ContextMenuEntry.addToLidarr,
    icon: const Icon(Icons.library_add_outlined),
    label: const Text('Add to Lidarr'),
    run: () => showLidarrAddSheet(context, target),
  ),
];

class CatalogContextMenuRegion extends ConsumerWidget {
  const CatalogContextMenuRegion({
    required this.child,
    this.target,
    this.actionsBuilder,
    this.onTap,
    super.key,
  });

  final Widget child;
  final LidarrTarget? target;
  final List<ContextMenuAction> Function(BuildContext context)? actionsBuilder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = this.target;
    final lidarr = target != null && ref.watch(lidarrAddVisibleProvider);
    // An album that can be streamed has a library album's menu too.
    final album =
        target is LidarrAlbumTarget &&
            ref.watch(octoProvider.select((octo) => octo.isReady))
        ? target.album
        : null;
    final actions =
        actionsBuilder ??
        (lidarr || album != null
            ? (BuildContext context) => [
                if (album != null) ...externalAlbumActions(context, ref, album),
                if (lidarr) ...catalogItemActions(context, target),
              ]
            : null);
    return GestureDetector(
      onTap: onTap,
      onLongPress: actions == null
          ? null
          : () => showLongPressContextMenuSheet(
              context,
              actions: actions(context),
            ),
      onSecondaryTapUp: actions != null
          ? (details) => showContextMenu(
              context,
              position: details.globalPosition,
              actions: actions(context),
            )
          : null,
      behavior: HitTestBehavior.opaque,
      child: child,
    );
  }
}

class AddToLidarrButton extends ConsumerWidget {
  const AddToLidarrButton({
    required this.target,
    this.fullWidth = false,
    super.key,
  });

  final LidarrTarget target;

  /// Phone layout (`ice-C-Album`, `ice-C-Artist`): a 48 px button across the
  /// page, filled with the accent while there is something to add.
  final bool fullWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(lidarrAddVisibleProvider)) {
      if (!ref.watch(lidarrConnectHintProvider)) return const SizedBox.shrink();
      return Text(
        'Connect your Lidarr in Settings > Integrations to add music',
        style: RondoText.caption.copyWith(
          color: AppPalette.from(context).muted,
        ),
      );
    }
    final status = switch (target) {
      LidarrAlbumTarget(:final album) =>
        ref
            .watch(
              lidarrAlbumStatusProvider(lidarrAlbumKey(album)),
            )
            .valueOrNull,
      LidarrArtistTarget(:final artist) =>
        ref
            .watch(
              lidarrArtistStatusProvider((
                name: artist.name,
                musicBrainzId: musicBrainzArtistOf(artist),
              )),
            )
            .valueOrNull,
    };
    final (label, icon) = switch (status?.state) {
      null || LidarrEntityState.notAdded => (
        'Add to Lidarr',
        Icons.library_add_outlined,
      ),
      LidarrEntityState.added => (
        switch (target) {
          LidarrArtistTarget() => 'Already in Lidarr',
          LidarrAlbumTarget() => 'In Lidarr, not monitored',
        },
        Icons.library_add_check,
      ),
      LidarrEntityState.monitored => ('Monitored', Icons.schedule),
      LidarrEntityState.downloading => (
        'Adding ${((status?.progress ?? 0) * 100).round()}%',
        Icons.hourglass_top,
      ),
      LidarrEntityState.downloaded => ('Added', Icons.check),
    };
    final color = Theme.of(context).colorScheme.onSurface;
    final albumId = status?.albumId;
    final canSearch =
        status?.state == LidarrEntityState.monitored && albumId != null;
    if (fullWidth) {
      void open() => unawaited(showLidarrAddSheet(context, target));
      final notAdded =
          status == null || status.state == LidarrEntityState.notAdded;
      return Row(
        children: [
          Expanded(
            child: notAdded
                ? PrimaryButton(label: label, icon: icon, onPressed: open)
                : SecondaryButton(
                    label: label,
                    icon: icon,
                    expand: true,
                    onPressed: open,
                  ),
          ),
          if (canSearch) ...[
            const SizedBox(width: 8),
            SecondaryButton(
              label: 'Search again',
              icon: Icons.refresh,
              onPressed: () => unawaited(_confirmSearch(context, ref, albumId)),
            ),
          ],
        ],
      );
    }
    ButtonStyle style({BorderRadius? radius}) => OutlinedButton.styleFrom(
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      foregroundColor: color,
      side: BorderSide(color: color.withValues(alpha: 0.4)),
      shape: radius == null
          ? null
          : RoundedRectangleBorder(borderRadius: radius),
    );
    final main = OutlinedButton.icon(
      onPressed: () => unawaited(showLidarrAddSheet(context, target)),
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: style(
        radius: canSearch
            ? const BorderRadius.horizontal(left: Radius.circular(20))
            : null,
      ),
    );
    if (!canSearch) return main;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        main,
        Transform.translate(
          offset: const Offset(-1, 0),
          child: OutlinedButton(
            onPressed: () => unawaited(_confirmSearch(context, ref, albumId)),
            style:
                style(
                  radius: const BorderRadius.horizontal(
                    right: Radius.circular(20),
                  ),
                ).copyWith(
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
            child: const Tooltip(
              message: 'Search again',
              child: Icon(Icons.refresh, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmSearch(
    BuildContext context,
    WidgetRef ref,
    int albumId,
  ) async {
    final title = switch (target) {
      LidarrAlbumTarget(:final album) => album.title,
      LidarrArtistTarget(:final artist) => artist.name,
    };
    final confirmed = await showAppDialog<bool>(
      context,
      builder: (context) => AlertDialog.adaptive(
        title: Text.rich(
          TextSpan(
            text: 'Ask Lidarr to search for ',
            children: [
              TextSpan(
                text: '"$title"',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: ' again?'),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        actions: [
          AdaptiveDialogAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          AdaptiveDialogAction(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Search'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(lidarrAdderProvider).searchAlbum(albumId);
      messenger.showSnackBar(
        SnackBar(content: Text('Lidarr is searching for "$title"')),
      );
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            error is LidarrException
                ? error.message
                : 'Lidarr request failed: $error',
          ),
        ),
      );
    }
  }
}
