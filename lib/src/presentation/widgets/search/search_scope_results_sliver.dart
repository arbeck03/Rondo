import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/item_row_view.dart';
import 'package:jplayer/src/presentation/widgets/offline_notice.dart';
import 'package:jplayer/src/presentation/widgets/search/search_filter_bar.dart';
import 'package:jplayer/src/presentation/widgets/search_songs_sliver.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// One type tab of search (Playlists, Albums, Artists or Songs): every
/// result of that type that passes the filters, as rows.
class SearchScopeResultsSliver extends ConsumerWidget {
  const SearchScopeResultsSliver({
    required this.category,
    this.isPending = false,
    super.key,
  });

  final ItemList category;
  final bool isPending;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    if (ref.watch(isOfflineProvider)) {
      return const SliverToBoxAdapter(
        child: OfflineNotice(
          message: "You're offline, so search needs a connection.",
          showDownloadsLink: true,
        ),
      );
    }

    final filters = ref.watch(searchFiltersProvider);
    final results = ref.watch(filteredSearchItemsProvider(category));
    final shown = results.valueOrNull?.shown ?? const <LibraryItem>[];

    if (shown.isEmpty) {
      if (isPending || results.isLoading) {
        return SliverToBoxAdapter(
          child: SongRowsShimmer(device: device, count: 8),
        );
      }
      final filtering = filters.isActive;
      return SliverToBoxAdapter(
        child: Column(
          children: [
            SizedBox(
              height: filtering ? 240 : 320,
              child: StateMessage(
                icon: RondoIcons.search,
                title: results.hasError
                    ? 'Search failed'
                    : filtering
                    ? 'Nothing matches these filters'
                    : 'Nothing found',
                message: results.hasError
                    ? 'Check the connection and try again.'
                    : filtering
                    ? 'Turn a filter off to see more.'
                    : 'Try another spelling, or a shorter word.',
                isError: results.hasError,
              ),
            ),
            const SearchHiddenNotice(),
          ],
        ),
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        if (category == ItemList.songs)
          SearchSongsSliver(songs: shown)
        else
          SliverList.builder(
            itemCount: shown.length,
            itemBuilder: (context, index) {
              final item = shown[index];
              return ItemRowView(
                item: item,
                edgePadding: 0,
                onTap: (item) => openSearchResult(context, ref, category, item),
                optionsBuilder: (context) => contextMenuActions(
                  context,
                  ref,
                  item,
                  scope: ContextMenuScope.browse,
                ),
              );
            },
          ),
        const SliverToBoxAdapter(child: SearchHiddenNotice()),
      ],
    );
  }
}
