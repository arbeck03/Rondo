import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/core/octo/octo_relay.dart';
import 'package:jplayer/src/domain/models/models.dart';

import 'fake_octo.dart';

void main() {
  late FakeOcto octo;
  late OctoRelay relay;
  final failures = <OctoError>[];
  var lookups = 0;

  const item = LibraryItem(
    id: 'so-1',
    name: 'Signal Path',
    kind: ItemKind.song,
    octoExternal: true,
  );
  final bytes = List.generate(4096, (i) => i % 251);

  setUp(() async {
    failures.clear();
    lookups = 0;
    octo = await FakeOcto.start();
    relay = OctoRelay(
      streamUri: (id) => Uri.parse('${octo.base}/rest/stream?id=$id&t=secret'),
      findAgain: (_, _) async {
        lookups++;
        return 'so-2';
      },
      onFailure: (error, _) => failures.add(error),
      retryDelay: Duration.zero,
    );
  });

  tearDown(() async {
    await relay.close();
    await octo.close();
  });

  Future<(int, List<int>, HttpClientResponse)> fetch([Uri? uri]) async {
    final client = HttpClient();
    addTearDown(() => client.close(force: true));
    final request = await client.getUrl(uri ?? await relay.register(item));
    final response = await request.close();
    final body = await response.fold<List<int>>([], (all, c) => all..addAll(c));
    return (response.statusCode, body, response);
  }

  test('the player is given a loopback address without credentials', () async {
    final uri = await relay.register(item);

    expect(uri.host, '127.0.0.1');
    expect('$uri', isNot(contains('secret')));
  });

  test('a stream of unknown length arrives whole', () async {
    octo.streams.add(FakeOcto.audio(bytes));

    final (status, body, response) = await fetch();

    expect(status, 200);
    expect(body, bytes);
    expect(response.contentLength, -1);
    expect(response.headers.contentType?.mimeType, 'audio/ogg');
  });

  test('the library shape keeps its length', () async {
    octo.streams.add(FakeOcto.audio(bytes, chunked: false));

    final (_, body, response) = await fetch();

    expect(body, bytes);
    expect(response.contentLength, bytes.length);
  });

  test('a 502 is retried exactly once', () async {
    octo.streams
      ..add(FakeOcto.status(502))
      ..add(FakeOcto.audio(bytes));

    final (status, body, _) = await fetch();

    expect(status, 200);
    expect(body, bytes);
    expect(octo.count('stream'), 2);
  });

  test('a second 502 looks the track up once more, then gives up', () async {
    octo.streams.add(FakeOcto.status(502));

    final uri = await relay.register(item);
    expect((await fetch(uri)).$1, 502);
    expect((await fetch(uri)).$1, 502);

    expect(lookups, 1);
    expect(octo.count('stream'), 3);
    expect(octo.queries.last.queryParameters['id'], 'so-2');
    expect(failures, [OctoError.unavailable]);
  });

  test('a refused login is never retried', () async {
    octo.streams.add(FakeOcto.status(401));

    expect((await fetch()).$1, 401);
    expect(octo.count('stream'), 1);
    expect(failures, [OctoError.auth]);
  });

  test('error 70 looks the track up once and plays the new ID', () async {
    octo.streams
      ..add(FakeOcto.error(70))
      ..add(FakeOcto.audio(bytes));

    final (status, body, _) = await fetch();

    expect(status, 200);
    expect(body, bytes);
    expect(lookups, 1);
    expect(octo.queries.last.queryParameters['id'], 'so-2');
  });

  test('a lasting error 70 is not looked up twice', () async {
    octo.streams.add(FakeOcto.error(70));

    expect((await fetch()).$1, 404);
    expect(lookups, 1);
    expect(octo.count('stream'), 2);
  });
}
