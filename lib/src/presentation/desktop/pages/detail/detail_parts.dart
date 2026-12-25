import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_art.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/color_scheme_provider.dart';

/// The colour a detail page's header takes from its artwork, as the phone
/// tints its headers: null when the setting is off or the art has no colour
/// to give.
Color? artworkTint(BuildContext context, WidgetRef ref, Uri? art) {
  if (art == null) return null;
  if (!ref.watch(settingProvider(AppSetting.albumArtTint))) return null;
  final color = ref.watch(artworkEdgeColorProvider(art)).valueOrNull;
  if (color == null) return null;
  // The phone's cover tint, from the palette: half the artwork's colour on
  // a dark scheme, a third of it on the surface of a light one.
  final palette = AppPalette.from(context);
  return Theme.of(context).brightness == Brightness.light
      ? Color.lerp(palette.surface, color, 0.35)!
      : Color.lerp(palette.background, color, 0.5)!;
}

/// Text colours over a tinted ground: the palette's text, and a softer one
/// for labels and details.
extension HeroInk on AppPalette {
  Color get heroSoft => text.withValues(alpha: 0.78);
  Color get heroButton => text.withValues(alpha: 0.12);
}

/// The columns of an album's or playlist's table that fit the desktop's data.
List<SongColumn> songColumns(
  S s, {
  required bool plays,
  bool artist = false,
}) => [
  if (artist)
    SongColumn(label: s.artist, width: 200, artist: true, hideBelow: 640),
  SongColumn(
    label: s.plays,
    width: 48,
    numeric: true,
    hideBelow: plays ? 480 : double.infinity,
  ),
  SongColumn(label: s.format, width: 88, hideBelow: 560),
];

/// The big round button of a header: white, and in the accent as a pause
/// button while the song that plays comes from this page.
class HeroPlayButton extends ConsumerWidget {
  const HeroPlayButton({
    required this.label,
    required this.onPressed,
    required this.sourceId,
    this.busy = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  /// The album, playlist or artist of the page.
  final String sourceId;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final playing =
        ref.watch(playingFromProvider(sourceId)) &&
        ref.watch(barPlayingProvider);
    return DeskIconButton(
      icon: playing ? DeskIcons.pause : DeskIcons.play,
      label: playing ? S.of(context).pause : label,
      size: 56,
      iconSize: 28,
      background: playing ? palette.accent : palette.text,
      color: playing ? palette.onAccent : palette.background,
      onPressed: busy
          ? null
          : playing
          ? () => unawaited(ref.read(barControlsProvider).togglePlay())
          : onPressed,
    );
  }
}

/// A 44 px round button on a header, without a ground of its own.
class HeroIconButton extends StatelessWidget {
  const HeroIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.toggled,
    this.color,
    super.key,
  });

  final DeskIcons icon;
  final String label;
  final VoidCallback? onPressed;
  final bool? toggled;
  final Color? color;

  @override
  Widget build(BuildContext context) => DeskIconButton(
    icon: icon,
    label: label,
    size: 44,
    toggled: toggled,
    color: color,
    onPressed: onPressed,
  );
}

/// The format all [songs] share, or null when they differ or don't say.
String? sharedFormat(List<LibraryItem> songs) {
  String? format;
  for (final song in songs) {
    final codec =
        (song.audioSources.firstOrNull?.codec ??
                song.audioSources.firstOrNull?.container)
            ?.toUpperCase();
    if (codec == null || codec.isEmpty) return null;
    if (format != null && format != codec) return null;
    format = codec;
  }
  return format;
}

/// A titled part of the right-hand column: More from, Newest release.
class DetailSide extends StatelessWidget {
  const DetailSide({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DeskSectionHeader(title: title),
      const SizedBox(height: 4),
      child,
    ],
  );
}

/// What an album or artist is about. "Read more" opens the whole text when it
/// runs past a few lines.
class AboutSide extends StatefulWidget {
  const AboutSide(this.text, {super.key});

  final String text;

  @override
  State<AboutSide> createState() => _AboutSideState();
}

class _AboutSideState extends State<AboutSide> {
  static const _lines = 5;
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final style = DeskText.menu.copyWith(
      fontWeight: FontWeight.w400,
      height: 1.55,
      color: AppPalette.from(context).muted,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: _lines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DeskSectionHeader(
              title: s.about,
              actionLabel: overflows ? (_open ? s.readLess : s.readMore) : null,
              onAction: () => setState(() => _open = !_open),
            ),
            const SizedBox(height: 4),
            Text(
              widget.text,
              maxLines: _open ? null : _lines,
              overflow: _open ? null : TextOverflow.ellipsis,
              style: style,
            ),
          ],
        );
      },
    );
  }
}

/// Album covers in a row that fills the width; [all] lays every one out.
class CoverRow extends StatelessWidget {
  const CoverRow({
    required this.count,
    required this.builder,
    this.all = false,
    super.key,
  });

  static const _gap = 20.0;
  static const _extent = 160.0;

  static int columns(double width) =>
      math.max(1, ((width + _gap) / (_extent + _gap)).floor());

  final int count;
  final Widget Function(BuildContext context, int index) builder;
  final bool all;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final fits = columns(constraints.maxWidth);
      final cell = (constraints.maxWidth - _gap * (fits - 1)) / fits;
      return Wrap(
        spacing: _gap,
        runSpacing: _gap,
        children: [
          for (
            var index = 0;
            index < (all ? count : math.min(count, fits));
            index++
          )
            SizedBox(
              width: cell.floorToDouble(),
              child: builder(context, index),
            ),
        ],
      );
    },
  );
}

/// Whether a row of covers runs past the width it has.
bool coversOverflow(double width, int count) => count > CoverRow.columns(width);
