import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';

typedef RefSearch = Future<List<RuleRef>> Function(String query);

/// The fields of the rules, in the groups of board `RuleField`.
const _listening = [
  SmartField.playCount,
  SmartField.lastPlayed,
  SmartField.recentPlays,
  SmartField.rating,
  SmartField.favourite,
];
const _song = [
  SmartField.artist,
  SmartField.albumArtist,
  SmartField.album,
  SmartField.genre,
  SmartField.year,
  SmartField.duration,
  SmartField.title,
  SmartField.playlist,
];
const _file = [SmartField.dateAdded, SmartField.codec, SmartField.loudness];

Future<SmartField?> showRuleFieldSheet(
  BuildContext context,
  List<SmartField> fields, {
  SmartField? selected,
}) => showRondoSheet<SmartField>(
  context,
  builder: (sheet) {
    final s = S.of(sheet);
    final p = AppPalette.from(sheet);
    return _SheetBody(
      title: s.whatRule,
      children: [
        for (final (label, group) in [
          (s.howYouListen, _listening),
          (s.theSong, _song),
          (s.theFile, _file),
        ]) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: Semantics(
              header: true,
              child: Text(
                label,
                style: RondoText.body.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: p.muted,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 8,
              children: [
                for (final field in group)
                  if (fields.contains(field) || field == selected)
                    RondoChip(
                      label: smartFieldLabel(s, field),
                      selected: field == selected,
                      onTap: () => Navigator.of(sheet).pop(field),
                    ),
              ],
            ),
          ),
        ],
      ],
    );
  },
);

/// Asks what [rule] compares with. The rule with the answer, or null.
Future<SmartRule?> showSmartValueSheet(
  BuildContext context, {
  required SmartRule rule,
  required RefSearch search,
  bool linked = false,
}) async {
  final title = smartFieldLabel(S.of(context), rule.field, linked: linked);
  if (rule.usesRefs) {
    final refs = await showRondoSheet<List<RuleRef>>(
      context,
      builder: (_) =>
          SmartRefPicker(title: title, search: search, selected: rule.refs),
    );
    return refs == null ? null : rule.copyWith(refs: refs);
  }
  return showRondoSheet<SmartRule>(
    context,
    builder: (_) => _ValueSheet(title: title, rule: rule),
  );
}

class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.only(bottom: 34),
    child: SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [const SheetHandle(), SheetTitle(title), ...children],
      ),
    ),
  );
}

/// Text, a number, two numbers, stars or a period.
class _ValueSheet extends StatefulWidget {
  const _ValueSheet({required this.title, required this.rule});

  final String title;
  final SmartRule rule;

  @override
  State<_ValueSheet> createState() => _ValueSheetState();
}

class _ValueSheetState extends State<_ValueSheet> {
  late SmartRule _rule =
      widget.rule.field == SmartField.recentPlays ||
          _isPeriod(widget.rule.operator)
      ? widget.rule.copyWith(
          period: () => widget.rule.period ?? RulePeriod.month,
        )
      : widget.rule;

  late final _text = TextEditingController(text: _rule.text ?? '');
  late final _low = TextEditingController(text: _shown(_rule.number));
  late final _high = TextEditingController(text: _shown(_rule.upper));
  late final _amount = TextEditingController(
    text: _rule.period == null ? '' : '${_rule.period!.amount}',
  );

  static bool _isPeriod(RuleOperator op) =>
      op == RuleOperator.inLast || op == RuleOperator.notInLast;

  bool get _minutes => _rule.field == SmartField.duration;

  String _shown(num? value) =>
      value == null ? '' : numberLabel(_minutes ? value / 60 : value);

  num? _parsed(String text) {
    final value = num.tryParse(text.trim().replaceAll(',', '.'));
    return value == null || !_minutes ? value : value * 60;
  }

