import 'dart:async';

import 'package:jplayer/src/presentation/widgets/external_album_actions.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/domain/providers/on_the_way_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/get_sheet.dart';
import 'package:optional_features/lidarr.dart';

export 'package:jplayer/src/domain/providers/lidarr_provider.dart'
    show LidarrAlbumTarget, LidarrArtistTarget, LidarrTarget;

/// The menu rows of something the library lacks: getting it, and keeping an
/// album on the list.
List<ContextMenuAction> catalogItemActions(
  BuildContext context,
  LidarrTarget target,
) {
  final s = S.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final album = switch (target) {
    LidarrAlbumTarget(:final album) => album,
    LidarrArtistTarget() => null,
  };
  final remembered =
      album != null && container.read(onTheWayProvider).remembers(album.key);
  return [
    if (container.read(lidarrAddVisibleProvider))
      ContextMenuAction(
        entry: ContextMenuEntry.addToLidarr,
        icon: const RondoIcon(RondoIcons.plus, size: 22),
        label: Text(album == null ? s.getEverything : s.getThisAlbum),
        run: () => showGetSheet(context, target),
      ),
    if (album != null)
      ContextMenuAction(
        entry: ContextMenuEntry.remember,
        icon: const RondoIcon(RondoIcons.bookmark, size: 22),
        label: Text(remembered ? s.forgetIt : s.rememberIt),
        run: () async {
          final list = container.read(onTheWayProvider.notifier);
          remembered ? list.forget(album) : list.remember(album);
        },
      ),
  ];
}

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
    final shown =
        target is LidarrAlbumTarget ||
        (target != null && ref.watch(lidarrAddVisibleProvider));
    // An album that can be streamed has a library album's menu too.
    final album =
        target is LidarrAlbumTarget &&
            ref.watch(octoProvider.select((octo) => octo.isReady))
        ? target.album
        : null;
    final actions =
        actionsBuilder ??
        (shown
            ? (BuildContext context) => [
                if (album != null) ...externalAlbumActions(context, ref, album),
                ...catalogItemActions(context, target!),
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

/// The two buttons of an album the library lacks (board `CatAlbum`): getting
/// it, or how far it is, and remembering it.
class GetAlbumButtons extends ConsumerWidget {
  const GetAlbumButtons({required this.album, super.key});

  final CatalogAlbum album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final remembered = ref.watch(isRememberedProvider(album.key));
    final remember = SecondaryButton(
      label: remembered ? s.rememberedIt : s.rememberIt,
      icon: remembered ? RondoIcons.check : RondoIcons.bookmark,
      expand: true,
      onPressed: () {
        final list = ref.read(onTheWayProvider.notifier);
        remembered ? list.forget(album) : list.remember(album);
      },
    );
    if (!ref.watch(lidarrAddVisibleProvider)) return remember;
    final status = ref
        .watch(lidarrAlbumStatusProvider(lidarrAlbumKey(album)))
        .valueOrNull;
    void follow() {
      if (status?.albumId case final id?) {
        ref.read(lidarrAdderProvider).follow(id, album);
      }
      openOnTheWay(context);
    }

    return switch (status?.state) {
      LidarrEntityState.monitored ||
      LidarrEntityState.downloading => SecondaryButton(
        label: status!.state == LidarrEntityState.downloading
            ? '${s.onTheWay}, '
                  '${s.wayPercent('${((status.progress ?? 0) * 100).round()}')}'
            : s.onTheWay,
        icon: RondoIcons.clock,
        expand: true,
        onPressed: follow,
      ),
      LidarrEntityState.downloaded => Row(
        children: [
          RondoIcon(
            RondoIcons.checkCircle,
            size: 20,
            color: AppPalette.from(context).muted,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              s.lidarrHasIt,
              style: RondoText.body.copyWith(
                color: AppPalette.from(context).muted,
              ),
            ),
          ),
        ],
      ),
      _ => ButtonPair(
        first: PrimaryButton(
          label: s.getThisAlbum,
          icon: RondoIcons.plus,
          onPressed: () =>
              unawaited(showGetSheet(context, LidarrAlbumTarget(album))),
        ),
        second: remember,
      ),
    };
  }
}

/// The two buttons of an artist the library lacks (board `CatArtist`).
class GetArtistButtons extends ConsumerStatefulWidget {
  const GetArtistButtons({required this.artist, super.key});

  final CatalogArtist artist;

  @override
  ConsumerState<GetArtistButtons> createState() => _GetArtistButtonsState();
}

class _GetArtistButtonsState extends ConsumerState<GetArtistButtons> {
  var _busy = false;

  LidarrArtistTarget get _target => LidarrArtistTarget(widget.artist);

  Future<void> _stopWatching() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final artist = lidarrArtistOf(
        await ref.read(lidarrArtistsProvider.future),
        lidarrArtistKey(widget.artist),
      );
      if (artist != null) {
        await ref.read(lidarrAdderProvider).stopWatching(artist);
      }
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(error is LidarrException ? error.message : '$error'),
        ),
      );
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(lidarrAddVisibleProvider)) return const SizedBox.shrink();
    final s = S.of(context);
    final watching =
        ref
            .watch(lidarrArtistStatusProvider(lidarrArtistKey(widget.artist)))
            .valueOrNull
            ?.state ==
        LidarrEntityState.monitored;
    return ButtonPair(
      first: PrimaryButton(
        label: s.getEverything,
        icon: RondoIcons.plus,
        onPressed: () => unawaited(showGetSheet(context, _target)),
      ),
      second: Semantics(
        toggled: watching,
        child: SecondaryButton(
          label: watching ? s.watchingArtist : s.watchArtist,
          icon: watching ? RondoIcons.check : RondoIcons.bell,
          expand: true,
          busy: _busy,
          onPressed: () => unawaited(
            watching
                ? _stopWatching()
                : showGetSheet(context, _target, everything: false),
          ),
        ),
      ),
    );
  }
}

/// Beside an album the library lacks: getting it, or how far it is.
class GetAlbumTrailing extends StatelessWidget {
  const GetAlbumTrailing({required this.album, this.status, super.key});

  final CatalogAlbum album;
  final LidarrEntityStatus? status;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    return switch (status?.state) {
      LidarrEntityState.downloading => InkWell(
        onTap: () => openOnTheWay(context),
        customBorder: const CircleBorder(),
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: ProgressRing(
              value: status!.progress ?? 0,
              size: 38,
              semanticLabel: s.onTheWayPercent(
                '${((status!.progress ?? 0) * 100).round()}',
              ),
            ),
          ),
        ),
      ),
      LidarrEntityState.monitored => RondoIconButton(
        icon: RondoIcons.clock,
        label: s.onTheWay,
        size: 22,
        color: p.muted,
        onPressed: () => openOnTheWay(context),
      ),
      LidarrEntityState.downloaded => SizedBox.square(
        dimension: 48,
        child: Center(
          child: RondoIcon(
            RondoIcons.checkCircle,
            size: 22,
            color: p.muted,
            semanticLabel: s.lidarrHasIt,
          ),
        ),
      ),
      _ => SecondaryButton(
        label: s.getLabel,
        height: 38,
        onPressed: () =>
            unawaited(showGetSheet(context, LidarrAlbumTarget(album))),
      ),
    };
  }
}
