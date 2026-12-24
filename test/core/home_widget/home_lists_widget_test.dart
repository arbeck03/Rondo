import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/history/comes_back.dart';
import 'package:jplayer/src/core/home_widget/home_lists_widget_sync.dart';
import 'package:jplayer/src/domain/models/models.dart';

LibraryItem _album(String id) =>
    LibraryItem(id: id, name: 'Album $id', kind: ItemKind.album);

void main() {
  test('Comes back has an album a day, true on that day', () {
    final content = homeWidgetContent(
      s: S(),
      now: DateTime(2026, 12, 30, 21),
      comesBack: [
        ComeBack(
          album: _album('a'),
          kind: ComeBackKind.goesWith,
        ),
        ComeBack(
          album: _album('b'),
          kind: ComeBackKind.yearAgo,
          year: 1,
          date: DateTime(2025, 12, 30),
        ),
        ComeBack(
          album: _album('c'),
          kind: ComeBackKind.unfinished,
        ),
      ],
      leftOff: const [],
      coverOf: (id) => id == 'b' ? '/b.png' : null,
      days: 3,
    );
    expect(content['comesBack'], [
      {
        'day': '2026-12-30',
        'id': 'b',
        'title': 'A year ago today',
        'album': 'Album b',
        'cover': '/b.png',
      },
      {
        'day': '2026-12-31',
        'id': 'c',
        'title': 'Never finished',
        'album': 'Album c',
        'cover': null,
      },
      {
        'day': '2027-01-01',
        'id': 'b',
        'title': 'A year ago this week',
        'album': 'Album b',
        'cover': '/b.png',
      },
    ]);
  });

  test('nothing due and nothing left halfway is an empty widget', () {
    expect(
      homeWidgetContent(
        s: S(),
        now: DateTime(2026),
        comesBack: const [],
        leftOff: const [],
        coverOf: (_) => null,
      ),
      {'comesBack': isEmpty, 'leftOff': isEmpty},
    );
  });
}
