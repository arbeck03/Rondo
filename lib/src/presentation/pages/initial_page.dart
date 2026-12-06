import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The splash: the accent mark and wordmark over black, with a quiet
/// "Loading…" line (`ice-S-Splash`).
class InitialPage extends StatelessWidget {
  const InitialPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RondoMark(size: 104, color: p.accent),
              const SizedBox(height: 18),
              const Wordmark(),
              const SizedBox(height: 40),
              Text(
                S.of(context).loading,
                style: RondoText.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: p.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
