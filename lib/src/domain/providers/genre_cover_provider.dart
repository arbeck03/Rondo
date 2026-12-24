import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// An album whose cover stands for a genre in the list of genres, or null
/// when there is none to show.
final FutureProviderFamily<LibraryItem?, String> genreCoverProvider =
    FutureProvider.family<LibraryItem?, String>((ref, genreId) async {
      if (ref.watch(isOfflineProvider)) return null;
      final page = await ref
          .watch(mediaServerClientProvider)
          .getAlbums(
            LibraryQuery(
              libraryId: ref.watch(currentLibraryProvider).valueOrNull?.id,
              genreIds: [genreId],
              limit: 1,
            ),
          );
      return page.items.firstOrNull;
    });
