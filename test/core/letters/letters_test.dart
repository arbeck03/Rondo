import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/letters/letters.dart';
import 'package:jplayer/src/core/letters/letters_platform.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/presentation/pages/letter_page.dart';
import 'package:jplayer/src/presentation/widgets/letter_host.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app_wrapper.dart';
import '../../provider_container.dart';

const _url = 'https://downloads.example.org/rondo/update.json';

class _Server implements HttpClientAdapter {
  final files = <String, Object>{};
  final requests = <String>[];
  int failures = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add('${options.uri}');
    if (failures > 0) {
      failures--;
      throw const SocketException('offline');
    }
    final file = files['${options.uri}'];
    return file == null
        ? ResponseBody.fromString('', 404)
        : ResponseBody.fromBytes(utf8.encode(jsonEncode(file)), 200);
  }

  @override
  void close({bool force = false}) {}
}

class _Platform extends LettersPlatform {
  Uri? url;
  List<String> slots = const [];
  final seenIds = <String>[];
  bool tap = false;
  late VoidCallback tapped;
  late VoidCallback arrived;

  @override
  bool get supported => true;

  @override
  void listen({
    required VoidCallback onTapped,
    required VoidCallback onArrived,
  }) {
    tapped = onTapped;
    arrived = onArrived;
  }

  @override
  Future<void> watch(Uri? url, List<String> slots) async {
    this.url = url;
    this.slots = slots;
  }

  @override
  Future<bool> takeTap() async {
    final taken = tap;
    tap = false;
    return taken;
  }

  @override
  Future<void> seen(String id) async => seenIds.add(id);
}

void main() {
  final friend = LetterAddress(host: 'Music.example.org', user: ' Friend ');
  final other = LetterAddress(host: 'music.example.org', user: 'other');
  late _Server server;
  late _Platform platform;
  late DateTime now;
  late Letters letters;

  void send(String id, {LetterAddress? to, String clip = 'c1.mp4'}) {
    final address = to ?? friend;
    server.files['https://downloads.example.org/rondo/letters.json'] = {
      address.slot: {'id': id, 'from': '2026-12-27'},
    };
    server.files['https://downloads.example.org/rondo/letters/'
        '${address.file(id)}.json'] = {
      'title': 'Hello',
      'overline': '27 December',
      'text': 'Первая строка\n\nSecond ✨',
      'clip': clip,
    };
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    server = _Server();
    platform = _Platform();
    now = DateTime(2026, 12, 27);
    letters = Letters(
      url: _url,
      dio: Dio()..httpClientAdapter = server,
      platform: platform,
      now: () => now,
    );
  });

  // The command that sends letters makes the same names.
  test('names are stable and ignore case', () {
    expect(friend, LetterAddress(host: 'music.example.org', user: 'friend'));
    expect(
      friend.slot,
      '089ae3fcc2b5d262aaa0033b3924235ed6c0fc5e444a73e13964167a247229ef',
    );
    expect(
      friend.file('abc'),
      '354d03e1580bb6246b0176f65b3268f5071e870c230c8bdc3837673f93221ea4',
    );
  });

  test('a letter waits for its day', () async {
    send('a');
    now = DateTime(2026, 12, 26, 23, 59, 59);
    expect(await letters.due([friend]), isNull);
    now = DateTime(2026, 12, 27);
    final letter = await letters.due([friend]);
    expect(letter!.text, 'Первая строка\n\nSecond ✨');
    expect(
      letter.clip,
      Uri.parse('https://downloads.example.org/rondo/letters/c1.mp4'),
    );
    now = DateTime(2027, 1, 2);
    expect(await letters.due([friend]), isNotNull);
  });

  test('others neither get it nor tell who they are', () async {
    send('a');
    expect(await letters.due([other]), isNull);
    expect(server.requests, [
      'https://downloads.example.org/rondo/letters.json',
    ]);
  });

  test('shown once, again on a tap or when sent again', () async {
    send('a');
    await letters.shown((await letters.due([friend]))!);
    expect(platform.seenIds, ['a']);
    expect(await letters.due([friend]), isNull);
    expect(await letters.due([friend], again: true), isNotNull);
    send('b');
    expect((await letters.due([friend]))!.id, 'b');
  });

  test('one for everyone on the server, beside a personal one', () async {
    final all = LetterAddress.everyone('music.example.org');
    send('a');
    const index = 'https://downloads.example.org/rondo/letters.json';
    final personal = server.files[index]! as Map<String, Object>;
    send('b', to: all);
    server.files[index] = {
      ...personal,
      ...server.files[index]! as Map<String, Object>,
    };
    final both = [friend, all];
    for (final id in ['a', 'b']) {
      final letter = await letters.due(both);
      expect(letter!.id, id);
      await letters.shown(letter);
    }
    expect(await letters.due(both), isNull);
    expect((await letters.due([other, all], again: true))!.id, 'b');
  });

  test('the listener is known by name and as part of the server', () {
    final container = createProviderContainer(
      overrides: [
        onlyMyServerProvider.overrideWithValue(false),
        currentUserProvider.overrideWith(
          (_) => const User(userId: 'Friend', token: ''),
        ),
        baseUrlProvider.overrideWith((_) => 'https://Music.example.org:4533/'),
      ],
    );
    expect(container.read(letterAddressesProvider), {
      friend,
      LetterAddress.everyone('music.example.org'),
    });
    container.read(currentUserProvider.notifier).state = null;
    expect(container.read(letterAddressesProvider), isEmpty);
  });

  test('a clip can only be a file next to the letter', () async {
    send('a', clip: 'https://evil.example/x.mp4');
    expect((await letters.due([friend]))!.clip, isNull);
  });

  group('the app', () {
    Future<void> open(
      WidgetTester tester, {
      Set<LetterAddress>? addresses,
    }) async {
      await tester.pumpWidget(
        createTestApp(
          providerContainer: createProviderContainer(
            overrides: [
              lettersProvider.overrideWithValue(letters),
              letterAddressesProvider.overrideWithValue(
                addresses ?? {friend},
              ),
            ],
          ),
          home: const LetterHost(child: Text('Home')),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('opens the letter by itself, once', (tester) async {
      send('a', clip: 'none');
      await open(tester);
      expect(platform.slots, [friend.slot]);
      expect(find.byType(LetterPage), findsOneWidget);
      expect(find.text('Hello'), findsOneWidget);
      Navigator.of(tester.element(find.byType(LetterPage))).pop();
      await tester.pumpAndSettle();
      platform.arrived();
      await tester.pumpAndSettle();
      expect(find.byType(LetterPage), findsNothing);

      // Tapping a notification opens it again.
      platform.tap = true;
      platform.tapped();
      await tester.pumpAndSettle();
      expect(find.byType(LetterPage), findsOneWidget);
      Navigator.of(tester.element(find.byType(LetterPage))).pop();
      await tester.pumpAndSettle();

      // So does sending it again.
      send('b', clip: 'none');
      platform.arrived();
      await tester.pumpAndSettle();
      expect(find.byType(LetterPage), findsOneWidget);
    });

    testWidgets('tries again when the network is late', (tester) async {
      send('a', clip: 'none');
      server.failures = 2;
      platform.tap = true;
      await open(tester);
      expect(find.byType(LetterPage), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.byType(LetterPage), findsOneWidget);
    });

    testWidgets('nobody signed in: nothing is asked', (tester) async {
      send('a');
      await open(tester, addresses: {});
      expect(server.requests, isEmpty);
      expect(platform.url, isNull);
    });
  });
}
