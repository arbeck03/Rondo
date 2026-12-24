import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The newest album of a library: its cover stands for a library that has no
/// picture of its own.
final libraryCoverProvider = FutureProvider.autoDispose
    .family<LibraryItem?, String>((ref, libraryId) async {
      final page = await ref
          .watch(mediaServerClientProvider)
          .getAlbums(
            LibraryQuery(
              libraryId: libraryId,
              sort: ItemSort.dateCreated,
              direction: SortDirection.descending,
              limit: 1,
            ),
          );
      return page.items.firstOrNull;
    });

/// A library to pick in setup: its picture, its name and a mark (`PickLib`).
class LibraryView extends ConsumerWidget {
  const LibraryView({
    required this.library,
    this.selected = false,
    this.onTap,
    super.key,
  });

  final LibraryItem library;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    final album = ref.watch(libraryCoverProvider(library.id)).valueOrNull;
    final image =
        images.itemImageOrNull(library) ??
        (album == null ? null : images.itemImageOrNull(album));
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 88),
          child: Row(
            spacing: 16,
            children: [
              CoverArt(
                size: 64,
                radius: 12,
                image: image,
                placeholderIcon: Icons.library_music_outlined,
              ),
              Expanded(
                child: Text(
                  library.name,
                  style: RondoText.itemTitle.copyWith(color: p.text),
                ),
              ),
              RadioDot(selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}
