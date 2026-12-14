import 'package:jplayer/src/domain/models/models.dart';

/// A track known only by its metadata, to be found on a server.
class TrackQuery {
  const TrackQuery({
    required this.title,
    required this.artist,
    this.album = '',
    this.discNumber = 1,
    this.trackNumber = 0,
    this.duration = Duration.zero,
  });

  factory TrackQuery.ofItem(LibraryItem item) => TrackQuery(
    title: item.name,
    artist: item.artistLabel,
    album: item.albumName ?? '',
    discNumber: item.discNumber ?? 1,
    trackNumber: item.indexNumber,
    duration: item.duration,
  );

  final String title;
  final String artist;
  final String album;
  final int discNumber;
  final int trackNumber;
  final Duration duration;

  /// A key that stays the same for this track between runs.
  String get key => [
    foldText(artist),
    foldText(album),
    foldTitle(title).key,
    '$discNumber',
    '$trackNumber',
  ].join('|');
}

/// What a server offers, in the terms [TrackQuery] uses.
typedef Candidate<T> = ({
  T value,
  String title,
  String artist,
  String album,
  int discNumber,
  int trackNumber,
  Duration duration,
});

const _durationSlack = Duration(seconds: 15);

const _diacritics = {
  'a': 'àáâãäåāăą',
  'c': 'çćĉċč',
  'd': 'ďđð',
  'e': 'èéêëēĕėęěё',
  'g': 'ĝğġģ',
  'h': 'ĥħ',
  'i': 'ìíîïĩīĭįı',
  'j': 'ĵ',
  'k': 'ķ',
  'l': 'ĺļľŀł',
  'n': 'ñńņňŉ',
  'o': 'òóôõöøōŏő',
  'r': 'ŕŗř',
  's': 'śŝşšș',
  't': 'ţťŧț',
  'u': 'ùúûüũūŭůűų',
  'w': 'ŵ',
  'y': 'ýÿŷ',
  'z': 'źżž',
  'ae': 'æ',
  'oe': 'œ',
  'ss': 'ß',
};

final Map<String, String> _folded = {
  for (final entry in _diacritics.entries)
    for (final rune in entry.value.runes) String.fromCharCode(rune): entry.key,
};

final _combining = RegExp(r'[̀-ͯ]');
final _punctuation = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// [value] in lower case without accents or punctuation, words space-separated.
String foldWords(String value) {
  final out = StringBuffer();
  for (final rune in value.toLowerCase().replaceAll('&', ' and ').runes) {
    final char = String.fromCharCode(rune);
    out.write(_folded[char] ?? char);
  }
  return out
      .toString()
      .replaceAll(_combining, '')
      .replaceAll(RegExp("['’]"), '')
      .replaceAll(_punctuation, ' ')
      .trim();
}

String foldText(String value) => foldWords(value).replaceAll(' ', '');

final _brackets = RegExp(r'[\(\[\{]([^\)\]\}]*)[\)\]\}]');
final _dashSuffix = RegExp(r'\s[-–—]\s+([^-–—]*)$');
final _featuring = RegExp(r'\s(?:feat\.?|ft\.?|featuring)\s.*$');
final _suffixWords = RegExp(
  r'\b(live|remix|mix|acoustic|instrumental|demo|karaoke|edit|unplugged|'
  r'cover|reprise|remaster|remastered|deluxe|edition|version|anniversary|'
  r'expanded|bonus|mono|stereo|feat|ft|featuring|part|pt)\b',
);
final _versionWord = RegExp(
  r'\b(live|remix|acoustic|instrumental|demo|karaoke|edit|unplugged|cover|'
  r'reprise|sped up|slowed)\b',
);
final _plainMix = RegExp(r'\bmix\b');
final _soundMix = RegExp(r'\b(mono|stereo|original|album)\b');
final _part = RegExp(r'\b(?:part|pt)\s+(\w+)');

