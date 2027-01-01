import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/utils/search_categories.dart';
import 'package:jplayer/src/presentation/widgets/song_list_sliver.dart';

/// Song results, already filtered; playing one keeps the search in history.
class SearchSongsSliver extends ConsumerWidget {
  const SearchSongsSliver({
    required this.songs,
    this.limit,
    this.queue,
    this.showMore = true,
    this.asColumn = false,
    super.key,
  });

  /// What plays on after the song; the [songs] when null.
  final List<LibraryItem>? queue;
  final bool showMore;
  final bool asColumn;

  final List<LibraryItem> songs;
  final int? limit;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SongListSliver(
    songs: songs,
    limit: limit,
    queue: queue,
    showMore: showMore,
    asColumn: asColumn,
    onPlayed: (song) => rememberSearch(ref, opened: song),
    onItemUpdated: (updated) => ref
        .read(searchItemsProvider(ItemList.songs).notifier)
        .updateItem(updated),
  );
}
