import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/sleep_timer_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/file_facts.dart';
import 'package:jplayer/src/presentation/widgets/line_slider.dart';

Future<void> showSleepTimerModal(BuildContext context) =>
    showRondoSheet<void>(context, builder: (_) => const SleepTimerForm());

/// The sleep timer (`Sleep`): a dial that stops the music after some
/// minutes, after some songs, or at a time of day.
class SleepTimerForm extends ConsumerStatefulWidget {
  const SleepTimerForm({this.now = DateTime.now, super.key});

  /// The clock, for tests.
  final DateTime Function() now;

  @override
  ConsumerState<SleepTimerForm> createState() => _SleepTimerFormState();
}

class _SleepTimerFormState extends ConsumerState<SleepTimerForm> {
  static const _maxMinutes = 60;

  /// The most the dial shows; more can be typed.
  static const _maxDialSongs = 20;
  static const _maxSongs = 999;
  static const _quarter = 15;

  /// Eight hours of quarters.
  static const _maxQuarters = 32;

  late SleepTimerMode _mode;
  late int _songs;
  late int _minutes;
  late TimeOfDay _time;
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    final timer = ref.read(sleepTimerProvider);
    final last = SleepTimerSelection.parse(
      ref.read(appSettingsProvider.notifier).valueOf(AppSetting.sleepTimerLast),
    );
    _mode = timer?.mode ?? last.mode ?? SleepTimerMode.minutes;
    _songs = timer?.tracks ?? last.tracks ?? 5;
    _minutes = timer?.minutes ?? last.minutes ?? 30;
    _time = timer?.mode == SleepTimerMode.time
        ? TimeOfDay.fromDateTime(timer!.endsAt!)
        : last.hour != null
        ? TimeOfDay(hour: last.hour!, minute: last.minute!)
        : _quarterAt(4);
    // "Stops at" and "In 74 min" move with the clock.
    _tick = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  /// The next quarter of an hour.
  DateTime get _firstQuarter {
    final now = widget.now();
    final start = DateTime(now.year, now.month, now.day, now.hour);
    return start.add(
      Duration(minutes: (now.minute ~/ _quarter + 1) * _quarter),
    );
  }

  TimeOfDay _quarterAt(int index) => TimeOfDay.fromDateTime(
    _firstQuarter.add(Duration(minutes: index * _quarter)),
  );

  Duration get _untilTime {
    final now = widget.now();
    var at = DateTime(now.year, now.month, now.day, _time.hour, _time.minute);
    if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
    return at.difference(now);
  }

  int get _max => switch (_mode) {
    SleepTimerMode.minutes => _maxMinutes,
    SleepTimerMode.tracks => max(_maxDialSongs, _songs),
    SleepTimerMode.time => _maxQuarters,
  };

  /// Where the dial stands, 1 to [_max].
  int get _amount => switch (_mode) {
    SleepTimerMode.minutes => _minutes,
    SleepTimerMode.tracks => _songs,
    SleepTimerMode.time => (_untilTime.inMinutes / _quarter).ceil(),
  }.clamp(1, _max);

  void _setAmount(int value) => setState(() {
    final amount = value.clamp(1, _max);
    switch (_mode) {
      case SleepTimerMode.minutes:
        _minutes = amount;
      case SleepTimerMode.tracks:
        _songs = amount;
      case SleepTimerMode.time:
        _time = _quarterAt(amount - 1);
    }
  });

  void _start() {
    final notifier = ref.read(sleepTimerProvider.notifier);
    switch (_mode) {
      case SleepTimerMode.tracks:
        notifier.startTracks(_songs);
      case SleepTimerMode.minutes:
        notifier.startMinutes(_minutes);
      case SleepTimerMode.time:
        notifier.startTime(_time.hour, _time.minute);
    }
    Navigator.of(context).pop();
  }

  void _stop() {
    ref.read(sleepTimerProvider.notifier).cancel();
    Navigator.of(context).pop();
  }

