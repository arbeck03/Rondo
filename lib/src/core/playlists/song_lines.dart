import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// The lines of a pasted list that name something.
List<String> songLinesOf(String text) => [
  for (final line in text.split(RegExp(r'[\r\n\u2028]+')))
    if (_key(line).isNotEmpty) line.trim(),
];

final _apostrophes = RegExp("['’‘ʼ`´]");

/// Letters people leave the accents off when they type a list.
final _plainLetters = {
  for (final (plain, accented) in const [
    ('a', 'àáâãäåāă'),
    ('c', 'çćč'),
    ('e', 'èéêëēě'),
    ('i', 'ìíîïī'),
    ('n', 'ñńň'),
    ('o', 'òóôõöøō'),
    ('s', 'śš'),
    ('u', 'ùúûüūů'),
    ('y', 'ýÿ'),
    ('z', 'źżž'),
  ])
    for (final letter in accented.split('')) letter: plain,
};
final _accented = RegExp('[${_plainLetters.keys.join()}]');

/// [searchKey], for which ё is also е, é is e and an apostrophe is nothing.
/// Letters written as two characters (и and a breve) become one first.
String _key(String text) => searchKey(
  text
      .toLowerCase()
      .replaceAll('и\u0306', 'й')
      .replaceAll(RegExp('(?<=[a-z])[\u0300-\u036f]+'), '')
      .replaceAllMapped(_accented, (letter) => _plainLetters[letter[0]]!)
      .replaceAll('е\u0308', 'е')
      .replaceAll('ё', 'е')
      .replaceAll(_apostrophes, ''),
);

String _joined(String key) => key.replaceAll(' ', '');

/// Words between artists; a line may have others than the library.
const _joiners = {'and', 'и', 'feat', 'ft', 'featuring', 'x', 'vs', 'with'};

final _bullet = RegExp(r'^\s*[-–—•*·▪●♪]+\s*');

/// "4:05" at the end.
final _duration = RegExp(r'\s+[(\[]?\d{1,2}:\d{2}(:\d{2})?[)\]]?\s*$');

/// "1.", "1)", "[1]", "#1", "№1" before a song.
final _number = RegExp(r'^\s*[(\[#№]?\s*\d{1,3}\s*[.):\]]+\s*(?=\D|\d+\D)');

/// "01 - " and "01 ": may be a title as well ("22 - Taylor Swift").
final _looseNumber = RegExp(r'^\s*(?:[#№]?\d{1,3}\s*(?:[-–—]\s+|\t)|0\d\s+)');

/// "(Remastered 2011)" and " - 2011 Remaster".
final _brackets = RegExp(r'\s*[(\[][^)\]]*[)\]]');
final _version = RegExp(
  r'\s[-–—]\s[^-–—]*\b(remaster(ed)?|version|edit|mix|live|mono|stereo)\b.*$',
  caseSensitive: false,
);

final _dash = RegExp(r'\s+[-–—−]+\s+|\s*[–—|\t]\s*');

class _Entry {
  _Entry(this.song)
    : title = _key(song.name),
      plainTitle = _key(
        song.name.replaceAll(_brackets, ' ').replaceAll(_version, ' '),
      ),
      artist = {
        for (final artist in song.effectiveArtists)
          ..._key(artist.name).split(' '),
        ..._key(song.albumArtist ?? '').split(' '),
      }..remove(''),
      artists = [
        for (final artist in song.effectiveArtists)
          {..._key(artist.name).split(' ')}..remove(''),
      ];

  final LibraryItem song;
  final String title;
  final String plainTitle;

  /// Every word of the artists, and the words of each.
  final Set<String> artist;
  final List<Set<String>> artists;

  bool isBy(List<String> words) {
    final names = words.where((word) => !_joiners.contains(word));
    if (names.isEmpty) return false;
    if (names.every(artist.contains)) return true;
    // "Queen & David Bowie" where the library has Queen alone.
    return names.length < words.length &&
        artists.any((one) => one.isNotEmpty && names.toSet().containsAll(one));
  }
}

/// Finds the songs that lines of a list mean: "Song", "Song - Artist" or
/// "Artist - Song", whatever the letter case, punctuation and numbering.
class SongLineIndex {
  SongLineIndex(Iterable<LibraryItem> songs) {
    songs.forEach(_add);
  }

  /// Made a few milliseconds at a time, so a large library doesn't freeze
  /// the screen.
  static Future<SongLineIndex> inSteps(Iterable<LibraryItem> songs) async {
    final index = SongLineIndex(const []);
    final watch = Stopwatch()..start();
    for (final song in songs) {
      index._add(song);
      if (watch.elapsedMilliseconds < 4) continue;
      await Future<void>.delayed(Duration.zero);
      watch.reset();
    }
    return index;
  }

