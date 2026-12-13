import 'dart:async';

import 'package:flutter/material.dart';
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
    super.key,
  });

  final ItemList view;
  final ScrollController controller;
  final BrowseSource source;

  /// The width of the grid, to know how many items a row holds.
  final double width;

  @override
  State<LetterRuler> createState() => _LetterRulerState();
}

class _LetterRulerState extends State<LetterRuler> {
  String? _current;

  /// Where the items start under the page header.
  static const _top = 112.0;

  ({int columns, double extent}) get _rows {
    switch (widget.view) {
      case ItemList.artists:
        final columns = columnsFor(
          widget.width,
          BrowseMetrics.artist,
          BrowseMetrics.artistGap,
        );
        final cell =
            (widget.width - BrowseMetrics.artistGap * (columns - 1)) / columns;
        return (columns: columns, extent: cell + BrowseMetrics.cardText + 26);
      case ItemList.songs:
        return (columns: 1, extent: BrowseMetrics.songRow);
      case ItemList.genres:
        final columns = columnsFor(
          widget.width,
          BrowseMetrics.tileWidth,
          BrowseMetrics.tileGap,
        );
        return (
          columns: columns,
          extent: BrowseMetrics.tileHeight + BrowseMetrics.tileGap,
        );
      case ItemList.albums || ItemList.playlists:
        final columns = columnsFor(
          widget.width,
          BrowseMetrics.card,
          BrowseMetrics.cardGap,
        );
        final cell =
            (widget.width - BrowseMetrics.cardGap * (columns - 1)) / columns;
        return (
          columns: columns,
          extent: cell + BrowseMetrics.cardText + BrowseMetrics.cardRowGap,
        );
    }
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
      child: Column(
        children: [
          for (final letter in letterIndexLetters)
            DeskPressable(
              onPressed: () => unawaited(_jump(letter)),
              label: s.jumpTo(letter),
              radius: 6,
              builder: (context, hovered) {
                final lit = letter == _current;
                return Container(
                  width: 20,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: lit ? palette.selection : null,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    letter,
                    style: DeskText.small.copyWith(
                      fontWeight: lit ? FontWeight.w800 : FontWeight.w700,
                      color: lit || hovered ? palette.accent : palette.muted,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
