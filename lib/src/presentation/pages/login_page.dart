import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/server_probe_service.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/domain/providers/discovered_servers_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/setup/no_server_page.dart';
import 'package:jplayer/src/presentation/pages/setup/setup_parts.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';

enum _Step { welcome, address, signIn }

/// Setup until the sign-in: the welcome, the server's address and the account
/// (`Welcome`, `Address`, `AddressError`, `SignIn`, `SignInError`). The steps
/// after that are on the library page, which needs a session.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({this.addingServer = false, super.key});

  final bool addingServer;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  static const _demoUrl = 'https://demo.navidrome.org';
  static const _demoLogin = 'demo';

  final _url = TextEditingController();
  final _user = TextEditingController();
  final _password = TextEditingController();

  late _Step _step =
      widget.addingServer || ref.read(accountsProvider).isNotEmpty
      ? _Step.address
      : _Step.welcome;

  /// What answered at the address; null when nothing was recognised and the
  /// listener goes on anyway.
  ServerIdentity? _server;
  List<ServerIdentity> _apiChoices = const [];

  bool _probing = false;
  int _generation = 0;
  String? _addressError;

  /// The address may be right all the same.
  bool _unanswered = false;

  bool _submitting = false;
  String? _userError;
  String? _signInError;

  @override
  void initState() {
    super.initState();
    if (_step == _Step.address) _scan();
    if (!widget.addingServer) unawaited(_prefillLastServer());
  }

  Future<void> _prefillLastServer() async {
    final url = await ref.read(lastServerUrlProvider.future);
    if (!mounted || url == null || _url.text.isNotEmpty) return;
    _url.text = url;
  }

  @override
  void dispose() {
    _url.dispose();
    _user.dispose();
    _password.dispose();
    super.dispose();
  }

  void _scan() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) unawaited(ref.read(serverDiscoveryProvider.notifier).scan());
  });

  void _go(_Step step) {
    FocusScope.of(context).unfocus();
    _generation++;
    if (step == _Step.address && _step == _Step.welcome) _scan();
    setState(() {
      _step = step;
      _probing = false;
      _addressError = null;
      _unanswered = false;
      _userError = null;
      _signInError = null;
    });
  }

  /// The step before this one; null when there is none here.
  VoidCallback? get _back => switch (_step) {
    _Step.welcome => null,
    _Step.address when widget.addingServer => () => context.pop(),
    _Step.address => () => _go(_Step.welcome),
    _Step.signIn => () => _go(_Step.address),
  };

  String get _serverUrl =>
      _server?.serverUrl ?? normalizeServerUrl(_url.text.trim());

  /// Octo only runs next to servers that speak Subsonic.
  int get _steps =>
      _server == null || _server!.serverType == ServerType.subsonic ? 4 : 3;

  // The address.

  /// "192.168.1" and the like: no server can be there.
  static bool _isComplete(String address) {
    if (address.isEmpty || address.contains(RegExp(r'\s'))) return false;
    final uri = Uri.tryParse(normalizeServerUrl(address));
    if (uri == null || uri.host.isEmpty || uri.host.endsWith('.')) return false;
    final numbers = RegExp(r'^[\d.]+$').hasMatch(uri.host);
    return !numbers || RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(uri.host);
  }

  Future<void> _continueWithAddress({bool askCertificate = true}) async {
    final address = _url.text.trim();
    FocusScope.of(context).unfocus();
    if (!_isComplete(address)) {
      setState(() {
        _addressError = S.of(context).addressIncomplete;
        _unanswered = false;
      });
      return;
    }
    final generation = ++_generation;
    ref.read(serverDiscoveryProvider.notifier).cancel();
    setState(() {
      _probing = true;
      _addressError = null;
      _unanswered = false;
    });
    final found = await ref.read(serverProbeServiceProvider).discover(address);
    if (!mounted || generation != _generation) return;
    if (found != null) {
      _use(found, choices: [found, ...found.alternateApis]);
      return;
    }
    final host = Uri.parse(normalizeServerUrl(address)).host;
    if (askCertificate && await _trustServerCertificate(host)) {
      if (mounted) await _continueWithAddress(askCertificate: false);
      return;
    }
    if (!mounted) return;
    setState(() {
      _probing = false;
      _addressError = S.of(context).nothingAnsweredHere;
      _unanswered = true;
    });
  }

  void _use(ServerIdentity server, {List<ServerIdentity> choices = const []}) {
    ref.read(serverDiscoveryProvider.notifier).cancel();
    _go(_Step.signIn);
    setState(() {
      _server = server;
      _apiChoices = choices.length > 1 ? choices : const [];
    });
  }

  void _useFound(DiscoveredServer server) {
    _url.text = server.serverUrl;
    _use(
      ServerIdentity(
        serverUrl: server.serverUrl,
        serverType: server.serverType,
        name: server.name,
        quickConnect: server.quickConnect,
      ),
    );
  }

  void _goOnAnyway() {
    _go(_Step.signIn);
    setState(() {
      _server = null;
      _apiChoices = const [];
    });
  }

  void _useSaved(ServerAccount account) {
    if (!account.needsReauth) {
      unawaited(ref.read(authProvider.notifier).switchTo(account.serverId));
      return;
    }
    _url.text = account.url;
    _user.text = account.userName ?? '';
    _password.clear();
    unawaited(_continueWithAddress());
  }

  Future<bool> _trustServerCertificate(String host) async {
    final trust = ref.read(certificateTrustProvider);
    final certificate = trust.rejectedFor(host);
    if (certificate == null) return false;

    final confirmed = await showAppDialog<bool>(
      context,
      builder: (context) => CertificateTrustDialog(certificate: certificate),
    );
    if (confirmed ?? false) {
      await trust.trust(certificate);
      return true;
    }
    return false;
  }

  // The account.

  /// Signs in with [attempt] and, for a server that is new here, lets the
  /// library page show the steps that follow.
  Future<String?> _enter(
    String url,
    Future<String?> Function() attempt, {
    bool setup = true,
  }) async {
    final underWay = ref.read(setupUnderWayProvider.notifier);
    final known = ref
        .read(accountsProvider)
        .any((account) => account.url == url && account.libraryId != null);
    // Before the attempt: the router looks at it as soon as it succeeds.
    underWay.state = setup && !known;
    final error = await attempt();
    if (error != null) underWay.state = false;
    return error;
  }

  Future<void> _signIn({bool askCertificate = true}) async {
    final s = S.of(context);
    final user = _user.text.trim();
    if (user.isEmpty) {
      setState(() {
        _userError = s.userNameNeeded;
        _signInError = null;
      });
      return;
    }
    setState(() {
      _userError = null;
      _signInError = null;
      _submitting = true;
    });
    final url = _serverUrl;
    final error = await _enter(
      url,
      () => ref
          .read(authProvider.notifier)
          .login(
            UserCredentials(
              username: user,
              pw: _password.text.trim(),
              serverUrl: url,
            ),
            serverType: _server?.serverType,
          ),
    );
    if (!mounted) return;
    if (error == null) {
      setState(() => _submitting = false);
      if (widget.addingServer) context.go('/');
      return;
    }
    if (askCertificate &&
        await _trustServerCertificate(Uri.tryParse(url)?.host ?? '')) {
      if (!mounted) return;
      // Only now can the server say what it is.
      final found = await ref
          .read(serverProbeServiceProvider)
          .discover(_url.text.trim());
      if (!mounted) return;
      setState(() => _server = found ?? _server);
      await _signIn(askCertificate: false);
      return;
    }
    if (!mounted) return;
    setState(() {
      _signInError = error;
      _submitting = false;
    });
  }

  Future<void> _signInWithQuickConnect() async {
    setState(() => _signInError = null);
    final url = _serverUrl;
    final auth = ref.read(authProvider.notifier);
    final request = await auth.beginQuickConnect(
      url,
      serverType: _server?.serverType,
    );
    if (!mounted) return;
    if (request == null) {
      setState(() => _signInError = AuthNotifier.quickConnectUnavailableError);
      return;
    }
    final error = await _enter(url, () async {
      final result = await showAdaptiveDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (context) => QuickConnectDialog(code: request.code),
      );
      return result;
    });
    if (!mounted || error == null) return;
    if (error == AuthNotifier.quickConnectCancelled) return;
    setState(() => _signInError = error);
  }

  Future<void> _openNoServer() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NoServerPage(
          onDemo: () => _enter(
            _demoUrl,
            () => ref
                .read(authProvider.notifier)
                .login(
                  UserCredentials(
                    username: _demoLogin,
                    pw: _demoLogin,
                    serverUrl: _demoUrl,
                  ),
                  serverType: ServerType.subsonic,
                ),
            // It has one library, and no Octo.
            setup: false,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Kept for as long as the page is: the search goes on between the steps.
    ref.watch(serverDiscoveryProvider);
    final back = _back;
    return PopScope(
      canPop: _step == _Step.welcome || _step == _Step.address && back == null
          ? true
          : widget.addingServer && _step == _Step.address,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) back?.call();
      },
      child: switch (_step) {
        _Step.welcome => _Welcome(
          onConnect: () => _go(_Step.address),
          onNoServer: () => unawaited(_openNoServer()),
        ),
        _Step.address => _address(),
        _Step.signIn => _account(),
      },
    );
  }

  Widget _address() {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final discovery = ref.watch(serverDiscoveryProvider);
    final accounts = ref.watch(accountsProvider);
    final failed = _addressError != null;
    final servers = failed
        ? const <DiscoveredServer>[]
        : [
            for (final server in discovery.servers)
              if (!widget.addingServer || !_isAdded(server.id)) server,
          ];
    final saved = widget.addingServer ? const <ServerAccount>[] : accounts;
    void submit() => unawaited(_continueWithAddress());
    final label = failed ? s.tryAgain : s.continueLabel;

    return SetupStep(
      key: const ValueKey(_Step.address),
      step: 1,
      steps: 4,
      title: s.whereMusicLives,
      subtitle: s.looksAroundWifi,
      onBack: _back,
      actions: [
        if (servers.isEmpty)
          PrimaryButton(
            label: label,
            height: 56,
            busy: _probing,
            onPressed: _probing ? null : submit,
          )
        else
          SecondaryButton(
            label: label,
            height: 56,
            expand: true,
            busy: _probing,
            onPressed: _probing ? null : submit,
          ),
        if (_unanswered)
          Center(
            child: TextAction(
              label: s.goOnAnyway,
              color: p.text,
              onPressed: _goOnAnyway,
            ),
          ),
      ],
      children: [
        for (final (index, server) in servers.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SetupCard(
              icon: RondoIcons.server,
              title: server.name,
              text: server.serverUrl.replaceFirst(RegExp('^https?://'), ''),
              trailing: index == 0
                  ? PrimaryButton(
                      label: s.use,
                      expand: false,
                      height: 42,
                      onPressed: () => _useFound(server),
                    )
                  : SecondaryButton(
                      label: s.use,
                      height: 42,
                      onPressed: () => _useFound(server),
                    ),
            ),
          ),
        if (discovery.scanning && !failed)
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 8, 2, 26),
            child: Row(
              spacing: 12,
              children: [
                const WaitingRing(size: 24),
                Expanded(
                  child: Text(
                    s.stillLooking,
                    style: RondoText.label.copyWith(
                      color: p.muted,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          )
        else if (servers.isNotEmpty)
          const SizedBox(height: 18),
        RondoTextField(
          label: servers.isEmpty && !discovery.scanning || failed
              ? s.address
              : s.orTypeAddress,
          controller: _url,
          hint: 'music.example.com',
          error: _addressError,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.url],
          onChanged: (_) {
            if (_addressError == null) return;
            setState(() {
              _addressError = null;
              _unanswered = false;
            });
          },
          onSubmitted: (_) {
            if (!_probing) submit();
          },
        ),
        if (failed) ...[
          const SizedBox(height: 22),
          Text(
            s.stillNothing,
            style: RondoText.rowTitle.copyWith(color: p.text),
          ),
          SetupTip(icon: RondoIcons.wifi, text: s.tipSameWifi),
          SetupTip(icon: RondoIcons.server, text: s.tipOpenInBrowser),
          SetupTip(icon: RondoIcons.lock, text: s.tipHttpAndHttps),
        ] else if (saved.isNotEmpty) ...[
          const SizedBox(height: 26),
          Text(
            s.savedServers,
            style: RondoText.rowTitle.copyWith(color: p.text),
          ),
          const SizedBox(height: 4),
          for (final account in saved)
            ServerAccountRow(
              account: account,
              active: account.serverId == ref.watch(currentServerIdProvider),
              horizontalPadding: 0,
              onTap: () => _useSaved(account),
            ),
        ],
      ],
    );
  }

  bool _isAdded(String? serverId) => ref
      .read(accountsProvider)
      .any((account) => account.serverId == serverId && !account.needsReauth);

  Widget _account() {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final server = _server;
    final host = Uri.tryParse(_serverUrl)?.host ?? _serverUrl;
    final name =
        server?.productName ?? server?.name ?? server?.serverType.label;
    final refused = _signInError == AuthNotifier.invalidCredentialsError;
    final note = RondoText.label.copyWith(
      color: p.muted,
      fontWeight: FontWeight.w400,
      height: 1.5,
    );

    return SetupStep(
      key: const ValueKey(_Step.signIn),
      step: 2,
      steps: _steps,
      title: s.whosListening,
      subtitle: name == null || name == host ? host : s.atHost(name, host),
      onBack: _back,
      actions: [
        PrimaryButton(
          label: s.signIn,
          height: 56,
          busy: _submitting,
          onPressed: _submitting ? null : () => unawaited(_signIn()),
        ),
        if (server?.quickConnect ?? false)
          Center(
            child: TextAction(
              label: s.quickConnect,
              color: p.text,
              onPressed: () => unawaited(_signInWithQuickConnect()),
            ),
          ),
      ],
      children: [
        if (_apiChoices.isNotEmpty) ...[
          ServerApiSelector(
            choices: _apiChoices,
            selectedUrl: server?.serverUrl,
            onSelect: (choice) => setState(() => _server = choice),
          ),
          const SizedBox(height: 18),
        ],
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RondoTextField(
                label: s.userName,
                controller: _user,
                error: _userError,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
              ),
              const SizedBox(height: 18),
              RondoPasswordField(
                label: s.password,
                controller: _password,
                error: refused ? s.passwordRefused : null,
                onSubmitted: (_) {
                  if (!_submitting) unawaited(_signIn());
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_signInError case final error? when !refused)
          Semantics(
            liveRegion: true,
            child: Text(error, style: note.copyWith(color: p.error)),
          )
        else
          Text(
            refused
                ? s.passwordForgotten
                : (!kIsWeb && Platform.isIOS)
                ? 'Kept in iOS Keychain and sent only to your server.'
                : s.passwordKept,
            style: note,
          ),
      ],
    );
  }
}

/// The first screen (`Welcome`).
class _Welcome extends StatelessWidget {
  const _Welcome({required this.onConnect, required this.onNoServer});

  final VoidCallback onConnect;
  final VoidCallback onNoServer;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            left: -90,
            top: -60,
            child: ExcludeSemantics(
              child: RondoMark(size: 560, color: p.surface, dot: p.accent),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 44),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 68).clamp(
                      0,
                      double.infinity,
                    ),
                    maxWidth: 480,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          s.welcomeTitle,
                          // Very large already.
                          textScaler: MediaQuery.textScalerOf(
                            context,
                          ).clamp(maxScaleFactor: 1.15),
                          style: RondoText.welcomeTitle.copyWith(color: p.text),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        s.welcomeText,
                        style: RondoText.body.copyWith(
                          fontSize: 18,
                          color: p.muted,
                        ),
                      ),
                      const SizedBox(height: 30),
                      PrimaryButton(
                        label: s.connectMyServer,
                        height: 56,
                        onPressed: onConnect,
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: TextAction(
                          label: s.noServerYet,
                          color: p.text,
                          onPressed: onNoServer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
