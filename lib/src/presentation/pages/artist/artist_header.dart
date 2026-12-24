import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/artist_page_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/external_playback_provider.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/artist/artist_parts.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

// The parts both phone artist pages share: the library artist's and the
// one of an artist only the catalogue knows.

/// Popular tracks on the artist page: columns of three, four columns.
const _popularRows = 3;
const _popularColumns = 4;
const _popularColumnGap = 12.0;

/// Where the name starts on a phone artist page, under the clearest part of
/// the photo.
double artistHeroHeight(BuildContext context) =>
    224 + MediaQuery.paddingOf(context).top;

/// The photo at the top (board `Artist`), fading into the page, with the
/// name, a line about the artist and [buttons] over its foot.
class ArtistHero extends StatelessWidget {
  const ArtistHero({
    required this.name,
    this.image,
    this.stats = '',
    this.badge,
    this.buttons,
    super.key,
  });

  final String name;
  final ImageProvider? image;

  /// The line under the name: "5 albums in your library".
  final String stats;

  /// Drawn under [stats].
  final Widget? badge;
  final Widget? buttons;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final image = this.image;
    final top = artistHeroHeight(context);
    Color veil(double alpha) => p.background.withValues(alpha: alpha);
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: top + 136,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: p.surface),
              if (image != null)
                Image(
                  image: image,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.4),
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, 0.3, 0.475, 0.825],
                    colors: [veil(0.6), veil(0.15), veil(0.25), veil(1)],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, top, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  name,
                  textScaler: MediaQuery.textScalerOf(
                    context,
                  ).clamp(maxScaleFactor: 1.3),
                  style: RondoText.artistName.copyWith(color: p.text),
                ),
              ),
              if (stats.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  stats,
                  style: RondoText.body.copyWith(fontSize: 15, color: p.text),
                ),
              ],
              if (badge case final badge?) ...[
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerLeft, child: badge),
              ],
              if (buttons case final buttons?) ...[
                const SizedBox(height: 18),
                buttons,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Back, the heart and options over the photo; a bar with the name fades in
/// once the photo has scrolled away.
class ArtistTopBar extends StatelessWidget {
  const ArtistTopBar({
    required this.scroll,
    required this.name,
    this.actions = const [],
    super.key,
  });

  final ScrollController scroll;
  final String name;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final heroHeight = artistHeroHeight(context);
    return ListenableBuilder(
      listenable: scroll,
      builder: (context, _) {
        final offset = scroll.hasClients ? scroll.offset : 0.0;
        final fade = ((offset - (heroHeight - 80)) / 60).clamp(0.0, 1.0);
        return ColoredBox(
          color: p.background.withValues(alpha: fade),
          child: SafeArea(
            bottom: false,
            child: BackHeader(
              title: name,
              titleOpacity: fade,
              onBack: () => context.pop(),
              actions: actions,
            ),
          ),
        );
      },
    );
  }
}

/// The popular tracks as a carousel of columns of three, with a link to the
/// whole list; a spinner while they load, nothing when there are none.
List<Widget> popularTrackSlivers(
  BuildContext context, {
  required AsyncValue<ArtistPopular> popular,
  required LibraryItem artist,
  required VoidCallback onOpen,
  List<Widget> actions = const [],
}) {
  final tracks = popular.valueOrNull?.tracks ?? const <PopularTrack>[];
  if (popular.isLoading && tracks.isEmpty) {
    return [
      SliverToBoxAdapter(
        child: ArtistSectionTitle(S.of(context).popularTracks),
      ),
      SliverToBoxAdapter(
        child: SongRowsShimmer(
          device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
          count: _popularRows,
          edgePadding: 20,
        ),
      ),
    ];
  }
  if (tracks.isEmpty) return const [];
  final shown = tracks.take(_popularRows * _popularColumns).toList();
  final columns = (shown.length / _popularRows).ceil();
  return [
    SliverToBoxAdapter(
      child: ArtistSectionTitle(
        S.of(context).popularTracks,
        onOpen: onOpen,
        actions: actions,
      ),
    ),
    SliverToBoxAdapter(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = columns == 1
              ? constraints.maxWidth - 40
              : constraints.maxWidth - 74;
          return SizedBox(
            height:
                max(
                  62.0,
                  MediaQuery.textScalerOf(context).scale(29) * 1.35 + 9.0,
                ) *
                min(_popularRows, shown.length),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: SnapScrollPhysics(extent: width + _popularColumnGap),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: columns,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: _popularColumnGap),
              itemBuilder: (context, column) => SizedBox(
                width: width,
                child: Column(
                  children: [
                    for (
                      var i = column * _popularRows;
                      i < min((column + 1) * _popularRows, shown.length);
                      i++
                    )
                      PopularTrackRow(
                        artist: artist,
                        tracks: tracks,
                        index: i,
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  ];
}

/// A row of release covers under its [title], a link to the discography.
List<Widget> releaseRowSlivers({
  required String title,
  required VoidCallback onOpen,
  required List<ArtistRelease> releases,
  required double size,
  LibraryItem? artist,
  bool withArtist = false,
  Future<void> Function(LibraryItem album)? onLike,
  Map<String, Uri> covers = const {},
  bool showSource = true,
  bool catalogMenu = false,
}) => [
  SliverToBoxAdapter(child: ArtistSectionTitle(title, onOpen: onOpen)),
  SliverToBoxAdapter(
    child: Builder(
      builder: (context) => SizedBox(
        height: size + 14 + MediaQuery.textScalerOf(context).scale(44),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: releases.length,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (context, index) => ArtistReleaseTile(
            release: releases[index],
            size: size,
            artist: artist,
            withArtist: withArtist,
            onLike: onLike,
            cover: withArtist ? null : covers[releases[index].owned?.id],
            showSource: showSource,
            catalogMenu: catalogMenu,
          ),
        ),
      ),
    ),
  ),
];

/// Today, for how new a release is; tests set a day of their own.
@visibleForTesting
DateTime Function() artistPageNow = DateTime.now;

/// "New" within a year of coming out, "Coming" before it does.
String releaseNewness(DateTime date) {
  final days = artistPageNow().difference(date).inDays;
  if (days < 0) return 'Coming';
  return days <= 365 ? 'New' : 'Latest';
}

/// "6 Mar 2026".
String releaseDay(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Album", "Single", "EP", "Live album".
String catalogReleaseKind(CatalogAlbum album) => switch (album.releaseType) {
  CatalogReleaseType.single => 'Single',
  CatalogReleaseType.ep => 'EP',
  CatalogReleaseType.live => 'Live album',
  _ => 'Album',
};

/// The "Latest release" title and its card.
class LatestReleaseFrame extends StatelessWidget {
  const LatestReleaseFrame({required this.child, this.onTap, super.key});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ArtistSectionTitle(S.of(context).latestRelease),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Material(
            color: p.surface,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(padding: const EdgeInsets.all(12), child: child),
            ),
          ),
        ),
      ],
    );
  }
}

