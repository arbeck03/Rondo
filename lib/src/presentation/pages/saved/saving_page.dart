import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/auto_save_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/save_later_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/queue_cache_page.dart';
import 'package:jplayer/src/presentation/pages/saved/trip_text.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:jplayer/src/providers/network_type_provider.dart';

/// Something that is being saved: [progress] from 0 to 1, null while it
/// waits.
typedef SavingItem = ({
  LibraryItem item,
  int bytes,
  int songs,
  bool done,
  double? progress,
});

/// What is being saved, in order: the pack and what else Rondo saves by
/// itself, albums and playlists saved by hand, and what waits for home.
final AutoDisposeProvider<List<SavingItem>> savingProvider =
    Provider.autoDispose((ref) {
      final auto = ref.watch(autoSaverProvider);
      final progress = ref.watch(
        downloadActivityProvider.select((activity) => activity.collections),
      );
      final names = ref.watch(savingNamesProvider);
      final later = ref.watch(saveLaterProvider);
      final trip = auto.trip != null;
      final listed = <String>{};
      return [
        for (final kept in auto.albums.values)
          // What is done only counts as part of a pack.
          if (!kept.done ||
              (trip && kept.reasons.contains(KeptFor.trip) && auto.working))
            if (listed.add(kept.album.id))
              (
                item: kept.album,
                bytes: kept.bytes,
                songs: kept.songs,
                done: kept.done,
                progress: progress[kept.album.id],
              ),
        for (final MapEntry(key: id, value: part) in progress.entries)
          if (listed.add(id))
            (
              item:
                  names[id] ??
                  LibraryItem(id: id, name: '', kind: ItemKind.album),
              bytes: 0,
              songs: 0,
              done: false,
              progress: part,
            ),
        for (final MapEntry(key: id, value: name) in later.entries)
          if (listed.add(id))
            (
              item: LibraryItem(id: id, name: name, kind: ItemKind.album),
              bytes: 0,
              songs: 0,
              done: false,
              progress: null,
            ),
      ];
    });

/// `Saving`.
class SavingPage extends ConsumerStatefulWidget {
  const SavingPage({super.key});

  @override
  ConsumerState<SavingPage> createState() => _SavingPageState();
}

class _SavingPageState extends ConsumerState<SavingPage> {
  /// When this page first saw the progress, to tell how long the rest takes.
  ({DateTime at, double bytes})? _start;

  int? _minutesLeft(double done, int total) {
    final now = ref.read(clockProvider)();
    final start = _start ??= (at: now, bytes: done);
    final took = now.difference(start.at);
    final saved = done - start.bytes;
    // Too early to say, or not moving.
    if (took < const Duration(seconds: 8) || saved <= 0) return null;
    final seconds = (total - done) / (saved / took.inSeconds);
    final minutes = (seconds / 60).ceil();
    return minutes < 1 || minutes > 600 ? null : minutes;
  }

  /// What arrives now is on top, what is there already at the end.
  static List<SavingItem> _inOrder(List<SavingItem> items) => [
    ...items.where((item) => !item.done && item.progress != null),
    ...items.where((item) => !item.done && item.progress == null),
    ...items.where((item) => item.done),
  ];

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final items = ref.watch(savingProvider);
    final auto = ref.watch(autoSaverProvider);
    final saver = ref.read(autoSaverProvider.notifier);
    final trip = auto.trip;
    final packing = trip != null && auto.packed.any((kept) => !kept.done);

