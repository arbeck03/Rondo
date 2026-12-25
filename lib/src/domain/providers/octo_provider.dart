import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/core/octo/octo_relay.dart';
import 'package:jplayer/src/core/octo/octo_resolver.dart';
import 'package:jplayer/src/core/octo/track_matcher.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_credentials.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/keychain_access.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/stream_preference_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Set at build time for a local build; empty in published ones.
const _defaultOctoUrl = String.fromEnvironment('OCTO_URL');

const octoUnavailableMessage = 'Octo endpoint unavailable';
const octoPasswordMessage =
    'Octo rejected your login. Enter your server password again.';
const notStreamableMessage = 'This track is not available for streaming';

/// Something to tell the listener about Octo, shown once.
class OctoNotice {
  const OctoNotice(this.message, {this.retry});

  final String message;

  /// Offered as "Retry" beside the message.
  final void Function()? retry;
}

final octoNoticeProvider = StateProvider<OctoNotice?>((ref) => null);

typedef OctoClientFactory =
    OctoClient Function(String url, SubsonicCredentials credentials);

final octoClientFactoryProvider = Provider<OctoClientFactory>(
  (ref) =>
      (url, credentials) => OctoClient(baseUrl: url, credentials: credentials),
);

/// How the resolver spaces its requests: between one and the next, and before
/// the one retry.
final octoPacingProvider = Provider<({Duration gap, Duration retryWait})>(
  (ref) => (
    gap: const Duration(milliseconds: 350),
    retryWait: const Duration(seconds: 2),
  ),
);

enum OctoStatus {
  loading,

  /// Not offered for this account, or not ticked.
  off,
  checking,
  ready,
  unavailable,
  needsPassword,
}

class OctoState {
  const OctoState({
    this.status = OctoStatus.loading,
    this.supported = false,
    this.enabled = false,
    this.url = '',
    this.error,
  });

  final OctoStatus status;

  /// Whether the signed-in server can have the plugin at all.
  final bool supported;

  /// The checkbox, whether or not the endpoint passed its check.
  final bool enabled;
  final String url;
  final String? error;

  bool get isReady => status == OctoStatus.ready;
}

/// What plays through a checked endpoint.
class OctoSession {
  OctoSession({
    required this.client,
    required this.resolver,
    required this.relay,
  });

  final OctoClient client;
  final OctoResolver resolver;
  final OctoRelay relay;
}

/// The Octo endpoint of the signed-in account.
///
/// The address and the checkbox are plain settings; the token and salt derived
/// from the account's password are a bearer credential and stay in secure
/// storage, one entry per server and user.
class OctoNotifier extends StateNotifier<OctoState> {
  OctoNotifier(
    this._ref, {
    String? serverId,
    String? userId,
    String? accountToken,
    bool supported = false,
    bool cut = false,
  }) : _cut = cut,
       _serverId = serverId,
       _userId = userId,
       _accountToken = accountToken,
       super(OctoState(supported: supported)) {
    ready = _restore();
  }

  static String storageKey(String serverId, String userId) =>
      'octo_account:$serverId|$userId';

  static String enabledKey(String serverId, String userId) =>
      'octo_enabled.$serverId|$userId';

  static String urlKey(String serverId, String userId) =>
      'octo_url.$serverId|$userId';

  static String usernameKey(String serverId, String userId) =>
      'octo_username.$serverId|$userId';

  /// Removes everything kept for an account that is being removed.
  static Future<void> forget(
    FlutterSecureStorage storage,
    SharedPreferences prefs, {
    required String serverId,
    required String userId,
  }) async {
    await storage.delete(key: storageKey(serverId, userId));
    for (final key in [
      enabledKey(serverId, userId),
      urlKey(serverId, userId),
      usernameKey(serverId, userId),
      'octo_ids.$serverId|$userId',
    ]) {
      await prefs.remove(key);
    }
  }

  final Ref _ref;
  final String? _serverId;
  final String? _userId;
  final String? _accountToken;

  /// Outside services are cut off: what is saved stays as it is, unused.
  final bool _cut;

  /// Completes once the saved settings have been read and, when the account
  /// changed, checked again.
  late final Future<void> ready;

  OctoSession? _session;
  var _attempt = 0;

  OctoSession? get session => state.isReady ? _session : null;

  /// Ties the stored token to the account login it was made from.
  String get _source =>
      sha256.convert(utf8.encode(_accountToken ?? '')).toString();

