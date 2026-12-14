import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Marks an item the library doesn't hold. Never shown on one it does.
class NotInLibraryBadge extends StatelessWidget {
  const NotInLibraryBadge({
    this.fontSize = 10,
    this.onCover = false,
    super.key,
  });

  final double fontSize;

  /// Over artwork the chip needs a ground of its own.
  final bool onCover;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    return Tooltip(
      message: s.notInLibraryHint,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: onCover ? const Color(0xB3000000) : null,
          borderRadius: BorderRadius.circular(4),
          border: onCover ? null : Border.all(color: palette.divider),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
          child: Text(
            s.notInLibrary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              height: 1.3,
              color: onCover ? Colors.white : palette.muted,
            ),
          ),
        ),
      ),
    );
  }
}

/// The badge on an outside item being browsed. Without Octo there is nothing to
/// stream, and the pages stay as they are.
class CatalogNotInLibraryBadge extends ConsumerWidget {
  const CatalogNotInLibraryBadge({
    this.fontSize = 10,
    this.onCover = false,
    super.key,
  });

  final double fontSize;
  final bool onCover;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(octoProvider.select((octo) => octo.isReady))
      ? NotInLibraryBadge(fontSize: fontSize, onCover: onCover)
      : const SizedBox.shrink();
}
