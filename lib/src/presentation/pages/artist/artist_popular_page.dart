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

enum _PopularOrder {
  popular,
  title,
  album;

  String label(S s) => switch (this) {
    popular => s.mostPopular,
    title => s.byTitle,
    album => s.byAlbum,
  };
}

/// `Popular tracks · full list`: every popular track of the artist, ranked,
/// with play and shuffle.
class ArtistPopularPage extends ConsumerStatefulWidget {
  const ArtistPopularPage({
    required this.artist,
    this.catalogArtist,
    super.key,
  });

  /// The artist, or what stands for [catalogArtist]: see
  /// `catalogArtistItem`.
  final LibraryItem artist;

  /// The artist when the library lacks them.
  final CatalogArtist? catalogArtist;

  @override
  ConsumerState<ArtistPopularPage> createState() => _ArtistPopularPageState();
}

class _ArtistPopularPageState extends ConsumerState<ArtistPopularPage> {
  var _order = _PopularOrder.popular;
  var _searching = false;
  var _query = '';
  final _search = TextEditingController();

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

  List<PopularTrack> _arranged(List<PopularTrack> tracks) {
    final query = _query.trim().toLowerCase();
    final found = [
      for (final track in tracks)
        if (query.isEmpty ||
            track.title.toLowerCase().contains(query) ||
            track.albumTitle.toLowerCase().contains(query))
          track,
    ];
    return switch (_order) {
      _PopularOrder.popular => found,
      _PopularOrder.title =>
        found..sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        ),
      _PopularOrder.album =>
        found..sort(
          (a, b) => a.albumTitle.toLowerCase().compareTo(
            b.albumTitle.toLowerCase(),
          ),
        ),
    };
  }

  Future<void> _pickOrder() async {
    final s = S.of(context);
    final order = await showPickerSheet(
      context,
      title: s.orderPopular,
      options: [
        for (final order in _PopularOrder.values)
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
    final catalog = widget.catalogArtist;
    final popular = catalog != null
        ? ref.watch(catalogPopularProvider(catalog.key))
        : ref.watch(artistPopularProvider(libraryArtistKey(widget.artist)));
    final all = popular.valueOrNull?.tracks ?? const <PopularTrack>[];
    final tracks = _arranged([...all]);
    final playable = [
      for (final track in tracks)
        if (ref.read(popularPlaybackProvider.notifier).canPlay(track)) track,
    ];
    final source = popular.valueOrNull?.source;
    final owned = all.where((track) => track.inLibrary).length;
    final subtitle = [
      s.songCount(all.length),
      if (source == PopularSource.deezer) s.mostPlayedOnDeezer,
      if (source == PopularSource.server) s.byPlaysOnServer,
      if (source == PopularSource.deezer && catalog == null)
        s.inYourLibraryCount(owned),
    ].join(', ');
    void play(List<PopularTrack> tracks) => unawaited(
      ref.read(popularPlaybackProvider.notifier).play(widget.artist, tracks, 0),
    );

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ArtistListHeader(
              title: s.popularTracks,
              searching: _searching,
              controller: _search,
              hint: s.searchSongs,
              onSearching: _setSearching,
              onQuery: (query) => setState(() => _query = query),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  if (!_searching) ...[
                    SliverToBoxAdapter(
                      child: PageTitle(
                        s.popularTracks,
                        subtitle: [
                          widget.artist.name,
                          if (all.isNotEmpty) subtitle,
                        ].join('\n'),
                      ),
                    ),
                    if (playable.isNotEmpty)
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverToBoxAdapter(
                          child: ButtonPair(
                            first: PrimaryButton(
                              label: s.play,
                              icon: RondoIcons.play,
                              onPressed: () => play(playable),
                            ),
                            second: SecondaryButton(
                              label: s.shuffle,
                              icon: RondoIcons.shuffle,
                              expand: true,
                              onPressed: () => play([...playable]..shuffle()),
                            ),
                          ),
                        ),
                      ),
                  ],
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: OrderButton(
                          label: _order.label(s),
                          onTap: () => unawaited(_pickOrder()),
                        ),
                      ),
                    ),
                  ),
                  if (popular.isLoading && all.isEmpty)
                    SliverToBoxAdapter(
                      child: SongRowsShimmer(
                        device: DeviceType.fromScreenSize(
                          MediaQuery.sizeOf(context),
                        ),
                        count: 8,
                        edgePadding: 20,
                      ),
                    )
                  else if (tracks.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: StateMessage(
                        icon: RondoIcons.album,
                        title: all.isEmpty ? s.noPopular : s.noSongsMatch,
                      ),
                    )
                  else
                    SliverList.builder(
                      itemCount: tracks.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: PopularTrackRow(
                          artist: widget.artist,
                          tracks: tracks,
                          index: index,
                          position: all.indexOf(tracks[index]) + 1,
                          coverSize: 44,
                          showTime: true,
                          horizontalPadding: 20,
                        ),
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
