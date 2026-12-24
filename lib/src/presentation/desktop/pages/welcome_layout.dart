import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/brand.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/home/drift_ring.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The first start: the ring on the left, the step on the right. The two
/// stand together in the middle of the window, and the ring gives way in a
/// small one.
class DeskWelcomeLayout extends StatelessWidget {
  const DeskWelcomeLayout({required this.child, super.key});

  final Widget child;

  static const formWidth = 560.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= DeskMetrics.panelOverlayBelow;
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(60, 24, 60, 60),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              DriftRingArt(size: wide ? 400 : 300),
              SizedBox(width: wide ? 110 : 70),
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: formWidth),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// The title of a step and its line below.
class DeskWelcomeTitle extends StatelessWidget {
  const DeskWelcomeTitle({required this.title, this.subtitle, super.key});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final wide =
        MediaQuery.sizeOf(context).width >= DeskMetrics.panelOverlayBelow;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: DeskText.pageTitle.copyWith(
              fontSize: wide ? 56 : 44,
              height: 1.1,
              letterSpacing: wide ? -2.24 : -1.76,
              color: palette.text,
            ),
          ),
        ),
        if (subtitle case final subtitle?)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              subtitle,
              style: DeskText.body.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w400,
                height: 1.5,
                color: palette.muted,
              ),
            ),
          ),
      ],
    );
  }
}

/// The window before sign-in: the mark while the session is restored.
class DeskSplashPage extends StatelessWidget {
  const DeskSplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 24,
        children: [
          RondoMark(
            size: 72,
            color: palette.text,
            dotColor: palette.accent,
          ),
          Text(
            S.of(context).loading,
            style: DeskText.menu.copyWith(color: palette.muted),
          ),
        ],
      ),
    );
  }
}
