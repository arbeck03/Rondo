import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/lastfm/lastfm_client.dart';
import 'package:jplayer/src/domain/providers/lastfm_account_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/widgets/service_sheet.dart';
import 'package:url_launcher/url_launcher.dart';

class LastFmSheet extends ConsumerStatefulWidget {
  const LastFmSheet({super.key});

  @override
  ConsumerState<LastFmSheet> createState() => _LastFmSheetState();
}

class _LastFmSheetState extends ConsumerState<LastFmSheet> {
  late final _apiKeyController = TextEditingController(
    text: ref.read(lastFmAccountProvider).credentials?.apiKey,
  );
  late final _apiSecretController = TextEditingController(
    text: ref.read(lastFmAccountProvider).credentials?.apiSecret,
  );
  String? _error;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    // Filled now: a sheet may close without ever having shown its fields.
    _apiKeyController;
    _apiSecretController;
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _apiSecretController.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final url = await ref
        .read(lastFmAccountProvider.notifier)
        .beginAuthorization(
          apiKey: _apiKeyController.text,
          apiSecret: _apiSecretController.text,
        );
    if (url != null) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = ref.read(lastFmAccountProvider).error;
    });
  }

  Future<void> _done() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final connected = await ref
        .read(lastFmAccountProvider.notifier)
        .completeAuthorization();
    if (!mounted) return;
    if (connected) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _busy = false;
      _error = ref.read(lastFmAccountProvider).error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final account = ref.watch(lastFmAccountProvider);
    if (account.isConnected) {
      return ServiceSheet(
        title: 'Last.fm',
        children: [
          ServiceFields(
            children: [
              ServiceOutcome(s.connectedAs(account.userName ?? '')),
              SecondaryButton(
                label: s.disconnect,
                expand: true,
                onPressed: () => unawaited(
                  ref.read(lastFmAccountProvider.notifier).disconnect(),
                ),
              ),
            ],
          ),
        ],
      );
    }
    final waiting = account.isAuthorizing;
    final error = _error ?? account.error;
    return ServiceSheet(
      title: s.connectService('Last.fm'),
      text: waiting ? s.lastFmAllow : s.lastFmText,
      children: [
        ServiceFields(
          children: [
            if (!waiting) ...[
              RondoTextField(
                label: s.apiKey,
                controller: _apiKeyController,
                textInputAction: TextInputAction.next,
              ),
              RondoPasswordField(
                label: s.sharedSecret,
                controller: _apiSecretController,
                onSubmitted: (_) => unawaited(_open()),
              ),
              ServiceLink(
                label: s.makeLastFmKey,
                uri: LastFmClient.apiAccountUri,
              ),
            ] else
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextAction(
                  label: s.openLastFmAgain,
                  padding: 0,
                  onPressed: _busy ? null : () => unawaited(_open()),
                ),
              ),
            if (error != null) ServiceOutcome(error, isError: true),
            PrimaryButton(
              label: waiting ? s.done : s.openLastFm,
              busy: _busy,
              onPressed: () => unawaited(waiting ? _done() : _open()),
            ),
          ],
        ),
      ],
    );
  }
}
