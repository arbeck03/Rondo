import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/domain/models/models.dart';

String smartFieldLabel(S s, SmartField field, {bool linked = false}) =>
    switch (field) {
      SmartField.title => s.fieldTitle,
      SmartField.artist => s.fieldArtist,
      SmartField.albumArtist => s.fieldAlbumArtist,
      SmartField.album => s.fieldAlbum,
      SmartField.genre => s.fieldGenre,
      SmartField.year => s.fieldYear,
      SmartField.duration => s.fieldLength,
      SmartField.codec => s.fieldFormat,
      SmartField.favourite => s.fieldFavourite,
      SmartField.loudness => s.fieldLoudness,
      SmartField.rating => s.fieldRating,
      SmartField.playCount => s.fieldPlays,
      SmartField.lastPlayed => s.fieldLastPlayed,
      SmartField.dateAdded => s.fieldAdded,
      SmartField.playlist => s.fieldPlaylist,
      SmartField.recentPlays => linked ? s.fieldPlaysLinked : s.fieldPlaysHere,
    };

String smartOperatorLabel(S s, SmartField field, RuleOperator operator) =>
    switch ((field, operator)) {
      (SmartField.playlist, RuleOperator.isAnyOf) => s.opIn,
      (SmartField.playlist, _) => s.opNotIn,
      (SmartField.lastPlayed, RuleOperator.isEmpty) => s.opNever,
      (SmartField.lastPlayed, RuleOperator.isNotEmpty) => s.opEver,
      (SmartField.dateAdded, RuleOperator.notInLast) => s.opBefore,
      (SmartField.duration, RuleOperator.greaterThan) => s.opLonger,
      (SmartField.duration, RuleOperator.lessThan) => s.opShorter,
      (_, RuleOperator.isAnyOf || RuleOperator.equals) => s.opIs,
      (_, RuleOperator.isNoneOf) => s.opIsnt,
      (_, RuleOperator.contains) => s.opContains,
      (_, RuleOperator.notContains) => s.opContainsNot,
      (_, RuleOperator.greaterThan) => s.opMore,
      (_, RuleOperator.lessThan) => s.opLess,
      (_, RuleOperator.between) => s.opBetween,
      (_, RuleOperator.inLast) => s.opInLast,
      (_, RuleOperator.notInLast) => s.opNotInLast,
      (_, RuleOperator.isEmpty) => s.opMissing,
      (_, RuleOperator.isNotEmpty) => s.opKnown,
      (SmartField.loudness, RuleOperator.isTrue) => s.opHigh,
      (SmartField.loudness, _) => s.opLow,
      (_, RuleOperator.isTrue) => s.opYes,
      (_, RuleOperator.isFalse) => s.opNo,
    };

/// "month", "3 weeks".
String periodLabel(S s, RulePeriod period) => switch (period.unit) {
  PeriodUnit.days => s.periodDays(period.amount),
  PeriodUnit.weeks => s.periodWeeks(period.amount),
  PeriodUnit.months => s.periodMonths(period.amount),
};

/// "a month", "3 weeks", before "ago".
String _agoLabel(S s, RulePeriod period) => switch (period.unit) {
  PeriodUnit.days => s.agoDays(period.amount),
  PeriodUnit.weeks => s.agoWeeks(period.amount),
  PeriodUnit.months => s.agoMonths(period.amount),
};

String numberLabel(num value) =>
    value == value.roundToDouble() ? '${value.round()}' : '$value';

