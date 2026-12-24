import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// A sentence whose words between asterisks stand out.
class BoldWords extends StatelessWidget {
  const BoldWords(
    this.text, {
    required this.style,
    this.boldStyle,
    super.key,
  });

  final String text;
  final TextStyle style;

  /// White and bold when null.
  final TextStyle? boldStyle;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        for (final (index, part) in text.split('*').indexed)
          TextSpan(
            text: part,
            style: index.isOdd
                ? boldStyle ??
                      TextStyle(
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
