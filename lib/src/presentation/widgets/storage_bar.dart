import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The parts next to each other, each as wide as what it takes.
class StorageBar extends StatelessWidget {
  const StorageBar({required this.parts, super.key});

  final List<(Color, int?)> parts;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final total = parts.fold(0, (sum, part) => sum + (part.$2 ?? 0));
    return ExcludeSemantics(
      child: SizedBox(
        height: 14,
        child: total == 0
            ? DecoratedBox(
                decoration: BoxDecoration(
                  color: p.raised,
                  borderRadius: BorderRadius.circular(4),
                ),
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 3,
                children: [
                  for (final (color, bytes) in parts)
                    if ((bytes ?? 0) > 0)
                      Expanded(
                        // Never thinner than a visible sliver.
                        flex: (bytes! * 1000 ~/ total).clamp(10, 1000),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                ],
              ),
      ),
    );
  }
}