/// What a rule compares with, short enough for a chip. Null when nothing was
/// chosen yet, or when the operator needs nothing.
String? smartValueLabel(S s, SmartRule rule) {
  if (!smartRuleTakesValue(rule) || !rule.isValid) return null;
  final minutes = rule.field == SmartField.duration;
  String number(num value) => minutes
      ? s.minutesOf(numberLabel(value / 60))
      : rule.field == SmartField.rating
      ? s.valueStars(value.round())
      : numberLabel(value);
  final value = switch (rule.operator) {
    RuleOperator.isAnyOf || RuleOperator.isNoneOf => _either(s, [
      for (final ref in rule.refs) ref.name,
    ]),
    RuleOperator.contains || RuleOperator.notContains => rule.text!.trim(),
    RuleOperator.equals when rule.usesText => rule.text!.trim(),
    RuleOperator.equals ||
    RuleOperator.greaterThan ||
    RuleOperator.lessThan => number(rule.number!),
    RuleOperator.between => s.rangeOf(
      minutes ? numberLabel(rule.number! / 60) : numberLabel(rule.number!),
      number(rule.upper!),
    ),
    RuleOperator.inLast ||
    RuleOperator.notInLast => periodLabel(s, rule.period!),
    _ => '',
  };
  return rule.field == SmartField.recentPlays
      ? s.valueTimesIn(value, periodLabel(s, rule.period!))
      : value;
}

bool smartRuleTakesValue(SmartRule rule) => switch (rule.operator) {
  RuleOperator.isEmpty ||
  RuleOperator.isNotEmpty ||
  RuleOperator.isTrue ||
  RuleOperator.isFalse => false,
  _ => true,
};

String _either(S s, List<String> names) => names.length < 2
    ? names.join()
    : s.ruleListOr(names.take(names.length - 1).join(', '), names.last);

/// One rule as words: "*played 0 times*". Bold is between asterisks.
String smartRuleWords(S s, SmartRule rule) {
  if (!rule.isValid) return s.ruleUnfinished;
  final op = rule.operator;
  final value = switch (rule.field) {
    SmartField.duration when rule.number != null => numberLabel(
      rule.number! / 60,
    ),
    _ when rule.usesRefs => _either(s, [for (final r in rule.refs) r.name]),
    _ when rule.usesText => '“${rule.text!.trim()}”',
    _ when rule.number != null => numberLabel(rule.number!),
    _ => '',
  }.replaceAll('*', '');
  final high = rule.upper == null
      ? ''
      : numberLabel(
          rule.field == SmartField.duration ? rule.upper! / 60 : rule.upper!,
        );
  final period = rule.period == null ? '' : periodLabel(s, rule.period!);

  /// A choice of names, or a word in the name.
  String named(
    String Function(String) any,
    String Function(String) none,
    String Function(String) has,
    String Function(String) hasNot,
  ) => switch (op) {
    RuleOperator.isAnyOf => any(value),
    RuleOperator.isNoneOf => none(value),
    RuleOperator.contains => has(value),
    _ => hasNot(value),
  };

  String plays() => switch (op) {
    RuleOperator.greaterThan => s.rulePlayedOver(rule.number!.round()),
    RuleOperator.lessThan => s.rulePlayedUnder(rule.number!.round()),
    RuleOperator.between => s.rulePlayedBetween(value, high),
    _ => s.rulePlayed(rule.number!.round()),
  };

  return switch (rule.field) {
    SmartField.title => switch (op) {
      RuleOperator.equals => s.ruleTitleIs(value),
      RuleOperator.contains => s.ruleTitleHas(value),
      _ => s.ruleTitleHasNot(value),
    },
    SmartField.artist => named(
      s.ruleBy,
      s.ruleNotBy,
      s.ruleArtistHas,
      s.ruleArtistHasNot,
    ),
    SmartField.albumArtist => named(
      s.ruleAlbumsBy,
      s.ruleNotAlbumsBy,
      s.ruleAlbumsByHas,
      s.ruleAlbumsByHasNot,
    ),
    SmartField.album => named(
      s.ruleFrom,
      s.ruleNotFrom,
      s.ruleAlbumHas,
      s.ruleAlbumHasNot,
    ),
    SmartField.genre =>
      op == RuleOperator.isEmpty
          ? s.ruleNoGenre
          : named(
              s.ruleGenre,
              s.ruleNotGenre,
              s.ruleGenreHas,
              s.ruleGenreHasNot,
            ),
    SmartField.codec =>
      op == RuleOperator.isAnyOf ? s.ruleFormat(value) : s.ruleNotFormat(value),
    SmartField.playlist =>
      op == RuleOperator.isAnyOf
          ? s.ruleInPlaylist(value)
          : s.ruleNotInPlaylist(value),
    SmartField.year => switch (op) {
      RuleOperator.greaterThan => s.ruleYearAfter(value),
      RuleOperator.lessThan => s.ruleYearBefore(value),
      RuleOperator.between => s.ruleYearBetween(value, high),
      RuleOperator.isEmpty => s.ruleNoYear,
      RuleOperator.isNotEmpty => s.ruleHasYear,
      _ => s.ruleYearIs(value),
    },
    SmartField.rating => switch (op) {
      RuleOperator.greaterThan => s.ruleRatedOver(value),
      RuleOperator.lessThan => s.ruleRatedUnder(value),
      RuleOperator.between => s.ruleRatedBetween(value, high),
      RuleOperator.isEmpty => s.ruleNotRated,
      RuleOperator.isNotEmpty => s.ruleHasRating,
      _ => s.ruleRated(value),
    },
    SmartField.duration => switch (op) {
      RuleOperator.greaterThan => s.ruleLonger(value),
      RuleOperator.lessThan => s.ruleShorter(value),
      RuleOperator.between => s.ruleLastsBetween(value, high),
      _ => s.ruleLasts(value),
    },
    SmartField.favourite =>
      op == RuleOperator.isTrue ? s.ruleFavourite : s.ruleNotFavourite,
    SmartField.loudness => op == RuleOperator.isTrue ? s.ruleLoud : s.ruleQuiet,
    SmartField.playCount => plays(),
    SmartField.recentPlays => s.rulePlaysHere(plays(), period),
    SmartField.lastPlayed => switch (op) {
      RuleOperator.inLast => s.rulePlayedInLast(period),
      RuleOperator.notInLast => s.ruleNotPlayedInLast(period),
      RuleOperator.isEmpty => s.ruleNeverPlayed,
      _ => s.ruleEverPlayed,
    },
    SmartField.dateAdded => switch (op) {
      RuleOperator.inLast => s.ruleAddedInLast(period),
      RuleOperator.notInLast => s.ruleAddedBefore(_agoLabel(s, rule.period!)),
      RuleOperator.isEmpty => s.ruleNoAddedDate,
      _ => s.ruleHasAddedDate,
    },
  };
}

