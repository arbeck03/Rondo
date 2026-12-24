import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/downloads/download_folder.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

/// "412.6 MB": a download's size as the board writes it.
String downloadSize(int bytes) {
  const units = ['KB', 'MB', 'GB', 'TB'];
  var value = bytes / 1024;
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  return '${value.toStringAsFixed(1)} ${units[unit]}';
}

/// The rows of a collection download to show: the songs around the one in
/// progress, at most [count].
(int, int) downloadWindow(List<double> progress, {int count = 5}) {
  if (progress.length <= count) return (0, progress.length);
  final firstOpen = progress.indexWhere((value) => value < 1);
  final at = firstOpen < 0 ? progress.length : firstOpen;
  final start = (at - 2).clamp(0, progress.length - count);
  return (start, start + count);
}

/// `D-Downloads`: what is on this computer, what is downloading, and where.
class DeskDownloadsPage extends ConsumerWidget {
  const DeskDownloadsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final albums = ref.watch(downloadedAlbumsProvider).valueOrNull ?? const [];
    final playlists =
        ref.watch(downloadedPlaylistsProvider).valueOrNull ?? const [];
    // A partly downloaded album is listed as an album, so its songs aren't
    // listed again.
    final albumIds = {for (final album in albums) album.item.id};
    final songs = [
      for (final song
          in ref.watch(standaloneDownloadedSongsProvider).valueOrNull ??
              const <DownloadedSong>[])
        if (!albumIds.contains(song.item.albumId)) song,
    ];
    final all = ref.watch(downloadedSongsProvider).valueOrNull ?? const [];
    final activity = ref.watch(downloadActivityProvider);
    final busy = activity.jobs.isNotEmpty || activity.songs.isNotEmpty;
    final empty = albums.isEmpty && playlists.isEmpty && songs.isEmpty;

    final counts = [
      if (albums.isNotEmpty) s.downloadsCountAlbums(albums.length),
      if (playlists.isNotEmpty) s.downloadsCountPlaylists(playlists.length),
      if (songs.isNotEmpty) s.songCount(songs.length),
    ].join(' · ');

    Future<void> shuffle() async {
      final items = [for (final song in all) song.item];
      if (items.isEmpty) return;
      try {
        await ref
            .read(setPlaybackProvider.notifier)
            .shufflePlay(
              LibraryItem(
                id: 'downloads',
                name: s.onThisComputer,
                kind: ItemKind.playlist,
              ),
              () async => items,
            );
      } on Object {
        if (context.mounted) {
          showDeskToast(context, s.couldNotPlay(s.onThisComputer));
        }
      }
    }

