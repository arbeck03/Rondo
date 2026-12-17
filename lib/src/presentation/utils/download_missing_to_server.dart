import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/external_playback_provider.dart';
import 'package:jplayer/src/domain/providers/full_album_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/domain/providers/server_files_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// Whether "Download missing songs to server" is offered: Lidarr connected,
/// Octo set up, online, and a catalogue to find the whole album in.
bool canDownloadMissingToServer(WidgetRef ref) =>
    ref.read(serverFilesVisibleProvider) &&
    ref.read(octoProvider).isReady &&
    !ref.read(isOfflineProvider) &&
    ref.read(installedCatalogSourcesProvider).isEmpty == false;

/// Has the server fetch the songs of the album [key] the library lacks, for
/// Lidarr to pick up; tells how it went through [say].
Future<void> downloadMissingToServer(
  WidgetRef ref,
  LibraryAlbumKey key, {
  required String albumName,
  required void Function(String text) say,
}) async {
  say('Looking up the full album…');
  final watch = ref.listenManual(fullAlbumProvider(key), (_, _) {});
  final CatalogAlbumDetail? detail;
  try {
    detail = await ref.read(fullAlbumProvider(key).future);
  } on Object {
    return say('Could not look up "$albumName"');
  } finally {
    watch.close();
  }
  if (detail == null) {
    return say('Could not find this album on MusicBrainz or Deezer');
  }
  final items = await ref
      .read(externalPlaybackProvider.notifier)
      .albumItems(detail);
  final missing = [
    for (final item in items)
      if (item.octoExternal) item,
  ];
  if (missing.isEmpty) {
    // albumItems has said why when nothing could be found.
    if (items.isNotEmpty) say('You already have every song of this album');
    return;
  }
  final result = await ref.read(serverFilesProvider).downloadSongs(missing);
  say(
    result.started > 0
        ? serverDownloadMessage(result.started, failed: result.failed)
        : 'Could not download the missing songs to the server',
  );
}
