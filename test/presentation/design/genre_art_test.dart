import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/design/genre_art.dart';

import 'design_harness.dart';

const _genres = [
  'Rock', 'Hard Rock', 'Hip-Hop', 'Rap', 'Metal', 'Punk', //
  'Electronic', 'Drum & Bass', 'Ambient', 'Classical', 'Jazz', 'Blues',
  'R&B', 'Reggae', 'Latin', 'Country', 'Folk', 'Indie',
  'Pop', 'Spoken Word', 'Comedy', 'Kids', 'Christmas', 'Audiobook',
];

void main() {
  test('the same name always gives the same art, whatever its case', () {
    expect(GenreArtStyle.of('Jazz'), GenreArtStyle.of(' jazz '));
    final styles = {for (final g in _genres) GenreArtStyle.of(g)};
    expect(styles.length, _genres.length);
    expect({for (final s in styles) s.motif}.length, greaterThan(1));
  });

  test('genres are sorted into families by their name', () {
    const expected = {
      'Rock': GenreFamily.rock,
      'Hard Rock': GenreFamily.rock,
      'Indie Rock': GenreFamily.indie,
      'Folk Rock': GenreFamily.folk,
      'Hip-Hop': GenreFamily.hipHop,
      'hip hop': GenreFamily.hipHop,
      'Rap': GenreFamily.hipHop,
      'Trap': GenreFamily.hipHop,
      'Trip Hop': GenreFamily.ambient,
      'Nu Metal': GenreFamily.metal,
      'Pop Punk': GenreFamily.punk,
      'Synthpop': GenreFamily.electronic,
      'K-Pop': GenreFamily.pop,
      'Dubstep': GenreFamily.electronic,
      'Drum & Bass': GenreFamily.electronic,
      'Electric Blues': GenreFamily.blues,
      'R&B': GenreFamily.soul,
      'Dancehall': GenreFamily.reggae,
      'Soundtrack': GenreFamily.classical,
      'Spoken Word': GenreFamily.other,
    };
    for (final MapEntry(key: name, value: family) in expected.entries) {
      expect(GenreFamily.of(name), family, reason: name);
    }
  });

  test('rock and rap look different', () {
    final rock = GenreArtStyle.of('Rock');
    final rap = GenreArtStyle.of('Rap');
    expect(rock.motif, isNot(rap.motif));
    expect(rock.ground, isNot(rap.ground));
    expect(rock.tone, isNot(rap.tone));
  });

  testWidgets('genre art', (tester) async {
    await tester.pumpWidget(
      designApp(
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final g in _genres)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox.square(
                  dimension: 120,
                  child: GenreArt(name: g),
                ),
              ),
          ],
        ),
      ),
    );
    await expectLater(
      find.byType(Wrap),
      matchesGoldenFile('goldens/genre_art.png'),
    );
  });
}
