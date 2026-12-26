import 'package:optional_features/catalog.dart';

/// Tells an artist's own releases from those of others with the same name.
///
/// Deezer puts artists who share a name on one page: the Russian rapper
/// BOOKER's holds a house producer's, an R&B singer's and a pop band's
/// releases too. The ones known to be the artist's, in the library or on
/// MusicBrainz, show which labels and which other artists they work with; a
/// release with neither is someone else's.

/// Fewer releases than this known to be the artist's say too little about
/// the others, which are then all kept.
const namesakeMinimumKnown = 5;

final _betweenLabels = RegExp(
  r'\s*(?:[,/;]|\s-\s|\sпо лицензии\s)\s*',
  caseSensitive: false,
);

/// What DistroKid puts for "no label"; a number of its own for each account.
final _unnamedLabel = RegExp(r'^\d+recordsdk$');

const _anyonesLabels = {
  '',
  'independent',
  'selfreleased',
  'records',
  'music',
  'entertainment',
};

/// The labels named in [label] that tell artists apart: not "Independent",
/// nor the artist's own [name], which a namesake uses as well.
Set<String> labelsOf(String? label, {required String name}) => {
  for (final part in (label ?? '').split(_betweenLabels))
    if (normalizeCatalogName(part) case final key
        when !_anyonesLabels.contains(key) &&
            !_unnamedLabel.hasMatch(key) &&
            key != normalizeCatalogName(name))
      key,
};

final _scripts = {
  for (final script in [
    'Cyrillic',
    'Greek',
    'Hebrew',
    'Arabic',
    'Han',
    'Hangul',
    'Hiragana',
    'Katakana',
    'Thai',
    'Armenian',
    'Georgian',
  ])
    script: RegExp('\\p{Script=$script}', unicode: true),
};

Set<String> _scriptsOf(String title) => {
  for (final MapEntry(:key, :value) in _scripts.entries)
    if (value.hasMatch(title)) key,
};

/// Whether [label] is the artist's own [name]: they put it out themselves.
bool _selfReleased(String? label, String name) =>
    label != null && normalizeCatalogName(label) == normalizeCatalogName(name);

/// The IDs of those of [doubtful] that are a namesake's, going by the
/// releases [known] to be the artist's. [credits] are by release ID; a
/// release without any is kept.
Set<String> namesakeReleases({
  required String name,
  required String artistId,
  required List<CatalogAlbum> known,
  required List<CatalogAlbum> doubtful,
  required Map<String, ReleaseCredits> credits,
}) {
  if (known.length < namesakeMinimumKnown) return const {};
  final labels = <String>{};
  final others = <String>{};
  final scripts = <String, int>{};
  for (final album in known) {
    final credit = credits[album.id];
    labels.addAll(labelsOf(credit?.label, name: name));
    others.addAll(credit?.artistIds ?? const []);
    for (final script in _scriptsOf(album.title)) {
      scripts[script] = (scripts[script] ?? 0) + 1;
    }
  }
  others.remove(artistId);
  // One who puts out music under their own name may well have done so again.
  final selfReleases = known.any(
    (album) => _selfReleased(credits[album.id]?.label, name),
  );
  // An artist whose labels say nothing can't be told apart by them.
  if (labels.isEmpty) return const {};
  final written = {
    for (final MapEntry(:key, :value) in scripts.entries)
      if (value >= 3) key,
  };
  return {
    for (final album in doubtful)
      if (credits[album.id] case final credit?
          when labelsOf(
                credit.label,
                name: name,
              ).intersection(labels).isEmpty &&
              !(selfReleases && _selfReleased(credit.label, name)) &&
              !credit.artistIds.any(others.contains) &&
              _scriptsOf(album.title).intersection(written).isEmpty)
        album.id,
  };
}
