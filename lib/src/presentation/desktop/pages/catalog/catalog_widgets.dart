import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_downloads_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_preview_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/external_playback_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
import 'package:jplayer/src/presentation/widgets/song_download_mark.dart';

/// "214K", "1.2M": how the boards write a fan count.
String formatFans(int value) {
  if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
  if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)}K';
  return '$value';
}

/// The name of a catalogue source as the boards write it ("Deezer").
String catalogueSourceName(WidgetRef ref, String source) =>
    ref.watch(catalogBrandProvider(source))?.name ?? source;

/// The catalogue's track list, with 30-second previews. With Octo, and the
/// album's [detail] in hand, the tracks play in full instead, and those the
/// library lacks are marked.
class CatalogueTrackList extends ConsumerWidget {
  const CatalogueTrackList({
    required this.tracks,
    this.detail,
    this.showArtist = false,
    super.key,
  });

  final List<CatalogTrack> tracks;
  final CatalogAlbumDetail? detail;
  final bool showArtist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final previews = ref.watch(settingProvider(AppSetting.catalogPreviews));
    final state = ref.watch(catalogPreviewProvider);
    final detail = this.detail;
    final octo = detail != null && ref.watch(octoProvider).isReady;
    final lookingUp = octo ? ref.watch(externalPlaybackProvider) : null;
    final library = octo
        ? ref.watch(ownedTracksProvider(detail.album.key)).valueOrNull
        : null;
    if (octo) ref.watch(preparedAlbumProvider(detail.album.key));
    final ids = octo
        ? ref.watch(catalogTrackIdsProvider(detail.album.key)).valueOrNull
        : null;
    final playing = octo ? ref.watch(barSongProvider) : null;
    final note = octo
        ? s.playsThroughOcto
        : previews
        ? (tracks.isEmpty
              ? ''
              : s.previewsFrom(catalogueSourceName(ref, tracks.first.source)))
        : s.catalogueNoPreview;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (note.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              note,
              style: DeskText.caption.copyWith(color: palette.muted),
            ),
          ),
        if (tracks.isNotEmpty) const _TrackHeader(),
        for (final (index, track) in tracks.indexed)
          if (octo)
            _TrackRow(
              track: track,
              position: track.trackNumber ?? index + 1,
              playing: playing != null && playing.id == ids?[track.key],
              loading: lookingUp == track.key,
              playable: true,
              full: true,
              external: library != null && library.isExternal(track.key),
              songId: ids?[track.key],
              showArtist: showArtist,
              onPressed: () => unawaited(
                ref.read(externalPlaybackProvider.notifier).play(detail, track),
              ),
              onMenu: (position) => unawaited(
                showCatalogueTrackMenu(
                  context,
                  ref,
                  detail,
                  track,
                  position: position,
                ),
              ),
            )
          else
            _TrackRow(
              track: track,
              position: track.trackNumber ?? index + 1,
              playing: state.track == track.key,
              loading: state.track == track.key && state.loading,
              playable: previews && track.hasPreview,
              showArtist: showArtist,
              onPressed: () => unawaited(
                ref.read(catalogPreviewProvider.notifier).toggle(track),
              ),
            ),
      ],
    );
  }
}

class _TrackHeader extends StatelessWidget {
  const _TrackHeader();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final style = DeskText.columnHeader.copyWith(color: palette.muted);
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.divider)),
      ),
      child: Row(
        spacing: 20,
        children: [
          SizedBox(
            width: 24,
            child: Text('#', textAlign: TextAlign.right, style: style),
          ),
          Expanded(child: Text(s.columnTitle, style: style)),
          Text(s.timeLabel, style: style),
        ],
      ),
    );
  }
}

class _TrackRow extends StatelessWidget {
  const _TrackRow({
    required this.track,
    required this.position,
    required this.playing,
    required this.loading,
    required this.playable,
    required this.showArtist,
    required this.onPressed,
    this.full = false,
    this.external = false,
    this.songId,
    this.onMenu,
  });

  final CatalogTrack track;
  final int position;
  final bool playing;
  final bool loading;
  final bool playable;
  final bool showArtist;
  final VoidCallback onPressed;

  /// Plays the whole track, not the preview.
  final bool full;

  /// Not in the library: streams through Octo.
  final bool external;

  /// The item the track is downloaded as, when known.
  final String? songId;
  final void Function(Offset position)? onMenu;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final menu = onMenu;
    final row = DeskPressable(
      onPressed: playable ? onPressed : null,
      label: full
          ? track.title
          : playing
          ? s.stopPreview
          : s.playPreview,
      builder: (context, hovered) => Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: hovered ? palette.surface : null,
          borderRadius: BorderRadius.circular(DeskRadius.item),
        ),
        child: Row(
          spacing: 20,
          children: [
            SizedBox(
              width: 24,
              child: Align(
                alignment: Alignment.centerRight,
                child: playing && full
                    ? DeskIcon(
                        DeskIcons.bars,
                        size: 18,
                        color: palette.accent,
                      )
                    : Text(
                        '$position',
                        style: DeskText.menu.copyWith(
                          fontWeight: FontWeight.w400,
                          color: palette.muted,
                        ),
                      ),
              ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.body.copyWith(
                      color: playing ? palette.accent : palette.text,
                    ),
                  ),
                  if (showArtist && track.artistName != null || external)
                    Row(
                      spacing: 8,
                      children: [
                        if (showArtist)
                          if (track.artistName case final artist?)
                            Flexible(
                              child: Text(
                                artist,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: DeskText.caption.copyWith(
                                  color: palette.muted,
                                ),
                              ),
                            ),
                        if (external) const NotInLibraryBadge(fontSize: 9),
                      ],
                    ),
                ],
              ),
            ),
            if (songId case final id?) SongDownloadMark(songId: id),
            SizedBox.square(
              dimension: 18,
              child: loading
                  ? const CircularProgressIndicator(strokeWidth: 2)
                  : !playable
                  ? null
                  : DeskIcon(
                      playing && !full ? DeskIcons.pause : DeskIcons.play,
                      size: 18,
                      color: hovered || playing ? palette.text : palette.muted,
                    ),
            ),
            SizedBox(
              width: 44,
              child: Text(
                formatDuration(track.duration),
                textAlign: TextAlign.right,
                style: DeskText.time.copyWith(
                  fontSize: 14,
                  color: palette.muted,
                ),
              ),
            ),
            if (menu != null)
              Builder(
                builder: (anchor) => DeskIconButton(
                  icon: DeskIcons.more,
                  label: s.optionsFor(track.title),
                  iconSize: 18,
                  color: hovered ? palette.text : palette.muted,
                  onPressed: () => menu(menuAnchorBelow(anchor)),
                ),
              ),
          ],
        ),
      ),
    );
    if (menu == null) return row;
    return GestureDetector(
      onSecondaryTapUp: (details) => menu(details.globalPosition),
      child: row,
    );
  }
}

/// The ⋯ of a catalogue album that plays through Octo.
class ExternalAlbumMenuButton extends ConsumerWidget {
  const ExternalAlbumMenuButton({
    required this.album,
    this.size = 40,
    super.key,
  });

  final CatalogAlbum album;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Builder(
    builder: (anchor) => DeskIconButton(
      icon: DeskIcons.more,
      label: S.of(context).optionsFor(album.title),
      size: size,
      background: AppPalette.from(context).raised,
      onPressed: () => unawaited(
        showExternalAlbumMenu(
          anchor,
          ref,
          album,
          position: menuAnchorBelow(anchor),
        ),
      ),
    ),
  );
}
