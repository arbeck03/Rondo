import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/letters/letters.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/presentation/pages/letter_page.dart';
import 'package:jplayer/src/presentation/widgets/animated_cover_video.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';

/// The signed-in listener, under every address their server has.
final letterAddressesProvider = Provider<Set<LetterAddress>>((ref) {
  final user = ref.watch(currentUserProvider)?.userId;
  // "Only my server" cuts the downloads host off too.
  if (user == null || ref.watch(onlyMyServerProvider)) return const {};
  final base = ref.watch(baseUrlProvider);
  final urls = {
    base,
    for (final account in ref.watch(accountsProvider))
      if (account.userId == user &&
          [
            account.url,
            account.remoteUrl,
            account.relayUrl,
          ].contains(base)) ...[
        account.url,
        account.remoteUrl,
        account.relayUrl,
      ],
  };
  final hosts = {
    for (final url in urls)
      if (Uri.tryParse(url ?? '')?.host case final host? when host.isNotEmpty)
        host,
  };
  return {
    for (final host in hosts) LetterAddress(host: host, user: user),
    for (final host in hosts) LetterAddress.everyone(host),
  };
});

/// Opens a letter for the listener once, when the app is opened, comes back,
/// or its notification is tapped.
class LetterHost extends ConsumerStatefulWidget {
  const LetterHost({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LetterHost> createState() => _LetterHostState();
}

class _LetterHostState extends ConsumerState<LetterHost> {
  /// Coming back to the app looks again after this long.
  static const _lookEvery = Duration(minutes: 1);

  /// The network is often not there yet right after a tap.
  static const _patience = [
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 10),
  ];

  late final AppLifecycleListener _lifecycle;
  late final Letters _letters = ref.read(lettersProvider);
  DateTime? _looked;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _resumed);
    if (!_letters.enabled) return;
    _letters.platform.listen(
      onTapped: () => unawaited(_takeTap()),
      onArrived: () => unawaited(_look()),
    );
    ref.listenManual(letterAddressesProvider, (_, addresses) {
      unawaited(_letters.watch(addresses));
      if (addresses.isNotEmpty) unawaited(_takeTap(orLook: true));
    }, fireImmediately: true);
  }

  void _resumed() {
    final last = _looked;
    if (last != null && DateTime.now().difference(last) < _lookEvery) return;
    unawaited(_look());
  }

  Future<void> _takeTap({bool orLook = false}) async {
    final tapped = await _letters.platform.takeTap();
    if (tapped || orLook) await _look(again: tapped);
  }

  Future<void> _look({bool again = false}) async {
    if (!mounted || !_letters.enabled || _letters.busy) return;
    _letters.busy = true;
    try {
      final letter = await _fetch(again: again);
      if (letter == null || !mounted) return;
      final page = Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (_) => LetterPage(
            title: letter.title,
            overline: letter.overline,
            text: letter.text,
            picture: switch (letter.clip) {
              final clip? => AnimatedCoverVideo(url: clip, maxWidth: 560),
              null => null,
            },
          ),
        ),
      );
      await _letters.shown(letter);
      await page;
    } finally {
      _letters.busy = false;
    }
  }

  Future<Letter?> _fetch({required bool again}) async {
    for (var attempt = 0; mounted; attempt++) {
      try {
        final letter = await _letters.due(
          ref.read(letterAddressesProvider),
          again: again,
        );
        _looked = DateTime.now();
        return letter;
      } on Object catch (error) {
        debugPrint('[Letters] could not look: $error');
        if (attempt >= _patience.length) return null;
        await Future<void>.delayed(_patience[attempt]);
      }
    }
    return null;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
