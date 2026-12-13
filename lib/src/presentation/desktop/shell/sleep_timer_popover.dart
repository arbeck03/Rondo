import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The sleep timer popover over the player bar's moon button.
Future<void> showSleepTimerPopover(BuildContext anchor) => showDeskPopover(
  anchor,
  endInset: 22,
  label: S.of(anchor).sleepTimer,
  builder: (context) => const SleepTimerPopover(),
);

/// "24 min" or "1 h 05 min" until [endsAt].
String sleepTimeLeft(S s, DateTime endsAt, {DateTime? now}) {
  final left = endsAt.difference(now ?? DateTime.now());
  final minutes = (left.inSeconds / 60).ceil().clamp(0, 24 * 60);
  if (minutes < 60) return s.sleepMinutes(minutes);
  return '${minutes ~/ 60} h ${(minutes % 60).toString().padLeft(2, '0')} min';
}

/// What a running timer will do, for the popover and the moon's name.
String sleepTimerState(S s, SleepTimerState timer) => switch (timer.mode) {
  SleepTimerMode.minutes => s.sleepStopsIn(sleepTimeLeft(s, timer.endsAt!)),
  SleepTimerMode.time => s.sleepStopsAt(
    DateFormat.Hm('en_US').format(timer.endsAt!),
  ),
  SleepTimerMode.tracks => s.sleepSongsLeft(timer.tracksLeft ?? 1),
};

class SleepTimerPopover extends ConsumerStatefulWidget {
  const SleepTimerPopover({super.key});

  static const minutePresets = [15, 30, 45, 60, 90];
  static const songPresets = [1, 2, 3, 5, 10];

  @override
  ConsumerState<SleepTimerPopover> createState() => _SleepTimerPopoverState();
}

class _SleepTimerPopoverState extends ConsumerState<SleepTimerPopover> {
  late SleepTimerMode _mode;
  late int _minutes;
  late int _songs;

  /// Minutes after midnight.
  late int _clock;

  @override
  void initState() {
    super.initState();
    final timer = ref.read(sleepTimerProvider);
    final last = SleepTimerSelection.parse(
      ref.read(appSettingsProvider.notifier).valueOf(AppSetting.sleepTimerLast),
    );
    _mode = timer?.mode ?? last.mode ?? SleepTimerMode.minutes;
    _minutes = timer?.minutes ?? last.minutes ?? 30;
    _songs = timer?.tracks ?? last.tracks ?? 1;
    final now = DateTime.now();
    final at = timer?.mode == SleepTimerMode.time ? timer!.endsAt! : null;
    _clock = at != null
        ? at.hour * 60 + at.minute
        : last.hour != null
        ? last.hour! * 60 + last.minute!
        : _roundUp(now.hour * 60 + now.minute + 60);
  }

  static int _roundUp(int minutes) => ((minutes + 14) ~/ 15 * 15) % (24 * 60);

  String _clockText(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
      '${(minutes % 60).toString().padLeft(2, '0')}';

  void _start() {
    final timer = ref.read(sleepTimerProvider.notifier);
    switch (_mode) {
      case SleepTimerMode.minutes:
        timer.startMinutes(_minutes);
      case SleepTimerMode.tracks:
        timer.startTracks(_songs);
      case SleepTimerMode.time:
        timer.startTime(_clock ~/ 60, _clock % 60);
    }
    Navigator.of(context).pop();
  }

  void _stop() {
    ref.read(sleepTimerProvider.notifier).cancel();
    Navigator.of(context).pop();
  }

  void _step(int by) => setState(() {
    switch (_mode) {
      case SleepTimerMode.minutes:
        _minutes = (_minutes + 5 * by).clamp(5, sleepTimerMaxMinutes);
      case SleepTimerMode.tracks:
        _songs = (_songs + by).clamp(1, 99);
      case SleepTimerMode.time:
        _clock = (_clock + 15 * by) % (24 * 60);
    }
  });

  Future<void> _pickSongs(BuildContext anchor) => showDeskMenu(
    anchor,
    position: menuAnchorBelow(anchor),
    width: 170,
    entries: [
      for (final count in SleepTimerPopover.songPresets)
        DeskMenuItem(
          label: _songsLabel(S.of(context), count),
          checked: _mode == SleepTimerMode.tracks && _songs == count,
          onSelected: () => setState(() {
            _mode = SleepTimerMode.tracks;
            _songs = count;
          }),
        ),
    ],
  );

  Future<void> _pickClock(BuildContext anchor) {
    final now = DateTime.now();
    final first = _roundUp(now.hour * 60 + now.minute + 15);
    return showDeskMenu(
      anchor,
      position: menuAnchorBelow(anchor),
      width: 170,
      entries: [
        for (var i = 0; i < 8; i++)
          if ((first + 30 * i) % (24 * 60) case final slot)
            DeskMenuItem(
              label: _clockText(slot),
              checked: _mode == SleepTimerMode.time && _clock == slot,
              onSelected: () => setState(() {
                _mode = SleepTimerMode.time;
                _clock = slot;
              }),
            ),
      ],
    );
  }

  static String _songsLabel(S s, int count) =>
      count == 1 ? s.sleepEndOfSong : s.sleepAfterSongs(count);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final timer = ref.watch(sleepTimerProvider);

    final (value, less, more) = switch (_mode) {
      SleepTimerMode.minutes => (
        s.sleepMinutes(_minutes),
        s.fiveMinutesLess,
        s.fiveMinutesMore,
      ),
      SleepTimerMode.tracks => (
        s.sleepSongs(_songs),
        s.oneSongLess,
        s.oneSongMore,
      ),
      SleepTimerMode.time => (
        _clockText(_clock),
        s.quarterEarlier,
        s.quarterLater,
      ),
    };
    final presets = switch (_mode) {
      SleepTimerMode.minutes => SleepTimerPopover.minutePresets,
      SleepTimerMode.tracks => SleepTimerPopover.songPresets,
      SleepTimerMode.time => const <int>[],
    };
    final selected = _mode == SleepTimerMode.minutes ? _minutes : _songs;
    final label = DeskText.menu.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: palette.muted,
    );