/// A title split into what names the song and what names its version: a live
/// take, a remix or a second part is another recording, a remaster is not.
({String key, String base, Set<String> versions}) foldTitle(String title) {
  final versions = <String>{};
  void note(String suffix) {
    final words = foldWords(suffix);
    for (final match in _versionWord.allMatches(words)) {
      versions.add(match[1]!);
    }
    if (_plainMix.hasMatch(words) && !_soundMix.hasMatch(words)) {
      versions.add('remix');
    }
    final part = _part.firstMatch(words);
    if (part != null) versions.add('part ${part[1]}');
  }

  var rest = title.toLowerCase().replaceAllMapped(_brackets, (match) {
    note(match[1]!);
    return ' ';
  });
  while (true) {
    final dash = _dashSuffix.firstMatch(rest);
    if (dash == null || !_suffixWords.hasMatch(foldWords(dash[1]!))) break;
    note(dash[1]!);
    rest = rest.substring(0, dash.start);
  }
  rest = rest.replaceFirst(_featuring, '');
  final stripped = foldText(rest);
  // A title that is only a bracket, "(untitled)", keeps its own words.
  final base = stripped.isEmpty ? foldText(title) : stripped;
  final sorted = versions.toList()..sort();
  return (
    key: [base, ...sorted].join('+'),
    base: base,
    versions: versions,
  );
}

final _jointArtists = RegExp(
  r'\s*(?:,|;|/|\s(?:feat\.?|ft\.?|featuring)\s)\s*',
);

bool sameArtist(String a, String b) {
  final left = foldText(a);
  final right = foldText(b);
  if (left.isEmpty || right.isEmpty) return false;
  if (left == right) return true;
  String first(String value) =>
      foldText(value.toLowerCase().split(_jointArtists).first);
  return first(a) == right || left == first(b);
}

bool sameTitle(String a, String b) {
  final left = foldTitle(a);
  final right = foldTitle(b);
  return left.base.isNotEmpty &&
      left.base == right.base &&
      left.versions.length == right.versions.length &&
      left.versions.containsAll(right.versions);
}

bool sameAlbum(String a, String b) {
  final left = foldTitle(a).base;
  return left.isNotEmpty && left == foldTitle(b).base;
}

/// The candidate that is [query], or null when none is, or when there is no
/// telling which. Never guesses from a name alone.
///
/// [byPosition] also accepts a differently titled track at the same disc and
/// track number; only pass it for the tracks of a matched album.
Candidate<T>? matchTrack<T>(
  TrackQuery query,
  List<Candidate<T>> candidates, {
  bool byPosition = false,
}) {
  final titled = [
    for (final candidate in candidates)
      if (sameTitle(candidate.title, query.title) &&
          sameArtist(candidate.artist, query.artist))
        candidate,
  ];
  final onAlbum = [
    for (final candidate in titled)
      if (sameAlbum(candidate.album, query.album)) candidate,
  ];
  for (final tier in [onAlbum, titled]) {
    if (tier.isEmpty) continue;
    return _oneOf(query, tier);
  }
  if (!byPosition || query.trackNumber <= 0) return null;
  final placed = [
    for (final candidate in candidates)
      if (candidate.discNumber == query.discNumber &&
          candidate.trackNumber == query.trackNumber &&
          sameAlbum(candidate.album, query.album) &&
          sameArtist(candidate.artist, query.artist) &&
          _sameVersions(candidate.title, query.title) &&
          _closeEnough(query.duration, candidate.duration))
        candidate,
  ];
  return placed.length == 1 ? placed.single : null;
}

bool _sameVersions(String a, String b) {
  final left = foldTitle(a).versions;
  final right = foldTitle(b).versions;
  return left.length == right.length && left.containsAll(right);
}

bool _closeEnough(Duration wanted, Duration found) =>
    wanted <= Duration.zero ||
    found <= Duration.zero ||
    (wanted - found).abs() <= _durationSlack;

Candidate<T>? _oneOf<T>(TrackQuery query, List<Candidate<T>> tier) {
  final fitting = [
    for (final candidate in tier)
      if (_closeEnough(query.duration, candidate.duration)) candidate,
  ];
  if (fitting.isEmpty) return null;
  // Copies of one recording are interchangeable; clearly different lengths
  // with nothing to choose by are not.
  if (query.duration <= Duration.zero) {
    final lengths = [
      for (final candidate in fitting)
        if (candidate.duration > Duration.zero) candidate.duration,
    ]..sort();
    if (lengths.isNotEmpty && lengths.last - lengths.first > _durationSlack) {
      return null;
    }
  }
  // Of equals, the one at the same place on its disc.
  return fitting.firstWhere(
    (candidate) =>
        candidate.discNumber == query.discNumber &&
        candidate.trackNumber == query.trackNumber,
    orElse: () => fitting.first,
  );
}
