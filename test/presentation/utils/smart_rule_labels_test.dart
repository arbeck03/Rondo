import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/smart_playlists/smart_presets.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';

void main() {
  late S s;
  setUpAll(() async => s = await S.load(const Locale('en')));

  RuleRef named(String name) => RuleRef(id: name, name: name);

  test('- says the rules of the board as a sentence', () {
    final rules = SmartRules(
      root: RuleGroup(
        children: [
          const SmartRule(
            field: SmartField.playCount,
            operator: RuleOperator.equals,
            number: 0,
          ),
          const SmartRule(
            field: SmartField.dateAdded,
            operator: RuleOperator.notInLast,
            period: RulePeriod(1, PeriodUnit.months),
          ),
          SmartRule(
            field: SmartField.genre,
            operator: RuleOperator.isNoneOf,
            refs: [named('Live')],
          ),
        ],
      ),
      sort: const SmartSort(SmartSortField.dateAdded),
    );
    expect(
      smartRulesWords(s, rules),
      'Songs *played 0 times*, added *more than a month ago*, except *Live*. '
      'Oldest first.',
    );
  });

  test('- joins groups the other way round, in brackets', () {
    final rules = SmartRules(
      root: RuleGroup(
        children: [
          SmartRule(
            field: SmartField.genre,
            operator: RuleOperator.isAnyOf,
            refs: [named('Jazz'), named('Folk'), named('Pop')],
          ),
          const RuleGroup(
            match: RuleMatch.any,
            children: [
              SmartRule(
                field: SmartField.favourite,
                operator: RuleOperator.isTrue,
              ),
              SmartRule(
                field: SmartField.rating,
                operator: RuleOperator.greaterThan,
                number: 3,
              ),
            ],
          ),
        ],
      ),
      maxSongs: 50,
      maxPerArtist: 1,
    );
    expect(
      smartRulesWords(s, rules),
      'Songs in *Jazz, Folk or Pop*, (*you marked as favourite* or rated '
      '*more than 3 stars*). Random order. At most 50 songs. '
      'At most 1 song per artist.',
    );
  });

  test('- every field and operator has words, a label and a value', () {
    for (final field in SmartField.values) {
      expect(smartFieldLabel(s, field), isNotEmpty);
      for (final op in operatorsFor(field)) {
        final rule = SmartRule(
          field: field,
          operator: op,
          text: 'word',
          refs: [named('Name')],
          number: 2,
          upper: 4,
          period: const RulePeriod(3, PeriodUnit.weeks),
        );
        expect(rule.isValid, isTrue, reason: '$field $op');
        final words = smartRuleWords(s, rule);
        expect(words, contains('*'), reason: '$field $op');
        expect('*'.allMatches(words).length.isEven, isTrue, reason: words);
        expect(smartOperatorLabel(s, field, op), isNotEmpty);
        expect(
          smartValueLabel(s, rule) != null,
          smartRuleTakesValue(rule),
          reason: '$field $op',
        );
      }
    }
  });

  test('- an unfinished rule says so', () {
    final rule = SmartRule.initial(SmartField.genre);
    expect(smartRuleWords(s, rule), '*a rule that isn’t finished*');
    expect(smartValueLabel(s, rule), isNull);
  });

  test('- the presets read as sentences', () {
    for (final preset in smartPresets) {
      expect(smartRulesWords(s, preset.rules), startsWith('Songs'));
    }
  });
}
