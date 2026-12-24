import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/widgets/service_sheet.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// Octo of the connected server (`OctoSet`): a switch and its address. It
/// signs in with the server account, so there is no second login to fill in.
class OctoSheet extends ConsumerStatefulWidget {
  const OctoSheet({super.key});

  @override
  ConsumerState<OctoSheet> createState() => _OctoSheetState();
}

class _OctoSheetState extends ConsumerState<OctoSheet> {
  late final _url = TextEditingController(text: ref.read(octoProvider).url);
  final _password = TextEditingController();

  /// Switched on, but not yet saved.
  bool? _on;

  @override
  void initState() {
    super.initState();
    // Filled now: a sheet may close without ever having shown its fields.
    _url;
  }

  @override
  void dispose() {
    _url.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final password = _password.text;
    _password.clear();
    await ref
        .read(octoProvider.notifier)
        .save(enabled: true, url: _url.text, password: password);
  }

  void _switch(bool on) {
    setState(() => _on = on);
    if (on) return;
    unawaited(
      ref.read(octoProvider.notifier).save(enabled: false, url: _url.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final octo = ref.watch(octoProvider);
    final on = _on ?? octo.enabled;
    final serverId = ref.watch(currentServerIdProvider);
    final name = ref
        .watch(accountsProvider)
        .where((account) => account.serverId == serverId)
        .firstOrNull
        ?.userName;
    return ServiceSheet(
      title: 'Octo',
      text: s.octoText,
      children: [
        SettingsSwitch(title: s.useOcto, value: on, onChanged: _switch),
        if (on)
          ServiceFields(
            children: [
              RondoTextField(
                label: s.octoAddress,
                controller: _url,
                hint: 'https://octo.example.com',
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => unawaited(_save()),
              ),
              if (octo.status == OctoStatus.needsPassword)
                RondoPasswordField(
                  label: s.serverPassword,
                  controller: _password,
                  onSubmitted: (_) => unawaited(_save()),
                ),
              if (octo.error case final error?)
                ServiceOutcome(error, isError: true)
              else if (octo.isReady)
                ServiceOutcome(
                  name == null || name.isEmpty
                      ? s.connected
                      : s.connectedAs(name),
                ),
              PrimaryButton(
                label: s.saveAndTest,
                busy: octo.status == OctoStatus.checking,
                onPressed: () => unawaited(_save()),
              ),
            ],
          ),
      ],
    );
  }
}

/// Asked for once, after Octo refuses the stored login.
class OctoPasswordForm extends ConsumerStatefulWidget {
  const OctoPasswordForm({super.key});

  @override
  ConsumerState<OctoPasswordForm> createState() => _OctoPasswordFormState();
}

class _OctoPasswordFormState extends ConsumerState<OctoPasswordForm> {
  final _password = TextEditingController();
  var _submitting = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || _password.text.isEmpty) return;
    setState(() => _submitting = true);
    final ok = await ref
        .read(octoProvider.notifier)
        .save(
          enabled: true,
          url: ref.read(octoProvider).url,
          password: _password.text,
        );
    _password.clear();
    if (!mounted) return;
    if (ok) return Navigator.of(context).pop();
    setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ServiceSheet(
      title: 'Octo',
      text: s.octoPasswordRefused,
      children: [
        ServiceFields(
          children: [
            RondoPasswordField(
              label: s.serverPassword,
              controller: _password,
              autofocus: true,
              error: ref.watch(octoProvider).error,
              onSubmitted: (_) => unawaited(_submit()),
            ),
            PrimaryButton(
              label: s.signIn,
              busy: _submitting,
              onPressed: () => unawaited(_submit()),
            ),
          ],
        ),
      ],
    );
  }
}
