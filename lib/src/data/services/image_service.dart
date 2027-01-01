import 'dart:async';
import 'dart:io' show File;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/core/playlist_cover/built_in_cover.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/data/services/server_cover_image.dart';
import 'package:jplayer/src/domain/models/models.dart';

class ImageService {
  ImageService({
    required MediaServerClient Function() client,
    BaseCacheManager Function()? cacheManager,
    File? Function(String itemId)? customCover,
    File? Function(String albumId)? chosenCover,
    Future<Uri?> Function(LibraryItem item)? coverLookup,
  }) : _client = client,
       _cacheManager = cacheManager,
       _customCover = customCover,
       _chosenCover = chosenCover,
       _coverLookup = coverLookup;

  final MediaServerClient Function() _client;
  final BaseCacheManager Function()? _cacheManager;
  final File? Function(String itemId)? _customCover;

  /// A cover picked in the check-up for an album without one.
  final File? Function(String albumId)? _chosenCover;

  /// Finds a cover elsewhere (Deezer) for an album or song whose server cover
  /// is missing or shared.
  final Future<Uri?> Function(LibraryItem item)? _coverLookup;
  final Map<String, Future<Uri?>> _lookups = {};

  /// Album IDs by the picture their cover shows (`al-<id>_<picture>`): a
  /// picture shown by two albums is Navidrome's stand-in for a missing cover.
  final Map<String, Set<String>> _albumsByPicture = {};

  void _notePicture(LibraryItem item) {
    if (item.kind != ItemKind.album) return;
    final picture = coverPictureOf(item.images.primary);
    if (picture == null) return;
    _albumsByPicture.putIfAbsent(picture, () => {}).add(item.id);
  }

  bool _sharedPicture(LibraryItem item) {
    if (item.kind != ItemKind.album) return false;
    final picture = coverPictureOf(item.images.primary);
    return picture != null && (_albumsByPicture[picture]?.length ?? 0) > 1;
  }

  /// The picture part of a Navidrome album cover ID, `al-<album>_<picture>`.
  static String? coverPictureOf(String? id) {
    if (id == null || !id.startsWith('al-')) return null;
    final cut = id.lastIndexOf('_');
    return cut > 3 ? id.substring(cut + 1) : null;
  }

  Future<Uri?> _replacementFor(LibraryItem item) {
    final lookup = _coverLookup;
    if (lookup == null) return Future.value();
    final key = item.kind == ItemKind.album ? item.id : item.albumId ?? item.id;
    return _lookups.putIfAbsent(key, () async {
      try {
        return await lookup(item);
      } on Object catch (error) {
        debugPrint('[Covers] lookup for "${item.name}" failed: $error');
        // Tried again next time the cover is asked for.
        unawaited(Future<void>(() => _lookups.remove(key)));
        return null;
      }
    });
  }

  Uri? itemUri(
    LibraryItem item, {
    ImageKind kind = ImageKind.primary,
    int? size,
  }) {
    if (item.octoExternal) {
      final url = item.externalCoverUrl;
      return url == null || kind == ImageKind.backdrop
          ? null
          : Uri.tryParse(url);
    }
    if (kind == ImageKind.backdrop) {
      if (!item.images.hasBackdrop) return null;
      return _client().imageUri(item, kind: kind, size: size);
    }

    if (item.kind == ItemKind.playlist) {
      if (ownCoverUri(item) case final own?) return own;
    }
    if (item.kind == ItemKind.album || item.kind == ItemKind.song) {
      final chosen = _chosenCover?.call(item.albumId ?? item.id);
      if (chosen != null) return chosen.uri;
    }
    final downloaded = DownloadPaths.coverFile(item.albumId ?? item.id);
    if (downloaded != null) return downloaded.uri;
    if (!item.images.hasCover) return null;

    _notePicture(item);
    return _client().imageUri(item, kind: kind, size: size);
  }

  /// The cover the user made for [playlist], else the one Rondo draws for it;
  /// null for a playlist with neither.
  Uri? ownCoverUri(LibraryItem playlist) =>
      _customCover?.call(playlist.id)?.uri ?? builtInCoverUri(playlist);

  ImageProvider? ownCover(LibraryItem playlist) =>
      _imageOf(ownCoverUri(playlist));

  static Uri? builtInCoverUri(LibraryItem playlist) =>
      switch (BuiltInCover.of(playlist.id)) {
        final cover? => assetUri(cover.asset),
        null => null,
      };

  /// What [playlist] shows without a cover of the user's; null when that is
  /// its songs' covers.
  ImageProvider? defaultCover(LibraryItem playlist) => _imageOf(
    builtInCoverUri(playlist) ??
        (playlist.images.hasCover ? _client().imageUri(playlist) : null),
  );

  /// The item's own artwork on the server, never a saved album cover in its
  /// place: a song's embedded picture, say, where the album has none.
  Uri? ownArtUri(LibraryItem item, {int? size}) =>
      item.octoExternal ? null : _client().imageUri(item, size: size);

  ImageProvider? itemImageOrNull(
    LibraryItem item, {
    ImageKind kind = ImageKind.primary,
    int? size,
  }) => _imageOf(
    itemUri(item, kind: kind, size: size),
    item: item,
  );

  ImageProvider itemImage(
    LibraryItem item, {
    ImageKind kind = ImageKind.primary,
    int? size,
    String fallback = Images.album,
  }) => itemImageOrNull(item, kind: kind, size: size) ?? AssetImage(fallback);

  Uri? songArtUri(LibraryItem song, {LibraryItem? album, int? size}) =>
      itemUri(song, size: size) ??
      (album != null && album.id == song.albumId
          ? itemUri(album, size: size)
          : null);

  static Uri assetUri(String asset) =>
      Uri(scheme: 'asset', host: '', path: '/$asset');

  ImageProvider? artworkImageOrNull(Uri? uri, {int? size}) {
    if (uri == null ||
        !uri.isScheme('http') && !uri.isScheme('https') ||
        size == null) {
      return _imageOf(uri);
    }
    final url = uri.toString();
    final external = ArtworkCache.sizedExternalUrl(url, size);
    if (external != url) return _imageOf(Uri.parse(external));
    return _imageOf(_client().resizedImageUri(uri, size));
  }

  ImageProvider artworkImage(
    Uri? uri, {
    int? size,
    String fallback = Images.album,
  }) => artworkImageOrNull(uri, size: size) ?? AssetImage(fallback);

  ImageProvider? _imageOf(Uri? uri, {LibraryItem? item}) {
    if (uri == null) return null;
    if (uri.isScheme('file')) return FileImage(File.fromUri(uri));
    if (uri.isScheme('asset')) return AssetImage(uri.path.substring(1));
    final url = uri.toString();
    if (item != null &&
        !item.octoExternal &&
        (item.kind == ItemKind.album || item.kind == ItemKind.song)) {
      return ServerCoverImage(
        url,
        cacheKey: ArtworkCache.cacheKeyFor(url),
        cacheManager: _cacheManager?.call(),
        replacement: () => _replacementFor(item),
        shared: () => _sharedPicture(item),
      );
    }
    // An artist without a photo gets the server's star: checked too, so
    // the app's own artist placeholder shows in its place.
    if (item != null && !item.octoExternal && item.kind == ItemKind.artist) {
      return ServerCoverImage(
        url,
        cacheKey: ArtworkCache.cacheKeyFor(url),
        cacheManager: _cacheManager?.call(),
      );
    }
    return CachedNetworkImageProvider(
      url,
      cacheKey: ArtworkCache.cacheKeyFor(url),
      cacheManager: _cacheManager?.call(),
    );
  }
}