/// One rule as a chip of board `Ask`: "Length: under 3:00".
String smartRuleChip(S s, SmartRule rule) {
  final field = smartFieldLabel(s, rule.field);
  final op = rule.operator;
  if (rule.field == SmartField.playCount &&
      op == RuleOperator.equals &&
      rule.number == 0) {
    return s.chipOf(field, s.chipNone);
  }
  String number(num value) => switch (rule.field) {
    SmartField.duration =>
      '${value ~/ 60}:${'${value.round() % 60}'.padLeft(2, '0')}',
    SmartField.rating => s.valueStars(value.round()),
    _ => numberLabel(value),
  };
  final value = switch (op) {
    RuleOperator.greaterThan => s.chipOver(number(rule.number!)),
    RuleOperator.lessThan => s.chipUnder(number(rule.number!)),
    RuleOperator.between => s.rangeOf(
      number(rule.number!),
      number(rule.upper!),
    ),
    RuleOperator.inLast => s.chipInLast(periodLabel(s, rule.period!)),
    RuleOperator.notInLast => s.chipNotInLast(periodLabel(s, rule.period!)),
    RuleOperator.isEmpty => s.chipNone,
    _ when smartRuleTakesValue(rule) => smartValueLabel(s, rule) ?? '',
    _ => smartOperatorLabel(s, rule.field, op),
  };
  return s.chipOf(field, value);
}

String _groupWords(S s, RuleGroup group, {bool inner = false}) {
  final parts = [
    for (final child in group.children)
      switch (child) {
        SmartRule() => smartRuleWords(s, child),
        RuleGroup(:final children) when children.isEmpty => null,
        RuleGroup() => _groupWords(s, child, inner: true),
      },
  ].nonNulls.toList();
  final words = parts.join(group.match == RuleMatch.all ? ', ' : s.ruleOr);
  return inner && parts.length > 1 ? '($words)' : words;
}

