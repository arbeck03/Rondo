import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/network/outside_contacts.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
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
  DateTime? lastOf(OutsideService service) => _contacts.lastOf(service);

  @override
  void dispose() {
    _contacts.removeListener(notifyListeners);
    super.dispose();
  }
}

/// Services with a setting of their own: off there is off here.
const _settings = {
  OutsideService.deezer: AppSetting.catalogDiscovery,
  OutsideService.deezerFiles: AppSetting.catalogDiscovery,
  OutsideService.lrclib: AppSetting.lrclibLyrics,
  OutsideService.fanart: AppSetting.fanartArtistBackgrounds,
};

/// What may not be spoken to: switched off in Settings › Privacy, or by the
/// setting it belongs to. Always empty on the phone, which has no such list.
final blockedServicesProvider = Provider<Set<OutsideService>>((ref) {
  final names = ref.watch(
    appSettingsProvider.select(
      (settings) => switch (settings[AppSetting.blockedServices]) {
        final String text => text,
        _ => '',
      },
    ),
  );
  return {
    for (final name in names.split(','))
      ?OutsideService.values.asNameMap()[name],
  };
});

final outsideServiceOnProvider = Provider.family<bool, OutsideService>((
  ref,
  service,
) {
  if (_settings[service] case final setting?) {
    return ref.watch(settingProvider(setting));
  }
  return !ref.watch(blockedServicesProvider).contains(service);
});

/// Switches [service] on or off.
void setOutsideService(
  WidgetRef ref,
  OutsideService service, {
  required bool on,
}) {
  final settings = ref.read(appSettingsProvider.notifier);
  if (_settings[service] case final setting?) {
    return settings.setEnabled(setting, value: on);
  }
  final blocked = {...ref.read(blockedServicesProvider)};
  if (on) {
    blocked.remove(service);
  } else {
    blocked.add(service);
  }
  settings.setValue(
    AppSetting.blockedServices,
    blocked.map((service) => service.name).join(','),
  );
}

/// Tells [OutsideContacts] which addresses are the listener's own, and which
/// to refuse. Kept alive by the desktop app.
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
    ..setAddresses(OutsideService.lidarr, [
      ref.watch(lidarrAccountProvider.select((lidarr) => lidarr.url)),
    ])
    ..setAddresses(OutsideService.listenBrainz, [
      ref.watch(listenBrainzAccountProvider.select((lb) => lb.apiUrl)),
    ]);
  final blocked = {
    for (final service in OutsideService.values)
      if (service != OutsideService.server &&
          !ref.watch(outsideServiceOnProvider(service)))
        service,
  };
  // Not while providers are being built: pages listen.
  Future.microtask(() => contacts.blocked = blocked);
});
