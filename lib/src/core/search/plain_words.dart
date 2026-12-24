import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';

/// What a search like "jazz from the 70s I never played" means, as the rules
/// of a playlist (board `Ask`). Read on the phone, without any service.
class PlainWords {
  const PlainWords(this.rules, {this.sort = SmartSort.random});

  final List<SmartRule> rules;
  final SmartSort sort;

  SmartRules get smartRules => SmartRules(
    root: RuleGroup(children: rules),
    sort: sort,
  );
}

/// Reads [text], or null when it isn't a description of songs: then it is a
/// normal search. Every word has to be understood, so "Quiet Storm" or "Summer
/// of 69" stay names, and one lone word ("jazz", "1999") does too.
///
/// [genres] are the library's; [loudness] says whether its songs carry their
/// loudness.
PlainWords? readPlainWords(
  String text, {
  Iterable<String> genres = const [],
  bool loudness = false,
  DateTime? now,
}) => _Reader(text, now ?? DateTime.now()).read(genres, loudness: loudness);

const _numberWords = {
  'a': 1,
  'an': 1,
  'one': 1,
  'two': 2,
  'three': 3,
  'four': 4,
  'five': 5,
  'six': 6,
  'seven': 7,
  'eight': 8,
  'nine': 9,
  'ten': 10,
};

const _decadeWords = {
  'fifties': 1950,
  'sixties': 1960,
  'seventies': 1970,
  'eighties': 1980,
  'nineties': 1990,
  'noughties': 2000,
};

/// Words that hold a sentence together and say nothing by themselves.
const _fillers = {
  'a', 'all', 'and', 'any', 'are', 'but', 'by', 'from', 'give', 'have', 'i',
  "i've", 'in', 'is', 'it', 'me', 'music', 'my', 'of', 'on', 'play', 'show',
  'some', 'something', 'song', 'songs', 'stuff', 'that', "that's", 'the',
  'them', 'things', 'track', 'tracks', 'were', 'which', 'with', //
};

const _n = r'(\d+|an?|one|two|three|four|five|six|seven|eight|nine|ten)';
const _length = r'(\d+:\d\d|\d+(?:[.,]\d+)?)';
const _minutes = r'(?:\s*(?:minutes?|mins?|m)\b)';
const _over = '(?:more than|longer than|over|above|at least|>)';
const _under = '(?:less than|shorter than|under|below|up to|at most|<)';
const _unit = '(day|week|month|year)s?';
const _heard = '(?:played|heard|listened to)';
const _not = "(?:not|never|haven't|havent|have not|didn't|didnt)";

class _Reader {
  _Reader(String text, this.now)
    : rest =
          ' ${text.toLowerCase().replaceAll('’', "'").replaceAll(RegExp(r'[,;.!?]+(?=\s|$)'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim()} ';

  final DateTime now;
  String rest;
  final rules = <SmartRule>[];
  SmartSort sort = SmartSort.random;

  /// Something that can't be the name of a song.
  bool certain = false;
  bool _clash = false;

  void _add(SmartRule rule, {bool sure = true}) {
    if (rules.any((other) => other.field == rule.field)) _clash = true;
    rules.add(rule);
    certain = certain || sure;
  }

  /// Takes the first match of [pattern] out of the text.
  bool _take(String pattern, void Function(RegExpMatch match) use) {
    final match = RegExp(
      '(?<=\\s)(?:$pattern)(?=\\s)',
    ).firstMatch(rest);
    if (match == null) return false;
    rest = rest.replaceRange(match.start, match.end, ' ');
    use(match);
    return true;
  }

  static int _int(String word) => int.tryParse(word) ?? _numberWords[word]!;

  /// "3:30" or "3.5" minutes, in seconds.
  static int _seconds(String text) {
    if (text.contains(':')) {
      final parts = text.split(':').map(int.parse).toList();
      return parts[0] * 60 + parts[1];
    }
    return (double.parse(text.replaceAll(',', '.')) * 60).round();
  }

  static RulePeriod _period(int amount, String unit) => switch (unit) {
    'day' => RulePeriod(amount, PeriodUnit.days),
    'week' => RulePeriod(amount, PeriodUnit.weeks),
    'month' => RulePeriod(amount, PeriodUnit.months),
    _ => RulePeriod(amount * 12, PeriodUnit.months),
  };