    return Container(
      width: 340,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.elevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.divider),
        boxShadow: DeskShadow.dialog,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                s.sleepTimer,
                style: DeskText.dialogTitle.copyWith(
                  fontSize: 18,
                  color: palette.text,
                ),
              ),
            ),
            if (timer != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  sleepTimerState(s, timer),
                  style: label.copyWith(color: palette.accent),
                ),
              ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: DeskSegmented<SleepTimerMode>(
                value: _mode,
                onChanged: (mode) => setState(() => _mode = mode),
                segments: {
                  SleepTimerMode.minutes: s.sleepTime,
                  SleepTimerMode.tracks: s.sleepTracks,
                  SleepTimerMode.time: s.sleepClock,
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 10),
              child: Row(
                children: [
                  _Round(text: '−', label: less, onPressed: () => _step(-1)),
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        value,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: DeskText.pageTitle.copyWith(
                          fontSize: 40,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                          height: 1.2,
                          color: palette.text,
                        ),
                      ),
                    ),
                  ),
                  _Round(text: '+', label: more, onPressed: () => _step(1)),
                ],
              ),
            ),
            if (presets.isNotEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: [
                  for (final preset in presets)
                    _Preset(
                      text: '$preset',
                      label: _mode == SleepTimerMode.minutes
                          ? s.sleepMinutes(preset)
                          : _songsLabel(s, preset),
                      pressed: selected == preset,
                      onPressed: () => setState(() {
                        if (_mode == SleepTimerMode.minutes) {
                          _minutes = preset;
                        } else {
                          _songs = preset;
                        }
                      }),
                    ),
                ],
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(s.sleepStopAfter, style: label),
                  ),
                ),
                Builder(
                  builder: (anchor) => DeskSelect(
                    label: _mode == SleepTimerMode.tracks
                        ? _songsLabel(s, _songs)
                        : s.sleepEndOfSong,
                    width: 170,
                    onPressed: () => unawaited(_pickSongs(anchor)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(s.sleepStopAt, style: label),
                  ),
                ),
                Builder(
                  builder: (anchor) => DeskSelect(
                    label: _clockText(_clock),
                    width: 170,
                    onPressed: () => unawaited(_pickClock(anchor)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: PillButton(
                    label: s.stopTimer,
                    height: 38,
                    expand: true,
                    onPressed: timer == null ? null : _stop,
                  ),
                ),
                Expanded(
                  child: PillButton(
                    label: timer == null ? s.start : s.updateTimer,
                    height: 38,
                    expand: true,
                    style: PillStyle.primary,
                    onPressed: _start,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Round extends StatelessWidget {
  const _Round({
    required this.text,
    required this.label,
    required this.onPressed,
  });

  final String text;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      label: label,
      tooltip: label,
      radius: 20,
      onPressed: onPressed,
      builder: (context, hovered) => Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: hovered
              ? palette.muted.withValues(alpha: 0.3)
              : palette.divider,
          shape: BoxShape.circle,
        ),
        child: ExcludeSemantics(
          child: Text(
            text,
            style: DeskText.button.copyWith(fontSize: 20, color: palette.text),
          ),
        ),
      ),
    );
  }
}

/// A preset length: accent when it is the one chosen, as on the board.
class _Preset extends StatelessWidget {
  const _Preset({
    required this.text,
    required this.label,
    required this.pressed,
    required this.onPressed,
  });

  final String text;
  final String label;
  final bool pressed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      label: label,
      toggled: pressed,
      radius: 16,
      onPressed: onPressed,
      builder: (context, hovered) => Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: pressed
              ? palette.accent
              : (hovered
                    ? palette.muted.withValues(alpha: 0.3)
                    : palette.divider),
          borderRadius: BorderRadius.circular(16),
        ),
        child: ExcludeSemantics(
          child: Text(
            text,
            style: DeskText.chip.copyWith(
              color: pressed ? palette.onAccent : palette.text,
            ),
          ),
        ),
      ),
    );
  }
}