    final list = <Widget>[
      if (playlists.isNotEmpty) ...[
        _Heading(s.playlists),
        for (final playlist in playlists)
          _DownloadRow(
            item: playlist.item,
            subtitle: [
              s.playlist,
              downloadSize(playlist.sizeInBytes),
              if (EphemeralPlaylistId.parse(playlist.item.id) == null)
                s.followsYourServer,
            ].join(' · '),
            onDelete: () => ref
                .read(downloadManagerProvider)
                .deletePlaylist(playlist.item.id),
          ),
      ],
      if (albums.isNotEmpty) ...[
        _Heading(s.albums),
        for (final album in albums)
          _DownloadRow(
            item: album.item,
            subtitle: [
              if (album.item.albumArtist case final artist?
                  when artist.isNotEmpty)
                artist,
              downloadSize(album.sizeInBytes),
            ].join(' · '),
            onDelete: () =>
                ref.read(downloadManagerProvider).deleteAlbum(album.item.id),
          ),
      ],
      if (songs.isNotEmpty) ...[
        _Heading(s.songs),
        for (final song in songs)
          _DownloadRow(
            item: song.item,
            subtitle: [
              if (song.item.artistLabel.isNotEmpty) song.item.artistLabel,
              downloadSize(song.sizeInBytes),
            ].join(' · '),
            onDelete: () =>
                ref.read(downloadManagerProvider).deleteSong(song.item.id),
          ),
      ],
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        DeskMetrics.contentSide,
        DeskMetrics.contentTop,
        DeskMetrics.contentSide,
        DeskMetrics.contentBottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DeskPageHeader(
            title: s.onThisComputer,
            subtitle: counts.isEmpty ? null : counts,
            actions: [
              if (all.isNotEmpty)
                PillButton(
                  label: s.shuffleDownloads,
                  icon: DeskIcons.shuffle,
                  style: PillStyle.primary,
                  onPressed: () => unawaited(shuffle()),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 32,
            children: [
              Expanded(
                child: empty
                    ? Padding(
                        padding: const EdgeInsets.only(top: 80),
                        child: DeskEmptyState(
                          icon: DeskIcons.download,
                          title: s.noDownloadsYet,
                          message: s.noDownloadsMessage,
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: list,
                      ),
              ),
              SizedBox(
                width: 380,
                child: Column(
                  spacing: 16,
                  children: [
                    if (busy) const _ActiveCard(),
                    _StorageCard(
                      bytes: all.fold(0, (sum, song) => sum + song.sizeInBytes),
                      busy: busy,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 28, bottom: 12),
    child: Semantics(
      header: true,
      child: Text(
        title,
        style: DeskText.sectionTitle.copyWith(
          color: AppPalette.from(context).text,
        ),
      ),
    ),
  );
}

class _DownloadRow extends ConsumerWidget {
  const _DownloadRow({
    required this.item,
    required this.subtitle,
    required this.onDelete,
  });

  final LibraryItem item;
  final String subtitle;
  final Future<void> Function() onDelete;

  Future<void> _confirmDelete(BuildContext context) async {
    final s = S.of(context);
    final confirmed = await confirmDesk(
      context,
      title: s.removeDownloadOf(item.name),
      message: s.removeDownloadMessage,
      confirmLabel: s.remove,
      cancelLabel: s.cancel,
    );
    if (confirmed) await onDelete();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final image = ref
        .watch(imageServiceProvider)
        .itemImageOrNull(item, size: 96);
    return Stack(
      children: [
        DeskPressable(
          label: item.name,
          radius: 12,
          onPressed: () => openItem(context, item),
          builder: (context, hovered) => Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: hovered ? hoverFill(palette) : null,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              spacing: 14,
              children: [
                DeskCover(
                  size: 48,
                  radius: 8,
                  image: image,
                  fallback: item.kind == ItemKind.playlist
                      ? DeskIcons.lines
                      : DeskIcons.browse,
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DeskText.bodyStrong.copyWith(
                          fontSize: 15,
                          color: palette.text,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DeskText.caption.copyWith(color: palette.muted),
                      ),
                    ],
                  ),
                ),
                // Room for the two buttons above the row.
                const SizedBox(width: 34 * 2 + 14),
              ],
            ),
          ),
        ),
        Positioned(
          right: 12,
          top: 15,
          child: Row(
            spacing: 14,
            children: [
              Tooltip(
                message: s.downloadedLabel,
                child: Semantics(
                  label: s.downloadedLabel,
                  child: SizedBox.square(
                    dimension: 34,
                    child: Center(
                      child: DeskIcon(
                        DeskIcons.downloaded,
                        size: 18,
                        color: palette.accent,
                      ),
                    ),
                  ),
                ),
              ),
              DeskIconButton(
                icon: DeskIcons.trash,
                label: s.removeDownloadLabel(item.name),
                size: 34,
                iconSize: 18,
                color: palette.muted,
                onPressed: () => unawaited(_confirmDelete(context)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(DeskRadius.panel),
        border: Border.all(color: palette.raised),
      ),
      child: child,
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value, this.height = 4});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: palette.raised),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value.clamp(0.0, 1.0),
              child: ColoredBox(color: palette.accent),
            ),
          ],
        ),
      ),
    );
  }
}

/// The card of what is downloading now: the first album or playlist with
/// its songs, or the single songs.
class _ActiveCard extends ConsumerWidget {
  const _ActiveCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final activity = ref.watch(downloadActivityProvider);
    final manager = ref.read(downloadManagerProvider);
    final job = activity.jobs.values.firstOrNull;
    final tasks = activity.songs.values.toList();

    final rows = <Widget>[];
    String overline;
    double overall;
    Widget? header;
    if (job != null) {
      overline = s.downloadingProgress(job.done, job.songs.length);
      overall = activity.collections[job.item.id] ?? 0;
      header = Row(
        spacing: 14,
        children: [
          DeskCover(
            size: 56,
            radius: 10,
            image: ref
                .watch(imageServiceProvider)
                .itemImageOrNull(job.item, size: 112),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  overline.toUpperCase(),
                  style: DeskText.overline.copyWith(color: palette.accent),
                ),
                Text(
                  job.item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.bodyStrong.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: palette.text,
                  ),
                ),
                if (job.item.albumArtist ?? job.item.artistLabel
                    case final artist when artist.isNotEmpty)
                  Text(
                    artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.menu.copyWith(color: palette.muted),
                  ),
              ],
            ),
          ),
        ],
      );
      final (start, end) = downloadWindow(job.progress);
      for (var i = start; i < end; i++) {
        rows.add(
          _SongProgress(name: job.songs[i].name, value: job.progress[i]),
        );
      }
    } else {
      overline = s.downloadingSongs(tasks.length);
      overall = tasks.isEmpty
          ? 0
          : tasks.fold<double>(0, (sum, t) => sum + (t.progress.value ?? 0)) /
                tasks.length;
      header = Text(
        overline.toUpperCase(),
        style: DeskText.overline.copyWith(color: palette.accent),
      );
      for (final task in tasks.take(5)) {
        rows.add(
          ValueListenableBuilder<double?>(
            valueListenable: task.progress,
            builder: (context, value, _) =>
                _SongProgress(name: task.name, value: value ?? 0),
          ),
        );
      }
    }
    final waiting = activity.jobs.length - 1;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: _Bar(value: overall, height: 6),
          ),
          ...rows,
          if (waiting > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                s.moreDownloadsWaiting(waiting),
                style: DeskText.caption.copyWith(color: palette.muted),
              ),
            ),
          const SizedBox(height: 14),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: PillButton(
                  label: activity.paused ? s.resumeAll : s.pauseAll,
                  icon: activity.paused ? DeskIcons.play : null,
                  expand: true,
                  height: 34,
                  onPressed: activity.paused ? manager.resume : manager.pause,
                ),
              ),
              PillButton(
                label: s.cancel,
                style: PillStyle.ghost,
                height: 34,
                onPressed: () => unawaited(manager.cancelAll()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SongProgress extends StatelessWidget {
  const _SongProgress({required this.name, required this.value});

  final String name;
  final double value;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final done = value >= 1;
    final percent = '${(value.clamp(0.0, 1.0) * 100).round()}%';
    return Semantics(
      label: '$name, $percent',
      excludeSemantics: true,
      child: SizedBox(
        height: 40,
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DeskText.menu.copyWith(
                  color: value <= 0 ? palette.muted : palette.text,
                ),
              ),
            ),
            SizedBox(width: 120, child: _Bar(value: value)),
            SizedBox(
              width: 36,
              child: Text(
                percent,
                textAlign: TextAlign.right,
                style: DeskText.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: done ? palette.accent : palette.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "On this computer": the size of the downloads, their folder, and the
/// buttons to open or change it.
class _StorageCard extends ConsumerStatefulWidget {
  const _StorageCard({required this.bytes, required this.busy});

  final int bytes;

  /// Something is downloading, so the folder can't move now.
  final bool busy;

  @override
  ConsumerState<_StorageCard> createState() => _StorageCardState();
}

class _StorageCardState extends ConsumerState<_StorageCard> {
  String? get _root => DownloadPaths.root;

  Future<void> _open() async {
    final root = _root;
    if (root == null) return;
    final opened = await launchUrl(Uri.directory(root)).catchError(
      (Object _) => false,
    );
    if (!opened && mounted) {
      showDeskToast(context, S.of(context).couldNotOpenFolder);
    }
  }

  Future<void> _change() => changeDownloadFolder(
    context,
    ref,
    bytes: widget.bytes,
    busy: widget.busy,
  );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final root = _root;
    final moving = ref.watch(downloadFolderMovingProvider);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.onThisComputer.toUpperCase(),
            style: DeskText.overline.copyWith(color: palette.muted),
          ),
          const SizedBox(height: 6),
          Text(
            downloadSize(widget.bytes),
            style: DeskText.pageTitle.copyWith(
              fontSize: 26,
              color: palette.text,
            ),
          ),
          const SizedBox(height: 2),
          if (root != null)
            Text(
              moving ? s.movingDownloads : DownloadFolder.display(root),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DeskText.menu.copyWith(color: palette.muted),
            ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PillButton(
                label: s.openFolder,
                icon: DeskIcons.folder,
                height: 34,
                onPressed: root == null || moving
                    ? null
                    : () => unawaited(_open()),
              ),
              PillButton(
                label: s.changeFolder,
                style: PillStyle.ghost,
                height: 34,
                onPressed: root == null || moving
                    ? null
                    : () => unawaited(_change()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Whether the download folder is being moved.
final downloadFolderMovingProvider = StateProvider<bool>((ref) => false);

/// Asks for a new download folder and moves the downloads there: only the
/// folder Rondo owns, never while something downloads. [bytes] is the size
/// of the downloads, for the question.
Future<void> changeDownloadFolder(
  BuildContext context,
  WidgetRef ref, {
  required int bytes,
  required bool busy,
}) async {
  final s = S.of(context);
  final current = DownloadPaths.root;
  if (current == null) return;
  if (busy) return showDeskToast(context, s.finishDownloadsFirst);
  final picked = await getDirectoryPath(
    confirmButtonText: s.chooseDownloadFolder,
    initialDirectory: current,
  );
  if (picked == null || !context.mounted) return;
  final (target, problem) = await DownloadFolder.targetFor(
    picked,
    current: current,
  );
  if (!context.mounted) return;
  if (problem != null || target == null) {
    return showDeskToast(
      context,
      problem == DownloadFolderProblem.nested
          ? s.folderNested
          : s.folderNotEmpty,
    );
  }
  if (target == current) return;
  final confirmed = await confirmDesk(
    context,
    title: s.moveDownloadsTitle,
    message: s.moveDownloadsMessage(
      downloadSize(bytes),
      DownloadFolder.display(target),
    ),
    confirmLabel: s.move,
    cancelLabel: s.cancel,
    icon: DeskIcons.download,
    danger: false,
  );
  if (!confirmed || !context.mounted) return;
  final moving = ref.read(downloadFolderMovingProvider.notifier)..state = true;
  try {
    await DownloadFolder.move(current, target);
    await DownloadPaths.useRoot(target);
    await (await SharedPreferences.getInstance()).setString(
      DownloadFolder.preferenceKey,
      target,
    );
    ref.read(downloadsRevisionProvider.notifier).bump();
    if (context.mounted) {
      showDeskToast(
        context,
        s.downloadsMoved(DownloadFolder.display(target)),
      );
    }
  } on Object catch (error) {
    if (context.mounted) {
      showDeskToast(context, s.couldNotMoveDownloads('$error'));
    }
  } finally {
    moving.state = false;
  }
}
