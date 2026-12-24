import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_credentials.dart';
import 'package:jplayer/src/data/sound/sound_client.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/sound_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/network_type_provider.dart';

import '../../core/drift/sound_file.dart';

/// The sound service as the contract describes it.
class _Service implements HttpClientAdapter {
  Uint8List? file;
  String etag = '"1"';
  int? status;
  String? page;
  final asked = <RequestOptions>[];
  int sent = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    asked.add(options);
    if (status case final status?) {
      return ResponseBody.fromString(page ?? '{}', status);
    }
    if (file == null) return ResponseBody.fromString('not found', 404);
    if (options.uri.path.endsWith('/info')) {
      return ResponseBody.fromString(
        page ??
            jsonEncode({
              'format': 1,
              'projection': 'a1b2c3d4',
              'size': file!.length,
              'etag': etag,
            }),
        200,
      );
    }
    if (options.headers['If-None-Match'] == etag) {
      return ResponseBody.fromString('', 304);
    }
    sent++;
    return ResponseBody.fromBytes(
      file!,
      200,
      headers: {
        'etag': [etag],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Network extends StateNotifier<NetworkType>
    implements NetworkTypeNotifier {
  _Network(super.state);

  @override
  Future<void> get ready async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Service service;
  late Directory folder;
  late DateTime now;
  late ProviderContainer container;
  late NetworkType network;

  ProviderContainer make({bool offline = false}) {
    final dio = Dio()..httpClientAdapter = service;
    return ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => now),
        currentServerIdProvider.overrideWith((_) => 'https://music.test/nd'),
        recommendationsDirectoryProvider.overrideWithValue(
          Future.value(folder),
        ),
        isOfflineProvider.overrideWithValue(offline),
        networkTypeProvider.overrideWith((_) => _Network(network)),
        soundClientProvider.overrideWithValue(
          SoundClient(
            dio,
            baseUrl: 'https://music.test/nd',
            credentials: const SubsonicCredentials(
              username: 'sam',
              token: 'the-token',
              salt: 'the-salt',
            ),
          ),
        ),
      ],
    );
  }

  setUp(() async {
    service = _Service();
    folder = await Directory.systemTemp.createTemp('sound');
    now = DateTime(2026, 12, 24, 9);
    network = NetworkType.wifi;
    container = make();
  });

  tearDown(() async {
    container.dispose();
    await folder.delete(recursive: true);
  });

  SoundNotifier sound() => container.read(soundProvider.notifier);
  Future<void> restart({bool offline = false}) async {
    container.dispose();
    container = make(offline: offline);
    await sound().ready;
  }

  test('- a server without the service: no sound and no second ask', () async {
    await sound().checkIfDue();
    expect(container.read(soundProvider), isNull);
    expect(service.asked, hasLength(1));
    await sound().checkIfDue();
    expect(service.asked, hasLength(1));
  });

  test('- fetched once, asked again a day later, 304 keeps it', () async {
    service.file = soundFile({
      'a': [1, 2],
      'b': [2, 1],
    });
    await sound().checkIfDue();
    final first = container.read(soundProvider);
    expect(first!.length, 2);
    expect(service.sent, 1);

    now = now.add(const Duration(hours: 23));
    await sound().checkIfDue();
    expect(service.asked, hasLength(2));
    now = now.add(const Duration(hours: 2));
    await sound().checkIfDue();
    expect(service.asked, hasLength(4));
    expect(service.sent, 1);
    expect(container.read(soundProvider), same(first));
  });

  test('- is there after a restart, also offline', () async {
    service.file = soundFile({
      'a': [1, 2],
    });
    await sound().checkIfDue();
    await restart(offline: true);
    expect(container.read(soundProvider)!.contains('a'), isTrue);
    now = now.add(const Duration(days: 9));
    await sound().checkIfDue();
    expect(service.asked, hasLength(2));
  });

