import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/downloads/downloads_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

Color _partColor(AppPalette palette, int index) =>
    index == 0 ? palette.text : Color.lerp(palette.raised, palette.muted, 0.8)!;

/// How what Rondo keeps is divided, in bytes.
class DeskStorageBar extends StatelessWidget {
  const DeskStorageBar({required this.parts, super.key});

  final List<int> parts;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final total = parts.fold(0, (sum, part) => sum + part);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Container(
          height: 14,
          color: palette.dim,
          child: total == 0
              ? null
              : Row(
                  spacing: 3,
                  children: [
                    for (final (index, part) in parts.indexed)
                      if (part > 0)
                        Expanded(
                          flex: math.max(1, part * 1000 ~/ total),
                          child: ColoredBox(
                            color: _partColor(palette, index),
                            child: const SizedBox.expand(),
                          ),
                        ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// What a part of the bar is, and its size.
class DeskStorageLegend extends StatelessWidget {
  const DeskStorageLegend({
    required this.index,
    required this.label,
    required this.bytes,
    super.key,
  });

  final int index;
  final String label;
  final int bytes;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: _partColor(palette, index),
            shape: BoxShape.circle,
          ),
        ),
        Text(label, style: DeskText.menu.copyWith(color: palette.text)),
        Text(
          downloadSize(bytes),
          style: DeskText.menu.copyWith(color: palette.muted),
        ),
      ],
    );
  }
}
