import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_activity_provider.dart';
import 'package:jplayer/src/domain/providers/download_badge_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/downloads_revision_provider.dart';
import 'package:jplayer/src/presentation/pages/queue_cache_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

class CollectionDownloadButtonKeys {
  const CollectionDownloadButtonKeys({
    required this.download,
    required this.delete,
    required this.confirmationDialog,
    this.downloadRemaining,
  });

  final Key download;
  final Key delete;
  final Key confirmationDialog;
  final Key? downloadRemaining;
}

class CollectionDownloadButton extends ConsumerStatefulWidget {
  const CollectionDownloadButton({
    required this.item,
    required this.songs,
    this.canDownload = true,
    this.songsKey,
    this.testKeys,
    super.key,
  });

  final LibraryItem item;
  final Future<List<LibraryItem>> Function() songs;
  final bool canDownload;

  /// Changes whenever the list [songs] returns changes (the page's own list,
  /// say), so the count of songs not yet downloaded is taken again.
  final Object? songsKey;
  final CollectionDownloadButtonKeys? testKeys;

  @override
  ConsumerState<CollectionDownloadButton> createState() =>
      _CollectionDownloadButtonState();
}

class _CollectionDownloadButtonState
    extends ConsumerState<CollectionDownloadButton> {
  var _preparing = false;

  /// Songs of the collection that a downloaded copy still lacks.
  var _missing = 0;
  List<LibraryItem>? _knownSongs;
  var _checking = false;
  bool? _recheck;

  LibraryItem get item => widget.item;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkMissing());
  }

  @override
  void didUpdateWidget(CollectionDownloadButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.songsKey, widget.songsKey) ||
        oldWidget.canDownload != widget.canDownload) {
      unawaited(_checkMissing());
    }
  }

  bool get _canCheck =>
      widget.canDownload &&
      !ref.read(isOfflineProvider) &&
      ref.read(downloadBadgeProvider((item.kind, item.id))) ==
          DownloadBadge.downloaded;

  /// Counts the missing songs; [refetch] asks [CollectionDownloadButton.songs]
  /// for the list again instead of using the last one.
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
            .missingFrom(item, songs);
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

  bool get _isAlbum => item.kind == ItemKind.album;

  String get _noun => _isAlbum ? 'album' : 'playlist';

  @override
  Widget build(BuildContext context) {
    final badge = ref.watch(downloadBadgeProvider((item.kind, item.id)));
    ref
      ..listen(downloadBadgeProvider((item.kind, item.id)), (previous, next) {
        if (next != previous) unawaited(_checkMissing());
      })
      ..listen(downloadsRevisionProvider, (previous, next) {
        if (next != previous) unawaited(_checkMissing(refetch: false));
      })
      ..listen(isOfflineProvider, (previous, next) {
        if (next != previous) unawaited(_checkMissing());
      });
    if (badge == null &&
        (!widget.canDownload || ref.watch(isOfflineProvider))) {
      return const SizedBox.shrink();
    }
    final s = S.of(context);
    final p = AppPalette.from(context);
    if (_preparing || badge == DownloadBadge.downloading) {
      return Semantics(
        button: true,
        child: InkResponse(
          key: widget.testKeys?.delete,
          onTap: _preparing ? null : _cancel,
          radius: 24,
          child: Tooltip(
            message: s.stopSaving,
            child: SizedBox.square(
              dimension: 48,
              child: Center(
                child: _preparing
                    ? WaitingRing(size: 24, color: p.accent)
                    : ProgressRing(
                        value:
                            ref.watch(downloadProgressProvider(item.id)) ?? 0,
                        size: 26,
                        color: p.accent,
                        child: RondoIcon(
                          RondoIcons.close,
                          size: 12,
                          color: p.text,
                        ),
                      ),
              ),
            ),
          ),
        ),
      );
    }
    final button = RondoIconButton(
      key: badge == null ? widget.testKeys?.download : widget.testKeys?.delete,
      onPressed: badge == null ? _download : _remove,
      label: badge == null ? s.saveOnThisPhone : s.savedOnThisPhone,
      icon: badge == null ? RondoIcons.download : RondoIcons.checkCircle,
      color: badge == null ? null : p.accent,
    );
    final missing = _missing;
    if (badge == null ||
        missing == 0 ||
        !widget.canDownload ||
        ref.watch(isOfflineProvider)) {
      return button;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Badge(
          label: Text(missing > 999 ? '999+' : '$missing'),
          offset: const Offset(-2, 4),
          backgroundColor: p.text,
          textColor: p.background,
          child: RondoIconButton(
            key: widget.testKeys?.downloadRemaining,
            onPressed: _downloadRemaining,
            label: s.saveNewSongs(missing),
            icon: RondoIcons.download,
          ),
        ),
        button,
      ],
    );
  }

  Future<void> _downloadRemaining() async {
    final missing = _missing;
    setState(() => _preparing = true);
    final List<LibraryItem> list;
    try {
      list = await widget.songs();
    } on Object {
      if (mounted) {
        setState(() => _preparing = false);
        _notify('Not available offline');
      }
      return;
    }
    if (!mounted) return;
    _knownSongs = list;
    final download = ref
        .read(downloadManagerProvider)
        .downloadRemaining(item, list);
    setState(() {
      _preparing = false;
      _missing = 0;
    });
    _notify('Downloading $missing new ${missing == 1 ? 'song' : 'songs'}');
    await download;
    if (mounted) unawaited(_checkMissing(refetch: false));
  }

  Future<void> _download() async {
    setState(() => _preparing = true);
    final List<LibraryItem> list;
    try {
      list = await widget.songs();
    } on Object {
      if (mounted) {
        setState(() => _preparing = false);
        _notify('Not available offline');
      }
      return;
    }
    if (list.isEmpty) {
      if (mounted) {
        setState(() => _preparing = false);
        _notify(S.of(context).nothingToDownload);
      }
      return;
    }
    final manager = ref.read(downloadManagerProvider);
    final download = _isAlbum
        ? manager.downloadAlbum(item, list)
        : manager.downloadPlaylist(item, list);
    if (mounted) setState(() => _preparing = false);
    await download;
  }

  Future<void> _cancel() => _delete();

  Future<void> _remove() async {
    final s = S.of(context);
    final database = ref.read(downloadDatabaseProvider);
    final saved = _isAlbum
        ? await database.getDownloadedSongs(item.id)
        : await database.getDownloadedPlaylistSongs(item.id);
    if (!mounted) return;
    final size = saved.fold(0, (sum, song) => sum + song.sizeInBytes);
    final shouldDelete = await showConfirmDialog(
      context,
      dialogKey: widget.testKeys?.confirmationDialog,
      title: s.removeSongFromPhone(item.name),
      message: size > 0
          ? s.freesText(QueueCachePage.formatBytes(size))
          : s.removeFromPhoneHint,
      cancelLabel: s.keepIt,
      confirmLabel: s.remove,
      destructive: true,
    );
    if (!shouldDelete || !mounted) return;
    await _delete();
    if (mounted) _notify(s.removedFromPhone(item.name));
  }

  Future<void> _delete() {
    final manager = ref.read(downloadManagerProvider);
    return _isAlbum
        ? manager.deleteAlbum(item.id)
        : manager.deletePlaylist(item.id);
  }

  void _notify(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));
}
