// The switches need their types written out to infer their arms.
// ignore_for_file: omit_local_variable_types

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/pages/desk_offline.dart';

typedef DetailKey = ({ItemKind kind, String id});

/// An item fetched for its page: from the server, or from the downloads
/// when the server can't be reached.
final AutoDisposeFutureProviderFamily<LibraryItem, DetailKey>
deskDetailItemProvider = FutureProvider.autoDispose
    .family<LibraryItem, DetailKey>((ref, key) async {
      if (key.kind == ItemKind.playlist &&
          EphemeralPlaylistId.isSmart(key.id)) {
        final smart = ref.watch(smartPlaylistProvider(key.id));
        if (smart == null) throw StateError('No such smart playlist');
        return smart.item;
      }
      Object? failure;
      if (!ref.read(deskOfflineProvider)) {
        try {
          return await ref
              .read(mediaServerClientProvider)
              .getItem(key.id, kind: key.kind);
        } on Object catch (error) {
          failure = error;
        }
      }
      final database = ref.read(downloadDatabaseProvider);
      final LibraryItem? local = switch (key.kind) {
        ItemKind.album =>
          (await database.getDownloadedAlbums())
              .where((album) => album.item.id == key.id)
              .firstOrNull
              ?.item,
        ItemKind.playlist =>
          (await database.getDownloadedPlaylists())
              .where((playlist) => playlist.item.id == key.id)
              .firstOrNull
              ?.item,
        _ => null,
      };
      if (local != null) return local;
      if (failure != null) {
        Error.throwWithStackTrace(failure, StackTrace.current);
      }
      throw StateError('Not downloaded');
    });

/// Shows an item's page: at once with the item it was opened with, else
/// once it has loaded; with Retry when it can't be.
class DetailFrame extends ConsumerWidget {
  const DetailFrame({
    required this.kind,
    required this.id,
    required this.initial,
    required this.builder,
    super.key,
  });

  final ItemKind kind;
  final String id;
  final LibraryItem? initial;
  final Widget Function(BuildContext context, LibraryItem item) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (kind: kind, id: id);
    final opened = initial?.id == id ? initial : null;
    if (opened != null) {
      return builder(context, opened);
    }
    final state = ref.watch(deskDetailItemProvider(key));
    return switch (state) {
      AsyncData(:final value) => builder(context, value),
      AsyncError() => Padding(
        padding: const EdgeInsets.all(32),
        child: Align(
          alignment: Alignment.topCenter,
          child: DeskSectionError(
            onRetry: () => ref.invalidate(deskDetailItemProvider(key)),
          ),
        ),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}
