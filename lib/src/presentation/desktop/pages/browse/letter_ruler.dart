import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderSliver;
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/backend/letter_index.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_items.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/browse_source.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// "#" and A to Z down the right edge: jumps to the first item under a
/// letter. The letter of the first row in view is lit.
class LetterRuler extends StatefulWidget {
  const LetterRuler({
    required this.view,
    required this.controller,
    required this.source,
    required this.width,
    required this.layout,
    required this.items,
    super.key,
  });

  final ItemList view;
  final ScrollController controller;
  final BrowseSource source;

  /// The width of the grid, to know how many items a row holds.
  final double width;
  final BrowseLayout layout;

  /// The key of the items, to know where they start.
  final GlobalKey items;

  @override
  State<LetterRuler> createState() => _LetterRulerState();
}

class _LetterRulerState extends State<LetterRuler> {
  String? _current;

  /// Where the items start under the page header.
  double get _top {
    final items = widget.items.currentContext?.findRenderObject();
    if (items is! RenderSliver) return 0;
    final before = items.constraints.precedingScrollExtent;
    // The songs' first part is the table's header.
    return widget.view == ItemList.songs ? before + 36 : before;
  }

  ({int columns, double extent}) get _rows {
    if (widget.view == ItemList.songs) {
      return (columns: 1, extent: BrowseMetrics.songRow(context));
    }
    if (widget.layout == BrowseLayout.rows) {
      return (columns: 1, extent: BrowseMetrics.row);
    }
    if (widget.view == ItemList.genres) {
      final columns = columnsFor(
        widget.width,
        BrowseMetrics.tileWidth,
        BrowseMetrics.tileGap,
      );
      return (
        columns: columns,
        extent: BrowseMetrics.tileHeight + BrowseMetrics.tileGap,
      );
    }
    final (:extent, :gap) = BrowseMetrics.cards(widget.view);
    final columns = columnsFor(widget.width, extent, gap);
    final cell = (widget.width - gap * (columns - 1)) / columns;
    return (columns: columns, extent: cell + BrowseMetrics.cardText + gap);
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_track);
  }

  @override
  void didUpdateWidget(LetterRuler oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_track);
      widget.controller.addListener(_track);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_track);
    super.dispose();
  }

  void _track() {
    final rows = _rows;
    final offset = widget.controller.offset - _top;
    final index = offset <= 0
        ? 0
        : (offset / rows.extent).floor() * rows.columns;
    final item = widget.source.at(index);
    if (item == null) return;
    final letter = BrowseSource.initialOf(item.name);
    if (letter != _current) setState(() => _current = letter);
  }

  Future<void> _jump(String letter) async {
    final index = await widget.source.indexOfLetter(letter);
    if (index == null || !mounted || !widget.controller.hasClients) return;
    final rows = _rows;
    final target = _top + (index ~/ rows.columns) * rows.extent;
    widget.controller.jumpTo(
      target.clamp(0, widget.controller.position.maxScrollExtent),
    );
    setState(() => _current = letter);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    return Semantics(
      label: s.jumpToLetter,
      container: true,
      // 27 letters are taller than a small window's content.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          spacing: 5,
          children: [
            for (final letter in letterIndexLetters)
              DeskPressable(
                onPressed: () => unawaited(_jump(letter)),
                label: s.jumpTo(letter),
                radius: 9,
                builder: (context, hovered) {
                  final lit = letter == _current;
                  return Container(
                    width: 18,
                    height: 17,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: lit ? palette.text : null,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      letter,
                      style: DeskText.small.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: lit
                            ? palette.background
                            : hovered
                            ? palette.text
                            : palette.muted,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
