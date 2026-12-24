import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/shell/player_bar.dart';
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

  static const minutePresets = [15, 30, 60, 90, 180];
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

  static int _roundUp(int minutes) => ((minutes + 14) ~/ 15 * 15) % _day;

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

  /// Starts a timer for [songs] songs, such as to the end of the album.
  void _startSongs(int songs) {
    ref.read(sleepTimerProvider.notifier).startTracks(songs);
    Navigator.of(context).pop();
  }

  /// The slider's place, and what a new one means. Minutes go by five, the
  /// clock by quarters of an hour over the next twelve hours.
  static const int _maxSongs = 20;
  static const int _slots = 48;
  static const int _minuteSteps = sleepTimerMaxMinutes ~/ 5 - 1;
  static const int _day = 24 * 60;

  double get _place => switch (_mode) {
    SleepTimerMode.minutes => (_minutes / 5 - 1) / _minuteSteps,
    SleepTimerMode.tracks => (_songs - 1) / (_maxSongs - 1),
    SleepTimerMode.time => ((_clock - _firstSlot) % _day / 15) / _slots,
  }.clamp(0.0, 1.0);

  void _slide(double place) => setState(() {
    switch (_mode) {
      case SleepTimerMode.minutes:
        _minutes = 5 + 5 * (place * _minuteSteps).round();
      case SleepTimerMode.tracks:
        _songs = 1 + (place * (_maxSongs - 1)).round();
      case SleepTimerMode.time:
        _clock = (_firstSlot + 15 * (place * _slots).round()) % _day;
    }
  });

  double get _step => switch (_mode) {
    SleepTimerMode.minutes => 1 / _minuteSteps,
    SleepTimerMode.tracks => 1 / (_maxSongs - 1),
    SleepTimerMode.time => 1 / _slots,
  };

  int get _firstSlot {
    final now = DateTime.now();
    return _roundUp(now.hour * 60 + now.minute + 1);
  }

  static String _songsLabel(S s, int count) =>
      count == 1 ? s.sleepEndOfSong : s.sleepAfterSongs(count);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final timer = ref.watch(sleepTimerProvider);

    final now = DateTime.now();
    final (value, unit, detail) = switch (_mode) {
      SleepTimerMode.minutes => (
        '$_minutes',
        s.sleepMinutesUnit,
        s.sleepWillStopAt(
          DateFormat.Hm('en_US').format(now.add(Duration(minutes: _minutes))),
        ),
      ),
      SleepTimerMode.tracks => (
        '$_songs',
        s.sleepSongsUnit(_songs),
        _songsLabel(s, _songs),
      ),
      SleepTimerMode.time => (
        _clockText(_clock),
        '',
        s.sleepFromNow(
          sleepTimeLeft(
            s,
            now.add(
              Duration(minutes: (_clock - now.hour * 60 - now.minute) % _day),
            ),
            now: now,
          ),
        ),
      ),
    };
    final half = (now.hour * 60 + now.minute) ~/ 30 * 30 + 60;
    final presets = <(int, String, String)>[
      if (_mode == SleepTimerMode.minutes)
        for (final minutes in SleepTimerPopover.minutePresets)
          (minutes, '$minutes', s.sleepMinutes(minutes)),
      if (_mode == SleepTimerMode.tracks)
        for (final songs in SleepTimerPopover.songPresets)
          (songs, '$songs', _songsLabel(s, songs)),
      if (_mode == SleepTimerMode.time)
        for (var i = 0; i < 4; i++)
          if ((half + 30 * i) % _day case final slot)
            (slot, _clockText(slot), _clockText(slot)),
    ];
    final selected = switch (_mode) {
      SleepTimerMode.minutes => _minutes,
      SleepTimerMode.tracks => _songs,
      SleepTimerMode.time => _clock,
    };

    // How far the song and its album go on, from the queue.
    final songs = ref.watch(barQueueProvider);
    final current = ref.watch(barQueueIndexProvider) ?? -1;
    final song = current >= 0 && current < songs.length ? songs[current] : null;
    final progress = ref.watch(barProgressProvider);
    final songLeft = progress.remaining;
    var albumSongs = 0;
    var albumLeft = songLeft;
    if (song?.albumId case final album? when album.isNotEmpty) {
      while (current + albumSongs + 1 < songs.length &&
          songs[current + albumSongs + 1].albumId == album) {
        albumSongs++;
        albumLeft += songs[current + albumSongs].duration;
      }
    }

    return Container(
      width: 350,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.elevated,
        borderRadius: BorderRadius.circular(DeskRadius.panel),
        border: Border.all(color: palette.divider),
        boxShadow: DeskShadow.floating(palette),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      s.sleep,
                      style: DeskText.dialogTitle.copyWith(
                        fontSize: 20,
                        color: palette.text,
                      ),
                    ),
                  ),
                ),
                DeskIconButton(
                  icon: DeskIcons.close,
                  label: s.close,
                  iconSize: 18,
                  color: palette.muted,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            if (timer != null)
              Text(
                sleepTimerState(s, timer),
                style: DeskText.caption.copyWith(color: palette.accent),
              ),
            const SizedBox(height: 10),
            DeskChips<SleepTimerMode>(
              value: _mode,
              height: 34,
              onChanged: (mode) => setState(() => _mode = mode),
              options: {
                SleepTimerMode.minutes: s.sleepTime,
                SleepTimerMode.tracks: s.songs,
                SleepTimerMode.time: s.sleepClock,
              },
            ),
            const SizedBox(height: 22),
            Semantics(
              liveRegion: true,
              child: Text.rich(
                TextSpan(
                  text: value,
                  style: DeskText.hero.copyWith(
                    fontSize: 68,
                    letterSpacing: -3.4,
                    height: 1,
                    color: palette.text,
                  ),
                  children: [
                    if (unit.isNotEmpty)
                      TextSpan(
                        text: '  $unit',
                        style: DeskText.body.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0,
                          color: palette.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              detail,
              style: DeskText.caption.copyWith(color: palette.muted),
            ),
            const SizedBox(height: 14),
            DeskSlider(
              label: s.sleepTimer,
              value: _place,
              step: _step,
              knob: 21,
              showKnob: true,
              color: palette.text,
              semanticValue: (_) => '$value $unit'.trim(),
              onChanged: _slide,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (value, text, label) in presets)
                  _Preset(
                    text: text,
                    label: label,
                    pressed: selected == value,
                    onPressed: () => setState(() {
                      switch (_mode) {
                        case SleepTimerMode.minutes:
                          _minutes = value;
                        case SleepTimerMode.tracks:
                          _songs = value;
                        case SleepTimerMode.time:
                          _clock = value;
                      }
                    }),
                  ),
              ],
            ),
            if (song != null) ...[
              Container(
                height: 1,
                margin: const EdgeInsets.only(top: 18, bottom: 8),
                color: palette.divider,
              ),
              _EndRow(
                title: s.sleepWhenSongEnds,
                detail: s.timeLeft(playerTime(songLeft)),
                onPressed: () => _startSongs(1),
              ),
              if (albumSongs > 0)
                _EndRow(
                  title: s.sleepWhenAlbumEnds,
                  detail: s.timeLeft(ItemText.length(s, albumLeft)),
                  onPressed: () => _startSongs(albumSongs + 1),
                ),
            ],
            const SizedBox(height: 12),
            Row(
              spacing: 8,
              children: [
                if (timer != null)
                  Expanded(
                    child: PillButton(
                      label: s.stopTimer,
                      height: 44,
                      expand: true,
                      onPressed: _stop,
                    ),
                  ),
                Expanded(
                  child: PillButton(
                    label: timer == null ? s.startTimer : s.updateTimer,
                    height: 44,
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

/// Stops when the song or the album is over: one click starts it.
class _EndRow extends StatelessWidget {
  const _EndRow({
    required this.title,
    required this.detail,
    required this.onPressed,
  });

  final String title;
  final String detail;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      label: '$title, $detail',
      onPressed: onPressed,
      builder: (context, hovered) => Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        // The text lines up with the popover's own while at rest.
        transform: Matrix4.translationValues(-10, 0, 0),
        decoration: BoxDecoration(
          color: hovered ? hoverFill(palette) : null,
          borderRadius: BorderRadius.circular(DeskRadius.button),
        ),
        child: ExcludeSemantics(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 1,
            children: [
              Text(title, style: DeskText.body.copyWith(color: palette.text)),
              Text(
                detail,
                style: DeskText.caption.copyWith(color: palette.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A preset: white when it is the one chosen.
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
      radius: 18,
      onPressed: onPressed,
      builder: (context, hovered) => Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: pressed
              ? palette.text
              : hovered
              ? Color.alphaBlend(hoverFill(palette), palette.raised)
              : palette.raised,
          borderRadius: BorderRadius.circular(18),
        ),
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                text,
                style: DeskText.chip.copyWith(
                  color: pressed ? palette.background : palette.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
