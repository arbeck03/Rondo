import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/artist/namesake_releases.dart';
import 'package:optional_features/catalog.dart';

/// Releases as Deezer has them on the page of BOOKER, the Russian rapper.
typedef _Row = (String title, String? label, List<String> artists);

const _known = <_Row>[
  ('КАЧ', 'The Fence', ['4448623']),
  ('Злачное Место', 'The Fence', ['4448623']),
  ('THE BOX', 'Ренессанс', ['4448623']),
  ('BLADE RUNNER', 'Ренессанс', ['4448623']),
  ('GDE PAPA LONGMIX', 'The Fence', ['4448623', 'cmh']),
  ('Время колокольчиков', 'The Fence', ['4448623']),
];

const _his = <_Row>[
  ('RUSSKY RAP', 'The Fence', ['4448623', 'sted']),
  ('ДЖАНК', 'The Fence, МТС Лейбл', ['4448623']),
  ('Lowlife', 'Ренессанс', ['4448623']),
  ('Вавилон', 'Саппорт Музыка', ['4448623', 'maugli']),
  ('Tour', 'Somewhere Else', ['4448623', 'cmh']),
];

const _others = <_Row>[
  ('Revelations', 'Booker Tos Unlimited', ['4448623']),
  ('BUCETA', 'Notoriously Good', ['4448623']),
  ('SIN PRESION', 'MAGNANIMO', ['4448623']),
  ("Bird's Eye View", 'Booker', ['4448623']),
  ('Word of Life', '2255633 Records DK', ['4448623']),
];

void main() {
  CatalogAlbum album(_Row row) => CatalogAlbum(
    source: 'deezer',
    id: row.$1,
    title: row.$1,
    releaseType: CatalogReleaseType.album,
  );

  Set<String> sort(List<_Row> known, List<_Row> doubtful) => namesakeReleases(
    name: 'BOOKER',
    artistId: '4448623',
    known: [for (final row in known) album(row)],
    doubtful: [for (final row in doubtful) album(row)],
    credits: {
      for (final row in [...known, ...doubtful])
        row.$1: ReleaseCredits(label: row.$2, artistIds: row.$3),
    },
  );

  test("finds the other Bookers' releases and none of his", () {
    expect(sort(_known, [..._his, ..._others]), {
      for (final row in _others) row.$1,
    });
  });

  test('keeps everything when little is known of the artist', () {
    expect(sort(_known.take(4).toList(), _others), isEmpty);
  });

  test('keeps everything when the known labels say nothing', () {
    expect(
      sort([
        for (final row in _known) (row.$1, 'Booker', row.$3),
      ], _others),
      isEmpty,
    );
  });

  test("keeps what is out under the artist's name when they do that", () {
    expect(
      sort([
        ..._known,
        ('ШУМ', 'BOOKER', const ['4448623']),
      ], _others),
      isNot(contains("Bird's Eye View")),
    );
  });

  test('keeps a release whose credits could not be read', () {
    expect(
      namesakeReleases(
        name: 'BOOKER',
        artistId: '4448623',
        known: [for (final row in _known) album(row)],
        doubtful: [album(_others.first)],
        credits: {
          for (final row in _known)
            row.$1: ReleaseCredits(label: row.$2, artistIds: row.$3),
        },
      ),
      isEmpty,
    );
  });

  test('splits joint labels and leaves out those anyone has', () {
    expect(labelsOf('Silk по лицензии А+', name: 'x'), {'silk', 'а'});
    expect(labelsOf('The Fence, ДСХХ', name: 'x'), {'thefence', 'дсхх'});
    expect(labelsOf('Independent', name: 'x'), isEmpty);
    expect(labelsOf(null, name: 'x'), isEmpty);
  });
}
