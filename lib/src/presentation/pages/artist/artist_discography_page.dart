import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_parts.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/song_list_page.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

enum _ReleaseOrder {
  newest,
  oldest,
  title;

  String label(S s) => switch (this) {
    newest => s.newestReleases,
    oldest => s.oldestReleases,
    title => s.byTitle,
  };
}

/// The filter that leaves what the library lacks.
const missingFilter = 'missing';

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

  /// The [ReleaseGroup] name to open on, or [missingFilter]; all releases
  /// when null.
  final String? initialFilter;

  @override
  ConsumerState<ArtistDiscographyPage> createState() =>
      _ArtistDiscographyPageState();
}

class _ArtistDiscographyPageState extends ConsumerState<ArtistDiscographyPage> {
  late String? _filter = widget.initialFilter;
  final _search = TextEditingController();
  var _order = _ReleaseOrder.newest;
  var _searching = false;
  var _query = '';
  final _edits = <String, LibraryItem>{};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setSearching(bool searching) => setState(() {
    _searching = searching;
    _query = '';
    _search.clear();
  });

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

  Future<void> _pickOrder() async {
    final s = S.of(context);
    final order = await showPickerSheet(
      context,
      title: s.orderReleases,
      options: [
        for (final order in _ReleaseOrder.values)
          PickerOption(order, order.label(s)),
      ],
      selected: _order,
    );
    if (order != null && mounted) setState(() => _order = order);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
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
    final lacking = [
      for (final release in own)
        if (release.missing != null) release,
    ];
    final filters = <({String? key, String label})>[
      (key: null, label: s.filterAll(own.length)),
      // An artist outside the library lacks everything.
      if (catalog == null && lacking.isNotEmpty)
        (key: missingFilter, label: s.missingReleases(lacking.length)),
      for (final group in ReleaseGroup.values)
        if (byGroup[group]!.isNotEmpty)
          (key: group.name, label: '${group.label} ${byGroup[group]!.length}'),
    ];
    final filter = filters.any((option) => option.key == _filter)
        ? _filter
        : null;
    final shown = _arranged([
      ...switch (filter) {
        null => own,
        missingFilter => lacking,
        final name => byGroup[ReleaseGroup.values.byName(name)]!,
      },
    ]);
    final covers = catalog != null
        ? const <String, Uri>{}
        : ref.watch(
            artistReleaseCoversProvider(libraryArtistKey(widget.artist)),
          );

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ArtistListHeader(
              title: s.discography,
              searching: _searching,
              controller: _search,
              hint: s.searchReleases,
              onSearching: _setSearching,
              onQuery: (query) => setState(() => _query = query),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  if (!_searching)
                    SliverToBoxAdapter(
                      child: PageTitle(
                        s.discography,
                        subtitle: widget.artist.name,
                        padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                      child: Row(
                        spacing: 8,
                        children: [
                          for (final option in filters)
                            RondoChip(
                              label: option.label,
                              selected: option.key == filter,
                              onTap: () => setState(() => _filter = option.key),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: OrderButton(
                          label: _order.label(s),
                          onTap: () => unawaited(_pickOrder()),
                        ),
                      ),
                    ),
                  ),
                  if (loading && shown.isEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverToBoxAdapter(
                        child: SectionsShimmer(
                          device: DeviceType.fromScreenSize(
                            MediaQuery.sizeOf(context),
                          ),
                          cardRows: 2,
                        ),
                      ),
                    )
                  else if (shown.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: StateMessage(
                        icon: RondoIcons.disc,
                        title: s.noReleasesMatch,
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
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: gap,
                                  mainAxisSpacing: 18,
                                  mainAxisExtent:
                                      size +
                                      10 +
                                      MediaQuery.textScalerOf(
                                        context,
                                      ).scale(42),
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
                              final appears = byGroup[ReleaseGroup.appearsOn]!
                                  .contains(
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
            ),
          ],
        ),
      ),
    );
  }
}
