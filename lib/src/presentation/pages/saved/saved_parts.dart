import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/auto_save_provider.dart';
import 'package:jplayer/src/domain/providers/storage_use_provider.dart';
import 'package:jplayer/src/domain/providers/trip_pack_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/queue_cache_page.dart';
import 'package:jplayer/src/presentation/pages/saved/save_rules.dart';
import 'package:jplayer/src/presentation/pages/saved/saving_page.dart';
import 'package:jplayer/src/presentation/pages/saved/trip_text.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/storage_bar.dart';

/// At the top of On this phone, on phones and tablets.
const savedPageActions = <Widget>[_SavingButton(), _RulesButton()];

class _SavingButton extends ConsumerWidget {
  const _SavingButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final busy = ref.watch(savingProvider).isNotEmpty;
    return RondoIconButton(
      icon: RondoIcons.download,
      label: S.of(context).savingNow,
      // Ice blue: something is on its way.
      color: busy ? p.accent : p.text,
      onPressed: () => unawaited(context.pushNamed(Routes.saving.name)),
    );
  }
}

class _RulesButton extends StatelessWidget {
  const _RulesButton();

  @override
  Widget build(BuildContext context) => RondoIconButton(
    icon: RondoIcons.sliders,
    label: S.of(context).savingRules,
    color: AppPalette.from(context).text,
    onPressed: () => unawaited(showSaveRules(context)),
  );
}

/// `OfflineNone`.
class NothingSaved extends StatelessWidget {
  const NothingSaved({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return PageState(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
      art: ProgressRing(
        value: 0,
        size: 120,
        child: RondoIcon(
          RondoIcons.download,
          size: 36,
          color: AppPalette.from(context).soft,
        ),
      ),
      title: s.nothingSavedTitle,
      message: s.nothingSavedText,
      actions: [
        PrimaryButton(
          icon: RondoIcons.bag,
          label: s.packForTrip,
          expand: false,
          onPressed: () => unawaited(context.pushNamed(Routes.pack.name)),
        ),
        SecondaryButton(
          label: s.pickAlbums,
          onPressed: () => context.goNamed(Routes.browse.name),
        ),
      ],
    );
  }
}

/// How much there is, what it takes, and the bag.
class SavedOverview extends ConsumerWidget {
  const SavedOverview({required this.albums, required this.songs, super.key});

  final int albums;
  final List<DownloadedSong> songs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final use = ref.watch(storageUseProvider).valueOrNull;
    final room = ref.watch(phoneRoomProvider).valueOrNull;
    final lasts = songs.fold(
      Duration.zero,
      (sum, song) => sum + song.item.duration,
    );
    final saved =
        use?.saved ?? songs.fold<int>(0, (sum, song) => sum + song.sizeInBytes);
    final recent = use?.recent ?? 0;
    final others = room == null
        ? null
        : (room.total - room.free - saved - recent).clamp(0, room.total);
    final parts = [
      (s.savedByYou, p.text, saved),
      (s.keptFromRecent, p.placeholder, recent),
      if (others != null) (s.otherApps, p.track, others),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 10,
            children: [
              Text(
                albums == 0 ? s.songCount(songs.length) : s.albumCount(albums),
                style: RondoText.artistName.copyWith(
                  fontSize: 44,
                  height: 1,
                  letterSpacing: -1.98,
                  color: p.text,
                ),
              ),
              if (lasts > Duration.zero)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    lasts.inHours > 0
                        ? s.enoughForHours(lasts.inHours)
                        : s.enoughForMinutes(lasts.inMinutes),
                    style: RondoText.body.copyWith(
                      fontSize: 15,
                      color: p.muted,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          StorageBar(
            parts: [
              for (final (_, color, bytes) in parts) (color, bytes),
              if (room != null) (p.surface, room.free),
            ],
          ),
          const SizedBox(height: 14),
          for (final (label, color, bytes) in parts)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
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
                        fontWeight: FontWeight.w400,
                        color: p.muted,
                      ),
                    ),
                  ),
                  Text(
                    QueueCachePage.formatBytes(bytes),
                    style: RondoText.label.copyWith(
                      fontWeight: FontWeight.w400,
                      color: p.text,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          const PackCard(),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

/// "Pack for a trip", or the bag that is packed.
class PackCard extends ConsumerWidget {
  const PackCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final auto = ref.watch(autoSaverProvider);
    final trip = auto.trip;
    final packed = auto.packed.toList();
    final has = trip != null && packed.isNotEmpty;
    final busy = packed.any((kept) => !kept.done);
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => has
            ? unawaited(_open(context, ref, trip, packed))
            : unawaited(context.pushNamed(Routes.pack.name)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 80),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              spacing: 16,
              children: [
                RondoIcon(RondoIcons.bag, size: 26, color: p.text),
                Expanded(
                  child: TitleLines(
                    title: !has
                        ? s.packForTrip
                        : busy
                        ? packingTitle(s, trip.kind)
                        : packedTitle(s, trip.kind),
                    subtitle: has
                        ? s.packedText(
                            s.albumCount(packed.length),
                            QueueCachePage.formatBytes(_bytes(packed)),
                          )
                        : s.packForTripText,
                    titleLines: 2,
                    subtitleLines: 2,
                  ),
                ),
                RondoIcon(RondoIcons.chevronRight, size: 18, color: p.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static int _bytes(List<KeptAlbum> packed) =>
      packed.fold(0, (sum, kept) => sum + kept.bytes);

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    Trip trip,
    List<KeptAlbum> packed,
  ) {
    final s = S.of(context);
    final saver = ref.read(autoSaverProvider.notifier);
    final albums = s.albumCount(packed.length);
    return showActionSheet(
      context,
      header: SheetItemHeader(
        title: packedTitle(s, trip.kind),
        subtitle: s.packedText(
          albums,
          QueueCachePage.formatBytes(_bytes(packed)),
        ),
      ),
      actions: [
        SheetAction(
          icon: RondoIcons.download,
          label: s.savingNow,
          onTap: () => unawaited(context.pushNamed(Routes.saving.name)),
        ),
        SheetAction(
          icon: RondoIcons.bag,
          label: s.packForTrip,
          onTap: () => unawaited(context.pushNamed(Routes.pack.name)),
        ),
        SheetAction(
          icon: RondoIcons.bookmark,
          label: s.keepPack,
          onTap: () => unawaited(saver.keepPack()),
        ),
        SheetAction(
          icon: RondoIcons.trash,
          label: s.removePack,
          destructive: true,
          onTap: () => unawaited(() async {
            final sure = await showConfirmDialog(
              context,
              title: s.removePackQuestion,
              message: s.removePackText(albums),
              cancelLabel: s.keepIt,
              confirmLabel: s.remove,
              destructive: true,
            );
            if (sure) await saver.unpack();
          }()),
        ),
      ],
    );
  }
}
