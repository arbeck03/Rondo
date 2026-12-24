import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/providers/auth_provider.dart';

/// Another server ended the session and wants its password again
/// (`Notices`).
class SignedOutBanner extends ConsumerWidget {
  const SignedOutBanner({required this.account, super.key});

  final ServerAccount account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return NoticeBanner(
      icon: RondoIcons.warning,
      isError: true,
      title: s.wantsPasswordNotice(account.displayName),
      message: s.signedOutThere,
      actions: [
        (
          label: s.signIn,
          onTap: () => unawaited(
            ref.read(authProvider.notifier).switchTo(account.serverId),
          ),
        ),
      ],
    );
  }
}
