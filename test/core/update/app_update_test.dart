import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/update/app_release.dart';
import 'package:jplayer/src/core/update/app_update.dart';
import 'package:jplayer/src/core/update/update_platform.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _url = 'https://downloads.example.org/rondo/update.json';

class _Server implements HttpClientAdapter {
  Map<String, Object?>? announcement;
  List<int> apk = utf8.encode('a new version');
  bool offline = false;
  final requests = <Uri>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.uri);
    if (offline) throw const SocketException('offline');
    if (options.uri.path.endsWith('.apk')) {
      return ResponseBody.fromBytes(Uint8List.fromList(apk), 200);
    }
    final body = announcement;
    return body == null
        ? ResponseBody.fromString('', 404)
        : ResponseBody.fromString(jsonEncode(body), 200);
  }

  @override
  void close({bool force = false}) {}
}

class _Platform extends UpdatePlatform {
  Uri? scheduled;
  final asked = <bool>[];
  final seenIds = <String>[];
  final installed = <String>[];
  UpdateLaunch? launch;
  late VoidCallback launched;
  late VoidCallback announced;
  late void Function(String, {required bool cancelled}) installFailed;

  @override
  bool get supported => true;

  @override
  void listen({
    required VoidCallback onLaunched,
    required VoidCallback onAnnounced,
    required void Function(String message, {required bool cancelled})
    onInstallFailed,
  }) {
    launched = onLaunched;
    announced = onAnnounced;
    installFailed = onInstallFailed;
  }

  @override
  Future<void> schedule(Uri? url) async => scheduled = url;

  @override
  Future<void> askPermission({bool again = false}) async => asked.add(again);

  @override
  Future<UpdateLaunch?> takeLaunch() async {
    final taken = launch;
    launch = null;
    return taken;
  }

  @override
  Future<void> seen(String id) async => seenIds.add(id);

  @override
  Future<void> install(String path) async =>
      installed.add(File(path).readAsStringSync());
}

