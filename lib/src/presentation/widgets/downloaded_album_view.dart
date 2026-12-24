import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/pages/queue_cache_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

@visibleForTesting
class DownloadedAlbumViewKeys {
  @visibleForTesting
  const DownloadedAlbumViewKeys({
    required this.deleteButton,
    required this.confirmationDialog,
  });

  final Key deleteButton;
  final Key confirmationDialog;
}

class DownloadedAlbumView extends StatelessWidget {
  const DownloadedAlbumView({
    required this.album,
    this.onTap,
    this.onDelete,
    this.onPlayPressed,
    this.menu = const [],
    @visibleForTesting this.testKeys,
    super.key,
  });

  final DownloadedAlbum album;
  final List<SheetAction> menu;
  final void Function(DownloadedAlbum)? onTap;
  final FutureOr<void> Function(DownloadedAlbum)? onDelete;
  final Future<void> Function(DownloadedAlbum)? onPlayPressed;
  final DownloadedAlbumViewKeys? testKeys;

  @override
  Widget build(BuildContext context) => DownloadedItemView(
    item: album.item,
    sizeInBytes: album.sizeInBytes,
    onTap: (onTap != null) ? () => onTap!.call(album) : null,
    onDelete: (onDelete != null) ? () => onDelete!.call(album) : null,
    onPlayPressed: (onPlayPressed != null)
        ? () => onPlayPressed!.call(album)
        : null,
    menu: menu,
    testKeys: testKeys,
  );
}

class DownloadedPlaylistView extends StatelessWidget {
  const DownloadedPlaylistView({
    required this.playlist,
    this.subtitle,
    this.onTap,
    this.onDelete,
    this.onPlayPressed,
    this.menu = const [],
    @visibleForTesting this.testKeys,
    super.key,
  });

  final DownloadedPlaylist playlist;
  final List<SheetAction> menu;
  final String? subtitle;
  final void Function(DownloadedPlaylist)? onTap;
  final FutureOr<void> Function(DownloadedPlaylist)? onDelete;
  final Future<void> Function(DownloadedPlaylist)? onPlayPressed;
  final DownloadedAlbumViewKeys? testKeys;

  @override
  Widget build(BuildContext context) => DownloadedItemView(
    item: playlist.item,
    sizeInBytes: playlist.sizeInBytes,
    subtitlePrefix: subtitle ?? 'Playlist',
    onTap: (onTap != null) ? () => onTap!.call(playlist) : null,
    onDelete: (onDelete != null) ? () => onDelete!.call(playlist) : null,
    onPlayPressed: (onPlayPressed != null)
        ? () => onPlayPressed!.call(playlist)
        : null,
    menu: menu,
    testKeys: testKeys,
  );
}

class DownloadedItemView extends ConsumerStatefulWidget {
  const DownloadedItemView({
    required this.item,
    required this.sizeInBytes,
    this.subtitlePrefix,
    this.menu = const [],
    this.onTap,
    this.onDelete,
    this.onPlayPressed,
    @visibleForTesting this.testKeys,
    super.key,
  });

  final LibraryItem item;
  final int sizeInBytes;
  final String? subtitlePrefix;

  /// More for the menu that opens on a long press.
  final List<SheetAction> menu;
  final VoidCallback? onTap;
  final FutureOr<void> Function()? onDelete;
  final Future<void> Function()? onPlayPressed;
  final DownloadedAlbumViewKeys? testKeys;

  @override
  ConsumerState<DownloadedItemView> createState() => _DownloadedItemViewState();
}

class _DownloadedItemViewState extends ConsumerState<DownloadedItemView> {
  var _isBusy = false;

  Future<void> _onDeletePressed() async {
    final s = S.of(context);
    final shouldDelete = await showConfirmDialog(
      context,
      dialogKey: widget.testKeys?.confirmationDialog,
      title: s.removeSongFromPhone(widget.item.name),
      message: s.freesText(QueueCachePage.formatBytes(widget.sizeInBytes)),
      cancelLabel: s.keepIt,
      confirmLabel: s.remove,
      destructive: true,
    );
    if (shouldDelete && mounted) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      setState(() => _isBusy = true);
      await widget.onDelete?.call();
      messenger?.showSnackBar(
        SnackBar(content: Text('Removed "${widget.item.name}" from downloads')),
      );
      _isBusy = false;
      if (mounted) setState(() {});
    }
  }

  void _openMenu() => unawaited(
    showActionSheet(
      context,
      header: SheetItemHeader(
        title: widget.item.name,
        subtitle: _subtitle,
        leading: CoverArt(
          size: 56,
          radius: 10,
          image: ref.read(imageServiceProvider).itemImage(widget.item),
        ),
      ),
      actions: [
        if (widget.onPlayPressed case final play?)
          SheetAction(
            icon: RondoIcons.play,
            label: S.of(context).play,
            onTap: () => unawaited(play()),
          ),
        ...widget.menu,
        if (widget.onDelete != null)
          SheetAction(
            icon: RondoIcons.trash,
            label: S.of(context).remove,
            destructive: true,
            onTap: () => unawaited(_onDeletePressed()),
          ),
      ],
    ),
  );

  String get _subtitle =>
      widget.subtitlePrefix ?? widget.item.albumArtist ?? '';

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    return InkWell(
      onTap: widget.onTap,
      onLongPress: _openMenu,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
          child: Row(
            children: [
              CoverArt(
                size: 56,
                radius: 10,
                image: ref.watch(imageServiceProvider).itemImage(widget.item),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: TitleLines(title: widget.item.name, subtitle: _subtitle),
              ),
              const SizedBox(width: 10),
              Text(
                QueueCachePage.formatBytes(widget.sizeInBytes),
                style: RondoText.label.copyWith(
                  fontWeight: FontWeight.w400,
                  color: p.muted,
                ),
              ),
              if (widget.onDelete != null)
                RondoIconButton(
                  key: widget.testKeys?.deleteButton,
                  icon: RondoIcons.close,
                  size: 18,
                  color: p.muted,
                  label: s.removeNamed(widget.item.name),
                  onPressed: _isBusy ? null : _onDeletePressed,
                )
              else
                const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }
}
