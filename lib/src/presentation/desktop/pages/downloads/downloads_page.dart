import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/downloads/download_folder.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/on_the_way.dart';
import 'package:jplayer/src/presentation/desktop/pages/downloads/pack_dialog.dart';
import 'package:jplayer/src/presentation/desktop/pages/downloads/storage_bar.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_art.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

/// "412.6 MB": a download's size as the board writes it.
String downloadSize(int bytes) {
  const units = ['KB', 'MB', 'GB', 'TB'];
  if (bytes == 0) return '0 KB';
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

/// The parts of the page's list.
enum DownloadsView { albums, playlists, songs }

/// How the list is ordered.
enum DownloadsOrder { saved, name, artist, size }

/// Who keeps an album here: it was saved as a whole or by its songs, it only
/// came along with a playlist, or it was packed for a trip.
enum KeptBy { you, playlist, trip }

/// One line of the list, whatever it is.
@immutable
class SavedItem {
  const SavedItem({
    required this.item,
    required this.bytes,
    required this.saved,
    required this.songs,
    required this.keptBy,
  });

  final LibraryItem item;
  final int bytes;
  final DateTime saved;

  /// The songs on this computer, not the album's own count.
  final int songs;
  final KeptBy keptBy;

  String get artist => item.kind == ItemKind.playlist
      ? ''
      : item.kind == ItemKind.song
      ? item.artistLabel
      : item.albumArtist ?? item.artistLabel;
}

/// [items] in the chosen [order]: names from A, the newest and the largest
/// first.
List<SavedItem> orderSaved(List<SavedItem> items, DownloadsOrder order) =>
    [
      ...items,
    ]..sort((a, b) {
      int byName() =>
          a.item.name.toLowerCase().compareTo(b.item.name.toLowerCase());
      final first = switch (order) {
        DownloadsOrder.saved => b.saved.compareTo(a.saved),
        DownloadsOrder.name => 0,
        DownloadsOrder.artist => a.artist.toLowerCase().compareTo(
          b.artist.toLowerCase(),
        ),
        DownloadsOrder.size => b.bytes.compareTo(a.bytes),
      };
      return first != 0 ? first : byName();
    });

/// On this computer: what is saved here, what is being saved, and where.
class DeskDownloadsPage extends ConsumerStatefulWidget {
  const DeskDownloadsPage({super.key});

  @override
  ConsumerState<DeskDownloadsPage> createState() => _DeskDownloadsPageState();
}

class _DeskDownloadsPageState extends ConsumerState<DeskDownloadsPage> {
  DownloadsView? _view;
  var _order = DownloadsOrder.saved;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final albums = ref.watch(downloadedAlbumsProvider).valueOrNull ?? const [];
    final playlists =
        ref.watch(downloadedPlaylistsProvider).valueOrNull ?? const [];
    final own =
        ref.watch(standaloneDownloadedSongsProvider).valueOrNull ??
        const <DownloadedSong>[];
    final all =
        ref.watch(downloadedSongsProvider).valueOrNull ??
        const <DownloadedSong>[];
    final whole =
        ref.watch(downloadedCollectionsProvider).valueOrNull?.albums ??
        const <String>{};
    // A partly saved album is listed as an album, so its songs aren't
    // listed again.
    final albumIds = {for (final album in albums) album.item.id};
    final songs = [
      for (final song in own)
        if (!albumIds.contains(song.item.albumId)) song,
    ];
    final ownIds = {for (final song in own) song.item.id};
    // An album being saved is the user's own before its last song is in.
    final saving = ref.watch(downloadActivityProvider).jobs.keys.toSet();
    bool keptByYou(DownloadedSong song) =>
        saving.contains(song.item.albumId) ||
        whole.contains(song.item.albumId) ||
        ownIds.contains(song.item.id);
    final songsOf = <String, List<DownloadedSong>>{};
    for (final song in all) {
      if (song.item.albumId case final id?) (songsOf[id] ??= []).add(song);
    }
    final bytes = all.fold(0, (sum, song) => sum + song.sizeInBytes);
    final byYou = all
        .where(keptByYou)
        .fold(0, (sum, song) => sum + song.sizeInBytes);
    final length = all.fold(
      Duration.zero,
      (sum, song) => sum + song.item.duration,
    );

    final trip = ref.watch(tripProvider);
    final packed = {...?trip?.albums.keys};

    final lists = {
      DownloadsView.albums: [
        for (final album in albums)
          SavedItem(
            item: album.item,
            bytes: album.sizeInBytes,
            saved: album.downloadDate,
            songs: songsOf[album.item.id]?.length ?? 0,
            keptBy: packed.contains(album.item.id)
                ? KeptBy.trip
                : whole.contains(album.item.id) ||
                      (songsOf[album.item.id] ?? const []).any(keptByYou)
                ? KeptBy.you
                : KeptBy.playlist,
          ),
      ],
      DownloadsView.playlists: [
        for (final playlist in playlists)
          SavedItem(
            item: playlist.item,
            bytes: playlist.sizeInBytes,
            saved: playlist.downloadDate,
            songs: 0,
            keptBy: KeptBy.you,
          ),
      ],
      DownloadsView.songs: [
        for (final song in songs)
          SavedItem(
            item: song.item,
            bytes: song.sizeInBytes,
            saved: song.downloadDate,
            songs: 1,
            keptBy: KeptBy.you,
          ),
      ],
    };
    final views = [
      for (final view in DownloadsView.values)
        if (lists[view]!.isNotEmpty) view,
    ];
    final view = views.contains(_view) ? _view! : views.firstOrNull;
    final activity = ref.watch(downloadActivityProvider);
    final busy = activity.jobs.isNotEmpty || activity.songs.isNotEmpty;

    final counts = [
      if (albums.isNotEmpty) s.downloadsCountAlbums(albums.length),
      if (playlists.isNotEmpty) s.downloadsCountPlaylists(playlists.length),
      if (songs.isNotEmpty) s.songCount(songs.length),
      if (length > Duration.zero) s.enoughFor(_hours(s, length)),
    ].join(', ');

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
            title: s.onThisComputer,
            subtitle: counts.isEmpty ? null : counts,
            actions: [
              if (ref.watch(lidarrAddVisibleProvider))
                PillButton(
                  label: s.onTheWay,
                  height: 40,
                  onPressed: () => context.go(onTheWayPath),
                ),
              if (all.isNotEmpty)
                PillButton(
                  label: s.shuffle,
                  icon: DeskIcons.shuffle,
                  height: 40,
                  onPressed: () => unawaited(
                    _shuffle([for (final song in all) song.item]),
                  ),
                ),
              // An empty page offers it in its middle.
              if (view != null)
                PillButton(
                  label: s.packForTrip,
                  icon: DeskIcons.bag,
                  height: 40,
                  onPressed: () => unawaited(showPackDialog(context)),
                ),
            ],
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final storage = _StorageCard(
                bytes: bytes,
                byYou: byYou,
                busy: busy,
              );
              if (!busy) return storage;
              if (constraints.maxWidth < 760) {
                return Column(
                  spacing: 16,
                  children: [const _ActiveCard(), storage],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 24,
                children: [
                  const Expanded(child: _ActiveCard()),
                  Expanded(child: storage),
                ],
              );
            },
          ),
          if (trip != null) ...[
            const SizedBox(height: 16),
            _TripCard(trip: trip),
          ],
          const SizedBox(height: 24),
          if (view == null)
            Padding(
              padding: const EdgeInsets.only(top: 60),
              child: DeskEmptyState(
                icon: DeskIcons.download,
                title: s.noDownloadsYet,
                message: s.noDownloadsMessage,
                actionLabel: s.packForTrip,
                actionIcon: DeskIcons.bag,
                onAction: () => unawaited(showPackDialog(context)),
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: DeskChips<DownloadsView>(
                    value: view,
                    onChanged: (view) => setState(() => _view = view),
                    options: {
                      for (final view in views)
                        view: switch (view) {
                          DownloadsView.albums => s.albums,
                          DownloadsView.playlists => s.playlists,
                          DownloadsView.songs => s.songs,
                        },
                    },
                  ),
                ),
                Builder(
                  builder: (anchor) => QuietButton(
                    label: _orderLabel(s, _order),
                    icon: DeskIcons.sort,
                    tooltip: s.sortedBy(_orderLabel(s, _order)),
                    onPressed: () => unawaited(
                      showDeskMenu(
                        anchor,
                        position: menuAnchorBelow(anchor),
                        entries: [
                          for (final order in DownloadsOrder.values)
                            DeskMenuItem(
                              label: _orderLabel(s, order),
                              checked: order == _order,
                              onSelected: () => setState(() => _order = order),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _SavedHeader(view: view, color: palette.muted),
            for (final saved in orderSaved(lists[view]!, _order))
              _SavedRow(
                saved: saved,
                view: view,
                onDelete: () {
                  final manager = ref.read(downloadManagerProvider);
                  final id = saved.item.id;
                  return switch (view) {
                    DownloadsView.albums => manager.deleteAlbum(id),
                    DownloadsView.playlists => manager.deletePlaylist(id),
                    DownloadsView.songs => manager.deleteSong(id),
                  };
                },
              ),
          ],
        ],
      ),
    );
  }

  /// "13 hours", or the minutes of less than two.
  static String _hours(S s, Duration length) => length.inHours >= 2
      ? s.hoursCount(length.inHours)
      : ItemText.length(s, length);

  static String _orderLabel(S s, DownloadsOrder order) => switch (order) {
    DownloadsOrder.saved => s.lastSaved,
    DownloadsOrder.name => s.columnTitle,
    DownloadsOrder.artist => s.artist,
    DownloadsOrder.size => s.size,
  };

  Future<void> _shuffle(List<LibraryItem> items) async {
    final s = S.of(context);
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
      if (mounted) showDeskToast(context, s.couldNotPlay(s.onThisComputer));
    }
  }
}

/// The list's columns: which ones a view has, and how wide they are.
class _SavedCells extends StatelessWidget {
  const _SavedCells({
    required this.view,
    required this.title,
    required this.artist,
    required this.songs,
    required this.keptBy,
    required this.size,
  });

  final DownloadsView view;
  final Widget title;
  final Widget artist;
  final Widget songs;
  final Widget keptBy;
  final Widget size;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 620;
      return Row(
        children: [
          Expanded(flex: 36, child: title),
          const SizedBox(width: 20),
          if (view != DownloadsView.playlists) ...[
            Expanded(flex: 22, child: artist),
            const SizedBox(width: 20),
          ],
          if (view == DownloadsView.albums && wide) ...[
            Expanded(flex: 9, child: songs),
            const SizedBox(width: 20),
            Expanded(flex: 17, child: keptBy),
            const SizedBox(width: 20),
          ],
          SizedBox(width: 84, child: size),
          // The bin stands above the row.
          const SizedBox(width: 56),
        ],
      );
    },
  );
}

