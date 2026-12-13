import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/shared_preferences_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';

/// Servers signed in with "Remember this server on this computer" off. Rondo
/// logs out of them when it quits.
class ForgetServers {
  const ForgetServers._(this._ref);

  factory ForgetServers.of(WidgetRef ref) => ForgetServers._(ref.read);

  final T Function<T>(ProviderListenable<T>) _ref;

  static const _key = 'desktop_forget_servers';

  Future<void> set(String serverId, {required bool forget}) async {
    final prefs = await _ref(sharedPreferencesProvider.future);
    final ids = {...?prefs.getStringList(_key)};
    forget ? ids.add(serverId) : ids.remove(serverId);
    await prefs.setStringList(_key, ids.toList());
  }

  /// Logs out of every server marked to be forgotten.
  Future<void> forgetAll() async {
    final prefs = await _ref(sharedPreferencesProvider.future);
    final ids = prefs.getStringList(_key) ?? const [];
    if (ids.isEmpty) return;
    final auth = _ref(authProvider.notifier);
    for (final id in ids) {
      await auth.removeAccount(id);
    }
    await prefs.remove(_key);
  }
}
