import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/labeled_text_field.dart';

class LidarrConnectForm extends ConsumerStatefulWidget {
  const LidarrConnectForm({
    this.padding = const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
    this.onConnected,
    super.key,
  });

  const LidarrConnectForm.embedded({required this.onConnected, super.key})
    : padding = EdgeInsets.zero;

  final EdgeInsets padding;
  final VoidCallback? onConnected;

  bool get embedded => onConnected != null;

  @override
  ConsumerState<LidarrConnectForm> createState() => _LidarrConnectFormState();
}

class _LidarrConnectFormState extends ConsumerState<LidarrConnectForm> {
  late final _urlController = TextEditingController(
    text: ref.read(lidarrAccountProvider).url,
  );
  final _apiKeyController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  var _useApiKey = false;
  String? _error;
  var _submitting = false;

  @override
  void dispose() {
    _urlController.dispose();
    _apiKeyController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final account = ref.read(lidarrAccountProvider.notifier);
    final connected = _useApiKey
        ? await account.connect(_urlController.text, _apiKeyController.text)
        : await account.connectWithLogin(
            _urlController.text,
            _usernameController.text,
            _passwordController.text,
          );
    _passwordController.clear();
    if (!mounted) return;
    if (connected) {
      if (widget.onConnected case final onConnected?) {
        onConnected();
      } else {
        Navigator.of(context).pop();
      }
      return;
    }
    setState(() {
      _submitting = false;
      _error = ref.read(lidarrAccountProvider).error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      minimum: widget.padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!widget.embedded) ...[
            const ModalFormHeader('Connect Lidarr'),
            const SizedBox(height: 8),
          ],
          Text(
            _useApiKey
                ? 'The API key is under Settings > General in Lidarr.'
                : 'Sign in with your Lidarr login. Rondo reads the API key '
                      'and keeps only that, never the password.',
            style: TextStyle(
              fontSize: 14,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 16),
          LabeledTextField(
            controller: _urlController,
            label: 'Server address',
            placeholder: 'http://lidarr.home:8686',
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.next,
            autofocus: !widget.embedded,
          ),
          const SizedBox(height: 12),
          if (_useApiKey)
            LabeledTextField(
              controller: _apiKeyController,
              label: 'API key',
              placeholder: 'API key',
              obscureText: true,
              textInputAction: TextInputAction.done,
            )
          else ...[
            LabeledTextField(
              controller: _usernameController,
              label: 'Username',
              placeholder: 'Lidarr username',
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            LabeledTextField(
              controller: _passwordController,
              label: 'Password',
              placeholder: 'Lidarr password',
              obscureText: true,
              textInputAction: TextInputAction.done,
            ),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _submitting
                  ? null
                  : () => setState(() {
                      _useApiKey = !_useApiKey;
                      _error = null;
                    }),
              child: Text(
                _useApiKey
                    ? 'Sign in with your Lidarr login instead'
                    : 'Paste an API key instead',
              ),
            ),
          ),
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                error,
                style: TextStyle(fontSize: 13, color: theme.colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          ModalFormActions(
            submitLabel: 'Connect',
            onSubmit: () => unawaited(_submit()),
            busy: _submitting,
          ),
        ],
      ),
    );
  }
}
