/// The kinds of genre that get their own picture.
enum GenreFamily {
  metal,
  hipHop,
  punk,
  electronic,
  ambient,
  classical,
  jazz,
  blues,
  soul,
  reggae,
  latin,
  country,
  folk,
  indie,
  rock,
  pop,
  other;

  /// Word starts that put a name in a family, tried in this order, so
  /// "Indie Rock" is indie, "Folk Rock" folk and "Synthpop" electronic.
  static const _keywords = <GenreFamily, List<String>>{
    metal: [
      'metal', 'deathcore', 'grindcore', 'djent', 'doom', 'sludge', //
      'thrash', 'black metal', 'heavy',
    ],
    hipHop: [
      'hip hop', 'hiphop', 'rap', 'trap', 'grime', 'drill', 'boom bap', //
      'crunk', 'gangsta', 'phonk',
    ],
    punk: [
      'punk', 'hardcore', 'emo', 'screamo', 'noise', 'industrial', //
      'riot grrrl', 'post hardcore',
    ],
    electronic: [
      'electro', 'techno', 'house', 'trance', 'edm', 'dubstep', 'dnb', //
      'drum and bass', 'drum n bass', 'd and b', 'jungle', 'breakbeat',
      'idm', 'synth', 'hardstyle', 'garage house', 'uk garage', 'bass music',
      'eurodance', 'big beat', 'footwork', 'club',
    ],
    ambient: [
      'ambient', 'new age', 'chill', 'downtempo', 'lo fi', 'lofi', 'drone', //
      'meditat', 'sleep', 'relax', 'trip hop',
    ],
    classical: [
      'classical', 'baroque', 'opera', 'orchestr', 'symphon', 'chamber', //
      'choral',
      'soundtrack',
      'score',
      'film',
      'romantic',
      'contemporary classical',
      'minimalism', 'piano', 'neoclassical',
    ],
    jazz: ['jazz', 'swing', 'bebop', 'bop', 'big band', 'fusion', 'lounge'],
    blues: ['blues', 'delta'],
    soul: [
      'soul', 'r and b', 'rnb', 'randb', 'funk', 'gospel', 'motown', //
      'neo soul', 'quiet storm',
    ],
    reggae: [
      'reggae', 'ska', 'dub', 'dancehall', 'rocksteady', 'afro', //
    ],
    latin: [
      'latin', 'salsa', 'reggaeton', 'cumbia', 'bachata', 'samba', 'tango', //
      'flamenco', 'merengue', 'bossa', 'mpb', 'mariachi', 'corrido',
    ],
    country: ['country', 'western', 'honky', 'outlaw', 'bluegrass'],
    folk: [
      'folk', 'acoustic', 'singer songwriter', 'celtic', 'americana', //
      'world', 'traditional', 'chanson', 'bard',
    ],
    indie: [
      'indie', 'alternative', 'alt ', 'shoegaze', 'dream pop', 'post rock', //
      'math rock', 'slowcore', 'bedroom', 'experimental', 'art rock',
    ],
    rock: [
      'rock', 'grunge', 'garage', 'psychedel', 'prog', 'surf', 'britpop', //
      'stoner',
    ],
    pop: [
      'pop', 'dance', 'disco', 'schlager', 'idol', 'boy band', 'girl group', //
      'eurovision',
    ],
  };

  /// The family of a genre name, by the first keyword that starts a word.
  static GenreFamily of(String name) {
    final words = ' ${_normalise(name)} ';
    for (final MapEntry(key: family, value: keywords) in _keywords.entries) {
      for (final keyword in keywords) {
        if (words.contains(' $keyword')) return family;
      }
    }
    return other;
  }

  /// Lower case, `&` as "and", anything else that isn't a letter or digit
  /// as a single space: "R&B" → "r and b", "Hip-Hop" → "hip hop".
  static String _normalise(String name) => name
      .toLowerCase()
      .replaceAll('&', ' and ')
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
      .trim();
}
