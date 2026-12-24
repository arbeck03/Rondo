import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/search_words_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/search_categories.dart';
import 'package:jplayer/src/presentation/widgets/context_menu.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// A song found by a line of its lyrics: tapping it plays from that line.
class LyricsMatchRow extends ConsumerWidget {
  const LyricsMatchRow({required this.match, super.key});

  final LyricsMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final (:song, :line, :at) = match;
    final image = ref.watch(imageServiceProvider).itemImage(song);
    return ListRow(
      title: song.name,
      subtitle: at == null
          ? s.lyricLine(line)
          : s.lyricLineAt(
              line,
              '${at.inMinutes}:${'${at.inSeconds % 60}'.padLeft(2, '0')}',
            ),
      minHeight: 64,
      horizontalPadding: 0,
      leading: CoverArt(size: 46, radius: 8, image: image),
      onTap: () {
        rememberSearch(ref, opened: song);
        ref
            .read(playbackProvider.notifier)
            .play(
              song,
              [song],
              LibraryItem(
                id: song.albumId ?? song.id,
                name: song.albumName ?? '',
                kind: ItemKind.album,
                albumArtist: song.albumArtist,
                albumArtists: song.albumArtists,
                images: song.images,
              ),
              initialPosition: at,
            )
            .ignore();
      },
      onLongPress: () => showLongPressContextMenuSheet(
        context,
        actions: contextMenuActions(
          context,
          ref,
          song,
          scope: ContextMenuScope.browse,
        ),
        header: ContextMenuHeader(
          title: song.name,
          subtitle: song.artistLabel,
          image: image,
        ),
      ),
    );
  }
}

/// The Lyrics tab of search.
class LyricsResultsSliver extends ConsumerWidget {
  const LyricsResultsSliver({this.isPending = false, super.key});

  final bool isPending;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final result = ref.watch(lyricsSearchProvider);
    final found = result.valueOrNull ?? const <LyricsMatch>[];
    if (found.isEmpty) {
      return SliverToBoxAdapter(
        child: isPending || result.isLoading
            ? SongRowsShimmer(
                device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
                count: 4,
              )
            : SizedBox(
                height: 260,
                child: StateMessage(
                  horizontalPadding: 0,
                  icon: RondoIcons.lyrics,
                  title: s.noLyricsFound,
                  message: s.lyricsSearchHint,
                ),
              ),
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        SliverList.builder(
          itemCount: found.length,
          itemBuilder: (_, index) => LyricsMatchRow(match: found[index]),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              s.lyricsSearchHint,
              style: RondoText.caption.copyWith(color: p.muted),
            ),
          ),
        ),
      ],
    );
  }
}
