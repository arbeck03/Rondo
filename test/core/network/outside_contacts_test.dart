import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/network/certificate_trust.dart';
import 'package:jplayer/src/core/network/outside_contacts.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/privacy_section.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late OutsideContacts contacts;
  var now = DateTime(2026, 3, 4, 20);

  setUp(() {
    now = DateTime(2026, 3, 4, 20);
    contacts = OutsideContacts(now: () => now, saveAfter: Duration.zero)
      ..setAddresses(OutsideService.server, ['http://192.168.1.22:4533', null])
      ..setAddresses(OutsideService.lidarr, [
        'http://192.168.1.22:8686/lidarr',
      ]);
  });

  test('knows whose address it is', () {
    OutsideService? of(String url) => contacts.serviceOf(Uri.parse(url));

    expect(
      of('http://192.168.1.22:4533/rest/ping.view'),
      OutsideService.server,
    );
    expect(of('http://192.168.1.22:8686/api/v1'), OutsideService.lidarr);
    expect(of('https://api.deezer.com/search'), OutsideService.deezer);
    expect(
      of('https://cdn-images.dzcdn.net/a.jpg'),
      OutsideService.deezerFiles,
    );
    expect(
      of('https://labs.api.listenbrainz.org/x'),
      OutsideService.listenBrainz,
    );
    expect(of('https://notdeezer.com/'), isNull);
    expect(of('http://192.168.1.40:49152/desc.xml'), isNull);
  });

  test('a listener’s own server on a known host is their server', () {
    contacts.setAddresses(OutsideService.server, ['https://music.deezer.com']);

    expect(
      contacts.serviceOf(Uri.parse('https://music.deezer.com/rest')),
      OutsideService.server,
    );
  });

  test('cutting off leaves only the server', () {
    contacts.blocked = {...OutsideService.values};

    expect(
      () => contacts.check(Uri.parse('https://lrclib.net/api/get')),
      throwsA(isA<SocketException>()),
    );
    expect(
      () => contacts.check(Uri.parse('http://192.168.1.22:8686/api')),
      throwsA(isA<SocketException>()),
    );
    contacts.check(Uri.parse('http://192.168.1.22:4533/rest'));
    expect(contacts.lastOf(OutsideService.server), now);
    expect(contacts.lastOf(OutsideService.lrclib), isNull);
  });

  test('keeps the time and nothing else', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    contacts
      ..load(prefs)
      ..check(Uri.parse('https://api.deezer.com/search?q=secret'));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    final stored = prefs.getString(OutsideContacts.prefsKey)!;
    expect(jsonDecode(stored), {'deezer': now.millisecondsSinceEpoch});
    final next = OutsideContacts()..load(prefs);
    expect(next.lastOf(OutsideService.deezer), now);
  });

  test('every HTTP client is recorded and cut off', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) => request.response.close());
    final url = Uri.parse('http://127.0.0.1:${server.port}/api');
    contacts.setAddresses(OutsideService.octo, ['$url']);
    final client = TrustedCertificateHttpOverrides(
      CertificateTrust(),
      contacts: contacts,
    ).createHttpClient(null);
    addTearDown(() => client.close(force: true));

    final response = await (await client.getUrl(url)).close();
    expect(response.statusCode, 200);
    await response.drain<void>();
    expect(contacts.lastOf(OutsideService.octo), now);

    contacts.blocked = {...OutsideService.values};
    await expectLater(client.getUrl(url), throwsA(isA<SocketException>()));
  });

  test('says when an address last heard from Rondo', () async {
    final s = await S.load(const Locale('en'));
    String label(DateTime? at) => contactLabel(s, at, now: now);

    expect(label(null), 'Never');
    expect(label(now), 'Now');
    expect(label(DateTime(2026, 3, 4, 19, 48)), '12 minutes ago');
    expect(label(DateTime(2026, 3, 4, 18, 50)), '1 hour ago');
    expect(label(DateTime(2026, 3, 4, 9, 5)), '10 hours ago');
    expect(label(DateTime(2026, 3, 3, 23)), 'Yesterday');
    expect(label(DateTime(2026, 3, 1, 12)), '3 days ago');
  });
}
