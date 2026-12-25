import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// An extra column between the title and the trailing actions.
@immutable
class SongColumn {
  const SongColumn({
    required this.label,
    required this.width,
    this.numeric = false,
    this.artist = false,
    this.hideBelow = 0,
  });

  final String label;
  final double width;

  /// Right-aligned digits.
  final bool numeric;

  /// The artist's column. While it shows, the artist isn't also written
  /// under the title.
  final bool artist;

  /// The table width under which the column gives way to the title.
  final double hideBelow;
}

/// What the table draws for one song.
@immutable
class SongRowData {
  const SongRowData({
    required this.title,
    required this.artist,
    required this.duration,
    this.number,
    this.image,
    this.values = const [],
    this.favourite = false,
    this.downloaded = false,
    this.format,
    this.mark,
  });

  final String title;
  final String artist;
  final String duration;
  final String? number;
  final ImageProvider? image;

  /// One value per [SongColumn].
  final List<String> values;
  final bool favourite;

  /// Saved on this computer.
  final bool downloaded;

  /// The codec next to the artist, as the search board writes it.
  final String? format;

  /// After the artist, as "Not in library" for a song the library lacks.
  final Widget? mark;
}

/// Column widths shared by the header and the rows.
abstract final class _Cols {
  static const number = 36.0;
  static const mark = 28.0;
  static const saved = 20.0;
  static const duration = 58.0;
  static const more = 40.0;
  static const gap = 16.0;
  static const side = 10.0;

  /// What a title should have, cover included.
  static const title = 260.0;
}

/// The columns there is room for, with their widths. In a narrow table the
/// artist and album give up to a third of theirs, so titles can be read.
List<(int, SongColumn, double)> _shown(
  List<SongColumn> columns,
  double width, {
  required bool numbers,
}) {
  final shown = [
    for (final (index, column) in columns.indexed)
      if (width >= column.hideBelow) (index, column),
  ];
  final fixed =
      (numbers ? _Cols.number + _Cols.gap : 0) +
      _Cols.mark +
      _Cols.saved +
      _Cols.duration +
      _Cols.more +
      3 * _Cols.gap;
  final all = shown.fold(0.0, (sum, c) => sum + c.$2.width + _Cols.gap);
  final texts = shown
      .where((c) => !c.$2.numeric)
      .fold(0.0, (sum, c) => sum + c.$2.width);
  final missing = _Cols.title - (width - fixed - all);
  final keep = texts == 0 || missing <= 0
      ? 1.0
      : math.max(2 / 3, 1 - missing / texts);
  return [
    for (final (index, column) in shown)
      (index, column, column.numeric ? column.width : column.width * keep),
  ];
}

class SongTableHeader extends StatelessWidget {
  const SongTableHeader({
    required this.titleLabel,
    this.columns = const [],
    this.grips = false,
    this.numbers = true,
    this.durationLabel,
    super.key,
  });

  final String titleLabel;
  final List<SongColumn> columns;

  /// Kept for tables whose rows move: the grip takes the number's place, so
  /// the header needs no room for it.
  final bool grips;

  /// Whether the rows have a number.
  final bool numbers;

  /// "Time"; a clock when null.
  final String? durationLabel;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final style = DeskText.columnHeader.copyWith(color: palette.muted);
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: _Cols.side),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.divider)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          spacing: _Cols.gap,
          children: [
            if (numbers)
              SizedBox(
                width: _Cols.number,
                child: Text('#', textAlign: TextAlign.right, style: style),
              ),
            Expanded(child: Text(titleLabel, style: style)),
            for (final (_, column, width) in _shown(
              columns,
              constraints.maxWidth,
              numbers: numbers,
            ))
              SizedBox(
                width: width,
                child: Text(
                  column.label,
                  maxLines: 1,
                  textAlign: column.numeric ? TextAlign.right : null,
                  style: style,
                ),
              ),
            const SizedBox(width: _Cols.mark + _Cols.saved),
            SizedBox(
              width: _Cols.duration,
              child: durationLabel == null
                  ? Align(
                      alignment: Alignment.centerRight,
                      child: DeskIcon(
                        DeskIcons.clock,
                        size: 15,
                        color: palette.muted,
                      ),
                    )
                  : Text(
                      durationLabel!,
                      textAlign: TextAlign.right,
                      style: style,
                    ),
            ),
            const SizedBox(width: _Cols.more),
          ],
        ),
      ),
    );
  }
}

