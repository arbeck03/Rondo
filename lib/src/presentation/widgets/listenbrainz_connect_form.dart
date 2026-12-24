import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_client.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/widgets/service_sheet.dart';

class ListenBrainzSheet extends ConsumerStatefulWidget {
  const ListenBrainzSheet({super.key});

  static final Uri tokenPageUri = Uri.parse(
    'https://listenbrainz.org/settings/',
  );

  @override
  ConsumerState<ListenBrainzSheet> createState() => _ListenBrainzSheetState();
}

class _ListenBrainzSheetState extends ConsumerState<ListenBrainzSheet> {
  final _tokenController = TextEditingController();
  late final _apiUrlController = TextEditingController(
    text: ref.read(listenBrainzAccountProvider).apiUrl,
  );
  String? _error;
  var _submitting = false;

  @override
  void initState() {
    super.initState();
    // Filled now: a sheet may close without ever having shown its fields.
    _apiUrlController;
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _apiUrlController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final connected = await ref
        .read(listenBrainzAccountProvider.notifier)
        .connect(_tokenController.text, apiUrl: _apiUrlController.text);
    if (!mounted) return;
    if (connected) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _submitting = false;
      _error = ref.read(listenBrainzAccountProvider).error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final account = ref.watch(listenBrainzAccountProvider);
    if (account.isConnected) {
      return ServiceSheet(
        title: 'ListenBrainz',
        children: [
          ServiceFields(
            children: [
              ServiceOutcome(s.connectedAs(account.userName ?? '')),
              SecondaryButton(
                label: s.disconnect,
                expand: true,
                onPressed: () => unawaited(
                  ref.read(listenBrainzAccountProvider.notifier).disconnect(),
                ),
              ),
            ],
          ),
        ],
      );
    }
    final error = _error ?? account.error;
    return ServiceSheet(
      title: s.connectService('ListenBrainz'),
      text: s.listenBrainzText,
      children: [
        ServiceFields(
          children: [
            RondoPasswordField(
              label: s.userToken,
              controller: _tokenController,
              onSubmitted: (_) => unawaited(_submit()),
            ),
            RondoTextField(
              label: s.apiAddress,
              controller: _apiUrlController,
              hint: ListenBrainzClient.defaultApiUrl,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
            ),
            ValueListenableBuilder(
              valueListenable: _apiUrlController,
              builder: (_, value, _) =>
                  ListenBrainzClient.normalizeApiUrl(value.text) ==
                      ListenBrainzClient.defaultApiUrl
                  ? ServiceLink(
                      label: s.getToken,
                      uri: ListenBrainzSheet.tokenPageUri,
                    )
                  : const SizedBox.shrink(),
            ),
            if (error != null) ServiceOutcome(error, isError: true),
            PrimaryButton(
              label: s.connect,
              busy: _submitting,
              onPressed: () => unawaited(_submit()),
            ),
          ],
        ),
      ],
    );
  }
}