  @override
  void dispose() {
    _text.dispose();
    _low.dispose();
    _high.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _set(SmartRule rule) => setState(() => _rule = rule);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    void submit() {
      if (_rule.isValid) Navigator.of(context).pop(_rule);
    }

    final between = _rule.operator == RuleOperator.between;
    final period = _isPeriod(_rule.operator);
    return _SheetBody(
      title:
          '${widget.title} '
          '${smartOperatorLabel(s, _rule.field, _rule.operator)}',
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              if (_rule.usesText)
                RondoTextField(
                  label: s.text,
                  controller: _text,
                  autofocus: true,
                  onChanged: (text) => _set(_rule.copyWith(text: () => text)),
                  onSubmitted: (_) => submit(),
                )
              else if (_rule.field == SmartField.rating)
                for (final high in [false, if (between) true])
                  _StarChoice(
                    label: between
                        ? (high ? s.toNumber : s.fromNumber)
                        : s.starsChoice,
                    value: (high ? _rule.upper : _rule.number)?.round(),
                    onChanged: (stars) => _set(
                      high
                          ? _rule.copyWith(upper: () => stars)
                          : _rule.copyWith(number: () => stars),
                    ),
                  )
              else if (!period)
                Row(
                  spacing: 12,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: _number(
                        label: between
                            ? s.fromNumber
                            : _minutes
                            ? s.minutesLabel
                            : s.number,
                        controller: _low,
                        autofocus: true,
                        onChanged: (value) =>
                            _set(_rule.copyWith(number: () => value)),
                        onSubmitted: submit,
                      ),
                    ),
                    if (between)
                      Expanded(
                        child: _number(
                          label: s.toNumber,
                          controller: _high,
                          onChanged: (value) =>
                              _set(_rule.copyWith(upper: () => value)),
                          onSubmitted: submit,
                        ),
                      ),
                  ],
                ),
              if (period || _rule.field == SmartField.recentPlays) ...[
                _number(
                  label: s.timePeriod,
                  controller: _amount,
                  whole: true,
                  autofocus: period,
                  onChanged: (_) => _set(
                    _rule.copyWith(
                      period: () => RulePeriod(
                        int.tryParse(_amount.text.trim()) ?? 0,
                        _rule.period!.unit,
                      ),
                    ),
                  ),
                  onSubmitted: submit,
                ),
                SegmentedTabs<PeriodUnit>(
                  values: PeriodUnit.values,
                  selected: _rule.period!.unit,
                  labelOf: (unit) => switch (unit) {
                    PeriodUnit.days => s.days,
                    PeriodUnit.weeks => s.weeks,
                    PeriodUnit.months => s.months,
                  },
                  padding: EdgeInsets.zero,
                  onSelected: (unit) => _set(
                    _rule.copyWith(
                      period: () => RulePeriod(_rule.period!.amount, unit),
                    ),
                  ),
                ),
              ],
              PrimaryButton(
                label: s.use,
                large: true,
                onPressed: _rule.isValid ? submit : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _number({
    required String label,
    required TextEditingController controller,
    required ValueChanged<num?> onChanged,
    required VoidCallback onSubmitted,
    bool autofocus = false,
    bool whole = false,
  }) => RondoTextField(
    label: label,
    controller: controller,
    autofocus: autofocus,
    keyboardType: TextInputType.numberWithOptions(decimal: !whole),
    inputFormatters: [
      FilteringTextInputFormatter.allow(RegExp(whole ? '[0-9]' : '[0-9.,]')),
    ],
    onChanged: (text) => onChanged(_parsed(text)),
    onSubmitted: (_) => onSubmitted(),
  );
}

class _StarChoice extends StatelessWidget {
  const _StarChoice({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: RondoText.body.copyWith(color: AppPalette.from(context).muted),
      ),
      const SizedBox(height: 4),
      Wrap(
        spacing: 8,
        children: [
          for (var stars = 1; stars <= 5; stars++)
            RondoChip(
              label: '$stars',
              semanticLabel: S.of(context).valueStars(stars),
              selected: stars == value,
              onTap: () => onChanged(stars),
            ),
        ],
      ),
    ],
  );
}

/// How much a playlist of rules may hold. Both null: no limit.
Future<({int? songs, int? minutes})?> showSmartLimitSheet(
  BuildContext context, {
  required int? songs,
  required int? minutes,
}) => showRondoSheet(
  context,
  builder: (_) => _LimitSheet(songs: songs, minutes: minutes),
);

