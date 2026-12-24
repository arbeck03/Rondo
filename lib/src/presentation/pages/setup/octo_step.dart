import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/setup/setup_parts.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The third step: the address of Octo, for those who run it (`Octo`,
/// `OctoError`, `OctoPassword`).
class OctoStep extends ConsumerStatefulWidget {
  const OctoStep({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  ConsumerState<OctoStep> createState() => _OctoStepState();
}

class _OctoStepState extends ConsumerState<OctoStep> {
  final _url = TextEditingController();
  final _password = TextEditingController();

  /// A test was asked for here; before that nothing is an error.
  bool _tried = false;

  @override
  void initState() {
    super.initState();
    _url.text = ref.read(octoProvider).url;
  }

  @override
  void dispose() {
    _url.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _test() async {
    FocusScope.of(context).unfocus();
    setState(() => _tried = true);
    final password = _password.text;
    _password.clear();
    await ref
        .read(octoProvider.notifier)
        .save(enabled: true, url: _url.text.trim(), password: password);
  }

  Future<void> _skip() async {
    // An address that never worked isn't kept.
    if (_tried) await ref.read(octoProvider.notifier).discard();
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final octo = ref.watch(octoProvider);
    final p = AppPalette.from(context);
    final ready = octo.isReady;
    final failed = _tried && octo.status == OctoStatus.unavailable;
    final refused = _tried && octo.status == OctoStatus.needsPassword;
    final checking = _tried && octo.status == OctoStatus.checking;
    final https = _url.text.trim().toLowerCase().startsWith('https://');

    return SetupStep(
      step: 3,
      title: s.doYouUseOcto,
      subtitle: s.octoExplained,
      actions: ready
          ? [
              PrimaryButton(
                label: s.continueLabel,
                height: 56,
                onPressed: widget.onDone,
              ),
            ]
          : [
              PrimaryButton(
                label: failed ? s.tryAgain : s.testAndConnect,
                height: 56,
                busy: checking,
                onPressed: checking ? null : () => unawaited(_test()),
              ),
              Center(
                child: TextAction(
                  label: s.skipForNow,
                  color: p.text,
                  onPressed: () => unawaited(_skip()),
                ),
              ),
            ],
      children: [
        RondoTextField(
          label: s.octoAddress,
          controller: _url,
          hint: 'https://octo.example.com',
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
          enabled: !ready,
          error: !failed
              ? null
              : https
              ? s.nothingAnsweredHere
              : s.octoTipHttps,
          onSubmitted: (_) {
            if (!checking && !refused) unawaited(_test());
          },
        ),
        if (refused) ...[
          const SizedBox(height: 18),
          RondoPasswordField(
            label: s.serverPassword,
            controller: _password,
            error: s.octoPasswordRefused,
            onSubmitted: (_) => unawaited(_test()),
          ),
        ],
        if (ready) ...[
          const SizedBox(height: 20),
          Semantics(
            liveRegion: true,
            child: SetupCard(
              icon: RondoIcons.check,
              title: s.octoAnswered,
              text: s.octoAnsweredText,
            ),
          ),
        ] else if (failed) ...[
          const SizedBox(height: 22),
          if (https) SetupTip(icon: RondoIcons.lock, text: s.octoTipHttps),
          SetupTip(icon: RondoIcons.server, text: s.octoTipOwnAddress),
          SetupTip(icon: RondoIcons.sliders, text: s.octoTipLater),
        ] else if (!refused) ...[
          const SizedBox(height: 12),
          Text(
            s.octoSameLogin,
            style: RondoText.label.copyWith(
              color: p.muted,
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
        ],
      ],
    );
  }
}
