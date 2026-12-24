import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/search/plain_words.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/domain/providers/search_words_provider.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';

void main() {
  late S s;
  setUpAll(() async => s = await S.load(const Locale('en')));

  const genres = ['Jazz', 'Soul', 'New Wave', 'Hip-Hop', 'Folk', 'Pop'];
  List<String>? chips(String text, {bool loudness = true}) => readPlainWords(
    text,
    genres: genres,
    loudness: loudness,
    now: DateTime(2026, 12, 24),
  )?.rules.map((rule) => smartRuleChip(s, rule)).toList();

  test('- reads the search of the board', () {
    expect(chips('loud and under 3 minutes'), [
      'Length: under 3:00',
      'Loudness: high',
    ]);
  });

  test('- reads each kind of rule', () {
    const said = {
      'songs under 3:30': ['Length: under 3:30'],
      'longer than ten': null,
      'longer than 10 min': ['Length: over 10:00'],
      'between 3 and 5 minutes': ['Length: 3:00 to 5:00'],
      'short jazz': ['Genre: Jazz', 'Length: under 3:00'],
      'jazz or soul from the 70s': [
        'Genre: Jazz or Soul',
        'Year: 1970 to 1979',
      ],
      'new wave from the late 80s': [
        'Genre: New Wave',
        'Year: 1985 to 1989',
      ],
      'hip hop before 2000': ['Genre: Hip-Hop', 'Year: under 2000'],
      'folk since 2010': ['Genre: Folk', 'Year: over 2009'],
      'pop from 1984-1987': ['Genre: Pop', 'Year: 1984 to 1987'],
      'music from last year': ['Year: 2025'],
      'songs I never played': ['Plays: none'],
      'jazz I haven’t heard': ['Genre: Jazz', 'Plays: none'],
      'not played in a year': ['Last played: not in the last 12 months'],
      'haven’t heard for 3 months': [
        'Last played: not in the last 3 months',
      ],
      'played this week': ['Last played: in the last week'],
      'played more than 10 times': ['Plays: over 10'],
      'played once': ['Plays: 1'],
      'most played folk': ['Genre: Folk', 'Plays: over 0'],
      'my favourite jazz songs': ['Genre: Jazz', 'Favourite: yes'],
      '5 stars': ['Rating: 5 stars'],
      '4 stars or more': ['Rating: over 3 stars'],
      'rated at least 4 stars': ['Rating: over 3 stars'],
      'unrated pop': ['Genre: Pop', 'Rating: none'],
      'added last month': ['Added: in the last month'],
      'added in the last 2 weeks': ['Added: in the last 2 weeks'],
      'recently added': ['Added: in the last 30 days'],
      'quiet songs from 1999': ['Year: 1999', 'Loudness: low'],
    };
    for (final MapEntry(key: text, value: expected) in said.entries) {
      expect(chips(text), expected, reason: text);
    }
  });

  test('- leaves names alone', () {
    for (final name in [
      '',
      'the',
      'harbor',
      'jazz',
      'loud',
      '1999',
      'favourites',
      'long',
      'quiet storm',
      'summer of 69',
      'eighties',
      'under the bridge',
      'one more time',
      'three little birds',
      'nothing compares 2 u',
      'jazz harbor',
      'loud and quiet',
      'never',
      '24 hours',
      'in 5 minutes',
      'a day in the life',
    ]) {
      expect(chips(name), isNull, reason: name);
    }
  });

  test('- loud is only a word when the loudness is unknown', () {
    expect(chips('loud and under 3 minutes', loudness: false), isNull);
  });

  test('- most played comes most played first', () {
    final words = readPlainWords('most played songs from 2020')!;
    expect(words.smartRules.sort.field, SmartSortField.playCount);
    expect(words.smartRules.sort.descending, isTrue);
    expect(words.smartRules.isValid, isTrue);
  });

  test('- finds the name that was meant', () {
    const names = ['Wireframe', 'Wire', 'Marlow Vance', 'Juno Pale'];
    expect(closestName('wirefrane', names), 'Wireframe');
    expect(closestName('marlwo vance', names), 'Marlow Vance');
    expect(closestName('jnuo pale', names), 'Juno Pale');
    expect(closestName('harbor', names), isNull);
    expect(closestName('wireframe', names), isNull);
    expect(closestName('win', names), isNull);
  });

  test('- cuts a line of lyrics around the words', () {
    expect(lineAround('harbor lights', 'harbor'), 'harbor lights');
    expect(
      lineAround('and all the harbor kept its lights on for us', 'harbor'),
      '…the harbor kept its lights on for…',
    );
    expect(
      lineAround('we sang until the morning came over the harbor', 'harbor'),
      '…the morning came over the harbor',
    );
  });
}
