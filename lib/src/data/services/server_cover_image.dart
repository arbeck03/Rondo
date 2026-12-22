import 'dart:async';
import 'dart:io' show File;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Thrown when a server cover turns out to be no cover (the server's own
/// logo, or a picture several albums share) and nothing replaces it: the
/// image widget then shows its own grey placeholder.
class NoCoverException implements Exception {
  const NoCoverException(this.url);

  final String url;

  @override
  String toString() => 'NoCoverException: $url has no cover of its own';
}

/// Navidrome answers `getCoverArt` for an album without a cover with its
/// logo: a 1024×1024 WebP with alpha, at any requested size. For an artist
/// without a photo it sends a white star on grey: a lossy WebP of a few
/// hundred bytes (546 at 300×300). Real covers come back resized as JPEG or
/// PNG, and no real picture of 128 px or more fits in a kilobyte.
@visibleForTesting
bool isServerPlaceholderCover(Uint8List bytes) {
  if (bytes.length < 30) return false;
  bool tag(int at, String text) {
    for (var i = 0; i < text.length; i++) {
      if (bytes[at + i] != text.codeUnitAt(i)) return false;
    }
    return true;
  }

  if (!tag(0, 'RIFF') || !tag(8, 'WEBP')) return false;
  if (tag(12, 'VP8 ')) {
    // The frame's width and height follow the key frame's start code.
    int dimension(int at) => (bytes[at] | bytes[at + 1] << 8) & 0x3FFF;
    return bytes.length < 1024 && dimension(26) >= 128 && dimension(28) >= 128;
  }
  if (!tag(12, 'VP8X')) return false;
  final alpha = bytes[20] & 0x10 != 0;
  int dimension(int at) =>
      (bytes[at] | bytes[at + 1] << 8 | bytes[at + 2] << 16) + 1;
  return alpha && dimension(24) == 1024 && dimension(27) == 1024;
}

/// True when [bytes] start like a picture: JPEG, PNG, GIF or WebP. Subsonic
/// servers answer a failed cover request with status 200 and a JSON error.
@visibleForTesting
bool looksLikePicture(Uint8List bytes) {
  if (bytes.length < 12) return false;
  final jpeg = bytes[0] == 0xFF && bytes[1] == 0xD8;
  final png = bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E;
  final gif = bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46;
  final webp =
      bytes[0] == 0x52 && bytes[8] == 0x57 && bytes[9] == 0x45; // RIFF..WE
  return jpeg || png || gif || webp;
}

/// A cover from the media server that is checked before it is shown: when
/// the server sent its placeholder logo, or [shared] says the picture is one
/// several albums show (Navidrome's stand-in for a missing cover), the cover
/// [replacement] finds (Deezer's) is shown instead, else nothing, so the
/// widget's grey placeholder shows.
@immutable
class ServerCoverImage extends ImageProvider<ServerCoverImage> {
  const ServerCoverImage(
    this.url, {
    required this.cacheKey,
    this.cacheManager,
    this.replacement,
    this.shared,
  });

  final String url;
  final String cacheKey;
  final BaseCacheManager? cacheManager;

  /// Looks up another cover for the item; null when there is none.
  final Future<Uri?> Function()? replacement;

  /// Asked once the picture is in: true when other albums show it too.
  final bool Function()? shared;

  @override
  Future<ServerCoverImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<ServerCoverImage>(this);

  @override
  ImageStreamCompleter loadImage(
    ServerCoverImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(
    codec: _load(decode),
    scale: 1,
    debugLabel: url,
  );

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    final cache = cacheManager ?? DefaultCacheManager();
    final file = await cache.getSingleFile(url, key: cacheKey);
    var bytes = await file.readAsBytes();
    if (!looksLikePicture(bytes)) {
      // An error answer must not stay cached as this cover.
      unawaited(cache.removeFile(cacheKey));
      throw NoCoverException(url);
    }
    if (isServerPlaceholderCover(bytes) || (shared?.call() ?? false)) {
      final other = await replacement?.call();
      if (other == null) throw NoCoverException(url);
      if (other.isScheme('file')) {
        bytes = await File(other.toFilePath()).readAsBytes();
      } else {
        bytes = await (await cache.getSingleFile('$other')).readAsBytes();
      }
      if (!looksLikePicture(bytes)) throw NoCoverException('$other');
    }
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) =>
      other is ServerCoverImage &&
      other.url == url &&
      other.cacheKey == cacheKey;

  @override
  int get hashCode => Object.hash(url, cacheKey);

  @override
  String toString() => 'ServerCoverImage("$url")';
}
