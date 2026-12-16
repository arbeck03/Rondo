import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_activity_provider.dart';
import 'package:jplayer/src/domain/providers/download_badge_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/downloads_revision_provider.dart';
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
    this.songsKey,
    super.key,
  });

  final LibraryItem item;
  final Future<List<LibraryItem>> Function() songs;

  /// Changes whenever the list [songs] returns changes (the page's own list),
  /// so the count of songs not yet downloaded is taken again.
  final Object? songsKey;

  /// False for a smart playlist that can't be kept up to date offline.
  final bool canDownload;

  @override
  ConsumerState<CollectionDownloadIcon> createState() =>
      _CollectionDownloadIconState();
}

class _CollectionDownloadIconState
    extends ConsumerState<CollectionDownloadIcon> {
  var _preparing = false;

  /// Songs of the collection that a downloaded copy still lacks.
  var _missing = 0;
  List<LibraryItem>? _knownSongs;
  var _checking = false;
  bool? _recheck;

  LibraryItem get _item => widget.item;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkMissing());
  }

  @override
  void didUpdateWidget(CollectionDownloadIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.songsKey, widget.songsKey) ||
        oldWidget.canDownload != widget.canDownload) {
      unawaited(_checkMissing());
    }
  }

  bool get _canCheck =>
      widget.canDownload &&
      !ref.read(isOfflineProvider) &&
      ref.read(downloadBadgeProvider((_item.kind, _item.id))) ==
          DownloadBadge.downloaded;

  /// Counts the missing songs, as the phone's button; [refetch] asks
  /// [CollectionDownloadIcon.songs] for the list again.
  Future<void> _checkMissing({bool refetch = true}) async {
    if (_checking) {
      _recheck = (_recheck ?? false) || refetch;
      return;
    }
    _checking = true;
    try {
      var missing = 0;
      if (_canCheck) {
        final songs = refetch || _knownSongs == null
            ? await widget.songs()
            : _knownSongs!;
        _knownSongs = songs;
        if (!mounted) return;
        missing = await ref
            .read(downloadManagerProvider)
            .missingFrom(_item, songs);
      }
      if (mounted && missing != _missing) setState(() => _missing = missing);
    } on Object catch (error) {
      debugPrint('[Downloads] counting missing songs failed: $error');
    } finally {
      _checking = false;
      final again = _recheck;
      _recheck = null;
      if (again != null && mounted) unawaited(_checkMissing(refetch: again));
    }
  }

  Future<void> _downloadRemaining() async {
    final s = S.of(context);
    final missing = _missing;
    setState(() => _preparing = true);
    final List<LibraryItem> list;
    try {
      list = await widget.songs();
    } on Object {
      if (mounted) setState(() => _preparing = false);
      return _say(s.notAvailableOffline);
    }
    if (!mounted) return;
    _knownSongs = list;
    final download = ref
        .read(downloadManagerProvider)
        .downloadRemaining(_item, list);
    setState(() {
      _preparing = false;
      _missing = 0;
    });
    _say('Downloading $missing new ${missing == 1 ? 'song' : 'songs'}');
    await download;
    if (mounted) unawaited(_checkMissing(refetch: false));
  }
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
    ref
      ..listen(downloadBadgeProvider((_item.kind, _item.id)), (previous, next) {
        if (next != previous) unawaited(_checkMissing());
      })
      ..listen(downloadsRevisionProvider, (previous, next) {
        if (next != previous) unawaited(_checkMissing(refetch: false));
      })
      ..listen(isOfflineProvider, (previous, next) {
        if (next != previous) unawaited(_checkMissing());
      });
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
    final button = HeroIconButton(
      icon: done ? DeskIcons.checkCircle : DeskIcons.download,
      label: done ? s.removeDownload : s.download,
      toggled: done,
      color: done ? palette.downloaded : null,
      onPressed: () => unawaited(done ? _remove() : _download()),
    );
    final missing = _missing;
    if (!done ||
        missing == 0 ||
        !widget.canDownload ||
        ref.watch(isOfflineProvider)) {
      return button;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            HeroIconButton(
              icon: DeskIcons.download,
              label: 'Download $missing new ${missing == 1 ? 'song' : 'songs'}',
              onPressed: () => unawaited(_downloadRemaining()),
            ),
            Positioned(
              right: -4,
              top: -4,
              child: IgnorePointer(
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: palette.accent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    missing > 999 ? '999+' : '$missing',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      height: 18 / 11,
                      fontWeight: FontWeight.w800,
                      color: palette.onAccent,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        button,
      ],
    );
  }
}
