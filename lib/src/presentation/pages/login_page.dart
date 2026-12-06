import 'dart:async';

import 'package:collection/collection.dart';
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
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({this.addingServer = false, super.key});

  final bool addingServer;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => LoginPageState();
}

class LoginPageState extends ConsumerState<LoginPage> {
  String? error;
  final _serverUrlInputController = TextEditingController();
  final _emailInputController = TextEditingController();
  final _passwordInputController = TextEditingController();
  final _serverUrlFocusNode = FocusNode();

  String? _resolvedServerUrl;
  ServerType? _resolvedServerType;
  String? _resolvedProductName;
  bool _resolvedQuickConnect = false;
  String? _probedInput;
  int _probeGeneration = 0;
  List<ServerIdentity> _apiChoices = const [];

  ServerUrlFieldMode _mode = ServerUrlFieldMode.discovering;
  DiscoveredServer? _selectedServer;
  bool _manualEntry = false;
  bool _submitting = false;

  TextEditingController get serverUrlController => _serverUrlInputController;
  TextEditingController get loginController => _emailInputController;
  TextEditingController get passwordController => _passwordInputController;
  FocusNode get serverUrlFocusNode => _serverUrlFocusNode;
  DiscoveredServer? get selectedServer => _selectedServer;
  bool get quickConnectAvailable => _resolvedQuickConnect;
  bool get serverResolved => _resolvedServerType != null;
  ServerType? get resolvedServerType => _resolvedServerType;
  String? get serverProductName =>
      _apiChoices.firstOrNull?.productName ?? _resolvedProductName;

  void editSelectedServer() => _editSelectedServer();

