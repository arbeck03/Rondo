// The switches need their types written out to infer their arms.
// ignore_for_file: omit_local_variable_types

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/pages/browse/library_lists.dart';

/// The items of a Browse view: the server's pages, loaded as they scroll
/// into view, or what is downloaded on this computer.
class BrowseSource {
  const BrowseSource._({
    this.length = 0,
    this.loading = false,
    this.error,
    this.retry,
    PagedItems? paged,
    ItemListNotifier? notifier,
    List<LibraryItem>? items,
    List<LibraryItem> leads = const [],
  }) : _paged = paged,
       _notifier = notifier,
       _items = items,
       _leads = leads;

  const BrowseSource.loading() : this._(loading: true);

  factory BrowseSource.server(WidgetRef ref, ItemList view) {
    final provider = itemListProvider(view);
    final state = ref.watch(provider);
    final paged = state.valueOrNull;
    if (paged == null) {
      return BrowseSource._(
        loading: state.isLoading,
        error: state.error,
        retry: () => ref.invalidate(provider),
      );
    }
    return BrowseSource._(
      length: paged.length,
      paged: paged,
      notifier: ref.read(provider.notifier),
      retry: () => ref.invalidate(provider),
    );
  }

  factory BrowseSource.downloaded(WidgetRef ref, ItemList view, Filter sort) {
    final AsyncValue<List<LibraryItem>> state = switch (view) {
      ItemList.albums =>
        ref
            .watch(downloadedAlbumsProvider)
            .whenData((list) => [for (final album in list) album.item]),
      ItemList.artists =>
        ref
            .watch(downloadedAlbumsProvider)
            .whenData((list) => _artistsOf([for (final a in list) a.item])),
      ItemList.playlists =>
        ref
            .watch(downloadedPlaylistsProvider)
            .whenData((list) => [for (final playlist in list) playlist.item]),
      ItemList.songs =>
        ref
            .watch(downloadedSongsProvider)
            .whenData((list) => [for (final song in list) song.item]),
      ItemList.genres => const AsyncData([]),
    };
    final items = state.valueOrNull;
    if (items == null) {
      return BrowseSource._(loading: state.isLoading, error: state.error);
    }
    final sorted = sortLocally(items, sort);
    return BrowseSource._(length: sorted.length, items: sorted);
  }

  /// Every song, in the order Rondo put them in.
  factory BrowseSource.sorted(WidgetRef ref) {
    final state = ref.watch(sortedSongsProvider);
    final items = state.valueOrNull;
    if (items == null) {
      return BrowseSource._(
        loading: state.isLoading,
        error: state.error,
        retry: () => ref.invalidate(sortedSongsProvider),
      );
    }
    return BrowseSource._(length: items.length, items: items);
  }

  final int length;
  final bool loading;
  final Object? error;
  final void Function()? retry;
  final PagedItems? _paged;
  final ItemListNotifier? _notifier;
  final List<LibraryItem>? _items;

  /// Items shown before the others, as Liked songs before the playlists.
  final List<LibraryItem> _leads;

  /// How many items there are, or null while the server hasn't said.
  int? get total => switch (_paged) {
    null => loading || error != null ? null : length,
    PagedItems(:final totalCount?) => totalCount + _leads.length,
    _ => null,
  };

  /// The same items with `leads` first; nothing changes while they load.
  BrowseSource withLeads(List<LibraryItem> leads) {
    if (leads.isEmpty || loading && length == 0 || error != null) return this;
    return BrowseSource._(
      length: length + leads.length,
      retry: retry,
      paged: _paged,
      notifier: _notifier,
      items: _items,
      leads: leads,
    );
  }

  bool get isEmpty => !loading && error == null && length == 0;

  /// The item at [index], or null while its page loads; asking for one
  /// that isn't loaded yet loads its page.
  LibraryItem? at(int position) {
    if (position < _leads.length) return _leads[position];
    final index = position - _leads.length;
    if (_items case final items?) return items.elementAtOrNull(index);
    final paged = _paged;
    final notifier = _notifier;
    if (paged == null || notifier == null) return null;
    final item = paged.itemAt(index);
    if (item == null) {
      scheduleMicrotask(() => notifier.touchPage(index ~/ paged.pageSize));
    }
    // Lists without a total grow a page at a time as their end shows.
    if (paged.totalCount == null && index >= paged.length - 20) {
      scheduleMicrotask(() => unawaited(notifier.loadMore()));
    }
    return item;
  }

  /// Every item loaded so far, in order: what a song plays with.
  List<LibraryItem> get loaded => [
    ..._leads,
    ...?(_items ?? _paged?.items),
  ];

  /// What plays with the item at [index]: everything loaded, or the part
  /// around it when that is more than a queue should hold.
  List<LibraryItem> around(int index) {
    final all = loaded;
    if (all.length <= queueLimit) return all;
    final start = (index - queueLimit ~/ 10).clamp(0, all.length - queueLimit);
    return all.sublist(start, start + queueLimit);
  }

  static const queueLimit = 1000;

  /// Whether letters can be found without asking the server.
  bool get knowsLetters => _items != null;

  /// Where the first item under [letter] is, if the server can say.
  Future<int?> indexOfLetter(String letter) async {
    final shift = _leads.length;
    if (_items case final items?) {
      final index = items.indexWhere(
        (item) => _initialOf(item.name) == letter,
      );
      return index < 0 ? null : index + shift;
    }
    final index = await _notifier?.indexOfLetter(letter);
    return index == null ? null : index + shift;
  }

  static String _initialOf(String name) {
    final first = name.trim().isEmpty ? '' : name.trim()[0].toUpperCase();
    return RegExp('[A-Z]').hasMatch(first) ? first : '#';
  }

  static String initialOf(String name) => _initialOf(name);

  static List<LibraryItem> _artistsOf(List<LibraryItem> albums) {
    final artists = <String, LibraryItem>{};
    for (final album in albums) {
      for (final artist in album.albumArtists) {
        artists.putIfAbsent(
          artist.id,
          () => LibraryItem(
            id: artist.id,
            name: artist.name,
            kind: ItemKind.artist,
          ),
        );
      }
    }
    return artists.values.toList();
  }

  /// Downloads sorted on this computer by the sorts that can be: name,
  /// album artist and date added. Other sorts keep the download order.
  static List<LibraryItem> sortLocally(List<LibraryItem> items, Filter sort) {
    int byName(LibraryItem a, LibraryItem b) =>
        a.name.toLowerCase().compareTo(b.name.toLowerCase());
    final Comparator<LibraryItem>? compare = switch (sort.orderBy) {
      EntityFilter.sortName => byName,
      EntityFilter.albumArtist => (a, b) {
        final byArtist = (a.albumArtist ?? a.artistLabel)
            .toLowerCase()
            .compareTo(
              (b.albumArtist ?? b.artistLabel).toLowerCase(),
            );
        return byArtist != 0 ? byArtist : byName(a, b);
      },
      EntityFilter.dateCreated => (a, b) {
        final at = a.dateAdded;
        final bt = b.dateAdded;
        if (at == null || bt == null) return byName(a, b);
        return at.compareTo(bt);
      },
      _ => null,
    };
    if (compare == null) return items;
    final sorted = [...items]..sort(compare);
    return sort.desc ? sorted.reversed.toList() : sorted;
  }
}