class SongRow extends StatefulWidget {
  const SongRow({
    required this.data,
    required this.onPressed,
    required this.onFavourite,
    required this.onMenu,
    required this.favouriteLabel,
    required this.menuLabel,
    this.playing = false,
    this.selected = false,
    this.compact = false,
    this.minimal = false,
    this.leading,
    super.key,
  });

  static const gripWidth = 28.0;

  /// A row's height with the chosen [SongRowSize]: an album's, or every other
  /// list's.
  static double heightOf(BuildContext context, {bool albumTable = false}) =>
      (albumTable ? 48 : 50) - (SongRowSize.denseIn(context) ? 12 : 0);

  /// A control in the number's place under the pointer, such as a drag grip.
  final Widget? leading;

  /// A short list: no favourite button and no length.
  final bool minimal;

  /// The album table: the tracks share the album's cover, so there is none.
  final bool compact;

  final SongRowData data;
  final VoidCallback onPressed;
  final VoidCallback onFavourite;

  /// Opens the song menu at a global position: the more button or right click.
  final void Function(Offset position) onMenu;
  final String favouriteLabel;
  final String menuLabel;
  final bool playing;
  final bool selected;

  @override
  State<SongRow> createState() => _SongRowState();
}

class _SongRowState extends State<SongRow> {
  var _over = false;
  var _focused = false;

  double get _height => SongRow.heightOf(context, albumTable: widget.compact);

