import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The covers of the first songs of the instant mix [item]; null for anything
/// else, and for a mix with a cover of its own.
Widget? instantMixCover(WidgetRef ref, LibraryItem item) {
  if (!isInstantMixId(item.id)) return null;
  if (ref.watch(customPlaylistCoverProvider(item.id)) != null) return null;
  final songs = ref
      .watch(libraryInstantMixesProvider)
      .firstWhereOrNull((mix) => mix.item.id == item.id)
      ?.songs;
  if (songs == null || songs.isEmpty) return null;

  final imageService = ref.read(imageServiceProvider);
  return CoverMosaic(
    images: [for (final song in songs.take(4)) imageService.itemImage(song)],
  );
}

void openInstantMix(BuildContext context, WidgetRef ref, LibraryItem item) {
  ref.read(instantMixesProvider.notifier).touch(item.id);
  unawaited(
    context.pushNamed(
      branchAwareName(context, Routes.instantMix),
      extra: {'mix': item},
    ),
  );
}
