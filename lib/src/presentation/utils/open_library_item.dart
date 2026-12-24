import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/models/models.dart';

/// Opens the page of an album, artist, playlist or genre. A song has none.
void openLibraryItem(BuildContext context, LibraryItem item) {
  final (Routes, String) target;
  switch (item.kind) {
    case ItemKind.album:
      target = (Routes.album, 'album');
    case ItemKind.artist:
      target = (Routes.artist, 'artist');
    case ItemKind.playlist:
      target = (Routes.playlist, 'playlist');
    case ItemKind.genre:
      target = (Routes.genre, 'genre');
    case _:
      return;
  }
  final (route, key) = target;
  unawaited(
    context.pushNamed(branchAwareName(context, route), extra: {key: item}),
  );
}
