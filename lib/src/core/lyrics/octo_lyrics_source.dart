import 'package:jplayer/src/core/lyrics/lyrics_source.dart';
import 'package:jplayer/src/core/octo/octo_client.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// Lyrics of an external track, from the endpoint its ID belongs to.
class OctoLyricsSource implements LyricsSource {
  OctoLyricsSource(this._client);

  final OctoClient _client;

  @override
  String get id => 'octo';

  @override
  Future<Lyrics?> fetch(LyricsRequest request) async =>
      request.external ? _client.getLyrics(request.itemId) : null;
}
