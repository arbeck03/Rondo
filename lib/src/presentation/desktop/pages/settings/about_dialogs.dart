import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/queue_cache_database.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/queue_cache_report_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/downloads/downloads_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// How high a list in a dialog may be in this window.
double _listHeight(BuildContext context) =>
    (MediaQuery.sizeOf(context).height - 320).clamp(200, 460);

/// The next songs kept ready on this computer, to see what the cache does.
class QueueCacheDialog extends ConsumerWidget {
  const QueueCacheDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final limit = ref.watch(forwardCacheLimitProvider);
    final entries =
        ref.watch(queueCacheReportProvider).valueOrNull ??
        const <CacheDetail>[];
    final playback = ref.watch(playbackProvider);
    final queue = {for (final song in playback.songs) song.id};
    final used = entries.fold(0, (sum, entry) => sum + entry.sizeInBytes);
    final queued = entries.where((e) => queue.contains(e.item.id)).length;

    return DeskDialog(
      title: s.queueCache,
      width: 600,
      onClose: () => Navigator.of(context).pop(),
      message: limit.isEnabled
          ? [
              s.usedOf(downloadSize(used), downloadSize(limit.bytes)),
              s.cachedInQueue(entries.length, queued),
            ].join('. ')
          : s.queueCacheOff,
      actions: [
        PillButton(
          label: s.refresh,
          onPressed: () => ref.invalidate(queueCacheReportProvider),
        ),
        PillButton(
          label: s.clear,
          onPressed: entries.isEmpty
              ? null
              : () async {
                  final container = ProviderScope.containerOf(
                    context,
                    listen: false,
                  );
                  await container.read(queueCacheServiceProvider).purge();
                  container.invalidate(queueCacheReportProvider);
                },
        ),
      ],
      child: entries.isEmpty
          ? null
          : SizedBox(
              height: _listHeight(context),
              child: ListView.builder(
                itemCount: entries.length,
                itemBuilder: (context, index) => _CachedSong(
                  entry: entries[index],
                  queued: queue.contains(entries[index].item.id),
                ),
              ),
            ),
    );
  }
}

class _CachedSong extends StatelessWidget {
  const _CachedSong({required this.entry, required this.queued});

  final CacheDetail entry;
  final bool queued;

  static String _ago(S s, DateTime time) {
    final elapsed = DateTime.now().difference(time);
    if (elapsed.inMinutes < 1) return s.justNow;
    if (elapsed.inHours < 1) return s.minutesAgo(elapsed.inMinutes);
    if (elapsed.inDays < 1) return s.hoursAgo(elapsed.inHours);
    if (elapsed.inDays == 1) return s.yesterday;
    return s.daysAgo(elapsed.inDays);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        spacing: 16,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.body.copyWith(color: palette.text),
                ),
                Text(
                  [
                    downloadSize(entry.sizeInBytes),
                    _ago(s, entry.lastUsedDate),
                    if (!entry.onDisk) s.fileMissing,
                  ].join(', '),
                  style: DeskText.caption.copyWith(
                    color: entry.onDisk ? palette.muted : palette.error,
                  ),
                ),
              ],
            ),
          ),
          if (queued)
            Text(
              s.inTheQueue,
              style: DeskText.caption.copyWith(color: palette.muted),
            ),
        ],
      ),
    );
  }
}

typedef _Package = ({String name, List<LicenseEntry> entries});

/// The licences of everything Rondo is built from: the packages on the left,
/// the words of the chosen one on the right.
class LicencesDialog extends StatefulWidget {
  const LicencesDialog({super.key});

  @override
  State<LicencesDialog> createState() => _LicencesDialogState();
}

class _LicencesDialogState extends State<LicencesDialog> {
  late final Future<List<_Package>> _packages = _load();
  final _text = ScrollController();
  var _chosen = 0;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  static Future<List<_Package>> _load() async {
    final byName = <String, List<LicenseEntry>>{};
    await for (final entry in LicenseRegistry.licenses) {
      for (final name in entry.packages) {
        byName.putIfAbsent(name, () => []).add(entry);
      }
    }
    return [
      for (final name
          in byName.keys.toList()..sort(
            (a, b) => a.toLowerCase().compareTo(b.toLowerCase()),
          ))
        (name: name, entries: byName[name]!),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    return DeskDialog(
      title: s.licences,
      width: 860,
      onClose: () => Navigator.of(context).pop(),
      actions: const [],
      child: SizedBox(
        height: _listHeight(context) + 80,
        child: FutureBuilder(
          future: _packages,
          builder: (context, snapshot) {
            final packages = snapshot.data;
            if (packages == null || packages.isEmpty) {
              return const SizedBox();
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 28,
              children: [
                SizedBox(
                  width: 240,
                  child: ListView.builder(
                    itemCount: packages.length,
                    itemExtent: 36,
                    // Room for the focus ring.
                    padding: const EdgeInsets.all(5),
                    itemBuilder: (context, index) => _PackageRow(
                      name: packages[index].name,
                      selected: index == _chosen,
                      onPressed: () {
                        setState(() => _chosen = index);
                        if (_text.hasClients) _text.jumpTo(0);
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: SelectionArea(
                    child: ListView(
                      controller: _text,
                      padding: const EdgeInsets.only(right: 12),
                      children: [
                        for (final entry in packages[_chosen].entries)
                          for (final paragraph in entry.paragraphs)
                            Padding(
                              padding: EdgeInsets.only(
                                bottom: 12,
                                left: 16.0 * paragraph.indent.clamp(0, 6),
                              ),
                              child: Text(
                                paragraph.text,
                                style: DeskText.caption.copyWith(
                                  color: palette.muted,
                                  height: 1.5,
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PackageRow extends StatelessWidget {
  const _PackageRow({
    required this.name,
    required this.selected,
    required this.onPressed,
  });

  final String name;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      onPressed: onPressed,
      selected: selected,
      radius: 10,
      builder: (context, hovered) => Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected || hovered ? palette.raised : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: DeskText.menu.copyWith(
            color: selected ? palette.text : palette.muted,
          ),
        ),
      ),
    );
  }
}