  Future<void> _restore() async {
    final serverId = _serverId;
    final userId = _userId;
    if (!state.supported || serverId == null || userId == null) {
      _set(const OctoState(status: OctoStatus.off));
      return;
    }
    final attempt = _attempt;
    try {
      final prefs = await _ref.read(sharedPreferencesProvider.future);
      final url = prefs.getString(urlKey(serverId, userId)) ?? _defaultOctoUrl;
      final enabled =
          !_cut && (prefs.getBool(enabledKey(serverId, userId)) ?? false);
      final saved = enabled ? await _readSecret(serverId, userId) : null;
      if (!mounted || attempt != _attempt) return;
      if (!enabled) {
        _set(OctoState(status: OctoStatus.off, supported: true, url: url));
        return;
      }
      if (saved == null || saved.source != _source) {
        // A new login: derive from it and check the endpoint again.
        await save(enabled: true, url: url);
        return;
      }
      if (saved.rejected) {
        _set(_enabled(OctoStatus.needsPassword, url, octoPasswordMessage));
      } else if (saved.checkedUrl == url) {
        _open(url, saved.credentials, serverId, userId);
        _set(_enabled(OctoStatus.ready, url));
      } else {
        _set(
          _enabled(OctoStatus.unavailable, url, octoUnavailableMessage),
        );
      }
    } on Object catch (error) {
      debugPrint('[Octo] reading the settings failed: ${error.runtimeType}');
      if (mounted && attempt == _attempt) {
        _set(const OctoState(status: OctoStatus.off, supported: true));
      }
    }
  }

  /// Saves the settings and, when ticked, checks the endpoint. [password] is
  /// only needed after Octo refused the account's own login.
  Future<bool> save({
    required bool enabled,
    required String url,
    String? password,
  }) async {
    final serverId = _serverId;
    final userId = _userId;
    if (!state.supported || serverId == null || userId == null) return false;
    final attempt = ++_attempt;
    final prefs = await _ref.read(sharedPreferencesProvider.future);
    await prefs.setBool(enabledKey(serverId, userId), enabled);
    await prefs.setString(usernameKey(serverId, userId), userId);
    if (!enabled) {
      _close();
      if (mounted && attempt == _attempt) {
        _set(
          OctoState(status: OctoStatus.off, supported: true, url: state.url),
        );
      }
      return true;
    }

    final base = OctoClient.normalizeUrl(url);
    if (base == null) {
      _close();
      _set(
        _enabled(
          OctoStatus.unavailable,
          url.trim(),
          'Enter an address starting with https://',
        ),
      );
      return false;
    }
    await prefs.setString(urlKey(serverId, userId), base);

    final saved = await _readSecret(serverId, userId);
    final credentials = _credentials(userId, password, saved);
    if (credentials == null) {
      _close();
      _set(_enabled(OctoStatus.needsPassword, base, octoPasswordMessage));
      return false;
    }
    if (!mounted || attempt != _attempt) return false;
    _close();
    _set(_enabled(OctoStatus.checking, base));

    OctoError? failure;
    try {
      await _ref.read(octoClientFactoryProvider)(base, credentials).validate();
    } on OctoException catch (error) {
      failure = error.error;
    }
    if (!mounted || attempt != _attempt) return false;
    await _writeSecret(
      serverId,
      userId,
      credentials,
      checkedUrl: failure == null ? base : null,
      rejected: failure == OctoError.auth,
    );
    if (!mounted || attempt != _attempt) return false;
    switch (failure) {
      case null:
        _open(base, credentials, serverId, userId);
        _set(_enabled(OctoStatus.ready, base));
        return true;
      case OctoError.auth:
        _set(_enabled(OctoStatus.needsPassword, base, octoPasswordMessage));
      case OctoError.notFound || OctoError.unavailable:
        _set(_enabled(OctoStatus.unavailable, base, octoUnavailableMessage));
    }
    return false;
  }

  /// Forgets an address that was only tried, as if nobody had typed one.
  Future<void> discard() async {
    final serverId = _serverId;
    final userId = _userId;
    if (!state.supported || serverId == null || userId == null) return;
    _attempt++;
    _close();
    await forget(
      _ref.read(secureStorageProvider),
      await _ref.read(sharedPreferencesProvider.future),
      serverId: serverId,
      userId: userId,
    );
    if (mounted) {
      _set(const OctoState(status: OctoStatus.off, supported: true));
    }
  }

  /// Octo refused the stored login while playing: stop asking it, and say so
  /// once.
  void rejected() {
    if (!mounted || !state.isReady) return;
    _set(_enabled(OctoStatus.needsPassword, state.url, octoPasswordMessage));
    _ref.read(octoNoticeProvider.notifier).state = const OctoNotice(
      octoPasswordMessage,
    );
    _close();
    final serverId = _serverId;
    final userId = _userId;
    if (serverId == null || userId == null) return;
    unawaited(() async {
      final saved = await _readSecret(serverId, userId);
      if (saved == null) return;
      await _writeSecret(serverId, userId, saved.credentials, rejected: true);
    }());
  }

