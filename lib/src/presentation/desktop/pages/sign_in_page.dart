import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/server_probe_service.dart';
import 'package:jplayer/src/domain/providers/discovered_servers_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/forget_servers.dart';
import 'package:jplayer/src/presentation/desktop/pages/welcome_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// Sign in to a Navidrome, Subsonic or OpenSubsonic server. With [adding] it
/// adds a server next to the ones already signed in and can be cancelled.
class DeskSignInPage extends ConsumerStatefulWidget {
  const DeskSignInPage({this.adding = false, this.onCancel, super.key});

  final bool adding;
  final VoidCallback? onCancel;

  @override
  ConsumerState<DeskSignInPage> createState() => _DeskSignInPageState();
}

class _DeskSignInPageState extends ConsumerState<DeskSignInPage> {
  final _url = TextEditingController();
  final _login = TextEditingController();
  final _password = TextEditingController();
  final _urlFocus = FocusNode();
  final _loginFocus = FocusNode();
  var _remember = true;
  var _submitting = false;
  String? _error;
  var _urlError = false;
  var _typed = false;

  @override
  void initState() {
    super.initState();
    _url.addListener(() {
      if (_url.text.isNotEmpty) _typed = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ref.read(serverDiscoveryProvider.notifier).scan());
    });
    if (!widget.adding) unawaited(_prefillLastServer());
  }

  Future<void> _prefillLastServer() async {
    final url = await ref.read(lastServerUrlProvider.future);
    if (!mounted || url == null || url.isEmpty || _typed) return;
    _url.text = url;
    _loginFocus.requestFocus();
  }

  /// A server found on the network fills an empty address field.
  void _onDiscovery(ServerDiscoveryState discovery) {
    if (_typed || discovery.servers.isEmpty) return;
    final auth = ref.read(authProvider.notifier);
    for (final server in discovery.servers) {
      if (widget.adding && auth.isAdded(server.id)) continue;
      _url.text = server.serverUrl;
      _typed = false;
      return;
    }
  }

  @override
  void dispose() {
    _url.dispose();
    _login.dispose();
    _password.dispose();
    _urlFocus.dispose();
    _loginFocus.dispose();
    super.dispose();
  }

  /// Anything [_attemptSignIn] does not expect, such as a keychain that
  /// refuses the login, is shown instead of leaving the button busy.
  Future<void> _signIn() async {
    try {
      await _attemptSignIn();
    } on Object catch (error, stackTrace) {
      log('Sign-in failed', error: error, stackTrace: stackTrace);
      if (!mounted) return;
      setState(() {
        _error = '$error';
        _submitting = false;
      });
    }
  }

  Future<void> _attemptSignIn({bool askAboutCertificate = true}) async {
    final s = S.of(context);
    final raw = _url.text.trim();
    final login = _login.text.trim();
    if (raw.isEmpty || login.isEmpty) {
      setState(() {
        _error = s.serverUrlAndLoginRequired;
        _urlError = raw.isEmpty;
      });
      return;
    }
    setState(() {
      _error = null;
      _urlError = false;
      _submitting = true;
    });

    // The probe finds the API behind the address, as on the phone.
    final identity = await ref.read(serverProbeServiceProvider).discover(raw);
    if (!mounted) return;
    final url = identity?.serverUrl ?? normalizeServerUrl(raw);
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.isAbsolute || uri.host.isEmpty) {
      setState(() {
        _error = s.serverUrlInvalid;
        _urlError = true;
        _submitting = false;
      });
      return;
    }

    final failure = await ref
        .read(authProvider.notifier)
        .login(
          UserCredentials(
            username: login,
            pw: _password.text.trim(),
            serverUrl: url,
          ),
          serverType: identity?.serverType,
        );
    if (!mounted) return;
    if (failure == null) {
      final serverId = ref.read(currentServerIdProvider);
      if (serverId != null) {
        await ForgetServers.of(ref).set(serverId, forget: !_remember);
      }
      if (!mounted) return;
      setState(() => _submitting = false);
      // A new server opens on its library, or on Home if it has one.
      if (widget.adding) context.go('/home');
      return;
    }

    if (askAboutCertificate && await _trustCertificate(uri.host)) {
      if (mounted) await _attemptSignIn(askAboutCertificate: false);
      return;
    }
    if (!mounted) return;
    setState(() {
      _error = failure;
      _urlError = failure == AuthNotifier.serverUnreachableError;
      _submitting = false;
    });
  }

  Future<bool> _trustCertificate(String host) async {
    final trust = ref.read(certificateTrustProvider);
    final certificate = trust.rejectedFor(host);
    if (certificate == null) return false;
    final s = S.of(context);
    final confirmed = await showDeskDialog<bool>(
      context,
      builder: (context) => DeskDialog(
        width: 400,
        icon: DeskIcons.warning,
        title: s.certificateTitle,
        message: s.certificateMessage(certificate.host),
        actions: [
          PillButton(
            label: s.cancel,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          PillButton(
            label: s.trustCertificate,
            style: PillStyle.primary,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) return false;
    await trust.trust(certificate);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(serverDiscoveryProvider, (_, next) => _onDiscovery(next));
    final palette = AppPalette.from(context);
    final s = S.of(context);
    void submit([_]) => _submitting ? null : unawaited(_signIn());

    return DeskWelcomeLayout(
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            DeskWelcomeTitle(
              title: widget.adding ? s.addServer : s.signInToRondo,
              subtitle: s.signInSubtitle,
            ),
            const SizedBox(height: 36),
            DeskTextField(
              label: s.serverUrl,
              controller: _url,
              focusNode: _urlFocus,
              autofocus: true,
              icon: DeskIcons.server,
              hint: 'https://music.example.com',
              error: _urlError,
              autofillHints: const [AutofillHints.url],
              onSubmitted: submit,
            ),
            const SizedBox(height: 16),
            DeskTextField(
              label: s.login,
              controller: _login,
              focusNode: _loginFocus,
              autofillHints: const [AutofillHints.username],
              onSubmitted: submit,
            ),
            const SizedBox(height: 16),
            DeskTextField(
              label: s.password,
              controller: _password,
              icon: DeskIcons.lock,
              hint: s.password,
              obscure: true,
              onSubmitted: submit,
              autofillHints: const [AutofillHints.password],
            ),
            const SizedBox(height: 16),
            Row(
              spacing: 10,
              children: [
                DeskSwitch(
                  value: _remember,
                  label: s.rememberServer,
                  onChanged: (value) => setState(() => _remember = value),
                ),
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(
                      s.rememberServer,
                      style: DeskText.menu.copyWith(color: palette.muted),
                    ),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              DeskErrorLine(_error!),
            ],
            const SizedBox(height: 22),
            SizedBox(
              height: 46,
              child: PillButton(
                label: _submitting ? s.signingIn : s.signInButton,
                style: PillStyle.primary,
                height: 46,
                expand: true,
                onPressed: _submitting ? null : submit,
              ),
            ),
            if (widget.onCancel != null) ...[
              const SizedBox(height: 10),
              PillButton(
                label: s.cancel,
                style: PillStyle.ghost,
                height: 46,
                expand: true,
                onPressed: widget.onCancel,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
