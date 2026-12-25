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
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/forget_servers.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/welcome_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// Sign in to a Navidrome, Subsonic or OpenSubsonic server in two steps:
/// where it is, then the name and password. With [adding] it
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

  /// The server found behind the address, once the first step is done.
  ServerIdentity? _identity;
  var _step = _Step.address;
  final _urlFocus = FocusNode();
  final _loginFocus = FocusNode();
  var _remember = true;
  var _submitting = false;
  String? _error;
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

  /// The first step: finds the API behind the address, as on the phone. An
  /// address nothing answers at still goes on, as its certificate may only
  /// need the user's trust.
  Future<void> _findServer(String raw) async {
    final s = S.of(context);
    if (raw.isEmpty) {
      setState(() => _error = s.serverAddressRequired);
      return;
    }
    setState(() {
      _error = null;
      _submitting = true;
    });
    ServerIdentity? identity;
    try {
      identity = await ref.read(serverProbeServiceProvider).discover(raw);
    } on Object catch (error, stackTrace) {
      log('Server probe failed', error: error, stackTrace: stackTrace);
    }
    if (!mounted) return;
    final uri = Uri.tryParse(identity?.serverUrl ?? normalizeServerUrl(raw));
    // `Uri` writes a space or a stray sign in a host as `%20`.
    final valid =
        uri != null &&
        uri.isAbsolute &&
        uri.host.isNotEmpty &&
        !uri.host.contains('%');
    setState(() {
      _submitting = false;
      _identity = identity;
      if (valid) {
        _step = _Step.login;
      } else {
        _error = s.serverUrlInvalid;
      }
    });
    if (valid) _focusSoon(_loginFocus);
  }

  void _use(DiscoveredServer server) {
    _url.text = server.serverUrl;
    unawaited(_findServer(server.serverUrl));
  }

  void _back() {
    setState(() {
      _step = _Step.address;
      _error = null;
    });
    _focusSoon(_urlFocus);
  }

  /// `autofocus` alone does nothing once another control had the focus.
  void _focusSoon(FocusNode node) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) node.requestFocus();
      });

  Future<void> _attemptSignIn({bool askAboutCertificate = true}) async {
    final s = S.of(context);
    final login = _login.text.trim();
    if (login.isEmpty) {
      setState(() => _error = s.nameRequired);
      return;
    }
    setState(() {
      _error = null;
      _submitting = true;
    });
    final identity = _identity;
    final url = identity?.serverUrl ?? normalizeServerUrl(_url.text.trim());
    final uri = Uri.parse(url);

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
      _submitting = false;
      // Nothing answers there: the address is what needs another look.
      if (failure == AuthNotifier.serverUnreachableError) {
        _step = _Step.address;
      }
    });
    _focusSoon(_step == _Step.address ? _urlFocus : _loginFocus);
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
  Widget build(BuildContext context) => DeskWelcomeLayout(
    child: switch (_step) {
      _Step.address => _addressStep(context),
      _Step.login => _loginStep(context),
    },
  );

  Widget _addressStep(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final auth = ref.read(authProvider.notifier);
    final found = [
      for (final server in ref.watch(serverDiscoveryProvider).servers)
        if (!widget.adding || !auth.isAdded(server.id)) server,
    ];
    void next([_]) =>
        _submitting ? null : unawaited(_findServer(_url.text.trim()));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        DeskWelcomeTitle(
          title: widget.adding ? s.addServer : s.whereIsYourMusic,
          subtitle: s.whereIsYourMusicHint,
        ),
        const SizedBox(height: 28),
        if (found.isNotEmpty) ...[
          Text(
            s.foundOnYourNetwork,
            style: DeskText.caption.copyWith(color: palette.muted),
          ),
          for (final server in found)
            Container(
              constraints: const BoxConstraints(minHeight: 72),
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(DeskRadius.menu),
              ),
              child: Row(
                spacing: 14,
                children: [
                  const DeskRowIcon(DeskIcons.server, accent: true),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          server.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DeskText.body.copyWith(color: palette.text),
                        ),
                        Text(
                          Uri.tryParse(server.serverUrl)?.host ??
                              server.serverUrl,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DeskText.caption.copyWith(
                            color: palette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PillButton(
                    label: s.useThisServer,
                    icon: DeskIcons.check,
                    style: PillStyle.primary,
                    height: 40,
                    onPressed: _submitting ? null : () => _use(server),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
        ],
        DeskTextField(
          label: found.isEmpty ? s.itsAddress : s.orTypeItsAddress,
          controller: _url,
          focusNode: _urlFocus,
          autofocus: true,
          large: true,
          hint: 'https://music.example.com',
          error: _error != null,
          autofillHints: const [AutofillHints.url],
          onSubmitted: next,
        ),
        if (_error case final error?) ...[
          const SizedBox(height: 14),
          DeskErrorLine(error),
        ],
        const SizedBox(height: 24),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            PillButton(
              label: _submitting ? s.lookingForServer : s.next,
              style: found.isEmpty ? PillStyle.primary : PillStyle.neutral,
              height: 48,
              onPressed: _submitting ? null : next,
            ),
            if (widget.onCancel case final cancel?)
              PillButton(label: s.cancel, height: 48, onPressed: cancel),
          ],
        ),
      ],
    );
  }

  Widget _loginStep(BuildContext context) {
    final s = S.of(context);
    void submit([_]) => _submitting ? null : unawaited(_signIn());
    final identity = _identity;
    final host =
        Uri.tryParse(
          identity?.serverUrl ?? normalizeServerUrl(_url.text.trim()),
        )?.host ??
        _url.text;
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          DeskWelcomeTitle(
            title: s.signInButton,
            subtitle: s.signInAt(
              productLabel(identity?.productName) ?? s.yourServer,
              host,
            ),
          ),
          const SizedBox(height: 24),
          DeskTextField(
            label: s.nameLabel,
            controller: _login,
            focusNode: _loginFocus,
            autofocus: true,
            large: true,
            autofillHints: const [AutofillHints.username],
            onSubmitted: submit,
          ),
          const SizedBox(height: 18),
          DeskTextField(
            label: s.password,
            controller: _password,
            large: true,
            obscure: true,
            onSubmitted: submit,
            autofillHints: const [AutofillHints.password],
          ),
          const SizedBox(height: 14),
          DeskRowInset(
            inset: 0,
            child: DeskSettingsRow(
              title: s.staySignedIn,
              subtitle: s.staySignedInHint,
              trailing: DeskSwitch(
                value: _remember,
                label: s.staySignedIn,
                onChanged: (value) => setState(() => _remember = value),
              ),
            ),
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 14),
            DeskErrorLine(error),
          ],
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              PillButton(
                label: _submitting ? s.signingIn : s.signInButton,
                style: PillStyle.primary,
                height: 48,
                onPressed: _submitting ? null : submit,
              ),
              PillButton(
                label: s.back,
                height: 48,
                onPressed: _submitting ? null : _back,
              ),
              if (widget.onCancel case final cancel?)
                PillButton(
                  label: s.cancel,
                  style: PillStyle.ghost,
                  height: 48,
                  onPressed: cancel,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _Step { address, login }
