import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Everybody the desktop app can talk to. Settings › Privacy shows this list,
/// and [OutsideContacts] uses it to cut them off.
enum OutsideService {
  /// The music server itself; never cut off.
  server,
  listenBrainz(hosts: ['listenbrainz.org']),
  deezer(hosts: ['deezer.com']),
  lrclib(hosts: ['lrclib.net']),

  /// Next to the listener's own server.
  octo,
  lidarr,
  lastFm(hosts: ['audioscrobbler.com']),
  fanart(hosts: ['fanart.tv']),
  musicBrainz(hosts: ['musicbrainz.org']),
  coverArt(hosts: ['coverartarchive.org', 'archive.org']),
  deezerFiles(hosts: ['dzcdn.net']),
  updates(hosts: ['api.github.com']);

  const OutsideService({this.hosts = const []});

  /// Fixed hosts; their subdomains count too.
  final List<String> hosts;
}

/// Remembers when each [OutsideService] was last spoken to, only on this
/// computer and only the time, and refuses to speak to the [blocked] ones.
///
/// Every HTTP client of the app passes here (see
/// `TrustedCertificateHttpOverrides`).
class OutsideContacts extends ChangeNotifier {
  OutsideContacts({
    DateTime Function() now = DateTime.now,
    Duration saveAfter = const Duration(seconds: 20),
  }) : _now = now,
       _saveAfter = saveAfter;

  static final OutsideContacts instance = OutsideContacts();

  static const prefsKey = 'outside_contacts';

  final DateTime Function() _now;
  final Duration _saveAfter;
  final Map<OutsideService, DateTime> _last = {};
  final Map<OutsideService, Set<String>> _own = {};
  SharedPreferences? _prefs;
  Timer? _save;
  Set<OutsideService> _blocked = const {};

  /// The services switched off in Settings.
  Set<OutsideService> get blocked => _blocked;
  set blocked(Set<OutsideService> value) {
    if (setEquals(_blocked, value)) return;
    _blocked = value;
    notifyListeners();
  }

  DateTime? lastOf(OutsideService service) => _last[service];

  void load(SharedPreferences prefs) {
    _prefs = prefs;
    _last.clear();
    final stored = prefs.getString(prefsKey);
    if (stored == null) return;
    try {
      final decoded = jsonDecode(stored);
      if (decoded is! Map) return;
      for (final service in OutsideService.values) {
        final at = decoded[service.name];
        if (at is int) {
          _last[service] = DateTime.fromMillisecondsSinceEpoch(at);
        }
      }
    } on FormatException {
      return;
    }
  }

  /// The addresses of a service that has no fixed host.
  void setAddresses(OutsideService service, Iterable<String?> urls) {
    _own[service] = {
      for (final url in urls.nonNulls)
        if (Uri.tryParse(url) case final uri? when uri.host.isNotEmpty)
          _placeOf(uri),
    };
  }

  static String _placeOf(Uri uri) => '${uri.host.toLowerCase()}:${uri.port}';

  /// Whose address [uri] is; null for a place that isn't on the list, such as
  /// a speaker at home.
  OutsideService? serviceOf(Uri uri) {
    final place = _placeOf(uri);
    // The listener's own things first: one of them may be on a known host.
    for (final service in OutsideService.values) {
      if (_own[service]?.contains(place) ?? false) return service;
    }
    final host = uri.host.toLowerCase();
    for (final service in OutsideService.values) {
      for (final known in service.hosts) {
        if (host == known || host.endsWith('.$known')) return service;
      }
    }
    return null;
  }

  /// Called for every request. Throws like a missing connection for a
  /// [blocked] service.
  void check(Uri uri) {
    final service = serviceOf(uri);
    if (service == null) return;
    if (_blocked.contains(service) && service != OutsideService.server) {
      throw SocketException('Switched off in Settings', port: uri.port);
    }
    note(service);
  }

  void note(OutsideService service) {
    final now = _now();
    final last = _last[service];
    _last[service] = now;
    _save ??= Timer(_saveAfter, _persist);
    // A page of covers isn't a page of redraws.
    if (last == null || now.difference(last) > const Duration(seconds: 1)) {
      scheduleMicrotask(notifyListeners);
    }
  }

  void _persist() {
    _save = null;
    unawaited(
      _prefs?.setString(
        prefsKey,
        jsonEncode({
          for (final MapEntry(key: service, value: at) in _last.entries)
            service.name: at.millisecondsSinceEpoch,
        }),
      ),
    );
  }

  @override
  void dispose() {
    _save?.cancel();
    super.dispose();
  }
}
