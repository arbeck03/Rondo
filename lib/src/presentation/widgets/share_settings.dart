import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/share/share_client.dart';
import 'package:jplayer/src/domain/providers/share_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/widgets/service_sheet.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// The address of the listener's `rondo-share` service: what turns an album
/// or a song into a link that plays in any browser, from their own server.
class ShareSheet extends ConsumerStatefulWidget {
  const ShareSheet({super.key});

  @override
  ConsumerState<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<ShareSheet> {
  late final _url = TextEditingController(text: ref.read(shareUrlProvider));
  var _checking = false;
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_checking) return;
    final raw = _url.text.trim();
    if (raw.isEmpty) {
      await ref.read(shareUrlProvider.notifier).save('');
      if (mounted) Navigator.of(context).pop();
      return;
    }
    if (ShareClient.normalizeUrl(raw) == null) {
      setState(() => _error = 'Enter an address starting with https://');
      return;
    }
    setState(() {
      _checking = true;
      _error = null;
    });
    final failure = await testShareService(ref, raw);
    if (!mounted) return;
    if (failure != null) {
      setState(() {
        _checking = false;
        _error = switch (failure) {
          ShareError.auth => 'The share service didn’t accept your login',
          ShareError.notSupported => 'Enter an address starting with https://',
          ShareError.unavailable => 'Couldn’t reach the share service',
        };
      });
      return;
    }
    await ref.read(shareUrlProvider.notifier).save(raw);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final currentUrl = ref.watch(shareUrlProvider);
    final serverId = ref.watch(currentServerIdProvider);
    final name = ref
        .watch(accountsProvider)
        .where((account) => account.serverId == serverId)
        .firstOrNull
        ?.userName;
    return ServiceSheet(
      title: 'Share links',
      text:
          'Share an album or a song as a link. It plays in any browser, '
          'straight from your own server, and needs no account.',
      children: [
        ServiceFields(
          children: [
            RondoTextField(
              label: 'Share service address',
              controller: _url,
              hint: 'https://share.example.com',
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => unawaited(_save()),
            ),
            if (_error case final error?)
              ServiceOutcome(error, isError: true)
            else if (currentUrl.isNotEmpty)
              ServiceOutcome(
                name == null || name.isEmpty
                    ? s.connected
                    : s.connectedAs(name),
              ),
            PrimaryButton(
              label: s.saveAndTest,
              busy: _checking,
              onPressed: () => unawaited(_save()),
            ),
          ],
        ),
      ],
    );
  }
}
