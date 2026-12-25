import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_playlist_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/home_sections_provider.dart';
import 'package:jplayer/src/domain/providers/item_list_providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/add_songs_page.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_playlist_editor.dart';

/// What kind of playlist to make: picked by hand, or filled by rules.
Future<void> showNewPlaylistChoice(BuildContext context, WidgetRef ref) =>
    showRondoSheet<void>(
      context,
      builder: (sheet) {
        final s = S.of(sheet);
        void then(Future<void> Function() next) {
          Navigator.of(sheet).pop();
          unawaited(next());
        }

        return SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 34),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SheetHandle(),
                SheetTitle(s.newPlaylist),
                SheetRow(
                  icon: RondoIcons.plus,
                  label: s.pickSongsMyself,
                  subtitle: s.pickSongsMyselfNote,
                  onTap: () => then(() => createPlaylist(context, ref)),
                ),
                SheetRow(
                  icon: RondoIcons.sliders,
                  label: s.setRules,
                  subtitle: s.setRulesNote,
                  onTap: () => then(() => createSmartPlaylist(context, ref)),
                ),
              ],
            ),
          ),
        );
      },
    );

void openPlaylist(BuildContext context, WidgetRef ref, LibraryItem playlist) {
  ref.read(currentPlaylistProvider.notifier).setPlaylist(playlist);
  unawaited(
    context.pushNamed(
      branchAwareName(context, Routes.playlist),
      extra: {'playlist': playlist},
    ),
  );
}

/// Asks for a name, then for songs, and opens the playlist. Going back from
/// the songs keeps it, empty.
Future<void> createPlaylist(BuildContext context, WidgetRef ref) async {
  final made = await showNewPlaylistForm(context);
  if (made == null || !context.mounted) return;
  final container = ProviderScope.containerOf(context, listen: false);
  final songs = await showAddSongs(
    context,
    made,
    skippable: true,
    // All of them at once: trying again can't add a song twice.
    save: (songs) async {
      await container
          .read(mediaServerClientProvider)
          .replacePlaylistItems(
            playlistId: made.id,
            itemIds: [for (final song in songs) song.id],
          );
      container
        ..invalidate(playlistsProvider)
        ..invalidate(homePlaylistsProvider);
    },
  );
  if (songs == null || !context.mounted) return;
  openPlaylist(context, ref, made);
}

/// Opens the rules, and then the playlist they made.
Future<void> createSmartPlaylist(BuildContext context, WidgetRef ref) async {
  final created = await showSmartPlaylistEditor(context);
  if (created == null || !context.mounted) return;
  openPlaylist(context, ref, created.item);
}

/// Asks for a name and makes the playlist on the server. Null when nothing
/// was made.
Future<LibraryItem?> showNewPlaylistForm(BuildContext context) =>
    showRondoSheet<LibraryItem>(
      context,
      builder: (_) => const NewPlaylistSheet(),
    );

class NewPlaylistSheet extends ConsumerStatefulWidget {
  const NewPlaylistSheet({super.key});

  @override
  ConsumerState<NewPlaylistSheet> createState() => _NewPlaylistSheetState();
}

class _NewPlaylistSheetState extends ConsumerState<NewPlaylistSheet> {
  final _name = TextEditingController();
  var _public = false;
  var _busy = false;
  var _failed = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (_busy || name.isEmpty) return;
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final id = await ref
          .read(mediaServerClientProvider)
          .createPlaylist(
            PlaylistData(
              name: name,
              userId: ref.read(currentUserProvider)!.userId,
              isPublic: _public,
            ),
          );
      if (id == null) throw StateError('No playlist id');
      // Also when the sheet was closed meanwhile: the playlist is there.
      container
        ..invalidate(playlistsProvider)
        ..invalidate(homePlaylistsProvider);
      if (mounted) {
        Navigator.of(context).pop(
          LibraryItem(
            id: id,
            name: name,
            kind: ItemKind.playlist,
            isPublic: _public,
          ),
        );
      }
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 34),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            SheetTitle(s.newPlaylist),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: RondoTextField(
                label: s.nameLabel,
                hint: s.playlistNameHint,
                controller: _name,
                autofocus: true,
                enabled: !_busy,
                textInputAction: TextInputAction.done,
                error: _failed ? s.couldNotCreatePlaylist : null,
                onChanged: (_) => setState(() => _failed = false),
                onSubmitted: (_) => unawaited(_submit()),
              ),
            ),
            SettingsSwitch(
              title: s.othersCanSee,
              value: _public,
              onChanged: (value) => setState(() => _public = value),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: PrimaryButton(
                label: s.create,
                large: true,
                busy: _busy,
                onPressed: _name.text.trim().isEmpty
                    ? null
                    : () => unawaited(_submit()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