  @override
  void initState() {
    super.initState();
    _serverUrlFocusNode.addListener(_onServerUrlFocusChange);
    _serverUrlInputController.addListener(_onServerUrlChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(ref.read(serverDiscoveryProvider.notifier).scan());
    });
    if (!widget.addingServer) unawaited(_prefillLastServer());
  }

  Future<void> _prefillLastServer() async {
    final url = await ref.read(lastServerUrlProvider.future);
    if (!mounted || url == null || url.isEmpty) return;
    if (_manualEntry || _serverUrlInputController.text.isNotEmpty) return;
    _serverUrlInputController.text = url;
    unawaited(_probeServer());
  }

  @override
  void dispose() {
    _serverUrlFocusNode
      ..removeListener(_onServerUrlFocusChange)
      ..dispose();
    _serverUrlInputController
      ..removeListener(_onServerUrlChanged)
      ..dispose();
    _emailInputController.dispose();
    _passwordInputController.dispose();
    super.dispose();
  }

  void _onServerUrlFocusChange() {
    if (!_serverUrlFocusNode.hasFocus) unawaited(_probeServer());
  }

  void _onServerUrlChanged() {
    final text = _serverUrlInputController.text.trim();
    if (!_manualEntry && text.isNotEmpty) _startManualEntry();
    if (_probedInput == null) return;
    if (text == _probedInput) return;
    _resetDiscoveredServer();
  }

  void _startManualEntry() {
    ref.read(serverDiscoveryProvider.notifier).cancel();
    _manualEntry = true;
    setState(() {
      _mode = ServerUrlFieldMode.manual;
      _selectedServer = null;
    });
  }

  void _onDiscoveryChanged(ServerDiscoveryState discovery) {
    if (_manualEntry) return;
    final candidate = discovery.servers.firstWhereOrNull(
      (server) => !widget.addingServer || !_isAdded(server.id),
    );
    if (candidate != null) {
      if (_selectedServer == null) _selectServer(candidate);
      return;
    }
    if (discovery.finished && _mode == ServerUrlFieldMode.discovering) {
      setState(() => _mode = ServerUrlFieldMode.manual);
    }
  }

  void _selectServer(DiscoveredServer server) {
    setState(() {
      error = null;
      _selectedServer = server;
      _mode = ServerUrlFieldMode.selected;
      _apiChoices = const [];
      _resolvedServerUrl = server.serverUrl;
      _resolvedServerType = server.serverType;
      _resolvedProductName = null;
      _resolvedQuickConnect = server.quickConnect;
    });
  }

  void _selectApi(ServerIdentity identity) {
    setState(() {
      error = null;
      _applyIdentity(identity);
    });
  }

  void _applyIdentity(ServerIdentity? identity) {
    _resolvedServerUrl = identity?.serverUrl;
    _resolvedServerType = identity?.serverType;
    _resolvedProductName = identity?.productName;
    _resolvedQuickConnect = identity?.quickConnect ?? false;
  }

  void _editSelectedServer() {
    final server = _selectedServer;
    ref.read(serverDiscoveryProvider.notifier).cancel();
    _manualEntry = true;
    _probedInput = server?.serverUrl;
    if (server != null) _serverUrlInputController.text = server.serverUrl;
    setState(() {
      _selectedServer = null;
      _mode = ServerUrlFieldMode.manual;
    });
    _serverUrlFocusNode.requestFocus();
  }

  String get _effectiveServerUrl {
    final server = _selectedServer;
    if (server != null) return server.serverUrl;
    final raw = _serverUrlInputController.text.trim();
    if (raw.isEmpty) return '';
    return _resolvedServerUrl ?? normalizeServerUrl(raw);
  }

  Future<void> _probeServer() async {
    final rawUrl = _serverUrlInputController.text.trim();
    if (rawUrl.isEmpty) {
      _resetDiscoveredServer();
      return;
    }
    if (rawUrl == _probedInput) return;

    final generation = ++_probeGeneration;
    _probedInput = rawUrl;
    if (_resolvedServerType != null) {
      setState(() {
        _apiChoices = const [];
        _applyIdentity(null);
      });
    }

    final result = await ref.read(serverProbeServiceProvider).discover(rawUrl);
    if (!mounted || generation != _probeGeneration) return;

    setState(() {
      _apiChoices = result == null || result.alternateApis.isEmpty
          ? const []
          : [result, ...result.alternateApis];
      _applyIdentity(result);
    });
  }

  void _resetDiscoveredServer() {
    _probeGeneration++;
    _probedInput = null;
    if (_resolvedServerType == null) return;
    setState(() {
      _apiChoices = const [];
      _applyIdentity(null);
    });
  }

  Future<void> signInWithQuickConnect() async {
    if (error != null) setState(() => error = null);

    final serverUrl = _effectiveServerUrl;
    if (serverUrl.isEmpty) {
      setState(() => error = S.of(context).serverUrlRequired);
      return;
    }

    final auth = ref.read(authProvider.notifier);
    final request = await auth.beginQuickConnect(
      serverUrl,
      serverType: _resolvedServerType,
    );
    if (!mounted) return;
    if (request == null) {
      setState(() => error = AuthNotifier.quickConnectUnavailableError);
      return;
    }

    final result = await showAdaptiveDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => QuickConnectDialog(code: request.code),
    );
    if (!mounted) return;
    if (result == null || result == AuthNotifier.quickConnectCancelled) return;
    setState(() => error = result);
  }

  Future<void> signIn({bool promptForCertificate = true}) async {
    setState(() {
      error = null;
      _submitting = true;
    });

    final credentials = UserCredentials(
      username: _emailInputController.text.trim(),
      pw: _passwordInputController.text.trim(),
      serverUrl: _effectiveServerUrl,
    );
    if (credentials.serverUrl.isEmpty || credentials.username.isEmpty) {
      setState(() {
        error = S.of(context).serverUrlAndLoginRequired;
        _submitting = false;
      });
      return;
    }

    final serverUri = Uri.tryParse(credentials.serverUrl);
    if (serverUri == null || !serverUri.isAbsolute || serverUri.host.isEmpty) {
      setState(() {
        error = S.of(context).serverUrlInvalid;
        _submitting = false;
      });
      return;
    }
    final resp = await ref
        .read(authProvider.notifier)
        .login(
          credentials,
          serverType: _resolvedServerType,
        );
    if (!mounted) return;
    if (resp == null) {
      setState(() => _submitting = false);
      if (widget.addingServer) context.go('/');
      return;
    }

    if (promptForCertificate && await _trustServerCertificate(serverUri.host)) {
      if (!mounted) return;
      await _reprobeServer();
      if (!mounted) return;
      await signIn(promptForCertificate: false);
      return;
    }
    if (!mounted) return;

    setState(() {
      error = resp;
      _submitting = false;
    });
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

  Future<void> _reprobeServer() async {
    _probedInput = null;
    await _probeServer();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(serverDiscoveryProvider, (_, next) => _onDiscoveryChanged(next));
    return Scaffold(body: _form());
  }

  Widget _form() {
    final s = S.of(context);
    final p = AppPalette.from(context);
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(p, s),
                _serverURLField(),
                _loginField(),
                _passwordField(),
                if (error case final message?)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: _errorText(message),
                  ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                  child: PrimaryButton(
                    label: s.signIn,
                    busy: _submitting,
                    onPressed: _submitting ? null : signIn,
                  ),
                ),
                if (widget.addingServer)
                  Center(
                    child: TextButton(
                      onPressed: context.pop,
                      child: Text(s.cancel),
                    ),
                  )
                else ...[
                  ?_savedServers(),
                  const SizedBox(height: 32),
                  ColorThemePicker(
                    label: s.pickYourColors,
                    centered: true,
                    scrollable: DeviceType.fromScreenSize(
                      MediaQuery.sizeOf(context),
                    ).isMobile,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(AppPalette p, S s) => SizedBox(
    height: 250,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const RondoLogoTile(),
          const SizedBox(height: 16),
          Text(
            s.signInToRondo,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.26,
              height: 1.25,
              color: p.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            s.signInSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.45,
              color: p.muted,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _fieldBlock(Widget child) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
    child: child,
  );

  bool _isAdded(String? serverId) => ref
      .read(accountsProvider)
      .any((account) => account.serverId == serverId && !account.needsReauth);

  Widget? _savedServers() {
    if (ref.watch(accountsProvider).isEmpty) return null;
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: ServerAccountList(
        removable: false,
        showAdd: false,
        onSelect: _useSavedServer,
      ),
    );
  }

  void _useSavedServer(ServerAccount account) {
    if (!account.needsReauth) {
      unawaited(ref.read(authProvider.notifier).switchTo(account.serverId));
      return;
    }
    _startManualEntry();
    _serverUrlInputController.text = account.url;
    _emailInputController.text = account.userName ?? '';
    _passwordInputController.clear();
    unawaited(_probeServer());
  }

  Widget _errorText(String message) => Semantics(
    liveRegion: true,
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: RondoText.caption.copyWith(
        color: AppPalette.from(context).error,
      ),
    ),
  );

  Widget _serverURLField() {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final found = _serverFoundLabel(s);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _fieldBlock(
          ServerUrlField(
            mode: _mode,
            controller: _serverUrlInputController,
            focusNode: _serverUrlFocusNode,
            servers: ref.watch(serverDiscoveryProvider).servers,
            scanning: ref.watch(serverDiscoveryProvider).scanning,
            selected: _selectedServer,
            onEdit: _editSelectedServer,
            onSelect: _selectServer,
            suffixIcon: _serverUrlSuffixIcon(),
          ),
        ),
        if (found != null || _resolvedQuickConnect)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
            child: Row(
              children: [
                if (found != null)
                  Expanded(
                    child: Text(
                      found,
                      style: RondoText.caption.copyWith(color: p.accent),
                    ),
                  ),
                if (_resolvedQuickConnect) _quickConnectButton(),
              ],
            ),
          ),
        ?_apiSelector(),
      ],
    );
  }

  String? _serverFoundLabel(S s) {
    final type = _resolvedServerType;
    if (type == null) return null;
    return s.serverFound(serverProductName ?? type.label);
  }

  Widget? _apiSelector() {
    if (_apiChoices.length < 2) return null;

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: ServerApiSelector(
        choices: _apiChoices,
        selectedUrl: _resolvedServerUrl,
        onSelect: _selectApi,
      ),
    );
  }

  Widget? _serverUrlSuffixIcon() => (_resolvedServerType != null)
      ? Icon(
          Icons.check_circle,
          color: AppPalette.from(context).accent,
          size: 22,
        )
      : null;

  Widget _loginField() => _fieldBlock(
    RondoTextField(
      label: S.of(context).login,
      keyboardType: TextInputType.text,
      controller: _emailInputController,
      textInputAction: TextInputAction.next,
    ),
  );

  Widget _passwordField() => _fieldBlock(
    RondoTextField(
      label: S.of(context).password,
      controller: _passwordInputController,
      obscureText: true,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) {
        if (!_submitting) unawaited(signIn());
      },
    ),
  );

  Widget _quickConnectButton() => TextButton(
    onPressed: signInWithQuickConnect,
    style: TextButton.styleFrom(
      minimumSize: const Size(44, 26),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      foregroundColor: AppPalette.from(context).accent,
      textStyle: RondoText.caption.copyWith(fontWeight: FontWeight.w700),
    ),
    child: Text(S.of(context).quickConnect),
  );
}
