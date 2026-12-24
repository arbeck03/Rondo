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
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    // Every second part stood between asterisks.
    final parts = smartRulesWords(S.of(context), rules).split('*');
    return Text.rich(
      TextSpan(
        children: [
          for (final (index, part) in parts.indexed)
            TextSpan(
              text: part,
              style: index.isOdd
                  ? TextStyle(color: p.text, fontWeight: FontWeight.w600)
                  : null,
            ),
        ],
      ),
      style: RondoText.body.copyWith(fontSize: 19, height: 1.5, color: p.muted),
    );
  }
}