class _SavedHeader extends StatelessWidget {
  const _SavedHeader({required this.view, required this.color});

  final DownloadsView view;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    Widget label(String text, {bool end = false}) => Text(
      text,
      maxLines: 1,
      textAlign: end ? TextAlign.right : null,
      style: DeskText.columnHeader.copyWith(color: color),
    );
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppPalette.from(context).divider),
        ),
      ),
      child: _SavedCells(
        view: view,
        title: label(s.columnTitle),
        artist: label(s.artist),
        songs: label(s.songs, end: true),
        keptBy: label(s.keptBy),
        size: label(s.size, end: true),
      ),
    );
  }
}

class _SavedRow extends ConsumerWidget {
  const _SavedRow({
    required this.saved,
    required this.view,
    required this.onDelete,
  });

  final SavedItem saved;
  final DownloadsView view;
  final Future<void> Function() onDelete;

  Future<void> _confirmDelete(BuildContext context) async {
    final s = S.of(context);
    final confirmed = await confirmDesk(
      context,
      title: s.removeSavedOf(saved.item.name),
      message: s.removeDownloadMessage,
      confirmLabel: s.remove,
      cancelLabel: s.keepIt,
    );
    if (confirmed) await onDelete();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final item = saved.item;
    final playing =
        ref.watch(playingFromProvider(item.id)) ||
        view == DownloadsView.songs &&
            ref.watch(barSongProvider)?.id == item.id;
    Widget cell(String text, {bool end = false}) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: end ? TextAlign.right : null,
      style: DeskText.menu.copyWith(
        fontWeight: FontWeight.w400,
        color: palette.muted,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    return Stack(
      children: [
        DeskPressable(
          label: [
            item.name,
            if (saved.artist.isNotEmpty) saved.artist,
            downloadSize(saved.bytes),
          ].join(', '),
          radius: DeskRadius.item,
          onPressed: () => openItem(context, item),
          onSecondaryTap: (position) => unawaited(
            showItemMenu(context, ref, item, position: position),
          ),
          builder: (context, hovered) => Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: hovered ? palette.surface : null,
              borderRadius: BorderRadius.circular(DeskRadius.item),
            ),
            child: _SavedCells(
              view: view,
              title: Row(
                spacing: 12,
                children: [
                  SizedBox.square(
                    dimension: 36,
                    child: DeskCover(
                      size: 36,
                      image: ref
                          .watch(imageServiceProvider)
                          .itemImageOrNull(item, size: 108),
                      fallback: item.kind == ItemKind.playlist
                          ? DeskIcons.lines
                          : DeskIcons.disc,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.body.copyWith(
                        color: playing ? palette.accent : palette.text,
                      ),
                    ),
                  ),
                ],
              ),
              artist: cell(saved.artist),
              songs: cell('${saved.songs}', end: true),
              keptBy: cell(switch (saved.keptBy) {
                KeptBy.you => s.keptByYou,
                KeptBy.playlist => s.keptByPlaylist,
                KeptBy.trip => s.forTrip,
              }),
              size: cell(downloadSize(saved.bytes), end: true),
            ),
          ),
        ),
        Positioned(
          right: 8,
          top: 8,
          child: DeskIconButton(
            icon: DeskIcons.trash,
            label: s.removeDownloadLabel(item.name),
            iconSize: 18,
            color: palette.muted,
            onPressed: () => unawaited(_confirmDelete(context)),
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
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
    decoration: BoxDecoration(
      color: AppPalette.from(context).surface,
      borderRadius: BorderRadius.circular(DeskRadius.card),
    ),
    child: child,
  );
}

/// The card of what is downloading now: the first album or playlist with
/// its songs, or the single songs.
/// What was packed for a trip, and the two ways to end it.
class _TripCard extends ConsumerWidget {
  const _TripCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final waiting = trip.waiting.length;
    final packer = ref.read(tripProvider.notifier);
    return _Card(
      child: Row(
        spacing: 16,
        children: [
          DeskIcon(DeskIcons.bag, size: 22, color: palette.text),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  waiting == 0
                      ? s.packedForTrip
                      : s.packingForTrip(
                          trip.albums.length - waiting,
                          trip.albums.length,
                        ),
                  style: DeskText.playing.copyWith(color: palette.text),
                ),
                Text(
                  '${s.albumCount(trip.albums.length)}, '
                  '${trip.removeWhenHome ? s.tripGoes : s.tripStays}',
                  style: DeskText.caption.copyWith(color: palette.muted),
                ),
              ],
            ),
          ),
          PillButton(
            label: s.keepTrip,
            onPressed: trip.over ? null : () => unawaited(packer.keep()),
          ),
          PillButton(
            label: s.removeTrip,
            onPressed: trip.over
                ? null
                : () async {
                    final remove = await confirmDesk(
                      context,
                      title: s.removeTripTitle,
                      message: s.removeTripMessage(
                        s.albumCount(trip.albums.length),
                      ),
                      confirmLabel: s.remove,
                      cancelLabel: s.keepIt,
                    );
                    if (remove) await packer.unpack();
                  },
          ),
        ],
      ),
    );
  }
}

