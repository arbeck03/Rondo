import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/desktop/system/server_watch.dart';

class _Handler extends ErrorInterceptorHandler {
  var passed = 0;

  @override
  void next(DioException error) => passed++;
}

void main() {
  DioException error(DioExceptionType type, [int? status]) {
    final options = RequestOptions(path: '/rest/ping');
    return DioException(
      requestOptions: options,
      type: type,
      response: status == null
          ? null
          : Response<Object?>(requestOptions: options, statusCode: status),
    );
  }

  testWidgets('a request without an answer asks whether the server is there', (
    tester,
  ) async {
    var asked = 0;
    final watch = ServerWatch(refresh: () async => asked++);
    final handler = _Handler();
    watch.onError(error(DioExceptionType.badResponse, 404), handler);
    expect(asked, 0, reason: 'the server answered');
    for (var i = 0; i < 6; i++) {
      watch.onError(error(DioExceptionType.connectionError), handler);
    }
    expect(asked, 1, reason: 'many failures are one question');
    await tester.pump(ServerWatch.pause);
    watch.onError(error(DioExceptionType.badResponse, 502), handler);
    expect(asked, 2);
    expect(handler.passed, 8, reason: 'errors go on to who asked');
    watch.dispose();
  });

  testWidgets('a server that is away is asked again until it is back', (
    tester,
  ) async {
    var asked = 0;
    final watch = ServerWatch(refresh: () async => asked++)..away = true;
    await tester.pump(ServerWatch.retry * 3);
    expect(asked, 3);
    watch.away = false;
    await tester.pump(ServerWatch.retry * 3);
    expect(asked, 3);
    watch.dispose();
  });
}
