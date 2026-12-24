import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_rule_sheets.dart';

typedef RefSearchFor = RefSearch Function(SmartField field);

/// One rule as three chips: what it looks at, how, and what it compares with.
class SmartRuleRow extends ConsumerWidget {
  const SmartRuleRow({
    required this.rule,
    required this.fields,
    required this.searchFor,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final SmartRule rule;
  final List<SmartField> fields;
  final RefSearchFor searchFor;
  final ValueChanged<SmartRule> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final linked = ref.watch(linkSignedInProvider);
    final value = smartValueLabel(s, rule);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 6),
      constraints: const BoxConstraints(minHeight: 60),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 6,
              children: [
                RuleChip(
                  label: smartFieldLabel(s, rule.field, linked: linked),
                  onTap: () => unawaited(() async {
                    final field = await showRuleFieldSheet(
                      context,
                      fields,
                      selected: rule.field,
                    );
                    if (field != null && field != rule.field) {
                      onChanged(SmartRule.initial(field));
                    }
                  }()),
                ),
                RuleChip(
                  label: smartOperatorLabel(s, rule.field, rule.operator),
                  strong: false,
                  onTap: () => unawaited(() async {
                    final next = await showPickerSheet<RuleOperator>(
                      context,
                      title: smartFieldLabel(s, rule.field, linked: linked),
                      options: [
                        for (final op in RuleOperator.values)
                          if (operatorsFor(rule.field).contains(op))
                            PickerOption(
                              op,
                              smartOperatorLabel(s, rule.field, op),
                            ),
                      ],
                      selected: rule.operator,
                    );
                    if (next != null && next != rule.operator) {
                      onChanged(rule.withOperator(next));
                    }
                  }()),
                ),
                if (smartRuleTakesValue(rule))
                  RuleChip(
                    label: value ?? s.choose,
                    missing: value == null,
                    onTap: () => unawaited(() async {
                      final next = await showSmartValueSheet(
                        context,
                        rule: rule,
                        search: searchFor(rule.field),
                        linked: linked,
                      );
                      if (next != null) onChanged(next);
                    }()),
                  ),
              ],
            ),
          ),
          RondoIconButton(
            icon: RondoIcons.close,
            label: s.removeRule,
            size: 18,
            color: p.placeholder,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

/// A part of a rule: 42 px high in a 48 px tap area.
class RuleChip extends StatelessWidget {
  const RuleChip({
    required this.label,
    required this.onTap,
    this.strong = true,
    this.missing = false,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final bool strong;

  /// Something still has to be chosen here.
  final bool missing;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            child: Container(
              constraints: const BoxConstraints(minHeight: 42),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: p.raised,
                borderRadius: BorderRadius.circular(21),
                border: missing ? Border.all(color: p.error, width: 1.5) : null,
              ),
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: RondoText.body.copyWith(
                  fontSize: 15,
                  fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
                  color: missing ? p.error : p.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rules that count as one, behind a line on their left.
class SmartGroupBox extends StatelessWidget {
  const SmartGroupBox({
    required this.group,
    required this.fields,
    required this.searchFor,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final RuleGroup group;
  final List<SmartField> fields;
  final RefSearchFor searchFor;
  final ValueChanged<RuleGroup> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final rules = group.children.whereType<SmartRule>().toList();
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 0, 4),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: p.chevron, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20),
            child: Row(
              children: [
                Expanded(
                  child: SmartMatchLine(
                    match: group.match,
                    onChanged: (match) =>
                        onChanged(group.copyWith(match: match)),
                  ),
                ),
                RondoIconButton(
                  icon: RondoIcons.close,
                  label: s.removeGroup,
                  size: 18,
                  color: p.placeholder,
                  onPressed: onRemove,
                ),
              ],
            ),
          ),
          for (final (index, rule) in rules.indexed)
            SmartRuleRow(
              rule: rule,
              fields: fields,
              searchFor: searchFor,
              onChanged: (next) => onChanged(
                group.copyWith(children: [...rules]..[index] = next),
              ),
              onRemove: () => onChanged(
                group.copyWith(children: [...rules]..removeAt(index)),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: SecondaryButton(
                label: s.rule,
                icon: RondoIcons.plus,
                height: 44,
                onPressed: () => unawaited(() async {
                  final field = await showRuleFieldSheet(context, fields);
                  if (field == null) return;
                  onChanged(
                    group.copyWith(
                      children: [...rules, SmartRule.initial(field)],
                    ),
                  );
                }()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Songs that match all of these"; tapping "all" makes it "any".
class SmartMatchLine extends StatelessWidget {
  const SmartMatchLine({
    required this.match,
    required this.onChanged,
    super.key,
  });

  final RuleMatch match;
  final ValueChanged<RuleMatch> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final style = RondoText.body.copyWith(
      fontSize: 16,
      color: AppPalette.from(context).muted,
    );
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(s.songsThatMatch, style: style),
        RuleChip(
          label: match == RuleMatch.all ? s.allOf : s.anyOf,
          onTap: () => onChanged(
            match == RuleMatch.all ? RuleMatch.any : RuleMatch.all,
          ),
        ),
        Text(s.ofThese, style: style),
      ],
    );
  }
}
