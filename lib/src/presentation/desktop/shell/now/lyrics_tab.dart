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

/// The fade of the other lines on the board: bright around the sung line,
/// quieter further on.
double deskLyricsFade(int distance) => switch (distance) {
  -1 => 0.7,
  -2 => 0.55,
  0 || 1 => 0.75,
  2 => 0.65,
  3 => 0.55,
  4 => 0.47,
  _ => 0.4,
};

/// The Lyrics tab of the Now panel.
class DeskLyricsTab extends ConsumerWidget {
  const DeskLyricsTab({super.key});

  /// The lines in [fontFamily], the app's chosen font.
  static LyricsLook lookIn(String? fontFamily) => LyricsLook(
    size: 25,
    activeSize: 25,
    gap: 22,
    unsyncedGap: 14,
    height: 1.25,
    letterSpacing: -0.38,
    fade: deskLyricsFade,
    scrollAlignment: 0.3,
    fontFamily: fontFamily,
    fontWeight: FontWeight.w700,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: LyricsToolbar(),
        ),
        Expanded(
          child: LyricsView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            color: palette.text,
            look: lookIn(DefaultTextStyle.of(context).style.fontFamily),
          ),
        ),
      ],
    );
  }
}

/// "Follows the song, from your server", then alignment and text size.
class LyricsToolbar extends ConsumerWidget {
  const LyricsToolbar({super.key});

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
    final source = lyrics == null ? null : sourceOf(s, lyrics);
    final synced = lyrics?.isSynced ?? false;
    final alignment = ref.watch(lyricsAlignmentProvider);
    final size = ref.watch(lyricsTextSizeProvider);
    final settings = ref.read(appSettingsProvider.notifier);

    void resize(double by) => settings.setNumber(
      AppSetting.lyricsTextSize,
      (size + by).clamp(lyricsTextSizeMin, lyricsTextSizeMax),
    );

    return SizedBox(
      height: 32,
      child: Row(
        spacing: 2,
        children: [
          if (lyrics != null)
            Expanded(
              child: Text(
                switch (source) {
                  null when synced => s.lyricsFollow,
                  null => '',
                  final source when synced => s.lyricsFollowFrom(source),
                  final source => source,
                },
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: DeskText.caption.copyWith(color: palette.muted),
              ),
            )
          else
            const Spacer(),
          ...[
            DeskIconButton(
              icon: DeskIcons.lines,
              label: s.lyricsAlignmentButton(switch (alignment) {
                LyricsAlignment.left => s.alignLeft,
                LyricsAlignment.center => s.alignCentre,
                LyricsAlignment.right => s.alignRight,
              }),
              size: 32,
              iconSize: 17,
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
              size: 13,
              label: s.smallerLyrics,
              onPressed: size > lyricsTextSizeMin ? () => resize(-10) : null,
            ),
            _TextButton(
              text: 'A+',
              size: 16,
              label: s.largerLyrics,
              onPressed: size < lyricsTextSizeMax ? () => resize(10) : null,
            ),
          ],
        ],
      ),
    );
  }
}

class _TextButton extends StatelessWidget {
  const _TextButton({
    required this.text,
    required this.size,
    required this.label,
    required this.onPressed,
  });

  final String text;
  final double size;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      label: label,
      tooltip: label,
      onPressed: onPressed,
      builder: (context, hovered) => Container(
        height: 32,
        width: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: hovered ? palette.raised : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: ExcludeSemantics(
          child: Text(
            text,
            style: DeskText.button.copyWith(
              fontSize: size,
              color: onPressed == null ? palette.muted : palette.text,
            ),
          ),
        ),
      ),
    );
  }
}
