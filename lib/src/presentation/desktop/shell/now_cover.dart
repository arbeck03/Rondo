import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/providers/color_scheme_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The song that plays, when it has a cover to ask the server for.
LibraryItem? _songWithCover(WidgetRef ref) {
  final song = ref.watch(barSongProvider);
  if (song == null) return null;
  return ref.watch(imageServiceProvider).itemUri(song) == null ? null : song;
}

/// The cover of what plays, checked like the covers in the lists: a server's
/// logo sent for a missing cover is never shown.
ImageProvider? nowCover(
  BuildContext context,
  WidgetRef ref, {
  required double size,
}) {
  final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
  final images = ref.watch(imageServiceProvider);
  if (_songWithCover(ref) case final song?) {
    return images.itemImageOrNull(song, size: pixels);
  }
  return images.artworkImageOrNull(
    ref.watch(barMediaItemProvider.select((item) => item?.artUri)),
    size: pixels,
  );
}

/// The colour of that cover's lower edge; null when nothing plays.
AsyncValue<Color?>? nowCoverColor(WidgetRef ref) {
  if (_songWithCover(ref) case final song?) {
    return ref.watch(coverEdgeColorProvider(song));
  }
  final art = ref.watch(barMediaItemProvider.select((item) => item?.artUri));
  return art == null ? null : ref.watch(artworkEdgeColorProvider(art));
}
