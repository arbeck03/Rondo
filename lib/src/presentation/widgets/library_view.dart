import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// A library row: 56 px square artwork, the name, and a chevron (`ice-S-Library`).
class LibraryView extends ConsumerWidget {
  const LibraryView({
    required this.library,
    this.onTap,
    super.key,
  });

  final LibraryItem library;
  final VoidCallback? onTap;

  ImageProvider libraryImage(WidgetRef ref) => ref
      .read(imageServiceProvider)
      .itemImage(library, fallback: Images.librarySample);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 76),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              CoverArt(
                size: 56,
                radius: 8,
                image: libraryImage(ref),
                placeholderIcon: Icons.library_music_outlined,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TitleLines(
                  title: library.name,
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: p.muted),
            ],
          ),
        ),
      ),
    );
  }
}
