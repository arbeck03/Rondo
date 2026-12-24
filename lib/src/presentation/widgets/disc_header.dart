import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

class DiscHeader extends StatelessWidget {
  const DiscHeader({
    required this.title,
    required this.fontSize,
    required this.edgePadding,
    this.leading,
    this.trailing,
    super.key,
  });

  final String title;
  final double fontSize;
  final double edgePadding;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final color = AppPalette.from(context).text;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        edgePadding,
        14,
        trailing == null ? edgePadding : edgePadding - 12,
        2,
      ),
      child: Row(
        children: [
          if (leading case final leading?) ...[
            leading,
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: RondoText.groupLabel.copyWith(color: color),
            ),
          ),
          if (trailing case final trailing?)
            IconTheme.merge(
              data: IconThemeData(color: color),
              child: trailing,
            ),
        ],
      ),
    );
  }
}
