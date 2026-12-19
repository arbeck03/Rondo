import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_parts.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

enum _PopularOrder {
  popular('Most popular'),
  title('Title'),
  album('Album');

  const _PopularOrder(this.label);

  final String label;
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

  Future<void> _pickOrder() => showContextMenuSheet(
    context,
    actions: [
      for (final order in _PopularOrder.values)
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
    header: const ContextMenuHeader(title: 'Sort popular tracks'),
  );

  @override
  Widget build(BuildContext context) {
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
      '${all.length} ${all.length == 1 ? 'song' : 'songs'}',
      switch (source) {
        PopularSource.deezer => 'most played on Deezer',
        PopularSource.server => 'by plays on your server',
        null => null,
      },
      if (source == PopularSource.deezer && catalog == null)
        '$owned in your library',
    ].nonNulls.join(' · ');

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
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Popular tracks',
                    style: RondoText.screenTitle.copyWith(
                      fontSize: 28,
                      height: 1.2,
                      color: p.text,
                    ),
                  ),
                  if (all.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: RondoText.body.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.muted,
                      ),
                    ),
                  ],
                  if (_searching)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: TextField(
                        autofocus: true,
                        onChanged: (value) => setState(() => _query = value),
                        decoration: const InputDecoration(
                          hintText: 'Find a song',
                          isDense: true,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  RondoChip(
                    label: _order.label,
                    trailingIcon: RondoIcons.chevronDown,
                    onTap: () => unawaited(_pickOrder()),
                  ),
                  const Spacer(),
                  RoundIconButton(
                    icon: RondoIcons.shuffle,
                    tooltip: 'Shuffle',
                    onPressed: playable.isEmpty
                        ? null
                        : () => unawaited(
                            ref
                                .read(popularPlaybackProvider.notifier)
                                .play(
                                  widget.artist,
                                  [...playable]..shuffle(),
                                  0,
                                ),
                          ),
                  ),
                  const SizedBox(width: 8),
                  AccentPlayButton(
                    tooltip: 'Play all',
                    size: 52,
                    onPressed: playable.isEmpty
                        ? null
                        : () => unawaited(
                            ref
                                .read(popularPlaybackProvider.notifier)
                                .play(widget.artist, playable, 0),
                          ),
                  ),
                ],
              ),
            ),
          ),
          if (popular.isLoading && all.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (tracks.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  all.isEmpty ? 'No popular tracks found' : 'No songs match',
                  style: RondoText.body.copyWith(color: p.muted),
                ),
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
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
        ],
      ),
    );
  }
}
