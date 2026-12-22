import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/core/offline/pending_changes.dart';
import 'package:jplayer/src/data/backend/media_server_backends.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/subsonic/offline_edits_client.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/server_probe_service.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/downloads_revision_provider.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_type_provider.dart';

final mediaServerClientProvider = Provider<MediaServerClient>((ref) {
  final user = ref.watch(currentUserProvider);
  final baseUrl = ref.watch(baseUrlProvider) ?? '';
  final serverType =
      ref.watch(currentServerTypeProvider) ?? ServerType.jellyfin;
  final dio = ref.watch(dioProvider);
  if (serverType != ServerType.subsonic) {
    return clientFor(
      serverType,
      dio: dio,
      baseUrl: baseUrl,
      userId: user?.userId ?? '',
      token: user?.token ?? '',
      deviceId: deviceId,
    );
  }
  return OfflineEditsClient(
    dio: dio,
    baseUrl: baseUrl,
    userId: user?.userId ?? '',
    token: user?.token ?? '',
    deviceId: deviceId,
    changes: ref.watch(pendingChangesProvider.notifier),
    isOffline: () => ref.read(isOfflineProvider),
    onChanged: (change) async {
      final updated = await ref
          .read(downloadDatabaseProvider)
          .updateUserData(
            change.id,
            favorite: change.kind == PendingKind.like ? change.liked : null,
            rating: change.kind == PendingKind.rating ? change.rating : null,
          );
      if (updated) ref.read(downloadsRevisionProvider.notifier).bump();
    },
    onServerAway: () =>
        unawaited(ref.read(connectivityProvider.notifier).refresh()),
    onPlaylists: (playlists) =>
        ref.read(knownPlaylistsProvider.notifier).remember(playlists),
  );
});