  OctoState _enabled(OctoStatus status, String url, [String? error]) =>
      OctoState(
        status: status,
        supported: true,
        enabled: true,
        url: url,
        error: error,
      );

  void _set(OctoState next) {
    if (mounted) state = next;
  }

  /// The login to use: a password just typed, else the account's own. A login
  /// Octo already refused is not tried again until the account's changes.
  SubsonicCredentials? _credentials(
    String userId,
    String? password,
    _Secret? saved,
  ) {
    if (password != null && password.isNotEmpty) {
      return SubsonicCredentials.fromPassword(
        username: userId,
        password: password,
      );
    }
    if (saved != null && saved.source == _source) {
      return saved.rejected ? null : saved.credentials;
    }
    final account = SubsonicCredentials.decode(
      username: userId,
      encodedToken: _accountToken ?? '',
    );
    if (account == null) return null;
    final plain = account.password;
    return plain == null
        ? account
        : SubsonicCredentials.fromPassword(username: userId, password: plain);
  }

  Future<_Secret?> _readSecret(String serverId, String userId) async {
    final raw = await KeychainAccess(
      _ref.read(secureStorageProvider),
    ).readSessionKey(storageKey(serverId, userId));
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return (
        credentials: SubsonicCredentials(
          username: userId,
          token: json['t'] as String,
          salt: json['s'] as String,
        ),
        source: json['source'] as String,
        checkedUrl: json['checkedUrl'] as String?,
        rejected: json['rejected'] == true,
      );
    } on Object {
      return null;
    }
  }

  Future<void> _writeSecret(
    String serverId,
    String userId,
    SubsonicCredentials credentials, {
    String? checkedUrl,
    bool rejected = false,
  }) => _ref
      .read(secureStorageProvider)
      .write(
        key: storageKey(serverId, userId),
        value: jsonEncode({
          't': credentials.token,
          's': credentials.salt,
          'source': _source,
          'checkedUrl': checkedUrl,
          'rejected': rejected,
        }),
      );

  void _open(
    String url,
    SubsonicCredentials credentials,
    String serverId,
    String userId,
  ) {
    _close();
    final client = _ref.read(octoClientFactoryProvider)(url, credentials);
    final resolver = OctoResolver(
      client: client,
      cache: OctoIdCache(scope: '$serverId|$userId'),
      gap: _ref.read(octoPacingProvider).gap,
      retryWait: _ref.read(octoPacingProvider).retryWait,
    );
    _session = OctoSession(
      client: client,
      resolver: resolver,
      relay: OctoRelay(
        // The quality chosen for the network the phone is on now.
        streamUri: (id) => client.streamUri(
          id,
          maxBitRate: _ref.read(activeStreamPreferenceProvider).maxBitRate,
        ),
        findAgain: (item, failed) => resolver.refresh(
          TrackQuery.ofItem(item),
          failed: failed,
          albumArtist: item.albumArtist,
        ),
        onFailure: _onStreamFailure,
      ),
    );
  }

  void _onStreamFailure(OctoError error, LibraryItem item) {
    if (!mounted) return;
    if (error == OctoError.auth) return rejected();
    _ref.read(octoNoticeProvider.notifier).state = OctoNotice(
      error == OctoError.notFound
          ? notStreamableMessage
          : 'Could not stream "${item.name}". Skipping.',
      retry: () => _retry(item),
    );
  }

  /// Goes back to a track that was skipped and tries its stream again.
  void _retry(LibraryItem item) {
    final session = this.session;
    if (session == null) return;
    session.relay.forgive(item.id);
    final index = _ref
        .read(playbackProvider)
        .songs
        .indexWhere((song) => song.id == item.id);
    if (index < 0) return;
    unawaited(
      _ref.read(playbackProvider.notifier).skipTo(index, autoPlay: true),
    );
  }

  void _close() {
    final session = _session;
    _session = null;
    if (session != null) unawaited(session.relay.close());
  }

  @override
  void dispose() {
    _close();
    super.dispose();
  }
}

typedef _Secret = ({
  SubsonicCredentials credentials,
  String source,
  String? checkedUrl,
  bool rejected,
});

final octoProvider = StateNotifierProvider<OctoNotifier, OctoState>((ref) {
  final user = ref.watch(currentUserProvider);
  return OctoNotifier(
    ref,
    serverId: ref.watch(currentServerIdProvider),
    userId: user?.userId,
    accountToken: user?.token,
    supported: ref.watch(currentServerTypeProvider) == ServerType.subsonic,
    cut: ref.watch(onlyMyServerProvider),
  );
});