void main() {
  late _Server server;
  late _Platform platform;
  late Directory cache;

  Map<String, Object?> announce({int versionCode = 2320, String id = 'a'}) => {
    'id': id,
    'version': '1.3.0',
    'versionCode': versionCode,
    'file': 'rondo-1.3.0-arm64.apk',
    'size': server.apk.length,
    'sha256': sha256.convert(server.apk).toString(),
    'notes': ['Updates inside the app'],
  };

  AppUpdateNotifier create({String url = _url}) {
    final updates = AppUpdateNotifier(
      url: url,
      dio: Dio()..httpClientAdapter = server,
      platform: platform,
      versionCode: 2314,
      cacheDirectory: () async => cache,
    );
    addTearDown(updates.dispose);
    return updates;
  }

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    server = _Server();
    platform = _Platform();
    cache = Directory.systemTemp.createTempSync('app_update');
    addTearDown(() => cache.deleteSync(recursive: true));
  });

  test('a build without an address never checks', () async {
    final updates = create(url: '');
    await updates.start(onLaunch: (_) {});
    await updates.check();
    expect(updates.state.enabled, isFalse);
    expect(server.requests, isEmpty);
    expect(platform.scheduled, isNull);
    expect(platform.asked, isEmpty);
  });

  test('start schedules the background check and finds the version', () async {
    server.announcement = announce();
    final updates = create();
    await updates.start(onLaunch: (_) {});
    expect(platform.scheduled, Uri.parse(_url));
    expect(platform.asked, [false]);
    expect(updates.state.phase, UpdatePhase.available);
    expect(updates.state.showBanner, isTrue);
    expect(
      updates.state.release!.url,
      Uri.parse('https://downloads.example.org/rondo/rondo-1.3.0-arm64.apk'),
    );
  });

  test('the installed, an older or no version is up to date', () async {
    final updates = create();
    for (final announcement in [
      announce(versionCode: 2314),
      announce(versionCode: 2309),
      null,
    ]) {
      server.announcement = announcement;
      await updates.check();
      expect(updates.state.phase, UpdatePhase.upToDate);
      expect(updates.state.showBanner, isFalse);
    }
  });

  test('a withdrawn announcement takes the banner away', () async {
    server.announcement = announce();
    final updates = create();
    await updates.check();
    server.announcement = null;
    await updates.check();
    expect(updates.state.release, isNull);
  });

  test('offline keeps the version found before', () async {
    server.announcement = announce();
    final updates = create();
    await updates.check();
    server.offline = true;
    await updates.check();
    expect(updates.state.phase, UpdatePhase.available);
    expect(updates.state.error, isNotNull);
  });

  test('a dismissed banner returns with the next announcement', () async {
    server.announcement = announce();
    final updates = create();
    await updates.check();
    await updates.dismiss();
    expect(updates.state.showBanner, isFalse);
    expect(platform.seenIds, ['a']);

    final later = create();
    await later.start(onLaunch: (_) {});
    expect(later.state.showBanner, isFalse);
    server.announcement = announce(id: 'b');
    await later.check();
    expect(later.state.showBanner, isTrue);
  });

  test('turning notifications off stops the background check', () async {
    final updates = create();
    await updates.start(onLaunch: (_) {});
    await updates.setNotify(notify: false);
    expect(platform.scheduled, isNull);

    final later = create();
    await later.start(onLaunch: (_) {});
    expect(later.state.notify, isFalse);
    expect(platform.scheduled, isNull);
    expect(platform.asked, [false]);
    await later.setNotify(notify: true);
    expect(platform.scheduled, Uri.parse(_url));
    expect(platform.asked, [false, true]);
  });

  test('a tapped notification is passed on once, also while open', () async {
    server.announcement = announce();
    platform.launch = UpdateLaunch.install;
    final launches = <UpdateLaunch>[];
    final updates = create();
    await updates.start(onLaunch: launches.add);
    expect(launches, [UpdateLaunch.install]);
    platform
      ..launch = UpdateLaunch.show
      ..launched();
    await pumpEventQueue();
    expect(launches, [UpdateLaunch.install, UpdateLaunch.show]);
  });

  test('install downloads, checks and hands over the APK', () async {
    server.announcement = announce();
    final updates = create();
    await updates.start(onLaunch: (_) {});
    final progress = <double>[];
    updates.addListener((state) => progress.add(state.progress));
    await updates.install();
    expect(platform.installed, ['a new version']);
    expect(updates.state.phase, UpdatePhase.installing);
    expect(progress, contains(1));

    // Cancelled in Android's dialog: the APK is kept for the next try.
    platform.installFailed('aborted', cancelled: true);
    expect(updates.state.phase, UpdatePhase.available);
    expect(updates.state.error, isNull);
    final before = server.requests.length;
    await updates.install();
    expect(platform.installed, hasLength(2));
    expect(server.requests, hasLength(before));

    platform.installFailed('No space', cancelled: false);
    expect(updates.state.error, 'No space');
  });

  test('a damaged download is never installed', () async {
    server.announcement = announce();
    server.apk = utf8.encode('not the version');
    final updates = create();
    await updates.check();
    await updates.install();
    expect(platform.installed, isEmpty);
    expect(updates.state.phase, UpdatePhase.available);
    expect(updates.state.error, contains('damaged'));
  });

  test('a failed download can be tried again', () async {
    server.announcement = announce();
    final updates = create();
    await updates.check();
    server.offline = true;
    await updates.install();
    expect(updates.state.error, contains('connection'));
    server.offline = false;
    await updates.install();
    expect(platform.installed, hasLength(1));
  });

  test('the APK must sit next to the announcement', () {
    for (final file in ['https://other.example/x.apk', '../x.apk', 'x.zip']) {
      expect(
        () => AppRelease.fromJson(
          {...announce(), 'file': file},
          source: Uri.parse(_url),
        ),
        throwsFormatException,
      );
    }
  });
}
