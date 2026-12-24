import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/widgets/service_sheet.dart';

/// The fields to sign in to Lidarr, for a sheet to show.
class LidarrConnectForm extends ConsumerStatefulWidget {
  const LidarrConnectForm({
    this.onConnected,
    super.key,
  });

  /// Once signed in; the sheet above it changes by itself.
  final VoidCallback? onConnected;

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
      widget.onConnected?.call();
      return;
    }
    setState(() {
      _submitting = false;
      _error = ref.read(lidarrAccountProvider).error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        SegmentedControl<bool>(
          values: const [false, true],
          selected: _useApiKey,
          labelOf: (key) => key ? s.apiKey : s.nameAndPassword,
          onSelected: (key) => setState(() {
            _useApiKey = key;
            _error = null;
          }),
        ),
        RondoTextField(
          label: s.address,
          controller: _urlController,
          hint: 'http://lidarr.home:8686',
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.next,
        ),
        if (_useApiKey)
          RondoPasswordField(
            label: s.apiKey,
            controller: _apiKeyController,
            onSubmitted: (_) => unawaited(_submit()),
          )
        else ...[
          RondoTextField(
            label: s.userName,
            controller: _usernameController,
            textInputAction: TextInputAction.next,
          ),
          RondoPasswordField(
            label: s.password,
            controller: _passwordController,
            onSubmitted: (_) => unawaited(_submit()),
          ),
        ],
        ServiceText(_useApiKey ? s.lidarrKeyText : s.lidarrKeepsKey),
        if (_error case final error?) ServiceOutcome(error, isError: true),
        PrimaryButton(
          label: s.connect,
          busy: _submitting,
          onPressed: () => unawaited(_submit()),
        ),
      ],
    );
  }
}
