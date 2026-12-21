import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/brand.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Sign in and Select library: the brand on the left, the form column on the
/// right. The split follows the window, and the brand scales with its panel,
/// so a small window and a maximised 4K one keep the same proportions.
class DeskWelcomeLayout extends StatelessWidget {
  const DeskWelcomeLayout({required this.child, super.key});

  final Widget child;

  /// The brand panel's share of the window width, and its limits.
  static const brandShare = 0.42;
  static const minBrand = 440.0;
  static const maxBrand = 1000.0;

  /// The form column: 420 px in the 1440 px window, a little wider beyond.
  static double formWidth(double window) =>
      (420 + (window - 1440) * 0.1).clamp(400, 500);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final brand = (width * brandShare).clamp(minBrand, maxBrand);
      // 1 in the 1440 px window (a 605 px panel).
      final k = brand / (1440 * brandShare);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: brand,
            child: _Brand(scale: k),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: SizedBox(width: formWidth(width), child: child),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _Brand extends StatelessWidget {
  const _Brand({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final markSize = 88 * scale;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(right: BorderSide(color: palette.divider)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 72 * scale),
        child: ExcludeSemantics(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The ring starts 11.5 % into the mark's square: pull it back
              // so its edge lines up with the wordmark below.
              Transform.translate(
                offset: Offset(-markSize * 0.115, 0),
                child: RondoMark(size: markSize, color: palette.accent),
              ),
              SizedBox(height: 24 * scale),
              Text(
                'Rondo',
                style: DeskText.pageTitle.copyWith(
                  fontSize: 60 * scale,
                  height: 1.1,
                  letterSpacing: -1.8 * scale,
                  color: palette.text,
                ),
              ),
              SizedBox(height: 12 * scale),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 400 * scale),
                child: Text(
                  s.welcomeTagline,
                  style: DeskText.body.copyWith(
                    fontSize: 17 * scale,
                    height: 1.5,
                    color: palette.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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
