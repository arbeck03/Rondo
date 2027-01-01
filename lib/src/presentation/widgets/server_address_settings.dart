import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/providers/server_probe_provider.dart';
import 'package:jplayer/src/data/services/server_probe_service.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';

Future<bool> _answersAsCurrentServer(
  WidgetRef ref,
  String url,
  ServerIdentity identity,
) async {
  final serverType = ref.read(currentServerTypeProvider);
  if (serverType != null && identity.serverType != serverType) return false;
  final id = identity.serverId;
  if (id != null && id.isNotEmpty) {
    final serverId = ref.read(currentServerIdProvider);
    return serverId == null || id == serverId;
  }
  final status = await ref.read(authProvider.notifier).sessionStatusAt(url);
  return status != SessionStatus.invalid;
}

/// Changes the home address, or the second one for [away] (`EditAddress`).
Future<void> showAddressSheet(BuildContext context, {required bool away}) =>
    showRondoSheet<void>(context, builder: (_) => AddressSheet(away: away));

class AddressSheet extends ConsumerStatefulWidget {
  const AddressSheet({required this.away, super.key});

  final bool away;

  @override
  ConsumerState<AddressSheet> createState() => _AddressSheetState();
}

enum _Trouble { empty, silent, other }

class _AddressSheetState extends ConsumerState<AddressSheet> {
  static const _typingPause = Duration(milliseconds: 700);

  late final String _before =
      (widget.away
          ? ref.read(serverAddressesProvider)?.remote
          : ref.read(serverAddressesProvider)?.home) ??
      '';
  late final _controller = TextEditingController(text: _before);
  Timer? _pause;

  /// Counts the checks; an answer to an older one is dropped.
  int _check = 0;
  _Trouble? _trouble;
  Duration? _reached;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (_before.isNotEmpty) unawaited(_look());
  }

  @override
  void dispose() {
    _pause?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _typed(String _) {
    _pause?.cancel();
    _check++;
    setState(() {
      _reached = null;
      _trouble = null;
    });
    _pause = Timer(_typingPause, () => unawaited(_look()));
  }

  /// Asks what is typed for its name. Null when it is this very server.
  Future<_Trouble?> _look() async {
    _pause?.cancel();
    final check = ++_check;
    final text = _controller.text.trim();
    if (text.isEmpty) return _Trouble.empty;
    final url = normalizeServerUrl(text);
    final watch = Stopwatch()..start();
    final identity = await ref.read(serverProbeServiceProvider).probe(url);
    final took = watch.elapsed;
    if (!mounted) return null;
    final trouble = identity == null
        ? _Trouble.silent
        : await _answersAsCurrentServer(ref, url, identity)
        ? null
        : _Trouble.other;
    if (mounted && check == _check) {
      setState(() {
        _trouble = trouble;
        _reached = trouble == null ? took : null;
      });
    }
    return trouble;
  }

  Future<void> _save() async {
    if (_saving) return;
    final text = _controller.text.trim();
    final url = normalizeServerUrl(text);
    if (text.isNotEmpty && url == _before) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _saving = true);
    final trouble = await _look();
    if (!mounted) return;
    // At home the away address may not answer, so that one is taken as it is.
    if (trouble != null && !(widget.away && trouble == _Trouble.silent)) {
      setState(() {
        _saving = false;
        _trouble = trouble;
      });
      return;
    }
    if (widget.away) {
      await ref.read(connectivityProvider.notifier).setRemote(url);
    } else {
      await ref.read(authProvider.notifier).updateHomeUrl(url);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _remove() async {
    await ref.read(connectivityProvider.notifier).setRemote(null);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final reached = _reached;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SafeArea(
        top: false,
        bottom: keyboard == 0,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetHandle(),
              SheetTitle(widget.away ? s.awayFromHome : s.homeAddress),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.away ? s.awayText : s.homeAddressText,
                      style: RondoText.caption.copyWith(
                        fontSize: 14,
                        height: 1.5,
                        color: p.muted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    RondoTextField(
                      label: s.address,
                      controller: _controller,
                      hint: widget.away
                          ? 'https://music.example.ts.net'
                          : 'http://192.168.1.22:4533',
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.done,
                      onChanged: _typed,
                      onSubmitted: (_) => unawaited(_save()),
                      error: switch (_trouble) {
                        _Trouble.empty => s.addressEmpty,
                        _Trouble.silent => s.addressSilent,
                        _Trouble.other => s.addressOther,
                        null => null,
                      },
                    ),
                    if (reached != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 14, 0, 4),
                        child: Row(
                          spacing: 12,
                          children: [
                            RondoIcon(
                              RondoIcons.check,
                              size: 20,
                              color: p.accent,
                            ),
                            Expanded(
                              child: Text(
                                s.reachedIt(reached.inMilliseconds),
                                style: RondoText.caption.copyWith(
                                  fontSize: 14,
                                  color: p.accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 18),
                    if (widget.away && _before.isNotEmpty)
                      ButtonPair(
                        first: SecondaryButton(
                          label: s.remove,
                          expand: true,
                          onPressed: _saving ? null : () => unawaited(_remove()),
                        ),
                        second: PrimaryButton(
                          label: s.save,
                          busy: _saving,
                          onPressed: () => unawaited(_save()),
                        ),
                      )
                    else
                      PrimaryButton(
                        label: s.save,
                        busy: _saving,
                        onPressed: () => unawaited(_save()),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
