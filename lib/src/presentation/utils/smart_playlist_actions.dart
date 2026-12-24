import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/download_manager_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/save_as_playlist_form.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_playlist_editor.dart';

Future<SmartPlaylist?> editSmartPlaylist(
  BuildContext context,
  WidgetRef ref,
  String playlistId,
) async {
  final notifier = ref.read(smartPlaylistsProvider.notifier);
  await notifier.restored;
  final existing = notifier.byId(playlistId);
  if (existing == null || !context.mounted) return null;
  return showSmartPlaylistEditor(context, existing: existing);
}

Future<bool> deleteSmartPlaylist(
  BuildContext context,
  WidgetRef ref,
  LibraryItem playlist,
) async {
  final downloaded = await ref
      .read(downloadDatabaseProvider)
      .isPlaylistDownloaded(playlist.id);
  if (!context.mounted) return false;
  final confirmed = await showConfirmDialog(
    context,
    title: S.of(context).deleteNamed(playlist.name),
    message: downloaded
        ? S.of(context).deleteRulesSaved
        : S.of(context).deleteRules,
    confirmLabel: S.of(context).delete,
    destructive: true,
  );
  if (!confirmed) return false;
  if (downloaded) {
    await ref.read(downloadManagerProvider).deletePlaylist(playlist.id);
  }
  await ref.read(smartPlaylistsProvider.notifier).delete(playlist.id);
  await ref
      .read(playlistCoversProvider.notifier)
      .remove(playlist.id)
      .catchError((Object _) {});
  return true;
}

Future<bool> confirmEveryTimeRefresh(
  BuildContext context,
  WidgetRef ref,
  SmartPlaylist playlist,
) async {
  final downloaded = await ref
      .read(downloadDatabaseProvider)
      .isPlaylistDownloaded(playlist.id);
  if (!downloaded) return true;
  if (!context.mounted) return false;
  final s = S.of(context);
  final choice = await showRondoSheet<_KeepOrRemove>(
    context,
    builder: (sheet) => SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(20, 0, 20, 34),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            Text(
              s.keepDownloadTitle,
              style: RondoText.sheetTitle.copyWith(
                color: AppPalette.from(sheet).text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              s.keepDownloadNote(playlist.name),
              style: RondoText.body.copyWith(
                height: 1.45,
                color: AppPalette.from(sheet).muted,
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: s.keepSaved,
              onPressed: () => Navigator.of(sheet).pop(_KeepOrRemove.keep),
            ),
            const SizedBox(height: 10),
            DestructiveButton(
              label: s.removeSaved,
              expand: true,
              onPressed: () => Navigator.of(sheet).pop(_KeepOrRemove.remove),
            ),
          ],
        ),
      ),
    ),
  );
  switch (choice) {
    case null:
      return false;
    case _KeepOrRemove.keep:
      return true;
    case _KeepOrRemove.remove:
      await ref.read(downloadManagerProvider).deletePlaylist(playlist.id);
      return true;
  }
}

enum _KeepOrRemove { keep, remove }

Future<void> saveSmartAsPlaylist(
  BuildContext context,
  WidgetRef ref,
  String playlistId,
) async {
  final notifier = ref.read(smartPlaylistsProvider.notifier);
  await notifier.restored;
  final playlist = notifier.byId(playlistId);
  if (playlist == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final saved = await showRondoSheet<bool>(
    context,
    builder: (_) => SaveAsPlaylistForm(playlist: playlist),
  );
  if (saved ?? false) {
    messenger?.showSnackBar(
      SnackBar(content: Text(S.current.savedToServer(playlist.name))),
    );
  }
}
