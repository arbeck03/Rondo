import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The large title at the top of a tab ("Settings", "Downloads"): 20/800,
/// with optional 44 px actions on the right.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, {this.actions = const [], super.key});

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RondoText.screenTitle.copyWith(
                  fontSize: 20,
                  letterSpacing: -0.4,
                  color: p.text,
                ),
              ),
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// A section header ("Recently added") with an optional small action
/// ("See all") on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    this.actionLabel,
    this.onAction,
    this.trailing,
    this.horizontalPadding = 20,
    super.key,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// A 44 px control after the action (the playlists sort button).
  final Widget? trailing;

  /// Space before the title; the action side keeps 12 px for its tap area.
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final action = actionLabel;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: EdgeInsets.fromLTRB(horizontalPadding, 0, 12, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: RondoText.sectionTitle.copyWith(color: p.text),
                  ),
                ),
              ),
            ),
            if (action != null)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: p.muted,
                  textStyle: RondoText.label.copyWith(
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.labelLarge?.fontFamily,
                  ),
                ),
                child: Text(action),
              ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// The accent group label above a block of settings or picker options.
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
    child: Semantics(
      header: true,
      child: Text(
        label,
        style: RondoText.groupLabel.copyWith(
          color: AppPalette.from(context).accent,
        ),
      ),
    ),
  );
}
