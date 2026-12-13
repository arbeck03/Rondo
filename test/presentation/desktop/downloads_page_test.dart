import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/desktop/pages/downloads/downloads_page.dart';

void main() {
  test('downloadSize writes one decimal and the right unit', () {
    expect(downloadSize(0), '0.0 KB');
    expect(downloadSize(1536), '1.5 KB');
    expect(downloadSize(432640819), '412.6 MB');
    expect(downloadSize(3 * 1024 * 1024 * 1024), '3.0 GB');
  });

  group('downloadWindow', () {
    test('shows every song of a short download', () {
      expect(downloadWindow(<double>[1, 0.5, 0]), (0, 3));
    });

    test('follows the song in progress', () {
      final progress = <double>[1, 1, 1, 1, 0.4, 0, 0, 0, 0, 0];
      expect(downloadWindow(progress), (2, 7));
    });

    test('stops at the end', () {
      final progress = [for (var i = 0; i < 10; i++) 1.0];
      expect(downloadWindow(progress), (5, 10));
    });
  });
}
