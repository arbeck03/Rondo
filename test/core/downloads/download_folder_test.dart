import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/downloads/download_folder.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory temp;
  late String current;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('rondo_folder_');
    current = p.join(temp.path, 'current');
    Directory(current).createSync();
    File(p.join(current, 'album', 'song.flac'))
      ..createSync(recursive: true)
      ..writeAsStringSync('music');
  });

  tearDown(() => temp.deleteSync(recursive: true));

  group('targetFor', () {
    test('uses an empty folder as it is', () async {
      final picked = Directory(p.join(temp.path, 'empty'))..createSync();
      final (target, problem) = await DownloadFolder.targetFor(
        picked.path,
        current: current,
      );
      expect(problem, isNull);
      expect(target, picked.path);
    });

    test('uses a Rondo folder inside a folder with files', () async {
      final picked = Directory(p.join(temp.path, 'Music'))..createSync();
      File(p.join(picked.path, 'mine.mp3')).createSync();
      final (target, problem) = await DownloadFolder.targetFor(
        picked.path,
        current: current,
      );
      expect(problem, isNull);
      expect(target, p.join(picked.path, 'Rondo'));
    });

    test('refuses when the Rondo folder has files too', () async {
      final picked = Directory(p.join(temp.path, 'Music'))..createSync();
      File(p.join(picked.path, 'mine.mp3')).createSync();
      File(p.join(picked.path, 'Rondo', 'x')).createSync(recursive: true);
      final (target, problem) = await DownloadFolder.targetFor(
        picked.path,
        current: current,
      );
      expect(target, isNull);
      expect(problem, DownloadFolderProblem.notEmpty);
    });

    test('refuses a folder inside the current one', () async {
      final inside = p.join(current, 'deeper');
      final (target, problem) = await DownloadFolder.targetFor(
        inside,
        current: current,
      );
      expect(target, isNull);
      expect(problem, DownloadFolderProblem.nested);
    });

    test('the current folder stays put', () async {
      final (target, problem) = await DownloadFolder.targetFor(
        current,
        current: current,
      );
      expect(problem, isNull);
      expect(target, current);
    });
  });

  test('move carries every file over and empties the old folder', () async {
    final to = p.join(temp.path, 'new', 'Rondo');
    await DownloadFolder.move(current, to);
    expect(
      File(p.join(to, 'album', 'song.flac')).readAsStringSync(),
      'music',
    );
    expect(Directory(current).listSync(), isEmpty);
  });

  test('display shortens the home folder to ~', () {
    expect(
      DownloadFolder.display('/home/me/Music/Rondo', home: '/home/me'),
      p.join('~', 'Music', 'Rondo'),
    );
    expect(
      DownloadFolder.display('/mnt/music', home: '/home/me'),
      '/mnt/music',
    );
  });
}