enum _Limit { none, songs, minutes }

class _LimitSheet extends StatefulWidget {
  const _LimitSheet({required this.songs, required this.minutes});

  final int? songs;
  final int? minutes;

  @override
  State<_LimitSheet> createState() => _LimitSheetState();
}

class _LimitSheetState extends State<_LimitSheet> {
  late var _limit = widget.minutes != null
      ? _Limit.minutes
      : widget.songs != null
      ? _Limit.songs
      : _Limit.none;
  late final _number = TextEditingController(
    text: '${widget.minutes ?? widget.songs ?? ''}',
  );

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final value = int.tryParse(_number.text.trim()) ?? 0;
    final valid = _limit == _Limit.none || value > 0;
    void submit() {
      if (!valid) return;
      Navigator.of(context).pop((
        songs: _limit == _Limit.songs ? value : null,
        minutes: _limit == _Limit.minutes ? value : null,
      ));
    }

    return _SheetBody(
      title: s.atMost,
      children: [
        SegmentedTabs<_Limit>(
          values: _Limit.values,
          selected: _limit,
          labelOf: (limit) => switch (limit) {
            _Limit.none => s.noLimit,
            _Limit.songs => s.songsLabel,
            _Limit.minutes => s.minutesLabel,
          },
          onSelected: (limit) => setState(() {
            if (_number.text.isEmpty) {
              _number.text = limit == _Limit.minutes ? '120' : '100';
            }
            _limit = limit;
          }),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              if (_limit != _Limit.none)
                RondoTextField(
                  label: _limit == _Limit.songs ? s.songsLabel : s.minutesLabel,
                  controller: _number,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => submit(),
                ),
              PrimaryButton(
                label: s.use,
                large: true,
                onPressed: valid ? submit : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Artists, albums, genres, formats or playlists to choose from.
class SmartRefPicker extends StatefulWidget {
  const SmartRefPicker({
    required this.title,
    required this.search,
    required this.selected,
    super.key,
  });

  final String title;
  final RefSearch search;
  final List<RuleRef> selected;

  @override
  State<SmartRefPicker> createState() => _SmartRefPickerState();
}

class _SmartRefPickerState extends State<SmartRefPicker> {
  late final List<RuleRef> _selected = [...widget.selected];
  final _query = TextEditingController();
  List<RuleRef> _results = const [];
  var _loading = true;
  var _failed = false;
  var _generation = 0;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    unawaited(_load(''));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => unawaited(_load(query.trim())),
    );
  }

  Future<void> _load(String query) async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final results = await widget.search(query);
      if (!mounted || generation != _generation) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } on Object {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _toggle(RuleRef ref) => setState(() {
    if (!_selected.remove(ref)) _selected.add(ref);
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final shown = [
      ...widget.selected,
      for (final ref in _results)
        if (!widget.selected.contains(ref)) ref,
    ];
    Widget message(String text) => Center(
      child: Text(text, style: RondoText.body.copyWith(color: p.muted)),
    );
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 34),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            SheetTitle(widget.title),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: RondoSearchField(
                controller: _query,
                hint: s.searchInList,
                onChanged: _onQueryChanged,
                onCleared: () => unawaited(_load('')),
              ),
            ),
            Flexible(
              child: SizedBox(
                height: 340,
                child: shown.isNotEmpty
                    ? ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: shown.length,
                        itemBuilder: (context, index) {
                          final ref = shown[index];
                          final chosen = _selected.contains(ref);
                          return Semantics(
                            checked: chosen,
                            child: ListRow(
                              title: ref.name,
                              minHeight: 52,
                              trailing: SelectionMark(
                                selected: chosen,
                                color: p.accent,
                              ),
                              onTap: () => _toggle(ref),
                            ),
                          );
                        },
                      )
                    : _loading
                    ? Center(child: WaitingRing(color: p.text))
                    : message(_failed ? s.couldNotLoadList : s.nothingFound),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: PrimaryButton(
                label: s.done,
                large: true,
                onPressed: () => Navigator.of(context).pop(_selected),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