  static const maxMatches = 20;

  final _byTitle = <String, List<_Entry>>{};
  final _byWord = <String, List<_Entry>>{};
  List<String>? _sorted;

  bool get isEmpty => _byTitle.isEmpty;

  void _add(LibraryItem song) {
    final entry = _Entry(song);
    for (final title in {_joined(entry.title), _joined(entry.plainTitle)}) {
      if (title.isNotEmpty) (_byTitle[title] ??= []).add(entry);
    }
    for (final word in {
      ...entry.title.split(' '),
      ...entry.artist,
    }) {
      if (word.isNotEmpty) (_byWord[word] ??= []).add(entry);
    }
    _sorted = null;
  }

  /// The songs [line] may mean, best first; only the exact ones when there
  /// are any.
  List<LibraryItem> find(String line) {
    final text = line.replaceFirst(_bullet, '').replaceFirst(_duration, '');
    final numbered = text.replaceFirst(_number, '');
    final loose = text.replaceFirst(_looseNumber, '');
    // The number may belong to the title: "99 Problems", "22 - Taylor Swift".
    final readings = [
      if (numbered != text) numbered,
      text,
      if (loose != text) loose,
    ];
    final plain = [
      for (final reading in readings)
        for (final shorter in [
          reading.replaceAll(_brackets, ' '),
          reading.replaceAll(_brackets, ' ').replaceFirst(_version, ''),
          if (reading.contains(',')) reading.replaceAll(',', ' & '),
        ])
          if (shorter != reading) shorter,
    ];
    for (final reading in [...readings, ...plain]) {
      final found = _exact(_key(reading));
      if (found.isNotEmpty) return found;
    }
    for (final reading in [
      if (numbered != text) numbered else if (loose != text) loose,
      if (numbered == text) text,
      ...plain,
    ]) {
      final found = _byWords(_key(reading));
      if (found.isNotEmpty) return found;
    }
    return const [];
  }

  /// Songs whose title is all of [key], or all but the artist.
  List<LibraryItem> _exact(String key) {
    final words = key.split(' ');
    final found = <String, LibraryItem>{};
    void titled(List<String> title, List<String> artist) {
      for (final entry in _byTitle[title.join()] ?? const <_Entry>[]) {
        if (entry.isBy(artist)) found[entry.song.id] = entry.song;
      }
    }

    for (var i = 1; i < words.length; i++) {
      final start = words.sublist(0, i);
      final end = words.sublist(i);
      titled(end, start);
      titled(start, end);
    }
    for (final entry in _byTitle[words.join()] ?? const <_Entry>[]) {
      found[entry.song.id] = entry.song;
    }
    return found.values.take(maxMatches).toList();
  }

  /// Songs with a word starting with each one of [key], one of them at
  /// least in the title.
  List<LibraryItem> _byWords(String key) {
    final all = key.split(' ')..remove('');
    final words = [
      for (final word in all)
        if (!_joiners.contains(word)) word,
    ];
    if (words.isEmpty) return const [];
    Set<_Entry>? fitting;
    for (final word in words) {
      final having = _startingWith(word);
      fitting = fitting == null ? having : fitting.intersection(having);
      if (fitting.isEmpty) return const [];
    }
    bool inTitle(_Entry entry) => entry.title
        .split(' ')
        .any((word) => words.any((wanted) => word.startsWith(wanted)));
    final found = [...fitting!.where(inTitle)];
    int rank(_Entry entry) => entry.title.startsWith(key) ? 0 : 1;
    found.sort((a, b) {
      final first = rank(a).compareTo(rank(b));
      return first != 0 ? first : a.title.length.compareTo(b.title.length);
    });
    return [for (final entry in found.take(maxMatches)) entry.song];
  }

  Set<_Entry> _startingWith(String start) {
    final sorted = _sorted ??= [..._byWord.keys]..sort();
    var low = 0;
    var high = sorted.length;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      if (sorted[middle].compareTo(start) < 0) {
        low = middle + 1;
      } else {
        high = middle;
      }
    }
    return {
      for (; low < sorted.length && sorted[low].startsWith(start); low++)
        ..._byWord[sorted[low]]!,
    };
  }

  /// What to ask a server for: most look for the title alone, and either
  /// side of a dash may be it.
  static List<String> termsOf(String line) {
    final text = line
        .replaceFirst(_bullet, '')
        .replaceFirst(_duration, '')
        .replaceFirst(_number, '')
        .replaceFirst(_looseNumber, '')
        .replaceAll(_brackets, ' ')
        .trim();
    final parts = [
      for (final part in text.split(_dash))
        if (nameKey(part).isNotEmpty) part.trim(),
    ];
    if (parts.isEmpty) return [line.trim()];
    return parts.length == 1 ? parts : [parts[1], parts[0]];
  }
}
