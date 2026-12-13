import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/services/download_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:path/path.dart' as p;

void main() {
  test('hold stops a download mid-file and release finishes it', () async {
    // A local server that sends the file in two halves, on request.
    final second = Completer<void>();
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      request.response
        ..bufferOutput = false
        ..contentLength = 8;
      request.response.add([1, 2, 3, 4]);
      await request.response.flush();
      await second.future;
      request.response.add([5, 6, 7, 8]);
      await request.response.close();
    });
    final temp = Directory.systemTemp.createTempSync('rondo_hold_');
    addTearDown(() async {
      DownloadService.release();
      await server.close(force: true);
      temp.deleteSync(recursive: true);
    });

    final task = DownloadTask(
      id: 'song',
      name: 'Song',
      url: 'http://127.0.0.1:${server.port}/song',
      destination: p.join(temp.path, 'song.flac'),
    );
    final done = DownloadService().fetchDirect(task);
    await _until(() => task.progress.value == 0.5);

    DownloadService.hold();
    second.complete();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(task.progress.value, 0.5);
    expect(File(task.destination).existsSync(), isFalse);

    DownloadService.release();
    expect(await done, isNull);
    expect(File(task.destination).readAsBytesSync(), [1, 2, 3, 4, 5, 6, 7, 8]);
  });
}

Future<void> _until(bool Function() condition) async {
  for (var i = 0; i < 100 && !condition(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  expect(condition(), isTrue);
}
