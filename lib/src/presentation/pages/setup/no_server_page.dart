import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:url_launcher/url_launcher.dart';

/// What somebody without a server needs, and Navidrome's demo to look around
/// in (`NoServer`).
class NoServerPage extends StatefulWidget {
  const NoServerPage({required this.onDemo, super.key});

  /// Signs in to the demo; answers what went wrong, or null.
  final Future<String?> Function() onDemo;

  static final navidrome = Uri.parse('https://www.navidrome.org');

  @override
  State<NoServerPage> createState() => _NoServerPageState();
}

class _NoServerPageState extends State<NoServerPage> {
  bool _busy = false;
  String? _error;

  Future<void> _demo() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.onDemo();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    Widget heading(String text) => Semantics(
      header: true,
      child: Text(
        text,
        style: RondoText.sectionTitle.copyWith(fontSize: 19, color: p.text),
      ),
    );
    Widget body(String text) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(text, style: RondoText.body.copyWith(color: p.muted)),
    );
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                const BackHeader(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          s.youNeedTwoThings,
                          style: RondoText.setupTitle.copyWith(
                            color: p.text,
                            height: 1.15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      heading(s.needComputer),
                      body(s.needComputerText),
                      const SizedBox(height: 26),
                      heading(s.needServer),
                      body(s.needServerText),
                      const SizedBox(height: 18),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: SecondaryButton(
                          icon: RondoIcons.external,
                          label: s.openNavidrome,
                          onPressed: () => unawaited(
                            launchUrl(
                              NoServerPage.navidrome,
                              mode: LaunchMode.externalApplication,
                            ),
                          ),
                        ),
                      ),
                      Divider(height: 61, thickness: 1, color: p.divider),
                      heading(s.justLookAround),
                      body(s.demoText),
                      const SizedBox(height: 18),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: PrimaryButton(
                          label: s.tryTheDemo,
                          expand: false,
                          busy: _busy,
                          onPressed: _busy ? null : () => unawaited(_demo()),
                        ),
                      ),
                      if (_error case final error?)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              error,
                              style: RondoText.caption.copyWith(color: p.error),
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
