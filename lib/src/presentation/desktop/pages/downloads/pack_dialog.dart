import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/downloads/trip_pack.dart';
import 'package:jplayer/src/domain/providers/trip_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/detail/detail_hero.dart';
import 'package:jplayer/src/presentation/desktop/pages/downloads/downloads_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

Future<void> showPackDialog(BuildContext context) =>
    showDeskDialog<void>(context, builder: (_) => const PackDialog());

/// Board `Pack`: how long somebody is away and what they would like, beside
/// what goes in the bag for it.
class PackDialog extends ConsumerStatefulWidget {
  const PackDialog({super.key});

  @override
  ConsumerState<PackDialog> createState() => _PackDialogState();
}

class _PackDialogState extends ConsumerState<PackDialog> {
  static const _most = 24;
  static const _shown = 9;

  var _hours = TripKind.flight.hours;
  var _middle = true;
  var _due = true;
  var _unplayed = true;
  var _remove = true;

  void _pack(PackPlan plan) {
    unawaited(
      ref
          .read(tripProvider.notifier)
          .pack(
            plan,
            kind: TripKind.of(_hours),
            removeWhenHome: _remove,
          ),
    );
    Navigator.of(context).pop();
  }

  Widget _switch(
    String title, {
    required bool value,
    required ValueChanged<bool> onChanged,
    String? hint,
  }) {
    final palette = AppPalette.from(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        spacing: 14,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: DeskText.body.copyWith(color: palette.text)),
                if (hint != null)
                  Text(
                    hint,
                    style: DeskText.caption.copyWith(color: palette.muted),
                  ),
              ],
            ),
          ),
          DeskSwitch(value: value, onChanged: onChanged, label: title),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final plan = ref.watch(
      packPlanProvider((
        hours: _hours,
        middle: _middle,
        due: _due,
        unplayed: _unplayed,
      )),
    );
    final bag = plan.valueOrNull;
    final free = ref.watch(diskFreeProvider).valueOrNull;
    final empty = bag == null || bag.albums.isEmpty;
    final noRoom =
        !empty && free != null && bag.bytes + TripPacker.spare > free;
    final caption = DeskText.caption.copyWith(
      height: 1.45,
      color: palette.muted,
    );

    final wishes = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: 12,
            children: [
              Text(
                '$_hours',
                style: DeskText.hero.copyWith(
                  fontSize: 76,
                  height: 1,
                  letterSpacing: -3.8,
                  color: palette.text,
                ),
              ),
              Text(
                s.hoursAwayLabel(_hours),
                style: DeskText.body.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                  color: palette.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        DeskSlider(
          label: s.hoursAwaySlider,
          value: (_hours - 1) / (_most - 1),
          step: 1 / (_most - 1),
          semanticValue: (value) => '${(value * (_most - 1)).round() + 1}',
          onChanged: (value) =>
              setState(() => _hours = (value * (_most - 1)).round() + 1),
        ),
        const SizedBox(height: 12),
        DeskChips<TripKind?>(
          options: {
            TripKind.train: s.tripTrain,
            TripKind.flight: s.tripFlight,
            TripKind.weekend: s.tripWeekend,
            TripKind.longer: s.tripLonger,
          },
          value: TripKind.of(_hours),
          onChanged: (kind) => setState(() => _hours = kind!.hours),
        ),
        const SizedBox(height: 20),
        _switch(
          s.packMiddle,
          value: _middle,
          onChanged: (on) => setState(() => _middle = on),
        ),
        _switch(
          s.packDue,
          value: _due,
          onChanged: (on) => setState(() => _due = on),
        ),
        _switch(
          s.packNew,
          value: _unplayed,
          onChanged: (on) => setState(() => _unplayed = on),
        ),
        _switch(
          s.packRemove,
          hint: s.packRemoveHint,
          value: _remove,
          onChanged: (on) => setState(() => _remove = on),
        ),
      ],
    );

    final result = Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            bag == null && !plan.hasError
                ? s.packReading
                : empty
                ? s.packNothing
                : s.albumCount(bag.albums.length),
            style: DeskText.playing.copyWith(color: palette.text),
          ),
          const SizedBox(height: 2),
          Text(
            bag == null
                ? plan.hasError
                      ? s.packNothingChosen
                      : ''
                : empty
                ? s.packNothingText
                : [
                    if (free == null)
                      downloadSize(bag.bytes)
                    else if (noRoom)
                      s.packNoRoom(downloadSize(bag.bytes), downloadSize(free))
                    else
                      s.packSize(downloadSize(bag.bytes), downloadSize(free)),
                    if (!bag.enough) s.packShort(lengthLabel(s, bag.length)),
                  ].join('. '),
            style: caption,
          ),
          if (!empty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final album in bag.albums.take(_shown))
                  Tooltip(
                    message: album.album.name,
                    child: DeskCover(
                      size: 93,
                      radius: 12,
                      image: ref
                          .watch(imageServiceProvider)
                          .itemImage(album.album),
                    ),
                  ),
              ],
            ),
            if (bag.albums.length > _shown)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  s.andMore(bag.albums.length - _shown),
                  style: caption,
                ),
              ),
          ],
        ],
      ),
    );

    return DeskDialog(
      title: s.packForTrip,
      width: 800,
      onClose: () => Navigator.of(context).pop(),
      actions: [
        PillButton(
          label: s.cancel,
          height: 44,
          onPressed: () => Navigator.of(context).pop(),
        ),
        PillButton(
          label: s.packIt,
          icon: DeskIcons.bag,
          style: PillStyle.primary,
          height: 44,
          onPressed: empty || noRoom ? null : () => _pack(bag),
        ),
      ],
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 40,
        children: [
          Expanded(child: wishes),
          SizedBox(width: 300, child: result),
        ],
      ),
    );
  }
}
