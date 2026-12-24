import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/domain/models/models.dart';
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

  group('orderSaved', () {
    SavedItem saved(String name, int bytes, int day) => SavedItem(
      item: LibraryItem(id: name, name: name, kind: ItemKind.album),
      bytes: bytes,
      saved: DateTime(2026, 12, day),
      songs: 1,
      keptBy: KeptBy.you,
    );
    final items = [saved('b', 5, 1), saved('A', 9, 2), saved('c', 1, 3)];
    List<String> names(DownloadsOrder order) => [
      for (final item in orderSaved(items, order)) item.item.name,
    ];

    test('the newest and the largest come first, names from A', () {
      expect(names(DownloadsOrder.saved), ['c', 'A', 'b']);
      expect(names(DownloadsOrder.size), ['A', 'b', 'c']);
      expect(names(DownloadsOrder.name), ['A', 'b', 'c']);
    });
  });
}
