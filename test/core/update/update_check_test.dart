import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/update/update_check.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers every request with [status] and [body].
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.status, this.body);

  final int status;
  final String body;
  var requests = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests++;
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<UpdateCheckNotifier> _checker(
  _FakeAdapter adapter, {
  bool automatic = false,
}) async {
  SharedPreferences.setMockInitialValues({
    UpdateCheckNotifier.automaticKey: automatic,
  });
  final checker = UpdateCheckNotifier(
    dio: Dio()..httpClientAdapter = adapter,
    currentVersion: '1.1.1',
  );
  // Let the start-up read of the preferences finish.
  await Future<void>.delayed(Duration.zero);
  return checker;
}

void main() {
  group('isNewerVersion', () {
    test('compares part by part', () {
      expect(isNewerVersion('v1.2.0', '1.1.9'), isTrue);
      expect(isNewerVersion('1.10.0', '1.9.0'), isTrue);
      expect(isNewerVersion('1.1.1', '1.1.1'), isFalse);
      expect(isNewerVersion('1.1.0', '1.1.1'), isFalse);
      expect(isNewerVersion('2', '1.9.9'), isTrue);
    });

    test('ignores build numbers and pre-release tags', () {
      expect(isNewerVersion('1.1.1+7', '1.1.1'), isFalse);
      expect(isNewerVersion('v1.2.0-beta', '1.1.1'), isTrue);
    });
  });

  test('a newer release is offered with its page', () async {
    final checker = await _checker(
      _FakeAdapter(
        200,
        '{"tag_name": "v1.2.0", '
        '"html_url": "https://github.com/arbeck03/Rondo/releases/tag/v1.2.0"}',
      ),
    );
    await checker.check();
    expect(checker.state.status, UpdateCheckStatus.available);
    expect(checker.state.update?.version, '1.2.0');
    expect(checker.state.update?.url.path, endsWith('/v1.2.0'));
  });

  test('the same version is up to date', () async {
    final checker = await _checker(_FakeAdapter(200, '{"tag_name": "1.1.1"}'));
    await checker.check();
    expect(checker.state.status, UpdateCheckStatus.upToDate);
  });

  test('no release yet (404) is up to date, not an error', () async {
    final checker = await _checker(_FakeAdapter(404, '{}'));
    await checker.check();
    expect(checker.state.status, UpdateCheckStatus.upToDate);
  });

  test('a server error is reported as failed', () async {
    final checker = await _checker(_FakeAdapter(500, '{}'));
    await checker.check();
    expect(checker.state.status, UpdateCheckStatus.failed);
  });

  test('turning automatic checks off is saved', () async {
    final checker = await _checker(_FakeAdapter(200, '{}'));
    await checker.setAutomatic(automatic: false);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(UpdateCheckNotifier.automaticKey), isFalse);
    expect(checker.state.automatic, isFalse);
  });

  test('with automatic checks off nothing is asked at start', () async {
    final adapter = _FakeAdapter(200, '{"tag_name": "9.0.0"}');
    await _checker(adapter);
    expect(adapter.requests, 0);
  });

  test('a closed notice stays closed for that version only', () async {
    final checker = await _checker(
      _FakeAdapter(200, '{"tag_name": "1.2.0", "html_url": "https://x/r"}'),
    );
    await checker.check();
    expect(checker.state.showNotice, isTrue);
    await checker.dismiss();
    expect(checker.state.showNotice, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(UpdateCheckNotifier.dismissedKey), '1.2.0');
  });

  test('a found update is shown again after a restart', () async {
    SharedPreferences.setMockInitialValues({
      UpdateCheckNotifier.automaticKey: false,
      UpdateCheckNotifier.latestKey: '1.3.0',
      UpdateCheckNotifier.latestUrlKey: 'https://x/r',
    });
    final checker = UpdateCheckNotifier(
      dio: Dio()..httpClientAdapter = _FakeAdapter(500, '{}'),
      currentVersion: '1.1.1',
    );
    await Future<void>.delayed(Duration.zero);
    expect(checker.state.status, UpdateCheckStatus.available);
    expect(checker.state.update?.version, '1.3.0');
  });
}
