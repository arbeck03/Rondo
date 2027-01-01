import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/share/share_client.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:jplayer/src/data/backend/subsonic/subsonic_credentials.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';
import 'package:optional_features/catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Optional build-time default for local builds; empty in published ones.
const _defaultShareUrl = String.fromEnvironment('SHARE_URL');

typedef ShareClientFactory =
    ShareClient Function(String url, SubsonicCredentials credentials);

final shareClientFactoryProvider = Provider<ShareClientFactory>(
  (ref) =>
      (url, credentials) => ShareClient(baseUrl: url, credentials: credentials),
);

/// The address of the listener's `rondo-share` service, kept per server and
/// user. Empty until they add one in Settings, Connections.
class ShareUrlNotifier extends StateNotifier<String> {
  ShareUrlNotifier(this._ref, {String? serverId, String? userId})
    : _key = serverId == null || userId == null
          ? null
          : urlKey(serverId, userId),
      super('') {
    ready = _restore();
  }

  static String urlKey(String serverId, String userId) =>
      'share_url.$serverId|$userId';

  static Future<void> forget(
    SharedPreferences prefs, {
    required String serverId,
    required String userId,
  }) => prefs.remove(urlKey(serverId, userId));

  final Ref _ref;
  final String? _key;

  /// Completes once the saved address has been read.
  late final Future<void> ready;

  Future<void> _restore() async {
    final key = _key;
    if (key == null) return;
    final prefs = await _ref.read(sharedPreferencesProvider.future);
    if (mounted) state = prefs.getString(key) ?? _defaultShareUrl;
  }

  /// Saves [input], or forgets the address when it is empty. False when it
  /// is not an https address.
  Future<bool> save(String input) async {
    final key = _key;
    if (key == null) return false;
    final prefs = await _ref.read(sharedPreferencesProvider.future);
    if (input.trim().isEmpty) {
      await prefs.remove(key);
      if (mounted) state = '';
      return true;
    }
    final base = ShareClient.normalizeUrl(input);
    if (base == null) return false;
    await prefs.setString(key, base);
    if (mounted) state = base;
    return true;
  }
}

final shareUrlProvider = StateNotifierProvider<ShareUrlNotifier, String>((ref) {
  final user = ref.watch(currentUserProvider);
  return ShareUrlNotifier(
    ref,
    serverId: ref.watch(currentServerIdProvider),
    userId: user?.userId,
  );
});

/// Sharing is offered when the server speaks Subsonic, an address is set, and
/// outside services have not been cut off.
final shareAvailableProvider = Provider<bool>(
  (ref) =>
      !ref.watch(onlyMyServerProvider) &&
      ref.watch(shareUrlProvider).isNotEmpty &&
      ref.watch(currentServerTypeProvider) == ServerType.subsonic,
);

/// Makes links for albums and songs (both from Navidrome and through Octo).
class ShareMaker {
  ShareMaker(this._client, this._userName);

  final ShareClient _client;
  final String? _userName;

  /// Verifies the share service accepts the listener's credentials.
  Future<void> validate() => _client.validate();

  /// A link to the album of [item] (an album, or a song of one), opening on
  /// the song when [item] is one.
  Future<Uri> link(LibraryItem item) {
    final isSong = item.kind == ItemKind.song;
    final fromOcto = item.octoExternal;
    return _client.create(
      albumId: isSong ? (fromOcto ? null : item.albumId) : item.id,
      songId: isSong ? item.id : null,
      octo: fromOcto,
      sharedBy: _userName,
      title: fromOcto ? (item.albumName ?? item.name) : null,
      artist: fromOcto ? item.artistLabel : null,
      year: fromOcto ? item.productionYear : null,
      genre: fromOcto ? item.genres.firstOrNull : null,
      coverUrl: fromOcto ? item.externalCoverUrl : null,
    );
  }

  /// A link to a browsed catalog album whose tracks play through Octo (or
  /// from Navidrome for any tracks the listener already owns).
  Future<Uri> linkCatalogAlbum(
    CatalogAlbumDetail detail,
    List<LibraryItem> songs, {
    LibraryItem? focusSong,
  }) {
    final album = detail.album;
    final genre = album.additionalData['genre'];
    final tracks = [
      for (final (i, song) in songs.indexed)
        ShareTrack(
          id: song.id,
          title: song.name,
          artist: song.artistLabel,
          number: song.indexNumber > 0 ? song.indexNumber : i + 1,
          discNumber: song.discNumber ?? 1,
          duration: song.duration,
          fromOcto: song.octoExternal,
        ),
    ];
    final hasOcto = tracks.any((t) => t.fromOcto);
    return _client.create(
      albumId: album.id,
      songId: focusSong?.id,
      octo: hasOcto,
      sharedBy: _userName,
      title: album.title,
      artist: album.artistName,
      year: album.releaseDate?.year,
      genre: genre is String && genre.isNotEmpty ? genre : null,
      coverUrl: album.coverUrl,
      tracks: tracks,
    );
  }
}

/// Null while there is no address, outside services are cut off, or there is
/// no Subsonic login to make links with.
final shareMakerProvider = Provider<ShareMaker?>((ref) {
  if (!ref.watch(shareAvailableProvider)) return null;
  final url = ref.watch(shareUrlProvider);
  final user = ref.watch(currentUserProvider);
  if (url.isEmpty || user == null) return null;
  final credentials = SubsonicCredentials.decode(
    username: user.userId,
    encodedToken: user.token,
  );
  if (credentials == null) return null;
  return ShareMaker(
    ref.read(shareClientFactoryProvider)(url, credentials),
    user.userId,
  );
});

/// Tests a candidate share-service [url] with the signed-in account's login.
Future<ShareError?> testShareService(WidgetRef ref, String url) async {
  final base = ShareClient.normalizeUrl(url);
  if (base == null) return ShareError.notSupported;
  final user = ref.read(currentUserProvider);
  if (user == null) return ShareError.auth;
  final credentials = SubsonicCredentials.decode(
    username: user.userId,
    encodedToken: user.token,
  );
  if (credentials == null) return ShareError.auth;
  try {
    await ref.read(shareClientFactoryProvider)(base, credentials).validate();
    return null;
  } on ShareException catch (error) {
    return error.error;
  } on Object {
    return ShareError.unavailable;
  }
}
