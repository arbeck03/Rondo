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
  const SongColumn({required this.label, required this.width});

  final String label;
  final double width;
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

  /// The codec next to the artist, as the search board writes it.
  final String? format;

  /// After the artist, as "Not in library" for a song the library lacks.
  final Widget? mark;
}

/// Column widths shared by the header and the rows.
abstract final class _Cols {
  static const number = 32.0;
  static const action = 36.0;
  static const duration = 52.0;
  static const gap = 12.0;
}

class SongTableHeader extends StatelessWidget {
  const SongTableHeader({
    required this.titleLabel,
    this.columns = const [],
    this.grips = false,
    super.key,
  });

  final String titleLabel;
  final List<SongColumn> columns;

  /// Leaves room for the rows' drag grips.
  final bool grips;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final style = DeskText.columnHeader.copyWith(color: palette.muted);
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.divider)),
      ),
      child: Row(
        spacing: _Cols.gap,
        children: [
          if (grips) const SizedBox(width: SongRow.gripWidth),
          SizedBox(
            width: _Cols.number,
            child: Text('#', style: style),
          ),
          Expanded(child: Text(titleLabel, style: style)),
          for (final column in columns)
            SizedBox(
              width: column.width,
              child: Text(column.label, maxLines: 1, style: style),
            ),
          const SizedBox(width: _Cols.action),
          SizedBox(
            width: _Cols.duration,
            child: Align(
              alignment: Alignment.centerRight,
              child: DeskIcon(DeskIcons.clock, size: 15, color: palette.muted),
            ),
          ),
          const SizedBox(width: _Cols.action),
        ],
      ),
    );
  }
}

class SongRow extends StatelessWidget {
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

  static const gripWidth = 16.0;

  /// A [gripWidth] wide control before the number, such as a drag grip.
  final Widget? leading;

  /// An artist's Popular list: no favourite button and no length.
  final bool minimal;

  /// The album table: 48 px rows with the title only, as the tracks share
  /// the album's cover and artist.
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
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    Widget cell(String text, double width) => SizedBox(
      width: width,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: DeskText.menu.copyWith(
          color: palette.muted,
          fontWeight: FontWeight.w400,
        ),
      ),
    );

    // The row is one control; its two buttons sit above it so that they are
    // separate stops for Tab and screen readers.
    return Stack(
      children: [
        DeskPressable(
          onPressed: onPressed,
          onSecondaryTap: onMenu,
          selected: selected,
          radius: DeskRadius.item,
          builder: (context, hovered) => Container(
            height: compact ? 48 : 52,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: selected
                  ? palette.selection
                  : hovered
                  ? palette.surface
                  : playing
                  ? palette.surface
                  : null,
              borderRadius: BorderRadius.circular(DeskRadius.item),
            ),
            child: Row(
              spacing: _Cols.gap,
              children: [
                if (leading != null) const SizedBox(width: gripWidth),
                if (data.number == null)
                  ...[]
                else if (playing)
                  SizedBox(
                    width: _Cols.number,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: DeskIcon(
                        DeskIcons.volume,
                        size: 15,
                        color: palette.accent,
                      ),
                    ),
                  )
                else
                  cell(data.number!, _Cols.number),
                Expanded(
                  child: Row(
                    spacing: 12,
                    children: [
                      if (!compact)
                        DeskCover(
                          size: 36,
                          image: data.image,
                          radius: DeskRadius.smallCover,
                        ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: DeskText.body.copyWith(
                                color: playing ? palette.accent : palette.text,
                              ),
                            ),
                            if (data.artist.isNotEmpty ||
                                data.format != null ||
                                data.mark != null)
                              Row(
                                spacing: 6,
                                children: [
                                  if (data.format case final format?)
                                    DeskBadge(format),
                                  if (data.artist.isNotEmpty)
                                    Flexible(
                                      child: Text(
                                        data.artist,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: DeskText.caption.copyWith(
                                          color: palette.muted,
                                        ),
                                      ),
                                    ),
                                  ?data.mark,
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                for (final (index, value) in data.values.indexed)
                  cell(value, _columnWidths(context)[index]),
                if (!minimal) ...[
                  const SizedBox(width: _Cols.action),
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
                const SizedBox(width: _Cols.action),
              ],
            ),
          ),
        ),
        if (leading case final leading?)
          Positioned(
            left: 12,
            top: 0,
            bottom: 0,
            width: gripWidth,
            child: leading,
          ),
        if (!minimal)
          Positioned(
            top: compact ? 6 : 8,
            right: 12 + _Cols.action + _Cols.duration + 2 * _Cols.gap,
            child: DeskIconButton(
              icon: data.favourite ? DeskIcons.heartFilled : DeskIcons.heart,
              label: favouriteLabel,
              toggled: data.favourite,
              color: data.favourite ? palette.favourite : palette.muted,
              iconSize: 17,
              onPressed: onFavourite,
            ),
          ),
        Positioned(
          top: compact ? 6 : 8,
          right: 12,
          child: Builder(
            builder: (context) => DeskIconButton(
              icon: DeskIcons.more,
              label: menuLabel,
              color: palette.muted,
              iconSize: 17,
              onPressed: () {
                final box = context.findRenderObject()! as RenderBox;
                onMenu(box.localToGlobal(Offset(0, box.size.height)));
              },
            ),
          ),
        ),
      ],
    );
  }

  static List<double> _columnWidths(BuildContext context) =>
      SongTableColumns.of(context).map((column) => column.width).toList();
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
