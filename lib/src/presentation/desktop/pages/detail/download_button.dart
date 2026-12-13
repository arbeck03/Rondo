import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_activity_provider.dart';
import 'package:jplayer/src/domain/providers/download_badge_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_parts.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// The header's download button of an album or playlist, as the phone's:
/// download, stop while it runs, remove once done.
class CollectionDownloadIcon extends ConsumerStatefulWidget {
  const CollectionDownloadIcon({
    required this.item,
    required this.songs,
    this.canDownload = true,
    super.key,
  });

  final LibraryItem item;
  final Future<List<LibraryItem>> Function() songs;

  /// False for a smart playlist that can't be kept up to date offline.
  final bool canDownload;

  @override
  ConsumerState<CollectionDownloadIcon> createState() =>
      _CollectionDownloadIconState();
}

class _CollectionDownloadIconState
    extends ConsumerState<CollectionDownloadIcon> {
  var _preparing = false;

  LibraryItem get _item => widget.item;
  bool get _album => _item.kind == ItemKind.album;

  void _say(String message) {
    if (mounted) showDeskToast(context, message);
  }

  Future<void> _download() async {
    final s = S.of(context);
    setState(() => _preparing = true);
    final List<LibraryItem> songs;
    try {
      songs = await widget.songs();
    } on Object {
      if (mounted) setState(() => _preparing = false);
      return _say(s.notAvailableOffline);
    }
    if (songs.isEmpty) {
      if (mounted) setState(() => _preparing = false);
      return _say(s.nothingToDownload);
    }
    final manager = ref.read(downloadManagerProvider);
    final download = _album
        ? manager.downloadAlbum(_item, songs)
        : manager.downloadPlaylist(_item, songs);
    if (mounted) setState(() => _preparing = false);
    await download;
  }

  Future<void> _delete() {
    final manager = ref.read(downloadManagerProvider);
    return _album
        ? manager.deleteAlbum(_item.id)
        : manager.deletePlaylist(_item.id);
  }

  Future<void> _remove() async {
    final s = S.of(context);
    final sure = await confirmDesk(
      context,
      title: s.removeDownloadOf(_item.name),
      message: s.removeDownloadMessage,
      confirmLabel: s.removeDownload,
      cancelLabel: s.cancel,
    );
    if (!sure || !mounted) return;
    await _delete();
    _say(s.downloadRemoved);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final badge = ref.watch(downloadBadgeProvider((_item.kind, _item.id)));
    if (badge == null &&
        (!widget.canDownload || ref.watch(isOfflineProvider))) {
      return const SizedBox.shrink();
    }
    if (_preparing || badge == DownloadBadge.downloading) {
      final progress = _preparing
          ? null
          : ref.watch(downloadProgressProvider(_item.id));
      return Stack(
        alignment: Alignment.center,
        children: [
          HeroIconButton(
            icon: DeskIcons.close,
            label: s.stopDownload,
            onPressed: _preparing ? null : () => unawaited(_delete()),
          ),
          IgnorePointer(
            child: SizedBox.square(
              dimension: 34,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 2,
                color: palette.accent,
                backgroundColor: palette.heroButton,
              ),
            ),
          ),
        ],
      );
    }
    final done = badge != null;
    return HeroIconButton(
      icon: done ? DeskIcons.checkCircle : DeskIcons.download,
      label: done ? s.removeDownload : s.download,
      toggled: done,
      color: done ? palette.downloaded : null,
      onPressed: () => unawaited(done ? _remove() : _download()),
    );
  }
}
