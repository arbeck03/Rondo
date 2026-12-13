import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/lyrics/lyrics_source.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/lyrics_overlay.dart';

/// The fade of the other lines on the boards: the next lines fade out
/// faster than the sung one's neighbours.
double deskLyricsFade(int distance) => switch (distance) {
  -1 => 0.5,
  -2 => 0.35,
  1 => 0.55,
  2 => 0.4,
  3 => 0.3,
  0 => 0.4,
  _ => 0.22,
};

/// The Lyrics tab of the Now panel.
class DeskLyricsTab extends ConsumerWidget {
  const DeskLyricsTab({super.key});

  static const look = LyricsLook(
    size: 20,
    gap: 18,
    unsyncedGap: 18,
    fade: deskLyricsFade,
    scrollAlignment: 0.3,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: LyricsToolbar(),
        ),
        Expanded(
          child: LyricsView(
            padding: const EdgeInsets.fromLTRB(22, 31, 22, 40),
            color: palette.text,
            look: look,
          ),
        ),
      ],
    );
  }
}

/// "Synced · From your server", then alignment and text size. The Stage
/// view shows the first half only.
class LyricsToolbar extends ConsumerWidget {
  const LyricsToolbar({this.controls = true, this.sourceLabel, super.key});

  final bool controls;

  /// Replaces the source line, as Stage view's plain "Lyrics".
  final String? sourceLabel;

  static String? sourceOf(S s, Lyrics lyrics) =>
      switch (lyricsSourceOf[lyrics]) {
        'server' => s.lyricsFromServer,
        'lrclib' => s.lyricsFromLrclib,
        'downloaded' => s.lyricsFromDownload,
        _ => null,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final song = ref.watch(barSongProvider);
    final lyrics = song == null
        ? null
        : ref.watch(lyricsProvider(song.id)).valueOrNull;
    final source = lyrics == null ? null : sourceLabel ?? sourceOf(s, lyrics);
    final alignment = ref.watch(lyricsAlignmentProvider);
    final size = ref.watch(lyricsTextSizeProvider);
    final settings = ref.read(appSettingsProvider.notifier);

    void resize(double by) => settings.setNumber(
      AppSetting.lyricsTextSize,
      (size + by).clamp(lyricsTextSizeMin, lyricsTextSizeMax),
    );

    return SizedBox(
      height: 30,
      child: Row(
        spacing: 6,
        children: [
          if (lyrics != null && lyrics.isSynced) SyncedBadge(s.lyricsSynced),
          if (source != null)
            Expanded(
              child: Text(
                source,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DeskText.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: palette.muted,
                ),
              ),
            )
          else
            const Spacer(),
          if (controls) ...[
            DeskIconButton(
              icon: DeskIcons.lines,
              label: s.lyricsAlignmentButton(switch (alignment) {
                LyricsAlignment.left => s.alignLeft,
                LyricsAlignment.center => s.alignCentre,
                LyricsAlignment.right => s.alignRight,
              }),
              size: 30,
              iconSize: 16,
              color: palette.muted,
              onPressed: () => settings.setValue(
                AppSetting.lyricsAlignment,
                switch (alignment) {
                  LyricsAlignment.left => LyricsAlignment.center,
                  LyricsAlignment.center => LyricsAlignment.right,
                  LyricsAlignment.right => LyricsAlignment.left,
                }.name,
              ),
            ),
            _TextButton(
              text: 'A−',
              label: s.smallerLyrics,
              onPressed: size > lyricsTextSizeMin ? () => resize(-10) : null,
            ),
            _TextButton(
              text: 'A+',
              label: s.largerLyrics,
              onPressed: size < lyricsTextSizeMax ? () => resize(10) : null,
            ),
          ],
        ],
      ),
    );
  }
}

/// The accent "SYNCED" tag.
class SyncedBadge extends StatelessWidget {
  const SyncedBadge(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Container(
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        text.toUpperCase(),
        style: DeskText.badge.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          color: palette.accent,
        ),
      ),
    );
  }
}

class _TextButton extends StatelessWidget {
  const _TextButton({
    required this.text,
    required this.label,
    required this.onPressed,
  });

  final String text;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      label: label,
      tooltip: label,
      radius: 15,
      onPressed: onPressed,
      builder: (context, hovered) => Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: hovered ? palette.raised : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: ExcludeSemantics(
          child: Text(
            text,
            style: DeskText.button.copyWith(
              fontSize: 13,
              color: onPressed == null ? palette.muted : palette.text,
            ),
          ),
        ),
      ),
    );
  }
}