  static int _century(int decade) =>
      decade >= 100 ? decade : (decade >= 30 ? 1900 : 2000) + decade;

  PlainWords? read(Iterable<String> genres, {required bool loudness}) {
    // Genres first: "2 tone" and "80s pop" are names of their own.
    _genres(genres);
    _listening();
    _rating();
    _dates();
    _lengths();
    if (loudness) _loudness();

    final left = rest
        .split(' ')
        .where((word) => word.isNotEmpty && !_fillers.contains(word));
    if (left.isNotEmpty || rules.isEmpty || _clash) return null;
    if (!certain && rules.length < 2) return null;
    if (rules.any((rule) => !rule.isValid)) return null;
    return PlainWords(rules, sort: sort);
  }

  void _genres(Iterable<String> genres) {
    final names = {
      for (final genre in genres)
        if (genre.trim().isNotEmpty) genre.trim().toLowerCase(): genre.trim(),
    };
    final found = <(int, String)>[];
    final byLength = names.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final name in byLength) {
      final pattern = RegExp.escape(name).replaceAll(RegExp('[- ]'), '[- ]');
      final match = RegExp('(?<=\\s)$pattern(?=\\s)').firstMatch(rest);
      if (match == null) continue;
      found.add((match.start, name));
      // The place stays, so "or" between two genres can be checked.
      rest = rest.replaceRange(
        match.start,
        match.end,
        '\u0000'.padRight(match.end - match.start, '\u0000'),
      );
    }
    if (found.isEmpty) return;
    rest = rest
        .replaceAll(RegExp('\u0000+ (?:or|and|&) (?=\u0000)'), ' ')
        .replaceAll(RegExp('\u0000+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
    found.sort((a, b) => a.$1.compareTo(b.$1));
    _add(
      SmartRule(
        field: SmartField.genre,
        operator: RuleOperator.isAnyOf,
        refs: [
          for (final (_, name) in found)
            RuleRef(id: names[name]!, name: names[name]!),
        ],
      ),
      sure: false,
    );
  }

  void _listening() {
    SmartRule last(RuleOperator op, RulePeriod period) =>
        SmartRule(field: SmartField.lastPlayed, operator: op, period: period);
    SmartRule plays(RuleOperator op, int number) =>
        SmartRule(field: SmartField.playCount, operator: op, number: number);

    // "not played in a year", "haven't heard for 3 months".
    _take(
      '$_not $_heard (?:it |them )?(?:in|for|since) '
      '(?:the )?(?:last |past )?(?:$_n )?$_unit',
      (m) => _add(
        last(
          RuleOperator.notInLast,
          _period(m[1] == null ? 1 : _int(m[1]!), m[2]!),
        ),
      ),
    );
    _take(
      "$_not (?:been )?$_heard(?: yet| before)?|unplayed|unheard|"
      'without plays|no plays',
      (_) => _add(plays(RuleOperator.equals, 0)),
    );
    _take(
      '$_heard (?:in the |this |the )?(?:last |past )?(?:$_n )?$_unit',
      (m) => _add(
        last(
          RuleOperator.inLast,
          _period(m[1] == null ? 1 : _int(m[1]!), m[2]!),
        ),
      ),
    );
    _take(
      '$_heard (?:recently|lately)|recently $_heard',
      (_) => _add(last(RuleOperator.inLast, RulePeriod.month)),
    );
    _take(
      '$_heard $_over (\\d+)(?: times?)?|$_over (\\d+) plays',
      (m) => _add(plays(RuleOperator.greaterThan, int.parse(m[1] ?? m[2]!))),
    );
    _take(
      '$_heard $_under (\\d+)(?: times?)?|$_under (\\d+) plays',
      (m) => _add(plays(RuleOperator.lessThan, int.parse(m[1] ?? m[2]!))),
    );
    _take(
      '$_heard (?:only )?(once|twice|(\\d+) times)',
      (m) => _add(
        plays(RuleOperator.equals, switch (m[1]) {
          'once' => 1,
          'twice' => 2,
          _ => int.parse(m[2]!),
        }),
      ),
    );
    _take('most played|$_heard (?:the )?most', (_) {
      sort = const SmartSort(SmartSortField.playCount, descending: true);
      _add(plays(RuleOperator.greaterThan, 0));
    });
    _take(
      "(?:$_not |un)(?:favou?rites?|favou?rited|loved|liked|starred)",
      (_) => _add(
        const SmartRule(
          field: SmartField.favourite,
          operator: RuleOperator.isFalse,
        ),
      ),
    );
    _take(
      '(?:i )?(?:favou?rites?|favou?rited|loved|liked|starred)',
      (_) => _add(
        const SmartRule(
          field: SmartField.favourite,
          operator: RuleOperator.isTrue,
        ),
        sure: false,
      ),
    );
  }

  void _rating() {
    SmartRule rated(RuleOperator op, [int? stars]) =>
        SmartRule(field: SmartField.rating, operator: op, number: stars);
    _take(
      'unrated|not rated|without (?:a )?rating',
      (_) => _add(rated(RuleOperator.isEmpty)),
    );
    // "At least 4" is "more than 3" to the rules.
    _take(
      '(?:rated )?(?:at least )?([1-5]) ?(?:\\+|stars? (?:or|and) '
      '(?:more|up|higher|better|over)|\\+ stars?)(?: stars?)?|'
      '(?:rated )?at least ([1-5])(?: stars?)',
      (m) => _add(
        rated(RuleOperator.greaterThan, int.parse(m[1] ?? m[2]!) - 1),
      ),
    );
    _take(
      '(?:rated )?(?:more than|over|above) ([1-5]) stars?|'
      'rated (?:more than|over|above) ([1-5])',
      (m) => _add(rated(RuleOperator.greaterThan, int.parse(m[1] ?? m[2]!))),
    );
    _take(
      '(?:rated )?(?:less than|under|below) ([1-5]) stars?|'
      'rated (?:less than|under|below) ([1-5])',
      (m) => _add(rated(RuleOperator.lessThan, int.parse(m[1] ?? m[2]!))),
    );
    _take(
      '(?:rated )?([1-5]|one|two|three|four|five)[- ]stars?|rated ([1-5])',
      (m) => _add(rated(RuleOperator.equals, _int(m[1] ?? m[2]!))),
    );
  }

  void _dates() {
    SmartRule added(RuleOperator op, RulePeriod period) =>
        SmartRule(field: SmartField.dateAdded, operator: op, period: period);
    SmartRule year(RuleOperator op, int from, [int? to]) => SmartRule(
      field: SmartField.year,
      operator: op,
      number: from,
      upper: to,
    );

    _take(
      '(?:added|new) (?:more than|over) $_n $_unit ago',
      (m) => _add(
        added(RuleOperator.notInLast, _period(_int(m[1]!), m[2]!)),
      ),
    );
    _take(
      '(?:added|new) (?:in the |this |the |within the )?(?:last |past )?'
      '(?:$_n )?$_unit',
      (m) => _add(
        added(
          RuleOperator.inLast,
          _period(m[1] == null ? 1 : _int(m[1]!), m[2]!),
        ),
      ),
    );
    _take(
      'added today',
      (_) => _add(
        added(RuleOperator.inLast, const RulePeriod(1, PeriodUnit.days)),
      ),
    );
    _take(
      'recently added|newly added|added recently|added lately',
      (_) => _add(added(RuleOperator.inLast, RulePeriod.month)),
    );

    const y = r'((?:19|20)\d\d)';
    _take(
      '(?:from )?(?:between )?$y ?(?:-|–|and|to) ?$y',
      (m) => _add(
        year(RuleOperator.between, int.parse(m[1]!), int.parse(m[2]!)),
      ),
    );
    _take(
      "(?:from |in )?(?:the )?(?:early |late )?(?:(19|20)?(\\d)0'?s|"
      '(${_decadeWords.keys.join('|')}))',
      (m) {
        final start = m[3] != null
            ? _decadeWords[m[3]]!
            : m[1] != null
            ? int.parse('${m[1]}${m[2]}0')
            : _century(int.parse(m[2]!) * 10);
        final early = m[0]!.contains('early ');
        final late = m[0]!.contains('late ');
        _add(
          year(
            RuleOperator.between,
            late ? start + 5 : start,
            early ? start + 4 : start + 9,
          ),
          sure: false,
        );
      },
    );
    _take(
      '(?:from |released )?(?:before|older than) $y',
      (m) => _add(year(RuleOperator.lessThan, int.parse(m[1]!))),
    );
    _take(
      '(?:from |released )?(?:after|newer than) $y',
      (m) => _add(year(RuleOperator.greaterThan, int.parse(m[1]!))),
    );
    _take(
      '(?:from |released )?since $y',
      (m) => _add(year(RuleOperator.greaterThan, int.parse(m[1]!) - 1)),
    );
    _take(
      '(?:from |released )?this year',
      (_) => _add(year(RuleOperator.equals, now.year)),
    );
    _take(
      '(?:from |released )?last year',
      (_) => _add(year(RuleOperator.equals, now.year - 1)),
    );
    _take(
      '(?:from |in |released in )?$y',
      (m) => _add(year(RuleOperator.equals, int.parse(m[1]!)), sure: false),
    );
  }

  void _lengths() {
    SmartRule length(RuleOperator op, int seconds, [int? to]) => SmartRule(
      field: SmartField.duration,
      operator: op,
      number: seconds,
      upper: to,
    );
    _take(
      '(?:between )?$_length$_minutes? ?(?:-|–|and|to) ?$_length$_minutes',
      (m) => _add(
        length(RuleOperator.between, _seconds(m[1]!), _seconds(m[2]!)),
      ),
    );
    // "Under 3:30" needs no unit, "under 3" does.
    _take(
      '$_under (?:$_length$_minutes|(\\d+:\\d\\d))(?: long)?',
      (m) => _add(length(RuleOperator.lessThan, _seconds(m[1] ?? m[2]!))),
    );
    _take(
      '$_over (?:$_length$_minutes|(\\d+:\\d\\d))(?: long)?',
      (m) => _add(length(RuleOperator.greaterThan, _seconds(m[1] ?? m[2]!))),
    );
    _take(
      'short',
      (_) => _add(length(RuleOperator.lessThan, 180), sure: false),
    );
    _take(
      'long',
      (_) => _add(length(RuleOperator.greaterThan, 360), sure: false),
    );
  }

  void _loudness() {
    void add(RuleOperator op) => _add(
      SmartRule(field: SmartField.loudness, operator: op),
      sure: false,
    );
    _take('loud', (_) => add(RuleOperator.isTrue));
    _take('quiet', (_) => add(RuleOperator.isFalse));
  }
}

/// The name closest to [query] among [names], for "Did you mean": at most a
/// typo per four letters away. Null when nothing is that close.
String? closestName(String query, Iterable<String> names) {
  final wanted = query.trim().toLowerCase();
  if (wanted.length < 4) return null;
  final allowed = (wanted.length / 4).floor().clamp(1, 3);
  String? best;
  var bestDistance = allowed + 1;
  for (final name in names) {
    final candidate = name.trim().toLowerCase();
    if (candidate == wanted) continue;
    if ((candidate.length - wanted.length).abs() >= bestDistance) continue;
    final distance = _distance(wanted, candidate, bestDistance);
    if (distance < bestDistance) {
      bestDistance = distance;
      best = name.trim();
      if (distance == 1) break;
    }
  }
  return best;
}

/// Edits between [a] and [b]; two letters swapped count once. Stops at
/// [limit].
int _distance(String a, String b, int limit) {
  var before = List<int>.filled(b.length + 1, 0);
  var previous = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final row = List<int>.filled(b.length + 1, i);
    var least = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      var value = previous[j - 1] + cost;
      if (previous[j] + 1 < value) value = previous[j] + 1;
      if (row[j - 1] + 1 < value) value = row[j - 1] + 1;
      if (i > 1 &&
          j > 1 &&
          a[i - 1] == b[j - 2] &&
          a[i - 2] == b[j - 1] &&
          before[j - 2] + 1 < value) {
        value = before[j - 2] + 1;
      }
      row[j] = value;
      if (value < least) least = value;
    }
    if (least >= limit) return limit;
    before = previous;
    previous = row;
  }
  return previous[b.length];
}
