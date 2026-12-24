import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/search/search_ranker.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/catalog_actions.dart';

/// An artist or album found outside the library.
typedef OutsideItem = ({CatalogArtist? artist, CatalogAlbum? album});

String _nameOf(OutsideItem item) => item.artist?.name ?? item.album!.title;

/// Artists and albums from the catalogue in one list, the name closest to
/// [query] first.
List<OutsideItem> outsideItems(
  String query,
  Iterable<CatalogArtist> artists,
  Iterable<CatalogAlbum> albums,
) {
  final key = searchKey(query);
  final items =
      <(OutsideItem, double, int)>[
        for (final (index, artist) in artists.indexed)
          ((artist: artist, album: null), nameMatch(key, artist.name), index),
        for (final (index, album) in albums.indexed)
          ((artist: null, album: album), nameMatch(key, album.title), index),
      ]..sort((a, b) {
        final byName = b.$2.compareTo(a.$2);
        return byName != 0 ? byName : a.$3.compareTo(b.$3);
      });
  return [for (final (item, _, _) in items) item];
}

/// "Not in your library" (board `Results`) or, when the library has nothing,
/// "Outside your library" (`NoResults`): the best few, then More.
class OutsideLibrary extends ConsumerStatefulWidget {
  const OutsideLibrary({
    required this.title,
    required this.items,
    this.shown = 3,
    this.large = false,
    super.key,
  });

  final String title;
  final List<OutsideItem> items;
  final int shown;
  final bool large;

  @override
  ConsumerState<OutsideLibrary> createState() => _OutsideLibraryState();
}

class _OutsideLibraryState extends ConsumerState<OutsideLibrary> {
  /// The words all results are shown for.
  String? _allFor;

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final s = S.of(context);
    final query = ref.watch(searchProvider);
    final all = _allFor == query || widget.items.length <= widget.shown;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          widget.title,
          horizontalPadding: 0,
          actionLabel: all ? null : s.moreLabel,
          onAction: all ? null : () => setState(() => _allFor = query),
        ),
        for (final item in all ? widget.items : widget.items.take(widget.shown))
          OutsideRow(item: item, large: widget.large),
      ],
    );
  }
}

void openOutsideItem(BuildContext context, OutsideItem item) {
  final artist = item.artist;
  unawaited(
    artist != null
        ? context.pushNamed(
            branchAwareName(context, Routes.catalogArtist),
            extra: {'artist': artist},
          )
        : context.pushNamed(
            branchAwareName(context, Routes.catalogAlbum),
            extra: {'album': item.album},
          ),
  );
}

class OutsideRow extends StatelessWidget {
  const OutsideRow({required this.item, this.large = false, super.key});

  final OutsideItem item;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final artist = item.artist;
    final album = item.album;
    final url = artist?.pictureUrl ?? album?.coverUrl;
    final size = large ? 56.0 : 46.0;
    void open() => openOutsideItem(context, item);
    return CatalogContextMenuRegion(
      target: artist != null
          ? LidarrArtistTarget(artist)
          : LidarrAlbumTarget(album!),
      child: ListRow(
        title: _nameOf(item),
        subtitle: artist != null
            ? s.kindArtist
            : [
                if (!large) s.kindAlbum,
                ?album!.artistName,
                if (album.releaseDate?.year case final year?) '$year',
              ].join(', '),
        horizontalPadding: 0,
        minHeight: large ? 76 : 64,
        leading: CoverArt(
          size: size,
          radius: artist != null ? size / 2 : (large ? 10 : 8),
          image: url == null ? null : CachedNetworkImageProvider(url),
        ),
        trailing: SecondaryButton(
          label: s.lookLabel,
          height: 38,
          onPressed: open,
        ),
        onTap: open,
      ),
    );
  }
}
