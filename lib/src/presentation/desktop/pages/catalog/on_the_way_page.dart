import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/on_the_way.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:url_launcher/url_launcher.dart';

/// What Lidarr is fetching for the user's server.
class DeskOnTheWayPage extends ConsumerWidget {
  const DeskOnTheWayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final account = ref.watch(lidarrAccountProvider);
    final albums = ref.watch(onTheWayProvider);
    final list = albums.valueOrNull ?? const <OnTheWayAlbum>[];
    final web = account.isConnected ? Uri.tryParse(account.url) : null;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        DeskMetrics.contentSide,
        DeskMetrics.contentTop,
        DeskMetrics.contentSide + DeskMetrics.contentEndExtra,
        DeskMetrics.contentBottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DeskPageHeader(
            title: s.onTheWay,
            subtitle: s.onTheWayExplained,
            actions: [
              if (web != null)
                PillButton(
                  label: s.openLidarr,
                  icon: DeskIcons.external,
                  height: 40,
                  onPressed: () =>
                      launchUrl(web, mode: LaunchMode.externalApplication),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 60),
              child: albums.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : DeskEmptyState(
                      icon: albums.hasError
                          ? DeskIcons.warning
                          : DeskIcons.download,
                      title: albums.hasError
                          ? s.lidarrUnreachable
                          : web == null
                          ? s.lidarrNotConnected
                          : s.nothingOnTheWay,
                      message: albums.hasError
                          ? '${albums.error}'
                          : web == null
                          ? s.lidarrConnectFirst
                          : s.nothingOnTheWayMessage,
                    ),
            )
          else
            for (final album in list) _Row(album: album, web: web),
        ],
      ),
    );
  }
}

String onTheWayStatus(S s, OnTheWayAlbum album) => switch (album.state) {
  OnTheWayState.searching => s.lookingForCopy,
  OnTheWayState.waiting => s.waitingToDownload,
  OnTheWayState.downloading => switch (album.timeLeft) {
    final left? when left.inHours > 0 => s.downloadingHoursLeft(left.inHours),
    final left? when left > Duration.zero => s.downloadingMinutesLeft(
      (left.inSeconds / 60).ceil(),
    ),
    _ => s.downloadingNow,
  },
  OnTheWayState.paused => s.downloadPaused,
  OnTheWayState.importing => s.addingToServer,
  OnTheWayState.stuck => s.lidarrNeedsYou,
};

class _Row extends ConsumerWidget {
  const _Row({required this.album, required this.web});

  final OnTheWayAlbum album;
  final Uri? web;

  Future<void> _searchAgain(BuildContext context, WidgetRef ref) async {
    final s = S.of(context);
    try {
      await ref.read(lidarrAdderProvider).searchAlbum(album.albumId!);
      ref.invalidate(onTheWayProvider);
      if (context.mounted) {
        showDeskToast(context, s.lidarrLooksAgain(album.title));
      }
    } on Object catch (error) {
      if (context.mounted) showDeskToast(context, '$error', problem: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final account = ref.watch(lidarrAccountProvider);
    final id = album.albumId;
    final percent = (album.progress * 100).round();
    final status = onTheWayStatus(s, album);
    final foreign = album.foreignAlbumId;
    final page = web == null || foreign == null || foreign.isEmpty
        ? null
        : Uri.tryParse('$web/album/$foreign');

    final progress = Semantics(
      label: percent > 0 ? '$status, $percent%' : status,
      excludeSemantics: true,
      child: Column(
        spacing: 9,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.menu.copyWith(
                    fontWeight: FontWeight.w400,
                    color: album.state == OnTheWayState.stuck
                        ? palette.error
                        : palette.text,
                  ),
                ),
              ),
              if (percent > 0)
                Text(
                  '$percent%',
                  style: DeskText.menu.copyWith(
                    fontWeight: FontWeight.w400,
                    color: palette.muted,
                  ),
                ),
            ],
          ),
          DeskProgressBar(value: album.progress),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          DeskCover(
            size: 76,
            radius: 12,
            image: id == null || !account.isConnected
                ? null
                : CachedNetworkImageProvider(
                    '${account.url}/api/v1/mediacover/album/$id/cover.jpg',
                    headers: {'X-Api-Key': account.apiKey},
                  ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  album.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.body.copyWith(
                    fontSize: 17,
                    color: palette.text,
                  ),
                ),
                Text(
                  [
                    ?album.artist,
                    if (album.year case final year?) '$year',
                  ].join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.caption.copyWith(color: palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: progress,
            ),
          ),
          const SizedBox(width: 20),
          Builder(
            builder: (anchor) => DeskIconButton(
              icon: DeskIcons.more,
              label: s.optionsFor(album.title),
              size: 40,
              iconSize: 20,
              color: palette.muted,
              onPressed: id == null && page == null
                  ? null
                  : () => unawaited(
                      showDeskMenu(
                        anchor,
                        position: menuAnchorBelow(anchor),
                        entries: [
                          if (id != null)
                            DeskMenuItem(
                              label: s.searchAgain,
                              icon: DeskIcons.refresh,
                              onSelected: () =>
                                  unawaited(_searchAgain(context, ref)),
                            ),
                          if (page != null)
                            DeskMenuItem(
                              label: s.openInLidarr,
                              icon: DeskIcons.external,
                              onSelected: () => launchUrl(
                                page,
                                mode: LaunchMode.externalApplication,
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
