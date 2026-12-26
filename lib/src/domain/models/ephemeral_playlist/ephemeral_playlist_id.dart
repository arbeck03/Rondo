import 'package:optional_features/genre_playlists.dart';

enum EphemeralPlaylistKind {
  likedSongs,
  onRepeat,
  instantMix,
  soundMix,
  genreInstantMix,
  genreMix,
  genreDiscovery,

  /// Daily Mix, Discover, Rediscover, ListenBrainz picks: made on the
  /// phone from the taste profile.
  dailyMix,
  smart,

  /// The endless mix; it has no songs of its own to open.
  drift,
}

class EphemeralPlaylistId {
  const EphemeralPlaylistId._(this.kind, this.key, this.createdAt);

  final EphemeralPlaylistKind kind;
  final String key;
  final DateTime? createdAt;

  static const likedSongsPrefix = 'jellybox:liked-songs:';
  static const onRepeatPrefix = 'jellybox:on-repeat:';
  static const smartPrefix = 'jellybox:smart:';
  static const dailyMixPrefix = 'rondo:daily:';
  static const drift = 'rondo:drift';
  static const instantMixPrefix = 'instant-mix:';
  static const soundSeedPrefix = 'sound:';
  static const genreRadioSeedPrefix = 'radio:';
  static const genreShuffleSeedPrefix = 'genre:';

  static final _stamp = RegExp(r':(\d+)$');

  static String likedSongs(String userId) => '$likedSongsPrefix$userId';

  static String onRepeat(String userId) => '$onRepeatPrefix$userId';

  static String smart(String key) => '$smartPrefix$key';

  /// A daily playlist; [slug] names it within the day (`daily-1`,
  /// `discover`…), [at] makes each day's id different.
  static String dailyMix(String slug, DateTime at) =>
      '$dailyMixPrefix$slug:${at.millisecondsSinceEpoch}';

  /// What a playlist's own cover is kept under: its ID, and for a daily
  /// playlist the ID without the day, so that the cover stays when it is
  /// made anew.
  static String coverKey(String id) {
    final parsed = parse(id);
    return parsed?.kind == EphemeralPlaylistKind.dailyMix
        ? '$dailyMixPrefix${parsed!.key}'
        : id;
  }

  static String instantMix(String seedId, DateTime at) =>
      '$instantMixPrefix$seedId:${at.millisecondsSinceEpoch}';

  static String soundSeed(String query) =>
      '$soundSeedPrefix${query.trim().toLowerCase()}';

  static String genreRadioSeed(String genre) =>
      '$genreRadioSeedPrefix${genre.trim().toLowerCase()}';

  static String genreShuffleSeed(String genre) =>
      '$genreShuffleSeedPrefix${genre.trim().toLowerCase()}';

  static EphemeralPlaylistId? parse(String id) {
    if (id == drift) {
      return const EphemeralPlaylistId._(
        EphemeralPlaylistKind.drift,
        '',
        null,
      );
    }
    if (id.startsWith(likedSongsPrefix)) {
      final userId = id.substring(likedSongsPrefix.length);
      if (userId.isEmpty) return null;
      return EphemeralPlaylistId._(
        EphemeralPlaylistKind.likedSongs,
        userId,
        null,
      );
    }
    if (id.startsWith(onRepeatPrefix)) {
      final userId = id.substring(onRepeatPrefix.length);
      if (userId.isEmpty) return null;
      return EphemeralPlaylistId._(
        EphemeralPlaylistKind.onRepeat,
        userId,
        null,
      );
    }
    if (id.startsWith(smartPrefix)) {
      final key = id.substring(smartPrefix.length);
      if (key.isEmpty) return null;
      return EphemeralPlaylistId._(EphemeralPlaylistKind.smart, key, null);
    }
    if (id.startsWith(dailyMixPrefix)) {
      final (slug, at) = _split(id.substring(dailyMixPrefix.length));
      if (slug.isEmpty) return null;
      return EphemeralPlaylistId._(EphemeralPlaylistKind.dailyMix, slug, at);
    }
    if (id.startsWith(instantMixPrefix)) {
      final (body, at) = _split(id.substring(instantMixPrefix.length));
      if (body.isEmpty) return null;
      if (body.startsWith(soundSeedPrefix)) {
        return EphemeralPlaylistId._(
          EphemeralPlaylistKind.soundMix,
          body.substring(soundSeedPrefix.length),
          at,
        );
      }
      for (final prefix in [genreRadioSeedPrefix, genreShuffleSeedPrefix]) {
        if (body.startsWith(prefix)) {
          return EphemeralPlaylistId._(
            EphemeralPlaylistKind.genreInstantMix,
            body.substring(prefix.length),
            at,
          );
        }
      }
      return EphemeralPlaylistId._(EphemeralPlaylistKind.instantMix, body, at);
    }
    if (isGeneratedPlaylistId(id)) {
      final genres = genreIdsOf(id);
      if (genres.isEmpty) return null;
      return EphemeralPlaylistId._(
        isDiscoveryPlaylistId(id)
            ? EphemeralPlaylistKind.genreDiscovery
            : EphemeralPlaylistKind.genreMix,
        genres.join(','),
        generatedPlaylistCreatedAt(id),
      );
    }
    return null;
  }

  static (String, DateTime?) _split(String body) {
    final stamp = _stamp.firstMatch(body);
    if (stamp == null || stamp.start == 0) return (body, null);
    return (
      body.substring(0, stamp.start),
      DateTime.fromMillisecondsSinceEpoch(int.parse(stamp.group(1)!)),
    );
  }

  static bool isEphemeral(String id) => parse(id) != null;

  static bool isLikedSongs(String id) =>
      parse(id)?.kind == EphemeralPlaylistKind.likedSongs;

  static bool isOnRepeat(String id) =>
      parse(id)?.kind == EphemeralPlaylistKind.onRepeat;

  static bool isSmart(String id) =>
      parse(id)?.kind == EphemeralPlaylistKind.smart;

  static bool isDrift(String? id) => id == drift;

  static bool isInstantMix(String id) => switch (parse(id)?.kind) {
    EphemeralPlaylistKind.instantMix ||
    EphemeralPlaylistKind.soundMix ||
    EphemeralPlaylistKind.genreInstantMix => true,
    _ => false,
  };

  static bool isGenerated(String id) => switch (parse(id)?.kind) {
    EphemeralPlaylistKind.genreMix ||
    EphemeralPlaylistKind.genreDiscovery ||
    EphemeralPlaylistKind.dailyMix => true,
    _ => false,
  };
}
