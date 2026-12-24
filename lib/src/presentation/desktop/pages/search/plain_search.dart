import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/search/plain_words.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/search_words_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/desktop/pages/playlist/rules_editor_dialog.dart';
import 'package:jplayer/src/presentation/desktop/pages/search/search_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';

String _period(S s, RulePeriod period) => switch (period.unit) {
  PeriodUnit.days => s.periodDays(period.amount),
  PeriodUnit.weeks => s.periodWeeks(period.amount),
  PeriodUnit.months => s.periodMonths(period.amount),
};

/// One rule as a chip: "Length: under 3:00".
@visibleForTesting
String plainRuleLabel(S s, SmartRule rule) {
  final field = smartFieldLabel(rule.field);
  String number(num value) => switch (rule.field) {
    SmartField.duration =>
      '${value ~/ 60}:${'${value.round() % 60}'.padLeft(2, '0')}',
    SmartField.rating => s.valueStars(value.round()),
    _ => '${value.round()}',
  };
  final value = switch (rule.operator) {
    RuleOperator.equals
        when rule.field == SmartField.playCount && rule.number == 0 =>
      s.chipNone,
    RuleOperator.equals => number(rule.number!),
    RuleOperator.greaterThan => s.chipOver(number(rule.number!)),
    RuleOperator.lessThan => s.chipUnder(number(rule.number!)),
    RuleOperator.between => s.rangeOf(
      number(rule.number!),
      number(rule.upper!),
    ),
    RuleOperator.inLast => s.chipInLast(_period(s, rule.period!)),
    RuleOperator.notInLast => s.chipNotInLast(_period(s, rule.period!)),
    RuleOperator.isEmpty => s.chipNone,
    RuleOperator.isTrue => s.chipYes,
    RuleOperator.isFalse => s.chipNo,
    _ when rule.usesRefs => switch ([for (final ref in rule.refs) ref.name]) {
      [final only] => only,
      [...final first, final last] => s.ruleListOr(first.join(', '), last),
      _ => '',
    },
    _ => rule.text ?? '',
  };
  return s.chipOf(field, value);
}

/// A search in plain words, such as "jazz from the 70s I never played": what
/// was understood as chips that can be taken off, and the songs that fit.
class PlainSearch extends ConsumerWidget {
  const PlainSearch({required this.query, required this.words, super.key});

  final String query;
  final PlainWords words;

  /// More than anybody scrolls through; Play takes them all.
  static const _shown = 100;

  void _edit(WidgetRef ref, {SmartField? remove}) {
    final edit = ref.read(plainWordsEditProvider);
    final removed = edit.query == query ? edit.removed : const <SmartField>{};
    ref.read(plainWordsEditProvider.notifier).state = PlainWordsEdit(
      query: query,
      removed: {...removed, ?remove},
      asWords: remove == null,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final result = ref.watch(plainWordsSongsProvider);
    final songs = result.valueOrNull ?? const <LibraryItem>[];
    final muted = DeskText.menu.copyWith(
      fontWeight: FontWeight.w400,
      color: palette.muted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Text(s.readThisAs, style: muted),
            ),
            for (final rule in words.rules)
              _RuleChip(
                label: plainRuleLabel(s, rule),
                onRemove: () => _edit(ref, remove: rule.field),
              ),
            QuietButton(
              label: s.searchWordsInstead(query),
              onPressed: () => _edit(ref),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (songs.isEmpty && result.isLoading)
          const Padding(
            padding: EdgeInsets.only(top: 60),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (songs.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: DeskEmptyState(
              icon: DeskIcons.search,
              title: s.noSongsFit,
              message: words.rules.length > 1 ? s.takeOffToSeeMore : null,
            ),
          )
        else ...[
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              PillButton(
                label: s.playSongsCount(songs.length),
                icon: DeskIcons.play,
                style: PillStyle.primary,
                height: 44,
                onPressed: () => playSong(ref, songs.first, songs),
              ),
              PillButton(
                label: s.keepAsPlaylist,
                icon: DeskIcons.plus,
                height: 44,
                onPressed: () => unawaited(
                  showNewRules(context, words.smartRules),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SearchSongsSection(
            songs: songs.length > _shown ? songs.sublist(0, _shown) : songs,
            queue: songs,
          ),
          if (songs.length > _shown)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(s.andMore(songs.length - _shown), style: muted),
            ),
        ],
      ],
    );
  }
}

class _RuleChip extends StatelessWidget {
  const _RuleChip({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      label: S.of(context).removeItem(label),
      onPressed: onRemove,
      builder: (context, hovered) => Container(
        height: 36,
        padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
        decoration: BoxDecoration(
          color: hovered
              ? Color.alphaBlend(hoverFill(palette), palette.raised)
              : palette.raised,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Text(label, style: DeskText.chip.copyWith(color: palette.text)),
            DeskIcon(DeskIcons.close, size: 14, color: palette.muted),
          ],
        ),
      ),
    );
  }
}