/// Inside the latest release card: cover, when, title, what it is, play.
class LatestReleaseRow extends StatelessWidget {
  const LatestReleaseRow({
    required this.cover,
    required this.label,
    required this.title,
    required this.meta,
    this.play,
    super.key,
  });

  final Widget cover;
  final String label;
  final String title;
  final String meta;
  final Widget? play;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Row(
      children: [
        cover,
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: RondoText.label.copyWith(
                  fontSize: 11,
                  letterSpacing: 0.9,
                  color: p.accent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: RondoText.heroTitle.copyWith(
                  fontSize: 17,
                  letterSpacing: 0,
                  color: p.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(meta, style: RondoText.caption.copyWith(color: p.muted)),
            ],
          ),
        ),
        ?play,
      ],
    );
  }
}

/// The latest release card of a release the library lacks: its catalogue
/// cover with the source mark, and a play button through Octo.
class CatalogLatestReleaseCard extends ConsumerStatefulWidget {
  const CatalogLatestReleaseCard({
    required this.album,
    this.showSource = true,
    super.key,
  });

  final CatalogAlbum album;

  /// Marks the cover with where the release came from.
  final bool showSource;

  @override
  ConsumerState<CatalogLatestReleaseCard> createState() =>
      _CatalogLatestReleaseCardState();
}

class _CatalogLatestReleaseCardState
    extends ConsumerState<CatalogLatestReleaseCard> {
  var _lookingUp = false;

  void _say(String text) => ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  /// Plays the release through Octo, from its first song.
  Future<void> _play() async {
    final album = widget.album;
    setState(() => _lookingUp = true);
    try {
      final detail = await ref.read(catalogAlbumProvider(album.key).future);
      final first = detail?.tracks.firstOrNull;
      if (detail == null || first == null) {
        return _say('Could not open "${album.title}"');
      }
      await ref.read(externalPlaybackProvider.notifier).play(detail, first);
    } on Object {
      _say('Could not open "${album.title}"');
    } finally {
      if (mounted) setState(() => _lookingUp = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final album = widget.album;
    final date = album.releaseDate;
    final detail = ref.watch(catalogAlbumProvider(album.key)).valueOrNull;
    final lengths = [
      for (final track in detail?.tracks ?? const <CatalogTrack>[])
        track.duration,
    ];
    final octo = ref.watch(octoProvider.select((octo) => octo.isReady));
    final cover = album.coverUrl;
    return LatestReleaseFrame(
      onTap: () => openCatalogAlbum(context, album),
      child: LatestReleaseRow(
        cover: Stack(
          children: [
            CoverArt(
              size: 88,
              image: cover == null
                  ? null
                  : ref
                        .read(imageServiceProvider)
                        .artworkImageOrNull(Uri.tryParse(cover)),
            ),
            if (widget.showSource)
              Positioned(
                top: 4,
                right: 4,
                child: CatalogCoverMark(source: album.source, size: 18),
              ),
          ],
        ),
        label: date == null
            ? 'Latest'
            : '${releaseNewness(date)} · ${releaseDay(date)}',
        title: album.title,
        meta: [
          catalogReleaseKind(album),
          if (lengths.isNotEmpty) ...[
            '${lengths.length} ${lengths.length == 1 ? 'song' : 'songs'}',
            totalTime(lengths.fold(Duration.zero, (sum, l) => sum + l)),
          ],
        ].join(' · '),
        play: octo
            ? _lookingUp
                  ? const SizedBox.square(
                      dimension: 48,
                      child: Center(child: WaitingRing(size: 22)),
                    )
                  : RondoIconButton(
                      icon: RondoIcons.play,
                      label: S.of(context).playNamed(album.title),
                      color: AppPalette.from(context).text,
                      onPressed: () => unawaited(_play()),
                    )
            : null,
      ),
    );
  }
}
