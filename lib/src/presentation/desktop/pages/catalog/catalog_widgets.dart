import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_preview_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/play_actions.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// "214K", "1.2M": how the boards write a fan count.
String formatFans(int value) {
  if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
  if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)}K';
  return '$value';
}

/// The name of a catalogue source as the boards write it ("Deezer").
String catalogueSourceName(WidgetRef ref, String source) =>
    ref.watch(catalogBrandProvider(source))?.name ?? source;

/// The catalogue's track list, with 30-second previews.
class CatalogueTrackList extends ConsumerWidget {
  const CatalogueTrackList({
    required this.tracks,
    this.showArtist = false,
    super.key,
  });

  final List<CatalogTrack> tracks;
  final bool showArtist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final previews = ref.watch(settingProvider(AppSetting.catalogPreviews));
    final state = ref.watch(catalogPreviewProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (previews)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              tracks.isEmpty
                  ? ''
                  : s.previewsFrom(
                      catalogueSourceName(ref, tracks.first.source),
                    ),
              style: DeskText.caption.copyWith(color: palette.muted),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              s.catalogueNoPreview,
              style: DeskText.caption.copyWith(color: palette.muted),
            ),
          ),
        for (final (index, track) in tracks.indexed)
          _TrackRow(
            track: track,
            position: track.trackNumber ?? index + 1,
            playing: state.track == track.key,
            loading: state.track == track.key && state.loading,
            playable: previews && track.hasPreview,
            showArtist: showArtist,
          ),
      ],
    );
  }
}

class _TrackRow extends ConsumerWidget {
  const _TrackRow({
    required this.track,
    required this.position,
    required this.playing,
    required this.loading,
    required this.playable,
    required this.showArtist,
  });

  final CatalogTrack track;
  final int position;
  final bool playing;
  final bool loading;
  final bool playable;
  final bool showArtist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    return DeskPressable(
      onPressed: playable
          ? () => unawaited(
              ref.read(catalogPreviewProvider.notifier).toggle(track),
            )
          : null,
      label: playing ? s.stopPreview : s.playPreview,
      radius: DeskRadius.button,
      builder: (context, hovered) => Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: playing
              ? palette.selection
              : hovered
              ? hoverFill(palette)
              : null,
          borderRadius: BorderRadius.circular(DeskRadius.button),
        ),
        child: Row(
          spacing: 10,
          children: [
            SizedBox.square(
              dimension: 28,
              child: loading
                  ? const Padding(
                      padding: EdgeInsets.all(6),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: playable ? palette.accent : palette.dim,
                        ),
                      ),
                      child: Center(
                        child: DeskIcon(
                          playing ? DeskIcons.pause : DeskIcons.play,
                          size: 10,
                          color: playable ? palette.accent : palette.dim,
                        ),
                      ),
                    ),
            ),
            SizedBox(
              width: 20,
              child: Text(
                '$position',
                style: DeskText.caption.copyWith(color: palette.muted),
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
                    style: DeskText.menu.copyWith(
                      color: playable ? palette.text : palette.muted,
                    ),
                  ),
                  if (showArtist)
                    if (track.artistName case final artist?)
                      Text(
                        artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DeskText.caption.copyWith(color: palette.muted),
                      ),
                ],
              ),
            ),
            Text(
              formatDuration(track.duration),
              style: DeskText.caption.copyWith(color: palette.muted),
            ),
          ],
        ),
      ),
    );
  }
}
