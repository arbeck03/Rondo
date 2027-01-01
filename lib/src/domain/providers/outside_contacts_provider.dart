import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/network/outside_contacts.dart';
import 'package:jplayer/src/core/update/app_update.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/domain/providers/share_provider.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';

final outsideContactsProvider = ChangeNotifierProvider<OutsideContacts>(
  (ref) => _Shared(OutsideContacts.instance),
);

/// The one instance outlives every container, so that a container going away
/// doesn't dispose it.
class _Shared extends OutsideContacts {
  _Shared(this._contacts) {
    _contacts.addListener(notifyListeners);
  }

  final OutsideContacts _contacts;

  @override
  bool get cut => _contacts.cut;

  @override
  DateTime? lastOf(OutsideService service) => _contacts.lastOf(service);

  @override
  OutsideService? serviceOf(Uri uri) => _contacts.serviceOf(uri);

  @override
  void dispose() {
    _contacts.removeListener(notifyListeners);
    super.dispose();
  }
}

/// Tells [OutsideContacts] which addresses are the listener's own, and
/// whether to cut the rest off. Kept alive by the app.
final outsideHostsProvider = Provider<void>((ref) {
  final contacts = OutsideContacts.instance
    ..setAddresses(OutsideService.server, [
      ref.watch(baseUrlProvider),
      ...?ref.watch(serverAddressesProvider)?.candidates,
      for (final account in ref.watch(accountsProvider)) ...[
        account.url,
        account.remoteUrl,
        account.relayUrl,
      ],
    ])
    ..setAddresses(OutsideService.octo, [
      ref.watch(octoProvider.select((octo) => octo.url)),
    ])
    ..setAddresses(OutsideService.share, [ref.watch(shareUrlProvider)])
    ..setAddresses(OutsideService.lidarr, [
      ref.watch(lidarrAccountProvider.select((lidarr) => lidarr.url)),
    ])
    ..setAddresses(OutsideService.listenBrainz, [
      ref.watch(listenBrainzAccountProvider.select((lb) => lb.apiUrl)),
    ])
    ..setAddresses(OutsideService.updates, [appUpdateUrl]);
  final cut = ref.watch(onlyMyServerProvider);
  // Not while providers are being built: pages listen.
  Future.microtask(() {
    contacts.cut = cut;
    unawaited(ref.read(appUpdateProvider.notifier).pause(paused: cut));
  });
});
