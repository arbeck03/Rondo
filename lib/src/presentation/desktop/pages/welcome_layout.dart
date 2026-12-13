import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/brand.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Sign in and Select library: the brand on the left, a 420 px column on the
/// right.
class DeskWelcomeLayout extends StatelessWidget {
  const DeskWelcomeLayout({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: 640,
          padding: const EdgeInsets.symmetric(horizontal: 80),
          decoration: BoxDecoration(
            color: palette.surface,
            border: Border(right: BorderSide(color: palette.divider)),
          ),
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RondoMark(size: 96, color: palette.accent),
                const SizedBox(height: 28),
                Text(
                  'Rondo',
                  style: DeskText.pageTitle.copyWith(
                    fontSize: 64,
                    letterSpacing: -1.92,
                    color: palette.text,
                  ),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Text(
                    s.welcomeTagline,
                    style: DeskText.body.copyWith(
                      fontSize: 18,
                      height: 1.5,
                      color: palette.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: SizedBox(width: 420, child: child),
            ),
          ),
        ),
      ],
    );
  }
}

/// The title of a welcome page and its line below.
class DeskWelcomeTitle extends StatelessWidget {
  const DeskWelcomeTitle({required this.title, this.subtitle, super.key});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: DeskText.pageTitle.copyWith(
              fontSize: 30,
              letterSpacing: -0.6,
              color: palette.text,
            ),
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, style: DeskText.menu.copyWith(color: palette.muted)),
        ],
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
          RondoMark(size: 72, color: palette.accent),
          Text(
            S.of(context).loading,
            style: DeskText.menu.copyWith(color: palette.muted),
          ),
        ],
      ),
    );
  }
}
