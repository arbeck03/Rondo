import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/downloaded_playlists_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/smart_playlist_actions.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';

/// When a playlist of rules was last filled, and how often that happens.
/// Tapping it changes how often, or checks the rules now.
class SmartPlaylistStatus extends ConsumerWidget {
  const SmartPlaylistStatus({
    required this.playlistId,
    required this.snapshot,
    required this.refreshing,
    required this.onRefresh,
    super.key,
  });

  final String playlistId;
  final SmartSnapshot? snapshot;
  final bool refreshing;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlist = ref.watch(smartPlaylistProvider(playlistId));
    if (playlist == null) return const SizedBox.shrink();
    final s = S.of(context);
    final p = AppPalette.from(context);
    final style = RondoText.body.copyWith(color: p.muted, height: 1.4);
    final snapshot = this.snapshot;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        InkWell(
          onTap: () => unawaited(
            chooseSmartRefresh(
              context,
              ref,
              playlist,
              onRefresh: refreshing ? null : onRefresh,
            ),
          ),
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                if (refreshing)
                  WaitingRing(size: 20, color: p.text)
                else
                  RondoIcon(RondoIcons.refresh, size: 20, color: p.muted),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    refreshing
                        ? s.checking
                        : smartStatusLabel(s, playlist, snapshot),
                    style: style,
                  ),
                ),
                const RowChevron(),
              ],
            ),
          ),
        ),
        SmartPlaylistNotes(playlist: playlist, snapshot: snapshot),
      ],
    );
  }
}

/// "Checked 3 h ago, changes every day".
String smartStatusLabel(S s, SmartPlaylist playlist, SmartSnapshot? snapshot) {
  final how = smartRefreshWords(s, playlist.refresh);
  if (snapshot == null) return s.changesHow(how);
  return s.updatedAgo(
    smartUpdatedLabel(s, snapshot.refreshedAt, now: DateTime.now()),
    how,
  );
}

/// What needs saying about the songs of [playlist]: that there are more, or
/// that the saved ones stay as they are.
class SmartPlaylistNotes extends StatelessWidget {
  const SmartPlaylistNotes({
    required this.playlist,
    required this.snapshot,
    super.key,
  });

  final SmartPlaylist playlist;
  final SmartSnapshot? snapshot;

  @override
  Widget build(BuildContext context) {
    final style = RondoText.body.copyWith(
      color: AppPalette.from(context).muted,
      height: 1.4,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (snapshot?.truncated ?? false)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(S.of(context).rulesTruncated, style: style),
          ),
        if (!playlist.downloadable)
          _FrozenDownloadNote(playlistId: playlist.id, style: style),
      ],
    );
  }
}

/// Asks how often [playlist] changes; [onRefresh] checks its rules now.
Future<void> chooseSmartRefresh(
  BuildContext context,
  WidgetRef ref,
  SmartPlaylist playlist, {
  required VoidCallback? onRefresh,
}) async {
  final s = S.of(context);
  final chosen = await showRondoSheet<SmartRefresh?>(
    context,
    builder: (sheet) => SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 34),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            SheetTitle(s.howOftenChanges),
            for (final refresh in SmartRefresh.values)
              RadioRow(
                label: smartRefreshLabel(s, refresh),
                selected: refresh == playlist.refresh,
                onTap: () => Navigator.of(sheet).pop(refresh),
              ),
            const SheetDivider(),
            SheetRow(
              icon: RondoIcons.refresh,
              label: s.checkNow,
              onTap: onRefresh == null
                  ? null
                  : () {
                      Navigator.of(sheet).pop();
                      onRefresh();
                    },
            ),
          ],
        ),
      ),
    ),
  );
  if (chosen == null || chosen == playlist.refresh || !context.mounted) {
    return;
  }
  if (chosen == SmartRefresh.live &&
      !await confirmEveryTimeRefresh(context, ref, playlist)) {
    return;
  }
  await ref
      .read(smartPlaylistsProvider.notifier)
      .edit(playlist.id, refresh: chosen);
}

class _FrozenDownloadNote extends ConsumerWidget {
  const _FrozenDownloadNote({required this.playlistId, required this.style});

  final String playlistId;
  final TextStyle style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final download = ref.watch(
      downloadedPlaylistsProvider.select(
        (downloads) => downloads.valueOrNull
            ?.where((download) => download.item.id == playlistId)
            .firstOrNull,
      ),
    );
    if (download == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.frozenDownload(
            MaterialLocalizations.of(
              context,
            ).formatMediumDate(download.downloadDate),
          ),
          style: style,
        ),
        Transform.translate(
          offset: const Offset(-8, 0),
          child: TextAction(
            label: s.removeSaved,
            color: AppPalette.from(context).text,
            onPressed: () => unawaited(
              ref.read(downloadManagerProvider).deletePlaylist(playlistId),
            ),
          ),
        ),
      ],
    );
  }
}
