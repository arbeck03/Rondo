import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_activity_provider.dart';
import 'package:jplayer/src/domain/providers/download_badge_provider.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/downloads_revision_provider.dart';
import 'package:jplayer/src/presentation/widgets/adaptive_dialog_action.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';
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
    final onPrimary = Theme.of(context).colorScheme.onSurface;
    if (_preparing || badge == DownloadBadge.downloading) {
      return HoverIconButton(
        key: widget.testKeys?.delete,
        onPressed: _preparing ? null : _cancel,
        tooltip: 'Stop download',
        icon: SizedBox.square(
          dimension: 24,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: _preparing
                    ? null
                    : ref.watch(downloadProgressProvider(item.id)),
                strokeWidth: 2,
                backgroundColor: onPrimary.withValues(alpha: 0.24),
              ),
              Icon(JPlayer.trash_2, size: 12, color: onPrimary),
            ],
          ),
        ),
      );
    }
    final button = HoverIconButton(
      key: badge == null ? widget.testKeys?.download : widget.testKeys?.delete,
      onPressed: badge == null ? _download : _remove,
      tooltip: badge == null
          ? 'Download'
          : widget.canDownload
          ? 'Remove download'
          : "Remove download (it isn't updated)",
      icon: Icon(badge == null ? JPlayer.download : JPlayer.trash_2),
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
        HoverIconButton(
          key: widget.testKeys?.downloadRemaining,
          onPressed: _downloadRemaining,
          tooltip: 'Download $missing new ${missing == 1 ? 'song' : 'songs'}',
          icon: Badge(
            label: Text(missing > 999 ? '999+' : '$missing'),
            child: const Icon(JPlayer.download),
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
        _notify('Nothing to download');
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
    final shouldDelete = await showAppDialog<bool>(
      context,
      builder: (context) => AlertDialog.adaptive(
        key: widget.testKeys?.confirmationDialog,
        title: Text.rich(
          TextSpan(
            text: 'Delete downloaded ',
            children: [
              TextSpan(
                text: '"${item.name}"',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const TextSpan(text: '?'),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        actions: [
          AdaptiveDialogAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          AdaptiveDialogAction(
            onPressed: () => Navigator.of(context).pop(true),
            isDestructiveAction: true,
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    if (!(shouldDelete ?? false) || !mounted) return;
    await _delete();
    if (mounted) _notify('Successfully deleted $_noun');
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