  Widget _number(AppPalette palette) {
    if (widget.selected) {
      return DeskIcon(DeskIcons.check, size: 18, color: palette.accent);
    }
    if (widget.playing) {
      return DeskIcon(DeskIcons.bars, size: 18, color: palette.accent);
    }
    // Five digits do not fit the column at full size.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        widget.data.number!,
        maxLines: 1,
        style: DeskText.menu.copyWith(
          color: palette.muted,
          fontWeight: FontWeight.w400,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final data = widget.data;
    final columns = SongTableColumns.of(context);
    final dense = SongRowSize.denseIn(context);
    final active = _over || _focused;
    final grip = active && widget.leading != null;

    Widget cell(String text, SongColumn column, double width) => SizedBox(
      width: width,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: column.numeric ? TextAlign.right : null,
        style: DeskText.menu.copyWith(
          color: palette.muted,
          fontWeight: FontWeight.w400,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );

    final row = DeskPressable(
      onPressed: widget.onPressed,
      onSecondaryTap: widget.onMenu,
      selected: widget.selected,
      radius: DeskRadius.item,
      builder: (context, hovered) => Container(
        height: _height,
        padding: const EdgeInsets.symmetric(horizontal: _Cols.side),
        decoration: BoxDecoration(
          color: widget.selected
              ? palette.selection
              : hovered
              ? palette.surface
              : null,
          borderRadius: BorderRadius.circular(DeskRadius.item),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final shown = _shown(
              columns,
              constraints.maxWidth,
              numbers: data.number != null,
            );
            final artistBelow =
                data.artist.isNotEmpty && !shown.any((c) => c.$2.artist);
            return Row(
              spacing: _Cols.gap,
              children: [
                if (data.number != null)
                  SizedBox(
                    width: _Cols.number,
                    child: grip
                        ? null
                        : Align(
                            alignment: Alignment.centerRight,
                            child: _number(palette),
                          ),
                  ),
                Expanded(
                  child: Row(
                    spacing: 12,
                    children: [
                      if (!widget.compact)
                        DeskCover(
                          size: dense ? 28 : 36,
                          image: data.image,
                          radius: DeskRadius.smallCover,
                        ),
                      Expanded(
                        child: _SongTexts(
                          data: data,
                          artist: artistBelow,
                          playing: widget.playing,
                          oneLine: dense,
                        ),
                      ),
                    ],
                  ),
                ),
                for (final (index, column, width) in shown)
                  cell(data.values.elementAtOrNull(index) ?? '', column, width),
                if (!widget.minimal) ...[
                  // The favourite button sits above, in the first part.
                  SizedBox(
                    width: _Cols.mark + _Cols.saved,
                    child: data.downloaded
                        ? Align(
                            alignment: Alignment.centerRight,
                            child: DeskIcon(
                              DeskIcons.download,
                              size: 16,
                              color: palette.downloaded,
                            ),
                          )
                        : null,
                  ),
                  SizedBox(
                    width: _Cols.duration,
                    child: Text(
                      data.duration,
                      textAlign: TextAlign.right,
                      style: DeskText.menu.copyWith(
                        color: palette.muted,
                        fontWeight: FontWeight.w400,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: _Cols.more),
              ],
            );
          },
        ),
      ),
    );

    // The row is one control; its buttons sit above it so that they are
    // separate stops for Tab and screen readers.
    return MouseRegion(
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (value) => setState(() => _focused = value),
        child: Stack(
          children: [
            row,
            if (widget.leading case final leading?)
              Positioned(
                left: _Cols.side + _Cols.number - SongRow.gripWidth,
                top: 0,
                bottom: 0,
                width: SongRow.gripWidth,
                child: Opacity(opacity: grip ? 1 : 0, child: leading),
              ),
            if (!widget.minimal)
              Positioned(
                top: (_height - _Cols.mark) / 2,
                right:
                    _Cols.side +
                    _Cols.more +
                    _Cols.duration +
                    _Cols.saved +
                    2 * _Cols.gap,
                // An empty heart shows with the pointer or the keyboard; a
                // full one always.
                child: AnimatedOpacity(
                  duration: DeskMotion.quick,
                  opacity: data.favourite || active ? 1 : 0,
                  alwaysIncludeSemantics: true,
                  child: DeskIconButton(
                    icon: data.favourite
                        ? DeskIcons.heartFilled
                        : DeskIcons.heart,
                    label: widget.favouriteLabel,
                    toggled: data.favourite,
                    color: data.favourite ? palette.favourite : palette.muted,
                    size: _Cols.mark,
                    iconSize: 16,
                    onPressed: widget.onFavourite,
                  ),
                ),
              ),
            Positioned(
              top: (_height - 36) / 2,
              right: _Cols.side,
              child: Builder(
                builder: (context) => DeskIconButton(
                  icon: DeskIcons.more,
                  label: widget.menuLabel,
                  color: active ? palette.text : palette.muted,
                  iconSize: 18,
                  onPressed: () {
                    final box = context.findRenderObject()! as RenderBox;
                    widget.onMenu(
                      box.localToGlobal(Offset(0, box.size.height)),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The title with the artist and the marks under it, or after it on one line.
class _SongTexts extends StatelessWidget {
  const _SongTexts({
    required this.data,
    required this.artist,
    required this.playing,
    required this.oneLine,
  });

  final SongRowData data;
  final bool artist;
  final bool playing;
  final bool oneLine;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final title = Text(
      data.title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: DeskText.body.copyWith(
        color: playing ? palette.accent : palette.text,
      ),
    );
    final details = [
      if (data.format case final format?) DeskBadge(format),
      if (artist)
        Flexible(
          child: Text(
            data.artist,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: DeskText.caption.copyWith(color: palette.muted),
          ),
        ),
      ?data.mark,
    ];
    if (oneLine) {
      if (details.isEmpty) return title;
      // The title takes what it needs, up to two thirds; the rest of the
      // line belongs to the details.
      return LayoutBuilder(
        builder: (context, constraints) => Row(
          spacing: 8,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * 2 / 3,
              ),
              child: title,
            ),
            Expanded(child: Row(spacing: 8, children: details)),
          ],
        ),
      );
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title,
        if (details.isNotEmpty) Row(spacing: 6, children: details),
      ],
    );
  }
}

/// Whether song rows are drawn low, with everything on one line (Settings ›
/// Look, *Rows*).
class SongRowSize extends InheritedWidget {
  const SongRowSize({required this.dense, required super.child, super.key});

  final bool dense;

  static bool denseIn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SongRowSize>()?.dense ?? false;

  @override
  bool updateShouldNotify(SongRowSize oldWidget) => oldWidget.dense != dense;
}

/// Gives the rows below the column widths of their table.
class SongTableColumns extends InheritedWidget {
  const SongTableColumns({
    required this.columns,
    required super.child,
    super.key,
  });

  final List<SongColumn> columns;

  static List<SongColumn> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SongTableColumns>()?.columns ??
      const [];

  @override
  bool updateShouldNotify(SongTableColumns oldWidget) =>
      oldWidget.columns != columns;
}