  /// An exact time or number of songs, which the dial can't give.
  Future<void> _pickExactly() async {
    if (_mode == SleepTimerMode.time) {
      final picked = await showTimePicker(context: context, initialTime: _time);
      if (picked != null && mounted) setState(() => _time = picked);
    } else if (_mode == SleepTimerMode.tracks) {
      final typed = await showDialog<int>(
        context: context,
        builder: (_) => _SongsDialog(initial: _songs),
      );
      if (typed != null && mounted) {
        setState(() => _songs = typed.clamp(1, _maxSongs));
      }
    }
  }

  String _clock(TimeOfDay time) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        time,
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    final running = ref.watch(sleepTimerProvider) != null;
    final (big, unit, ends) = switch (_mode) {
      SleepTimerMode.minutes => (
        '$_minutes',
        s.minutesWord(_minutes),
        s.stopsAt(
          _clock(
            TimeOfDay.fromDateTime(
              widget.now().add(Duration(minutes: _minutes)),
            ),
          ),
        ),
      ),
      SleepTimerMode.tracks => (
        '$_songs',
        s.songsWord(_songs),
        s.finishesEachSong,
      ),
      SleepTimerMode.time => (
        _clock(_time),
        s.onTheClock,
        s.inMinutes(formatMinutes(_untilTime)),
      ),
    };
    final quick = switch (_mode) {
      SleepTimerMode.minutes => [
        for (final value in [15, 30, 45, 60])
          (s.sleepMinutes(value), () => setState(() => _minutes = value)),
      ],
      SleepTimerMode.tracks => [
        for (final value in [1, 3, 5, 10])
          ('$value', () => setState(() => _songs = value)),
      ],
      SleepTimerMode.time => [
        for (final index in [0, 4, 8, 12])
          if (_quarterAt(index) case final time)
            (_clock(time), () => setState(() => _time = time)),
      ],
    };
    final exact = _mode != SleepTimerMode.minutes;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          SheetTitle(s.sleep),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedControl<SleepTimerMode>(
                    values: const [
                      SleepTimerMode.minutes,
                      SleepTimerMode.tracks,
                      SleepTimerMode.time,
                    ],
                    selected: _mode,
                    labelOf: (mode) => switch (mode) {
                      SleepTimerMode.minutes => s.sleepTime,
                      SleepTimerMode.tracks => s.sleepSongs,
                      SleepTimerMode.time => s.sleepClock,
                    },
                    onSelected: (mode) => setState(() => _mode = mode),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: SleepDial(
                      value: _amount / _max,
                      onChanged: (value) =>
                          _setAmount(max(1, (value * _max).round())),
                      onTap: exact ? _pickExactly : null,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              big,
                              maxLines: 1,
                              textScaler: MediaQuery.textScalerOf(
                                context,
                              ).clamp(maxScaleFactor: 1.15),
                              style: RondoText.heroTitle.copyWith(
                                fontSize: _mode == SleepTimerMode.time
                                    ? 54
                                    : 64,
                                letterSpacing: -3,
                                height: 1,
                                color: p.text,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            unit,
                            style: RondoText.body.copyWith(
                              fontSize: 15,
                              color: p.muted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            ends,
                            textAlign: TextAlign.center,
                            style: RondoText.body.copyWith(
                              fontSize: 14,
                              color: p.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  SizedBox(
                    height: 48,
                    child: LineSlider(
                      value: _amount.toDouble(),
                      min: 1,
                      max: _max.toDouble(),
                      divisions: _max - 1,
                      color: p.accent,
                      semanticLabel: s.sleepAmount,
                      semanticValue: '$big $unit',
                      onChanged: (value) => _setAmount(value.round()),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    spacing: 8,
                    children: [
                      for (final (label, onTap) in quick)
                        Expanded(child: _QuickButton(label, onTap: onTap)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    spacing: 10,
                    children: [
                      if (running)
                        Expanded(
                          child: SecondaryButton(
                            label: s.stopTimer,
                            expand: true,
                            onPressed: _stop,
                          ),
                        ),
                      Expanded(
                        child: PrimaryButton(
                          label: s.startTimer,
                          onPressed: _start,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickButton extends StatelessWidget {
  const _QuickButton(this.label, {required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Semantics(
      button: true,
      child: Material(
        color: p.raised,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    label,
                    maxLines: 1,
                    style: RondoText.button.copyWith(color: p.text),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The 280 px ring of the sleep timer and of a trip. Dragging along it changes [value]
/// (0 to 1); tapping the middle asks for an exact amount when [onTap] is set.
class SleepDial extends StatefulWidget {
  const SleepDial({
    required this.value,
    required this.onChanged,
    required this.child,
    this.onTap,
    this.color,
    super.key,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final VoidCallback? onTap;

  /// The accent when null: a running timer is something switched on.
  final Color? color;
  final Widget child;

  @override
  State<SleepDial> createState() => _SleepDialState();
}

class _SleepDialState extends State<SleepDial> {
  static const _size = 280.0;

  double? _last;

  /// The turn from the top, 0 to 1.
  double _turnAt(Offset position) {
    final d = position - const Offset(_size / 2, _size / 2);
    final turn = (atan2(d.dy, d.dx) + pi / 2) / (2 * pi);
    return turn < 0 ? turn + 1 : turn;
  }

  void _move(Offset position) {
    var turn = _turnAt(position);
    // Passing the top stops at the end instead of jumping to the other one.
    final last = _last;
    if (last != null && (turn - last).abs() > 0.5) turn = last > 0.5 ? 1 : 0;
    _last = turn;
    widget.onChanged(turn);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return SizedBox.square(
      dimension: _size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            // The slider under the dial does the same for screen readers.
            child: ExcludeSemantics(
              child: RawGestureDetector(
                behavior: HitTestBehavior.opaque,
                gestures: {
                  _RingDragRecognizer:
                      GestureRecognizerFactoryWithHandlers<_RingDragRecognizer>(
                        _RingDragRecognizer.new,
                        (recognizer) => recognizer
                          ..onStart = (details) {
                            _last = null;
                            _move(details.localPosition);
                          }
                          ..onUpdate = (details) =>
                              _move(details.localPosition),
                      ),
                },
                child: CustomPaint(
                  painter: _DialPainter(
                    value: widget.value.clamp(0.0, 1.0),
                    color: widget.color ?? p.accent,
                    track: p.ringTrack,
                    rim: p.surface,
                  ),
                ),
              ),
            ),
          ),
          SizedBox.square(
            dimension: 190,
            child: Semantics(
              button: widget.onTap != null,
              child: InkWell(
                onTap: widget.onTap,
                customBorder: const CircleBorder(),
                child: Center(child: widget.child),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A drag that starts on the ring; elsewhere the sheet scrolls or closes.
class _RingDragRecognizer extends PanGestureRecognizer {
  static const _centre = Offset(140, 140);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    final distance = (event.localPosition - _centre).distance;
    if (distance < 90 || distance > 146) return;
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.value,
    required this.color,
    required this.track,
    required this.rim,
  });

  static const _radius = 118.0;
  static const _stroke = 14.0;

  final double value;
  final Color color;
  final Color track;
  final Color rim;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawCircle(centre, _radius, paint);
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: _radius),
      -pi / 2,
      2 * pi * value,
      false,
      paint..color = color,
    );
    final end = 2 * pi * value - pi / 2;
    final thumb = centre + Offset(cos(end), sin(end)) * _radius;
    canvas
      ..drawCircle(thumb, 17.5, Paint()..color = rim)
      ..drawCircle(thumb, 12.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.value != value ||
      old.color != color ||
      old.track != track ||
      old.rim != rim;
}

class _SongsDialog extends StatefulWidget {
  const _SongsDialog({required this.initial});

  final int initial;

  @override
  State<_SongsDialog> createState() => _SongsDialogState();
}

class _SongsDialogState extends State<_SongsDialog> {
  late final _controller = TextEditingController(text: '${widget.initial}');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = int.tryParse(_controller.text) ?? 0;
    if (value > 0) Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return RondoDialog(
      title: s.typeSongs,
      content: RondoTextField(
        label: s.sleepSongs,
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(3),
        ],
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        SecondaryButton(
          label: s.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        PrimaryButton(label: s.done, onPressed: _submit),
      ],
    );
  }
}
