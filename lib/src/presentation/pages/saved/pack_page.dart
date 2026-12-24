import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/downloads/trip_pack.dart';
import 'package:jplayer/src/domain/providers/auto_save_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/storage_use_provider.dart';
import 'package:jplayer/src/domain/providers/trip_pack_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/queue_cache_page.dart';
import 'package:jplayer/src/presentation/pages/saved/trip_text.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/widgets/line_slider.dart';
import 'package:jplayer/src/presentation/widgets/sleep_timer.dart';

/// `Pack`: how long, from what, and how much that is.
class PackPage extends ConsumerStatefulWidget {
  const PackPage({super.key});

  @override
  ConsumerState<PackPage> createState() => _PackPageState();
}

class _PackPageState extends ConsumerState<PackPage> {
  static const _most = 24;

  int _hours = TripKind.flight.hours;
  bool _middle = true;
  bool _due = true;
  bool _unplayed = true;
  bool _remove = true;

  void _setHours(int hours) {
    final next = hours.clamp(1, _most);
    if (next != _hours) setState(() => _hours = next);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final plan = ref.watch(
      packPlanProvider((
        hours: _hours,
        middle: _middle,
        due: _due,
        unplayed: _unplayed,
      )),
    );
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const BackHeader(),
            Expanded(
              child: _FadedEnd(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 28),
                    children: [
                      PageTitle(s.packForTrip),
                      Center(
                        child: SleepDial(
                          value: _hours / _most,
                          color: p.text,
                          onChanged: (value) =>
                              _setHours((value * _most).round()),
                          child: _Hours(hours: _hours),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                        child: LineSlider(
                          value: _hours.toDouble(),
                          min: 1,
                          max: _most.toDouble(),
                          divisions: _most - 1,
                          semanticLabel: s.hoursAwaySlider,
                          semanticValue: '$_hours',
                          onChanged: (value) => _setHours(value.round()),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final kind in TripKind.values)
                              RondoChip(
                                label: tripName(s, kind),
                                selected: kind.hours == _hours,
                                onTap: () => _setHours(kind.hours),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      SettingsSwitch(
                        title: s.packMiddle,
                        value: _middle,
                        onChanged: (on) => setState(() => _middle = on),
                      ),
                      SettingsSwitch(
                        title: s.packDue,
                        value: _due,
                        onChanged: (on) => setState(() => _due = on),
                      ),
                      SettingsSwitch(
                        title: s.packNew,
                        value: _unplayed,
                        onChanged: (on) => setState(() => _unplayed = on),
                      ),
                      SettingsSwitch(
                        title: s.packRemove,
                        subtitle: s.packRemoveText,
                        value: _remove,
                        onChanged: (on) => setState(() => _remove = on),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _Bag(plan: plan, onPack: (plan) => _pack(plan)),
          ],
        ),
      ),
    );
  }

  void _pack(PackPlan plan) {
    unawaited(
      ref
          .read(autoSaverProvider.notifier)
          .pack(
            plan,
            kind: TripKind.of(_hours),
            removeWhenHome: _remove,
          ),
    );
    context.pushReplacementNamed(Routes.saving.name);
  }
}

/// The list runs out softly above the bag instead of at a hard edge.
class _FadedEnd extends StatelessWidget {
  const _FadedEnd({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final background = AppPalette.from(context).background;
    return Stack(
      children: [
        Center(child: child),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 28,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [background.withValues(alpha: 0), background],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Hours extends StatelessWidget {
  const _Hours({required this.hours});

  final int hours;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    return ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$hours',
            textScaler: MediaQuery.textScalerOf(
              context,
            ).clamp(maxScaleFactor: 1.15),
            style: RondoText.heroTitle.copyWith(
              fontSize: 68,
              height: 1,
              letterSpacing: -3.4,
              color: p.text,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hours == 1 ? s.hourAway : s.hoursAway,
            style: RondoText.body.copyWith(fontSize: 16, color: p.muted),
          ),
        ],
      ),
    );
  }
}

/// "12 albums / 3.8 GB, 35 GB free" and the button.
class _Bag extends ConsumerWidget {
  const _Bag({required this.plan, required this.onPack});

  final AsyncValue<PackPlan> plan;
  final ValueChanged<PackPlan> onPack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    String size(int bytes) => QueueCachePage.formatBytes(bytes);
    final bag = plan.valueOrNull;
    final free = ref.watch(phoneRoomProvider).valueOrNull?.free;
    final limit = ref.watch(saveLimitProvider);
    final use = ref.watch(storageUseProvider).valueOrNull;

    final empty = bag == null || bag.albums.isEmpty;
    final noRoom = !empty && free != null && bag.bytes + AutoSaver.spare > free;
    final overLimit =
        !empty &&
        limit.isSet &&
        use != null &&
        use.saved + use.recent + bag.bytes > limit.bytes;
    final note = switch (bag) {
      null when plan.hasError => s.packNothingText,
      null => s.packReading,
      _ when empty => s.packNothingText,
      _ when noRoom => s.packNoRoom(size(bag.bytes), size(free)),
      _ when overLimit => s.packOverLimit(size(bag.bytes), size(limit.bytes)),
      _ when free == null => size(bag.bytes),
      _ => s.packSize(size(bag.bytes), size(free)),
    };
    // The inset holds the bar and the system's edge already.
    return SafeArea(
      top: false,
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 4, 24, barInset(context, gap: 30)),
        child: Row(
          spacing: 16,
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (bag != null)
                      Text(
                        empty ? s.packNothing : s.albumCount(bag.albums.length),
                        style: RondoText.sectionTitle.copyWith(
                          color: p.text,
                        ),
                      ),
                    Text(
                      note,
                      style: RondoText.label.copyWith(
                        fontWeight: FontWeight.w400,
                        color: noRoom || overLimit ? p.error : p.muted,
                      ),
                    ),
                    if (!empty && !bag.enough)
                      Text(
                        s.packNotEnough(lengthLabel(s, bag.length) ?? ''),
                        style: RondoText.label.copyWith(
                          fontWeight: FontWeight.w400,
                          color: p.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            PrimaryButton(
              icon: RondoIcons.bag,
              label: s.packIt,
              large: true,
              expand: false,
              onPressed: empty || noRoom || overLimit
                  ? null
                  : () => onPack(bag),
            ),
          ],
        ),
      ),
    );
  }
}
