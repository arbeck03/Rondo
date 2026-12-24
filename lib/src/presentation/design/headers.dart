import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/buttons.dart';
import 'package:jplayer/src/presentation/design/icons/rondo_icons.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The large title at the top of a tab ("Library", "Search"): 32/600, with
/// optional 48 px actions on the right.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, {this.actions = const [], super.key});

  /// The space above the title, under the status bar.
  static const double top = 20;

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, top, 8, 10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: RondoText.screenTitle.copyWith(color: p.text),
                ),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// The row with the back arrow above a page's large title. [title] fades in
/// there when the page's own title has scrolled away.
class BackHeader extends StatelessWidget {
  const BackHeader({
    this.title,
    this.titleOpacity = 1,
    this.actions = const [],
    this.onBack,
    super.key,
  });

  final String? title;
  final double titleOpacity;
  final List<Widget> actions;

  /// Leaves the page when null.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final name = title;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            RondoIconButton(
              icon: RondoIcons.back,
              label: S.of(context).back,
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: name == null
                  ? const SizedBox.shrink()
                  : Opacity(
                      opacity: titleOpacity.clamp(0, 1),
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: RondoText.button.copyWith(color: p.text),
                      ),
                    ),
            ),
            if (actions.isEmpty) const SizedBox(width: 48) else ...actions,
          ],
        ),
      ),
    );
  }
}

/// The large title of a page with a [BackHeader].
class PageTitle extends StatelessWidget {
  const PageTitle(
    this.title, {
    this.subtitle,
    this.large = false,
    this.padding = const EdgeInsets.fromLTRB(20, 6, 20, 16),
    super.key,
  });

  final String title;
  final String? subtitle;

  /// 44 px instead of 32: a genre.
  final bool large;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final sub = (subtitle?.isEmpty ?? true) ? null : subtitle;
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: RondoText.screenTitle.copyWith(
                fontSize: large ? 44 : null,
                color: p.text,
                height: 1.15,
              ),
            ),
          ),
          if (sub != null) ...[
            const SizedBox(height: 6),
            Text(
              sub,
              style: RondoText.body.copyWith(fontSize: 15, color: p.muted),
            ),
          ],
        ],
      ),
    );
  }
}

/// A section header ("Comes back") with an optional small action ("See all")
/// on the right.
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    this.actionLabel,
    this.onAction,
    this.trailing,
    this.horizontalPadding = 20,
    this.topMargin = 18,
    this.minHeight = 48,
    super.key,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// A 48 px control after the action (the playlists sort button).
  final Widget? trailing;

  /// Space before the title and after the action.
  final double horizontalPadding;
  final double topMargin;

  /// The height of the line; it grows with larger text.
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final action = actionLabel;
    final end = (horizontalPadding - 8).clamp(0.0, double.infinity);
    return Padding(
      padding: EdgeInsets.fromLTRB(horizontalPadding, topMargin, end, 0),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: RondoText.sectionTitle.copyWith(color: p.text),
                ),
              ),
            ),
            if (action != null)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width / 2,
                ),
                child: TextAction(label: action, onPressed: onAction),
              ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// A small word that does something ("See all", "Retry"): 14/600, with a
/// 48 px tap area.
class TextAction extends StatelessWidget {
  const TextAction({
    required this.label,
    required this.onPressed,
    this.color,
    this.padding = 8,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Muted when null.
  final Color? color;
  final double padding;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: EdgeInsets.symmetric(horizontal: padding),
      foregroundColor: color ?? AppPalette.from(context).muted,
      textStyle: RondoText.label.copyWith(
        fontFamily: Theme.of(context).textTheme.labelLarge?.fontFamily,
      ),
    ),
    child: Text(label),
  );
}

/// The title above a group of settings ("Between songs"): 17/600.
class GroupLabel extends StatelessWidget {
  const GroupLabel(
    this.label, {
    this.padding = const EdgeInsets.fromLTRB(20, 24, 20, 8),
    super.key,
  });

  final String label;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Semantics(
      header: true,
      child: Text(
        label,
        style: RondoText.groupLabel.copyWith(
          color: AppPalette.from(context).text,
        ),
      ),
    ),
  );
}
