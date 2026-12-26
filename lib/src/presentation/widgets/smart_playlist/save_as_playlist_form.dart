import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/home_sections_provider.dart';
import 'package:jplayer/src/domain/providers/item_list_providers.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_songs_source.dart';

class SaveAsPlaylistForm extends ConsumerStatefulWidget {
  const SaveAsPlaylistForm({required this.playlist, super.key});

  final SmartPlaylist playlist;

  @override
  ConsumerState<SaveAsPlaylistForm> createState() => _SaveAsPlaylistFormState();
}

class _SaveAsPlaylistFormState extends ConsumerState<SaveAsPlaylistForm> {
  late final _name = TextEditingController(text: widget.playlist.name);
  var _isPublic = true;
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (_busy || name.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final client = ref.read(mediaServerClientProvider);
    String? createdId;
    try {
      final songs = await ref
          .read(playlistSongsSourceProvider)
          .songsOf(widget.playlist.id);
      if (songs.isEmpty) {
        _fail('This playlist has no songs yet.');
        return;
      }
      createdId = await client.createPlaylist(
        PlaylistData(
          name: name,
          userId: ref.read(currentUserProvider)!.userId,
          isPublic: _isPublic,
        ),
      );
      if (createdId == null) throw StateError('no playlist id');
      await client.replacePlaylistItems(
        playlistId: createdId,
        itemIds: [for (final song in songs) song.id],
      );
      await _copyCover(createdId, name);
      ref
        ..invalidate(playlistsProvider)
        ..invalidate(homePlaylistsProvider);
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      debugPrint('[SmartPlaylists] save as playlist failed: $error');
      if (createdId case final id?) {
        await client.deletePlaylist(id).catchError((Object _) {});
      }
      _fail("Couldn't save the playlist to your server.");
    }
  }

  Future<void> _copyCover(String playlistId, String name) async {
    final covers = ref.read(playlistCoversProvider.notifier);
    try {
      await covers.restored;
      final design = covers.designOf(widget.playlist.id);
      if (design == null) return;
      await covers.save(
        playlistId,
        design.title == widget.playlist.name
            ? design.copyWith(title: name)
            : design,
        background: await covers.backgroundOf(widget.playlist.id),
      );
    } on Object catch (error) {
      debugPrint('[SmartPlaylists] copying the cover failed: $error');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = message;
    });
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
            SheetTitle(s.saveAsPlaylist),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Text(
                s.saveAsPlaylistNote,
                style: RondoText.body.copyWith(
                  height: 1.45,
                  color: AppPalette.from(context).muted,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: RondoTextField(
                label: s.nameLabel,
                controller: _name,
                autofocus: true,
                error: _error,
                onChanged: (_) => setState(() {}),
              ),
            ),
            SettingsSwitch(
              title: s.othersCanSee,
              value: _isPublic,
              onChanged: (value) => setState(() => _isPublic = value),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: PrimaryButton(
                label: s.save,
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
