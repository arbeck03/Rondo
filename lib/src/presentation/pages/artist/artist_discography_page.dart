import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_parts.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

enum _ReleaseOrder {
  newest('Newest first'),
  oldest('Oldest first'),
  title('Title');

  const _ReleaseOrder(this.label);

  final String label;
}

/// One cover of the discography: a library release or a catalogue one.
typedef _Release = ArtistRelease;

/// `Discography · all releases`: every release of the artist in a grid,
/// narrowed by kind.
class ArtistDiscographyPage extends ConsumerStatefulWidget {
  const ArtistDiscographyPage({
    required this.artist,
    this.catalogArtist,
    this.initialFilter,
    super.key,
  });

  /// The artist, or what stands for [catalogArtist]: see
  /// `catalogArtistItem`.
  final LibraryItem artist;

  /// The artist when the library lacks them: the catalogue's releases only.
  final CatalogArtist? catalogArtist;

  /// The [ReleaseGroup] name to open on; all releases when null.
  final String? initialFilter;

  @override
  ConsumerState<ArtistDiscographyPage> createState() =>
      _ArtistDiscographyPageState();
}

class _ArtistDiscographyPageState extends ConsumerState<ArtistDiscographyPage> {
  late ReleaseGroup? _filter = ReleaseGroup.values
      .where((group) => group.name == widget.initialFilter)
      .firstOrNull;
  var _order = _ReleaseOrder.newest;
  var _searching = false;
  var _query = '';
  final _edits = <String, LibraryItem>{};

  Future<void> _onLike(LibraryItem album) async {
    final updated = await toggleFavourite(ref, album);
    if (mounted) setState(() => _edits[updated.id] = updated);
  }

  static int _year(_Release release) =>
      (release.owned != null
          ? releaseYear(release.owned!)
          : release.missing!.releaseDate?.year) ??
      0;

  static String _title(_Release release) =>
      (release.owned?.name ?? release.missing!.title).toLowerCase();

  List<_Release> _arranged(List<_Release> releases) {
    final query = _query.trim().toLowerCase();
    final found = [
      for (final release in releases)
        if (query.isEmpty || _title(release).contains(query)) release,
    ];
    int byTitle(_Release a, _Release b) => _title(a).compareTo(_title(b));
    return switch (_order) {
      _ReleaseOrder.newest =>
        found..sort((a, b) {
          final byYear = _year(b).compareTo(_year(a));
          return byYear != 0 ? byYear : byTitle(a, b);
        }),
      _ReleaseOrder.oldest =>
        found..sort((a, b) {
          final byYear = _year(a).compareTo(_year(b));
          return byYear != 0 ? byYear : byTitle(a, b);
        }),
      _ReleaseOrder.title => found..sort(byTitle),
    };
  }

  Future<void> _pickOrder() => showContextMenuSheet(
    context,
    actions: [
      for (final order in _ReleaseOrder.values)
        ContextMenuAction(
          entry: ContextMenuEntry.play,
          icon: RondoIcon(
            order == _order ? RondoIcons.check : RondoIcons.sort,
          ),
          label: Text(order.label),
          active: order == _order,
          run: () async => setState(() => _order = order),
        ),
    ],
    header: const ContextMenuHeader(title: 'Sort releases'),
  );

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final id = widget.artist.id;
    final catalog = widget.catalogArtist;
    LibraryItem edited(LibraryItem album) => _edits[album.id] ?? album;
    final List<LibraryItem> albums;
    final List<LibraryItem> appearsOn;
    final List<CatalogAlbum> missing;
    final bool loading;
    if (catalog != null) {
      final releases = ref.watch(catalogAlbumsProvider(catalog.key));
      albums = const [];
      appearsOn = const [];
      missing = [...?releases.valueOrNull]..sort(newestCatalogAlbumFirst);
      loading = releases.isLoading;
    } else {
      albums = [
        for (final album
            in ref.watch(artistAlbumsProvider(id)).valueOrNull ??
                const <LibraryItem>[])
          edited(album),
      ];
      appearsOn = [
        for (final album
            in ref.watch(artistAppearsOnProvider(id)).valueOrNull ??
                const <LibraryItem>[])
          edited(album),
      ];
      final discovery = ref.watch(catalogSourcesProvider).isNotEmpty;
      final deezer = discovery
          ? ref
                    .watch(
                      deezerReleasesProvider(libraryArtistKey(widget.artist)),
                    )
                    .valueOrNull ??
                const <CatalogAlbum>[]
          : const <CatalogAlbum>[];
      missing = ref.watch(artistAlbumsProvider(id)).hasValue
          ? releasesOutsideLibrary(deezer, albums)
          : const <CatalogAlbum>[];
      loading = ref.watch(artistAlbumsProvider(id)).isLoading;
    }

