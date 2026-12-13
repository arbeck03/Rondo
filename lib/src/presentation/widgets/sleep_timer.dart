import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/sleep_timer_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';

class SleepTimerButton extends ConsumerWidget {
  const SleepTimerButton({this.color, this.iconSize, this.style, super.key});

  final Color? color;
  final double? iconSize;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = ref.watch(sleepTimerProvider) != null;
    return HoverIconButton(
      onPressed: () => unawaited(showSleepTimerModal(context)),
      color: color,
      selectedColor: Colors.redAccent,
      iconSize: iconSize,
      style: style,
      tooltip: 'Sleep timer',
      icon: const Icon(Icons.schedule),
      selectedIcon: const Icon(Icons.watch_later),
      isSelected: isActive,
    );
  }
}

Future<void> showSleepTimerModal(BuildContext context) =>
    showFormModal<void>(context, builder: (context) => const SleepTimerForm());

class SleepTimerForm extends ConsumerStatefulWidget {
  const SleepTimerForm({super.key});

  @override
  ConsumerState<SleepTimerForm> createState() => _SleepTimerFormState();
}

class _SleepTimerFormState extends ConsumerState<SleepTimerForm> {
  late SleepTimerMode _mode;
  late final TextEditingController _tracksController;
  late int _minutes;
  late TimeOfDay _time;

  @override
  void initState() {
    super.initState();
    final timer = ref.read(sleepTimerProvider);
    final last = SleepTimerSelection.parse(
      ref.read(appSettingsProvider.notifier).valueOf(AppSetting.sleepTimerLast),
    );
    _mode = timer?.mode ?? last.mode ?? SleepTimerMode.minutes;
    _tracksController = TextEditingController(
      text: '${timer?.tracks ?? last.tracks ?? 5}',
    );
    // The phone's slider ends at 60; a longer timer set on a computer shows
    // as 60 here.
    _minutes = (timer?.minutes ?? last.minutes ?? 15).clamp(1, 60);
    _time = timer?.mode == SleepTimerMode.time
        ? TimeOfDay.fromDateTime(timer!.endsAt!)
        : last.hour != null
        ? TimeOfDay(hour: last.hour!, minute: last.minute!)
        : TimeOfDay.fromDateTime(DateTime.now().add(const Duration(hours: 1)));
  }

  @override
  void dispose() {
    _tracksController.dispose();
    super.dispose();
  }

  int? get _trackCount => int.tryParse(_tracksController.text);

  bool get _canSave => _mode != SleepTimerMode.tracks || (_trackCount ?? 0) > 0;

  void _save() {
    final notifier = ref.read(sleepTimerProvider.notifier);
    switch (_mode) {
      case SleepTimerMode.tracks:
        final tracks = _trackCount;
        if (tracks == null || tracks < 1) return;
        notifier.startTracks(tracks);
      case SleepTimerMode.minutes:
        notifier.startMinutes(_minutes);
      case SleepTimerMode.time:
        notifier.startTime(_time.hour, _time.minute);
    }
    Navigator.of(context).pop();
  }

  Future<void> _pickTime() async {
    setState(() => _mode = SleepTimerMode.time);
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
    );
    if (picked == null || !mounted) return;
    setState(() => _time = picked);
  }

  void _cancel() {
    if (ref.read(sleepTimerProvider) != null) {
      ref.read(sleepTimerProvider.notifier).cancel();
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    final running = ref.watch(sleepTimerProvider) != null;
    final groupLabel = RondoText.chip.copyWith(
      fontWeight: FontWeight.w800,
      color: p.accent,
    );
    Widget group(String text) => Container(
      height: 44,
      alignment: Alignment.bottomLeft,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Semantics(header: true, child: Text(text, style: groupLabel)),
    );

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 52, child: SheetTitle(s.stopIn)),
          SizedBox(
            height: 52,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final (mode, label) in [
                    (SleepTimerMode.minutes, s.sleepTime),
                    (SleepTimerMode.tracks, s.sleepTracks),
                    (SleepTimerMode.time, s.sleepClock),
                  ]) ...[
                    RondoChip(
                      label: label,
                      selected: _mode == mode,
                      onTap: () => setState(() => _mode = mode),
                    ),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(
            height: 56,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: SliderTheme(
                      data: SliderThemeData(
                        trackHeight: 4,
                        activeTrackColor: p.accent,
                        inactiveTrackColor: p.raised,
                        thumbColor: p.accent,
                        overlayShape: SliderComponentShape.noOverlay,
                        trackShape: const RectangularSliderTrackShape(),
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 8,
                        ),
                        showValueIndicator: ShowValueIndicator.never,
                      ),
                      child: Slider(
                        value: _minutes.toDouble(),
                        min: 1,
                        max: 60,
                        divisions: 59,
                        semanticFormatterCallback: (value) =>
                            s.sleepMinutes(value.round()),
                        onChanged: (value) => setState(() {
                          _mode = SleepTimerMode.minutes;
                          _minutes = value.round();
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 56,
                    child: Text(
                      s.sleepMinutes(_minutes),
                      textAlign: TextAlign.right,
                      style: RondoText.chip.copyWith(
                        fontWeight: FontWeight.w800,
                        color: p.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          group(s.orStopAfter),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
            child: RondoTextField(
              label: s.sleepTracks,
              controller: _tracksController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(3),
              ],
              onTap: () => setState(() => _mode = SleepTimerMode.tracks),
              onChanged: (_) => setState(() => _mode = SleepTimerMode.tracks),
            ),
          ),
          group(s.orStopAt),
          SizedBox(
            height: 54,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.sleepTime,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                        color: p.text,
                      ),
                    ),
                  ),
                  _timeButton(),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
            child: Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: running ? s.stopTimer : s.cancel,
                    expand: true,
                    onPressed: _cancel,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryButton(
                    label: s.save,
                    onPressed: _canSave ? _save : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _timeButton() {
    final p = AppPalette.from(context);
    return InkWell(
      onTap: () => unawaited(_pickTime()),
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 44,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _time.format(context),
              style: RondoText.chip.copyWith(color: p.accent),
            ),
            const SizedBox(width: 4),
            RondoIcon(RondoIcons.chevronDown, size: 18, color: p.accent),
          ],
        ),
      ),
    );
  }
}
