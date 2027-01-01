import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/recommendations/mix_maker.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/todays_playlists_provider.dart';

/// Why there is this mix, in the words of the rule that made it. Null when
/// no rule says so: a Daily Mix, or a mix made by the server.
String? mixReason(S s, LibraryItem mix) {
  final slug = mixSlugOf(mix.id);
  return switch (slug) {
    null => null,
    'discover' => s.mixNeverHeard,
    'rediscover' => s.mixNotLately,
    'listenbrainz' => s.mixFromListenBrainz,
    // Time-of-day mixes already say so in their title ("Evening hours", etc.).
    _ when MixMaker.partOf(slug) != null => null,
    // These come with their reason: the genre skipped least, how many songs
    // were never played.
    _ when MixMaker.isTunable(slug) => mix.overview,
    _ => null,
  };
}