    final byGroup = <ReleaseGroup, List<_Release>>{
      for (final group in ReleaseGroup.values) group: [],
    };
    for (final album in albums) {
      byGroup[ReleaseGroup.of(album)]!.add((owned: album, missing: null));
    }
    for (final album in missing) {
      byGroup[ReleaseGroup.ofCatalog(album)]!.add((
        owned: null,
        missing: album,
      ));
    }
    byGroup[ReleaseGroup.appearsOn]!.addAll([
      for (final album in appearsOn) (owned: album, missing: null),
    ]);
    final own = [
      for (final group in [
        ReleaseGroup.albums,
        ReleaseGroup.singles,
        ReleaseGroup.other,
      ])
        ...byGroup[group]!,
    ];
    final filters = <ReleaseGroup?>[
      null,
      for (final group in ReleaseGroup.values)
        if (byGroup[group]!.isNotEmpty) group,
    ];
    final filter = filters.contains(_filter) ? _filter : null;
    final shown = _arranged([...?(filter == null ? own : byGroup[filter])]);
    final covers = catalog != null
        ? const <String, Uri>{}
        : ref.watch(
            artistReleaseCoversProvider(libraryArtistKey(widget.artist)),
          );

    return Scaffold(
      backgroundColor: p.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: ArtistSubpageBar(
              artistName: widget.artist.name,
              action: IconButton(
                tooltip: _searching ? 'Close search' : 'Search in list',
                onPressed: () => setState(() {
                  _searching = !_searching;
                  _query = '';
                }),
                icon: RondoIcon(
                  _searching ? RondoIcons.close : RondoIcons.search,
                  size: 22,
                  color: p.text,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 12, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      'Discography',
                      style: RondoText.screenTitle.copyWith(
                        fontSize: 28,
                        height: 1.2,
                        color: p.text,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => unawaited(_pickOrder()),
                    style: TextButton.styleFrom(
                      foregroundColor: p.muted,
                      minimumSize: const Size(44, 36),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _order.label,
                          style: RondoText.body.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: p.muted,
                          ),
                        ),
                        const SizedBox(width: 6),
                        RondoIcon(
                          RondoIcons.chevronDown,
                          size: 16,
                          color: p.muted,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_searching)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: TextField(
                  autofocus: true,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    hintText: 'Find a release',
                    isDense: true,
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                itemCount: filters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final group = filters[index];
                  final count = group == null
                      ? own.length
                      : byGroup[group]!.length;
                  return RondoChip(
                    label: '${group?.label ?? 'All'} $count',
                    selected: group == filter,
                    onTap: () => setState(() => _filter = group),
                  );
                },
              ),
            ),
          ),
          if (loading && shown.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (shown.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  'No releases match',
                  style: RondoText.body.copyWith(color: p.muted),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  const gap = 16.0;
                  final size = (constraints.crossAxisExtent - gap) / 2;
                  return SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: gap,
                      mainAxisSpacing: 18,
                      mainAxisExtent: size + 52,
                    ),
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      final release = shown[index];
                      if (release.missing case final album?) {
                        return CatalogReleaseTile(
                          album: album,
                          size: size,
                          showSource: catalog == null,
                          menu: catalog != null,
                        );
                      }
                      final album = release.owned!;
                      final appears = byGroup[ReleaseGroup.appearsOn]!.contains(
                        release,
                      );
                      return ReleaseTile(
                        album: album,
                        size: size,
                        artist: appears ? null : widget.artist,
                        subtitle: appears
                            ? releaseMeta(album, withArtist: true)
                            : releaseMeta(album),
                        onLike: _onLike,
                        cover: appears ? null : covers[album.id],
                      );
                    },
                  );
                },
              ),
            ),
          const SliverBarInset(),
        ],
      ),
    );
  }
}