class _ActiveCard extends ConsumerStatefulWidget {
  const _ActiveCard();

  @override
  ConsumerState<_ActiveCard> createState() => _ActiveCardState();
}

class _ActiveCardState extends ConsumerState<_ActiveCard> {
  /// Whether the songs show under the bar, each with its progress.
  var _songs = false;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final activity = ref.watch(downloadActivityProvider);
    final manager = ref.read(downloadManagerProvider);
    final job = activity.jobs.values.firstOrNull;
    final tasks = activity.songs.values.toList();
    // Albums packed for a trip are saved one after the other.
    final waiting =
        activity.jobs.length -
        1 +
        (ref
                .watch(tripProvider)
                ?.waiting
                .where((packed) => !activity.jobs.containsKey(packed.album.id))
                .length ??
            0);

    final rows = <Widget>[];
    final String title;
    final String detail;
    final double overall;
    if (job != null) {
      title = s.savingItem(job.item.name);
      overall = activity.collections[job.item.id] ?? 0;
      detail = [
        s.savingProgress(
          (job.done + 1).clamp(1, job.songs.length),
          job.songs.length,
        ),
        if (waiting > 0) s.moreDownloadsWaiting(waiting),
      ].join(', ');
      final (start, end) = downloadWindow(job.progress);
      for (var i = start; i < end; i++) {
        rows.add(
          _SongProgress(name: job.songs[i].name, value: job.progress[i]),
        );
      }
    } else {
      title = tasks.length == 1
          ? s.savingItem(tasks.single.name)
          : s.savingSongs(tasks.length);
      detail = '';
      overall = tasks.isEmpty
          ? 0
          : tasks.fold<double>(0, (sum, t) => sum + (t.progress.value ?? 0)) /
                tasks.length;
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

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (job != null) ...[
                DeskCover(
                  size: 64,
                  radius: 12,
                  image: ref
                      .watch(imageServiceProvider)
                      .itemImageOrNull(job.item, size: 192),
                ),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      activity.paused ? s.savingPaused : title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.playing.copyWith(color: palette.text),
                    ),
                    if (detail.isNotEmpty)
                      Text(
                        detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DeskText.caption.copyWith(color: palette.muted),
                      ),
                  ],
                ),
              ),
              if (rows.length > 1)
                DeskIconButton(
                  icon: DeskIcons.chevronDown,
                  label: _songs ? s.hideSongs : s.showSongs,
                  size: 40,
                  iconSize: 18,
                  toggled: _songs,
                  color: palette.muted,
                  onPressed: () => setState(() => _songs = !_songs),
                ),
              const SizedBox(width: 4),
              DeskIconButton(
                icon: activity.paused ? DeskIcons.play : DeskIcons.pause,
                label: activity.paused ? s.resumeAll : s.pauseAll,
                size: 44,
                iconSize: 22,
                background: palette.raised,
                onPressed: activity.paused ? manager.resume : manager.pause,
              ),
              const SizedBox(width: 4),
              DeskIconButton(
                icon: DeskIcons.close,
                label: s.cancel,
                size: 44,
                onPressed: () {
                  unawaited(ref.read(tripProvider.notifier).stop());
                  unawaited(manager.cancelAll());
                },
              ),
            ],
          ),
          const SizedBox(height: 18),
          Semantics(
            label: '$title, ${(overall * 100).round()}%',
            child: DeskProgressBar(value: overall),
          ),
          if (_songs) ...[const SizedBox(height: 8), ...rows],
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
            SizedBox(width: 120, child: DeskProgressBar(value: value)),
            SizedBox(
              width: 36,
              child: Text(
                percent,
                textAlign: TextAlign.right,
                style: DeskText.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: done ? palette.text : palette.muted,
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
  const _StorageCard({
    required this.bytes,
    required this.byYou,
    required this.busy,
  });

  final int bytes;

  /// The part that was saved on its own, not only through a playlist.
  final int byYou;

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
    final lists = widget.bytes - widget.byYou;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 20,
            children: [
              Text(
                downloadSize(widget.bytes),
                style: DeskText.playing.copyWith(color: palette.text),
              ),
              Expanded(
                child: root == null
                    ? const SizedBox.shrink()
                    : Text(
                        moving
                            ? s.movingDownloads
                            : DownloadFolder.display(root),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: DeskText.caption.copyWith(color: palette.muted),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DeskStorageBar(parts: [widget.byYou, lists]),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: widget.bytes == 0
                    ? const SizedBox.shrink()
                    : Wrap(
                        spacing: 22,
                        runSpacing: 6,
                        children: [
                          DeskStorageLegend(
                            index: 0,
                            label: s.savedByYou,
                            bytes: widget.byYou,
                          ),
                          if (lists > 0)
                            DeskStorageLegend(
                              index: 1,
                              label: s.savedByPlaylists,
                              bytes: lists,
                            ),
                        ],
                      ),
              ),
              QuietButton(
                label: s.changeFolder,
                onPressed: root == null || moving
                    ? null
                    : () => unawaited(_change()),
              ),
              const SizedBox(width: 8),
              DeskIconButton(
                icon: DeskIcons.folder,
                label: s.openFolder,
                iconSize: 19,
                onPressed: root == null || moving
                    ? null
                    : () => unawaited(_open()),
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
  final container = ProviderScope.containerOf(context, listen: false);
  final moving = ref.read(downloadFolderMovingProvider.notifier)..state = true;
  try {
    await DownloadFolder.move(current, target);
    await DownloadPaths.useRoot(target);
    await (await SharedPreferences.getInstance()).setString(
      DownloadFolder.preferenceKey,
      target,
    );
    container.read(downloadsRevisionProvider.notifier).bump();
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
