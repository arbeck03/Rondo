import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';

/// A destination whose page belongs to a later milestone.
class DeskPlaceholderPage extends StatelessWidget {
  const DeskPlaceholderPage({
    required this.title,
    required this.icon,
    super.key,
  });

  final String title;
  final DeskIcons icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      DeskMetrics.contentSide,
      DeskMetrics.contentTop,
      DeskMetrics.contentSide,
      DeskMetrics.contentBottom,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskPageHeader(title: title),
        Expanded(
          child: DeskEmptyState(icon: icon, title: S.of(context).notBuiltYet),
        ),
      ],
    ),
  );
}