    final done = items.where((item) => item.done).length;
    final total = items.fold(0, (sum, item) => sum + item.bytes);
    final arrived = items.fold<double>(
      0,
      (sum, item) => sum + item.bytes * (item.done ? 1 : item.progress ?? 0),
    );
    final part = items.isEmpty
        ? 0.0
        : total > 0 && items.every((item) => item.bytes > 0)
        ? arrived / total
        : items.fold<double>(
                0,
                (sum, item) => sum + (item.done ? 1 : item.progress ?? 0),
              ) /
              items.length;
    final halt = auto.working ? auto.halt : null;
    final minutes = halt == null && total > 0
        ? _minutesLeft(arrived, total)
        : null;
    final wifi = ref.watch(networkTypeProvider) == NetworkType.wifi;
    String size(num bytes) => QueueCachePage.formatBytes(bytes.round());

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BackHeader(
              actions: [
                if (auto.working)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: SecondaryButton(
                      icon: auto.paused ? RondoIcons.play : RondoIcons.pause,
                      label: auto.paused ? s.goOn : s.pause,
                      height: 38,
                      onPressed: () {
                        _start = null;
                        unawaited(auto.paused ? saver.goOn() : saver.pause());
                      },
                    ),
                  ),
              ],
            ),
            Expanded(
              child: items.isEmpty
                  ? SingleChildScrollView(
                      child: PageState(
                        art: ProgressRing(
                          value: trip == null ? 0 : 1,
                          size: 120,
                          child: RondoIcon(
                            trip == null
                                ? RondoIcons.download
                                : RondoIcons.check,
                            size: 36,
                            color: p.text,
                          ),
                        ),
                        title: trip == null
                            ? s.nothingSaving
                            : packedTitle(s, trip.kind),
                        message: trip == null
                            ? s.nothingSavingText
                            : s.allSaved,
                      ),
                    )
                  : ListView(
                      padding: EdgeInsets.only(
                        bottom: 24 + barInset(context),
                      ),
                      children: [
                        const SizedBox(height: 10),
                        Center(
                          child: ProgressRing(
                            value: part,
                            size: 188,
                            semanticLabel: s.savingNow,
                            child: Padding(
                              padding: const EdgeInsets.all(28),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Column(
                                  children: [
                                    Text(
                                      s.savedOf(done, items.length),
                                      style: RondoText.heroTitle.copyWith(
                                        fontSize: 44,
                                        height: 1,
                                        letterSpacing: -1.8,
                                        color: p.text,
                                      ),
                                    ),
                                    if (total > 0) ...[
                                      const SizedBox(height: 5),
                                      Text(
                                        s.sizeOfSize(
                                          size(arrived),
                                          size(total),
                                        ),
                                        style: RondoText.label.copyWith(
                                          fontWeight: FontWeight.w400,
                                          color: p.muted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                          child: Semantics(
                            header: true,
                            child: Text(
                              packing
                                  ? packingTitle(s, trip.kind)
                                  : s.savingAlbums(items.length),
                              textAlign: TextAlign.center,
                              style: RondoText.artistName.copyWith(
                                fontSize: 24,
                                color: p.text,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
                          child: Text(
                            halt != null
                                ? haltText(s, halt)
                                : minutes == null
                                ? ''
                                : wifi
                                ? s.minutesLeftWifi(minutes)
                                : s.minutesLeftMobile(minutes),
                            textAlign: TextAlign.center,
                            style: RondoText.body.copyWith(
                              fontSize: 15,
                              color: halt == SaveHalt.noRoom
                                  ? p.error
                                  : p.muted,
                            ),
                          ),
                        ),
                        for (final item in _inOrder(items))
                          _SavingRow(entry: item),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavingRow extends ConsumerWidget {
  const _SavingRow({required this.entry});

  final SavingItem entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final progress = entry.progress;
    final note = switch (entry) {
      (done: true, :final bytes, item: _, songs: _, progress: _)
          when bytes > 0 =>
        QueueCachePage.formatBytes(bytes),
      (done: true, item: _, bytes: _, songs: _, progress: _) => s.saved,
      _ when progress == null => s.waiting,
      (:final songs, item: _, bytes: _, done: _, progress: _) when songs > 0 =>
        s.songOfSongs(
          (progress * songs).floor().clamp(0, songs - 1) + 1,
          '$songs',
        ),
      _ => entry.item.artistLabel,
    };
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 70),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
        child: Row(
          spacing: 14,
          children: [
            CoverArt(
              size: 52,
              radius: 10,
              image: ref.watch(imageServiceProvider).itemImage(entry.item),
            ),
            Expanded(
              child: TitleLines(title: entry.item.name, subtitle: note),
            ),
            if (entry.done)
              Padding(
                padding: const EdgeInsets.all(8),
                child: RondoIcon(
                  RondoIcons.check,
                  size: 22,
                  color: p.accent,
                  semanticLabel: s.saved,
                ),
              )
            else
              ProgressRing(
                value: progress ?? 0,
                size: 38,
                child: progress == null
                    ? null
                    : Text(
                        '${(progress * 100).round()}',
                        textScaler: TextScaler.noScaling,
                        style: RondoText.caption.copyWith(
                          fontSize: 11,
                          color: p.muted,
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
