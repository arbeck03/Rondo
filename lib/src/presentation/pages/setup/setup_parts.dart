import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// True from a sign-in to a new server until its libraries are picked: the
/// steps after signing in are shown then.
final setupUnderWayProvider = StateProvider<bool>((ref) => false);

/// The frame of a setup step: back, the progress marks, a large question, the
/// fields, and the buttons at the bottom of the screen.
class SetupStep extends StatelessWidget {
  const SetupStep({
    required this.title,
    required this.children,
    required this.actions,
    this.step,
    this.steps = 4,
    this.subtitle,
    this.onBack,
    super.key,
  });

  final String title;

  /// Words between stars are drawn in the accent.
  final String? subtitle;
  final List<Widget> children;
  final List<Widget> actions;

  /// Null outside setup: no marks then.
  final int? step;
  final int steps;

  /// No arrow when null.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
                  child: SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        if (onBack case final back?)
                          RondoIconButton(
                            icon: RondoIcons.back,
                            label: s.back,
                            onPressed: back,
                          )
                        else
                          const SizedBox(width: 48),
                        Expanded(
                          child: step == null
                              ? const SizedBox.shrink()
                              : Center(
                                  child: _Marks(step: step!, steps: steps),
                                ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: CustomScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(28, 18, 28, 0),
                        sliver: SliverFillRemaining(
                          hasScrollBody: false,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  title,
                                  style: RondoText.setupTitle.copyWith(
                                    color: p.text,
                                  ),
                                ),
                              ),
                              if (subtitle case final subtitle?) ...[
                                const SizedBox(height: 10),
                                BoldWords(
                                  subtitle,
                                  style: RondoText.body.copyWith(
                                    color: p.muted,
                                  ),
                                  boldStyle: TextStyle(color: p.accent),
                                ),
                              ],
                              const SizedBox(height: 26),
                              ...children,
                              const Spacer(),
                              const SizedBox(height: 24),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: 6,
                                children: actions,
                              ),
                              const SizedBox(height: 28),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Marks extends StatelessWidget {
  const _Marks({required this.step, required this.steps});

  final int step;
  final int steps;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Semantics(
      label: S.of(context).setupStep(step, steps),
      child: SizedBox(
        width: 96,
        child: Row(
          spacing: 5,
          children: [
            for (var i = 1; i <= steps; i++)
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= step ? p.text : p.track,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One thing to try: an icon and a line.
class SetupTip extends StatelessWidget {
  const SetupTip({required this.icon, required this.text, super.key});

  final RondoIcons icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          RondoIcon(icon, size: 20, color: p.muted),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 15, height: 1.45, color: p.muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// Something that was found: an accent icon, two lines and maybe a button.
class SetupCard extends StatelessWidget {
  const SetupCard({
    required this.icon,
    required this.title,
    required this.text,
    this.trailing,
    super.key,
  });

  final RondoIcons icon;
  final String title;
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 80),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        spacing: 14,
        children: [
          RondoIcon(icon, size: 26, color: p.accent),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: RondoText.rowTitle.copyWith(color: p.text)),
                Text(text, style: RondoText.caption.copyWith(color: p.muted)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
