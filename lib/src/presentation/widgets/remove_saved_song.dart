import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';

/// Asks before the saved copy of [song] is removed from this phone; true
/// when it was.
Future<bool> confirmRemoveSavedSong(
  BuildContext context,
  WidgetRef ref,
  LibraryItem song,
) async {
  final s = S.of(context);
  final manager = ref.read(downloadManagerProvider);
  final confirmed = await showConfirmDialog(
    context,
    title: s.removeSongFromPhone(song.name),
    message: s.removeFromPhoneHint,
    confirmLabel: s.remove,
    cancelLabel: s.keepIt,
  );
  if (!confirmed) return false;
  await manager.deleteSong(song.id);
  return true;
}