  test('- another projection replaces everything at once', () async {
    service.file = soundFile({
      'a': [1, 2],
      'b': [2, 1],
    });
    await sound().checkIfDue();
    service
      ..file = soundFile({
        'c': [1, 2, 3],
      }, projection: 'ffff0000')
      ..etag = '"2"';
    now = now.add(const Duration(days: 2));
    final seen = <String?>[];
    container.listen(
      soundProvider,
      (_, data) => seen.add('${data?.projection} ${data?.length}'),
    );
    await sound().checkIfDue();
    expect(seen, ['ffff0000 1']);
    expect(container.read(soundProvider)!.contains('a'), isFalse);
    await restart();
    expect(container.read(soundProvider)!.projection, 'ffff0000');
  });

  test("- a broken file leaves yesterday's until tomorrow", () async {
    service.file = soundFile({
      'a': [1, 2],
    });
    await sound().checkIfDue();
    service
      ..file = Uint8List.sublistView(service.file!, 0, service.file!.length - 1)
      ..etag = '"2"';
    now = now.add(const Duration(days: 2));
    await sound().checkIfDue();
    expect(container.read(soundProvider)!.contains('a'), isTrue);
    final asked = service.asked.length;
    now = now.add(const Duration(hours: 3));
    await sound().checkIfDue();
    expect(service.asked, hasLength(asked));
    await restart();
    expect(container.read(soundProvider)!.contains('a'), isTrue);
  });

  for (final (status, wait) in [
    (401, const Duration(days: 1)),
    (429, const Duration(hours: 1)),
    (503, const Duration(hours: 1)),
    (302, const Duration(hours: 1)),
  ]) {
    test('- $status is quiet, keeps what there is and waits', () async {
      service.file = soundFile({
        'a': [1, 2],
      });
      await sound().checkIfDue();
      service.status = status;
      now = now.add(const Duration(days: 2));
      await sound().checkIfDue();
      expect(container.read(soundProvider), isNotNull);
      final asked = service.asked.length;
      now = now.add(wait - const Duration(minutes: 1));
      await sound().checkIfDue();
      expect(service.asked, hasLength(asked));
      now = now.add(const Duration(minutes: 2));
      await sound().checkIfDue();
      expect(service.asked.length, greaterThan(asked));
    });
  }

  test('- a login page in its place counts as nothing', () async {
    service
      ..file = Uint8List(4)
      ..page = '<html>Sign in</html>';
    await sound().checkIfDue();
    expect(container.read(soundProvider), isNull);
    expect(service.asked, hasLength(1));
  });

  test('- waits for Wi-Fi, but not for ever', () async {
    network = NetworkType.cellular;
    service.file = soundFile({
      'a': [1, 2],
    });
    await restart();
    await sound().checkIfDue();
    now = now.add(const Duration(days: 1));
    await sound().checkIfDue();
    expect(service.asked, isEmpty);
    now = now.add(const Duration(days: 3));
    await sound().checkIfDue();
    expect(container.read(soundProvider), isNotNull);
  });

  test('- the login is in headers only, and nothing is logged', () async {
    final log = <String>[];
    final before = debugPrint;
    debugPrint = (message, {wrapWidth}) => log.add(message ?? '');
    addTearDown(() => debugPrint = before);
    service.file = soundFile({
      'a': [1, 2],
    });
    await sound().checkIfDue();
    service.status = 401;
    now = now.add(const Duration(days: 2));
    await sound().checkIfDue();
    for (final request in service.asked) {
      expect(request.method, 'GET');
      expect(request.uri.hasQuery, isFalse);
      expect(request.uri.path, startsWith('/nd/rondo-sound/v1/'));
      expect(request.headers['X-Subsonic-User'], 'sam');
      expect(request.headers['X-Subsonic-Token'], 'the-token');
      expect(request.headers['X-Subsonic-Salt'], 'the-salt');
      expect(request.data, isNull);
      expect(request.followRedirects, isFalse);
    }
    expect(log.join('\n'), isNot(contains('the-')));
    for (final file in folder.listSync().whereType<File>()) {
      expect(
        latin1.decode(file.readAsBytesSync()),
        isNot(contains('the-token')),
      );
    }
  });
}
