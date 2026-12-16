import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/app_checkbox.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/labeled_text_field.dart';

/// The Octo plugin of the connected server: a checkbox and its address. It
/// signs in with the server account, so there is no second login to fill in.
class OctoSettings extends ConsumerStatefulWidget {
  const OctoSettings({super.key});

  @override
  ConsumerState<OctoSettings> createState() => _OctoSettingsState();
}

class _OctoSettingsState extends ConsumerState<OctoSettings> {
  final _url = TextEditingController();
  final _password = TextEditingController();

  /// Ticked, but not yet saved.
  bool? _ticked;
  var _filled = false;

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

  void _tick(bool value) {
    setState(() => _ticked = value);
    if (value) return;
    unawaited(
      ref.read(octoProvider.notifier).save(enabled: false, url: _url.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final octo = ref.watch(octoProvider);
    if (!octo.supported || octo.status == OctoStatus.loading) {
      return const SizedBox.shrink();
    }
    if (!_filled) {
      _filled = true;
      _url.text = octo.url;
    }
    final theme = Theme.of(context);
    final muted = AppPalette.from(context).muted;
    final ticked = _ticked ?? octo.enabled;
    final checking = octo.status == OctoStatus.checking;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCheckbox(
          padding: const EdgeInsets.fromLTRB(9, 8, 12, 8),
          value: ticked,
          label: const Text('Enable Octo'),
          onChanged: _tick,
        ),
        if (ticked)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                LabeledTextField(
                  controller: _url,
                  label: 'Octo endpoint (HTTPS)',
                  placeholder: 'https://media.example.com',
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                ),
                if (octo.status == OctoStatus.needsPassword)
                  LabeledTextField(
                    controller: _password,
                    label: 'Server password',
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                  ),
                if (octo.error case final error?)
                  Text(
                    error,
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.colorScheme.error,
                    ),
                  )
                else if (octo.isReady)
                  Text(
                    'Tracks missing from your library stream on demand.',
                    style: TextStyle(fontSize: 13, color: muted),
                  ),
                TextButton.icon(
                  onPressed: checking ? null : () => unawaited(_save()),
                  icon: const Icon(Icons.check),
                  label: Text(checking ? 'Checking…' : 'Save and test'),
                ),
              ],
            ),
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
    final error = ref.watch(octoProvider).error;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const ModalFormHeader('Octo sign-in'),
          LabeledTextField(
            controller: _password,
            label: 'Server password',
            obscureText: true,
            autofocus: true,
            textInputAction: TextInputAction.done,
          ),
          if (error != null)
            Text(
              error,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ModalFormActions(
            submitLabel: 'Sign in',
            onSubmit: () => unawaited(_submit()),
            busy: _submitting,
          ),
        ],
      ),
    );
  }
}

/// The Octo address as a form of its own, for the desktop settings: saving
/// turns Octo on and checks the endpoint; it closes once the check passes.
class OctoEndpointForm extends ConsumerStatefulWidget {
  const OctoEndpointForm({super.key});

  @override
  ConsumerState<OctoEndpointForm> createState() => _OctoEndpointFormState();
}

class _OctoEndpointFormState extends ConsumerState<OctoEndpointForm> {
  late final _url = TextEditingController(text: ref.read(octoProvider).url);
  final _password = TextEditingController();
  var _submitting = false;

  @override
  void dispose() {
    _url.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || _url.text.trim().isEmpty) return;
    setState(() => _submitting = true);
    final password = _password.text;
    _password.clear();
    final ok = await ref
        .read(octoProvider.notifier)
        .save(
          enabled: true,
          url: _url.text,
          password: password.isEmpty ? null : password,
        );
    if (!mounted) return;
    if (ok && ref.read(octoProvider).isReady) {
      return Navigator.of(context).pop();
    }
    setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final octo = ref.watch(octoProvider);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const ModalFormHeader('Octo'),
          LabeledTextField(
            controller: _url,
            label: 'Octo endpoint (HTTPS)',
            placeholder: 'https://media.example.com',
            keyboardType: TextInputType.url,
            autofocus: true,
            textInputAction: TextInputAction.done,
          ),
          if (octo.status == OctoStatus.needsPassword)
            LabeledTextField(
              controller: _password,
              label: 'Server password',
              obscureText: true,
              textInputAction: TextInputAction.done,
            ),
          if (octo.error case final error? when !_submitting)
            Text(
              error,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ModalFormActions(
            submitLabel: 'Save and test',
            onSubmit: () => unawaited(_submit()),
            busy: _submitting,
          ),
        ],
      ),
    );
  }
}
