import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';

/// What a playlist of rules holds, in words (board `Smart`).
class SmartRulesSentence extends StatelessWidget {
  const SmartRulesSentence({required this.rules, super.key});

  final SmartRules rules;

  @override
  Widget build(BuildContext context) => BoldWords(
    smartRulesWords(S.of(context), rules),
    style: RondoText.body.copyWith(
      fontSize: 19,
      height: 1.5,
      color: AppPalette.from(context).muted,
    ),
  );
}

/// A sentence whose words between asterisks stand out.
class BoldWords extends StatelessWidget {
  const BoldWords(this.text, {required this.style, super.key});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        for (final (index, part) in text.split('*').indexed)
          TextSpan(
            text: part,
            style: index.isOdd
                ? TextStyle(
                    color: AppPalette.from(context).text,
                    fontWeight: FontWeight.w600,
                  )
                : null,
          ),
      ],
    ),
    style: style,
  );
}
