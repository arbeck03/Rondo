import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/fanart/fanart_client.dart';
import 'package:jplayer/src/domain/providers/fanart_provider.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/widgets/service_sheet.dart';

class FanartSheet extends ConsumerStatefulWidget {
  const FanartSheet({super.key});

  @override
  ConsumerState<FanartSheet> createState() => _FanartSheetState();
}

class _FanartSheetState extends ConsumerState<FanartSheet> {
  late final _apiKeyController = TextEditingController(
    text: ref.read(fanartAccountProvider).credentials.apiKey,
  );
  late final _clientKeyController = TextEditingController(
    text: ref.read(fanartAccountProvider).credentials.clientKey,
  );
  String? _error;
  var _submitting = false;

  @override
  void dispose() {
    _apiKeyController.dispose();
    _clientKeyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final saved = await ref
        .read(fanartAccountProvider.notifier)
        .useKeys(
          apiKey: _apiKeyController.text,
          clientKey: _clientKeyController.text,
        );
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _submitting = false;
      _error = ref.read(fanartAccountProvider).error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final account = ref.watch(fanartAccountProvider);
    final error = _error ?? account.error;
    return ServiceSheet(
      title: 'fanart.tv',
      text: s.fanartText,
      children: [
        SettingCheckbox(
          setting: AppSetting.fanartArtistBackgrounds,
          label: s.showArtistPictures,
        ),
        const SizedBox(height: 6),
        ServiceFields(
          children: [
            RondoPasswordField(
              label: s.projectKey,
              controller: _apiKeyController,
            ),
            RondoPasswordField(
              label: s.personalKey,
              controller: _clientKeyController,
              onSubmitted: (_) => unawaited(_submit()),
            ),
            ServiceLink(label: s.getFanartKeys, uri: FanartClient.apiKeyUri),
            if (error != null) ServiceOutcome(error, isError: true),
            if (account.usesOwnKeys)
              ButtonPair(
                first: SecondaryButton(
                  label: s.removeKeys,
                  expand: true,
                  onPressed: () => unawaited(_forget()),
                ),
                second: _saveButton(s),
              )
            else
              _saveButton(s),
          ],
        ),
      ],
    );
  }

  Widget _saveButton(S s) => PrimaryButton(
    label: s.save,
    busy: _submitting,
    onPressed: () => unawaited(_submit()),
  );

  Future<void> _forget() async {
    await ref.read(fanartAccountProvider.notifier).forgetKeys();
    if (mounted) Navigator.of(context).pop();
  }
}
