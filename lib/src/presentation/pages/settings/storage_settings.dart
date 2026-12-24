import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/queue_cache_report_provider.dart';
import 'package:jplayer/src/domain/providers/storage_use_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/queue_cache_page.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// `Storage`.
class StorageSettings extends ConsumerWidget {
  const StorageSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final use = ref.watch(storageUseProvider).valueOrNull;
    String size(int bytes) => QueueCachePage.formatBytes(bytes);
    final parts = [
      (s.savedByYou, p.text, use?.saved),
      (s.recentListening, p.placeholder, use?.recent),
      (s.covers, p.chevron, use?.covers),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                use == null ? '' : size(use.total),
                style: RondoText.artistName.copyWith(
                  fontSize: 44,
                  letterSpacing: -1.98,
                  color: p.text,
                ),
              ),
              const SizedBox(height: 14),
              _Bar(
                parts: [for (final (_, color, bytes) in parts) (color, bytes)],
              ),
              const SizedBox(height: 14),
              for (final (label, color, bytes) in parts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Row(
                    spacing: 10,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          label,
                          style: RondoText.label.copyWith(
                            color: p.muted,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      Text(
                        bytes == null ? '' : size(bytes),
                        style: RondoText.label.copyWith(
                          color: p.text,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SheetDivider(),
        SettingsEnumDropdown<ForwardCacheLimit>(
          label: s.recentListening,
          setting: AppSetting.forwardCacheLimit,
          value: forwardCacheLimitProvider,
          options: {
            for (final limit in ForwardCacheLimit.values)
              limit: limit.isEnabled
                  ? s.upToSize(size(limit.bytes))
                  : s.keepNothing,
          },
        ),
        SettingsTile(
          title: s.whatIsKept,
          onTap: () => context.pushNamed(Routes.queueCache.name),
        ),
        const SizedBox(height: 10),
        SheetRow(
          icon: RondoIcons.trash,
          label: s.clearRecentListening,
          subtitle: s.savedAlbumsStay,
          trailing: _Size(use == null ? '' : size(use.recent)),
          onTap: () => unawaited(confirmClearRecent(context, ref)),
        ),
        SheetRow(
          icon: RondoIcons.image,
          label: s.clearCovers,
          subtitle: s.coversLoadAgain,
          trailing: _Size(use == null ? '' : size(use.covers)),
          onTap: () => unawaited(_clearCovers(context, ref)),
        ),
      ],
    );
  }

  Future<void> _clearCovers(BuildContext context, WidgetRef ref) async {
    final s = S.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: s.clearCoversQuestion,
      message: s.coversLoadAgain,
      confirmLabel: s.clear,
    );
    if (!confirmed || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await ArtworkCache.instance.emptyCache();
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    ref.invalidate(storageUseProvider);
    messenger.showSnackBar(SnackBar(content: Text(s.coversCleared)));
  }
}

/// Clears what was kept while playing, after asking (`ClearCache`).
Future<void> confirmClearRecent(BuildContext context, WidgetRef ref) async {
  final s = S.of(context);
  final use = await ref.read(storageUseProvider.future);
  if (!context.mounted) return;
  final size = QueueCachePage.formatBytes(use.recent);
  final songs = use.savedSongs;
  final confirmed = await showConfirmDialog(
    context,
    title: s.clearRecentQuestion,
    message: songs == 0
        ? s.clearRecentTextNone(size)
        : s.clearRecentText(size, songs),
    confirmLabel: s.clear,
  );
  if (!confirmed || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  await ref.read(forwardCacheProvider.notifier).purge();
  ref
    ..invalidate(storageUseProvider)
    ..invalidate(queueCacheReportProvider);
  messenger.showSnackBar(SnackBar(content: Text(s.recentCleared)));
}

/// The parts next to each other, each as wide as what it takes.
class _Bar extends StatelessWidget {
  const _Bar({required this.parts});

  final List<(Color, int?)> parts;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final total = parts.fold(0, (sum, part) => sum + (part.$2 ?? 0));
    return ExcludeSemantics(
      child: SizedBox(
        height: 14,
        child: total == 0
            ? DecoratedBox(
                decoration: BoxDecoration(
                  color: p.raised,
                  borderRadius: BorderRadius.circular(4),
                ),
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 3,
                children: [
                  for (final (color, bytes) in parts)
                    if ((bytes ?? 0) > 0)
                      Expanded(
                        // Never thinner than a visible sliver.
                        flex: (bytes! * 1000 ~/ total).clamp(10, 1000),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                ],
              ),
      ),
    );
  }
}

class _Size extends StatelessWidget {
  const _Size(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: RondoText.caption.copyWith(
      fontSize: 15,
      color: AppPalette.from(context).muted,
    ),
  );
}