/// The rules as a sentence: "Songs *played 0 times*, added *more than a month
/// ago*. Oldest first." Bold is between asterisks.
String smartRulesWords(S s, SmartRules rules) {
  final words = _groupWords(s, rules.root);
  return [
    if (words.isEmpty) s.ruleSongs else '${s.ruleSongs} $words',
    smartSortLabel(s, rules.sort),
    if (rules.maxSongs case final max?) s.atMostSongs(max),
    if (rules.maxMinutes case final max?) s.atMostMinutes(max),
    if (rules.maxPerArtist case final max?) s.perArtist(max),
  ].map((sentence) => '$sentence.').join(' ');
}

/// The rules alone, in one line without bold: "Played 0 times, added more than
/// a month ago, not Live".
String smartRulesLine(S s, SmartRules rules) {
  final words =
      [
            _groupWords(s, rules.root),
            if (rules.maxSongs case final max?) s.atMostSongs(max),
            if (rules.maxMinutes case final max?) s.atMostMinutes(max),
            if (rules.maxPerArtist case final max?) s.perArtist(max),
          ]
          .where((part) => part.isNotEmpty)
          .indexed
          .map(
            (part) => part.$1 == 0 ? part.$2 : _lowerFirst(part.$2),
          );
  final line = words.join(', ').replaceAll('*', '');
  return line.isEmpty ? '' : line[0].toUpperCase() + line.substring(1);
}

String _lowerFirst(String text) =>
    text.isEmpty ? text : text[0].toLowerCase() + text.substring(1);

String smartSortLabel(S s, SmartSort sort) => switch (sort.field) {
  SmartSortField.random => s.orderRandom,
  SmartSortField.title => sort.descending ? s.orderTitleDown : s.orderTitle,
  SmartSortField.artist => sort.descending ? s.orderArtistDown : s.orderArtist,
  SmartSortField.album => sort.descending ? s.orderAlbumDown : s.orderAlbum,
  SmartSortField.year => sort.descending ? s.orderYearDown : s.orderYear,
  SmartSortField.duration => sort.descending ? s.orderLongest : s.orderShortest,
  SmartSortField.playCount =>
    sort.descending ? s.orderMostPlayed : s.orderLeastPlayed,
  SmartSortField.lastPlayed =>
    sort.descending ? s.orderPlayedLast : s.orderPlayedLongAgo,
  SmartSortField.dateAdded => sort.descending ? s.orderNewest : s.orderOldest,
  SmartSortField.rating => sort.descending ? s.orderBest : s.orderWorst,
  SmartSortField.recentPlays =>
    sort.descending ? s.orderPlayedLately : s.orderPlayedLatelyDown,
};

String smartRefreshLabel(S s, SmartRefresh refresh) => switch (refresh) {
  SmartRefresh.live => s.everyTimeYouOpenIt,
  SmartRefresh.daily => s.everyDayLabel,
  SmartRefresh.weekly => s.everyWeekLabel,
  SmartRefresh.manual => s.onlyWhenYouAskLabel,
};

/// The same, inside a sentence.
String smartRefreshWords(S s, SmartRefresh refresh) => switch (refresh) {
  SmartRefresh.live => s.everyTimeYouOpen,
  SmartRefresh.daily => s.everyDay,
  SmartRefresh.weekly => s.everyWeek,
  SmartRefresh.manual => s.onlyWhenYouAsk,
};

String smartUpdatedLabel(S s, DateTime refreshedAt, {required DateTime now}) {
  final age = now.difference(refreshedAt);
  if (age < const Duration(minutes: 1)) return s.justNow;
  if (age < const Duration(hours: 1)) return s.minutesAgo(age.inMinutes);
  if (age < const Duration(days: 1)) return s.hoursAgo(age.inHours);
  if (age < const Duration(days: 2)) return s.yesterday;
  return s.daysAgo(age.inDays);
}
