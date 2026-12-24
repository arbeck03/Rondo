import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/download_status.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The parts of an album, a playlist and an album from the catalogue on a
/// phone (boards `Album`, `CatAlbum`, `Playlist` and `Smart`).

const double _side = 20;

/// The cover in the middle, and under it the title with [details].
class CollectionHeader extends StatelessWidget {
  const CollectionHeader({
    required this.cover,
    required this.title,
    required this.details,
    this.titleKey,
    super.key,
  });

  static const double coverSize = 214;
  static const double coverRadius = 14;

  /// The size to ask the server for: sharp on every phone.
  static const int coverPixels = 720;

  final Widget cover;
  final String title;
  final Key? titleKey;

  /// The artist, the info line and what else is said under the title.
  final List<Widget> details;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(_side, 2, _side, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: SizedBox.square(dimension: coverSize, child: cover),
        ),
        const SizedBox(height: 22),
        Semantics(
          header: true,
          child: Text(
            title,
            key: titleKey,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: RondoText.screenTitle.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              height: 1.15,
              letterSpacing: -0.78,
              color: AppPalette.from(context).text,
            ),
          ),
        ),
        ...details,
      ],
    ),
  );
}

/// The artist under the title of a [CollectionHeader].
TextStyle collectionArtistStyle(AppPalette p) => RondoText.body.copyWith(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  height: 1.5,
  color: p.accent,
);

/// "2024, Indie, 11 songs, 47 min": what is known of [parts].
class CollectionInfo extends StatelessWidget {
  const CollectionInfo(this.parts, {this.gap = 1, super.key});

  final List<String?> parts;

  /// The space above it.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final line = parts.nonNulls.where((part) => part.isNotEmpty).join(', ');
    if (line.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: gap),
      child: Text(line, style: _infoStyle(context)),
    );
  }
}

TextStyle _infoStyle(BuildContext context) => RondoText.caption.copyWith(
  height: 1.5,
  color: AppPalette.from(context).muted,
);

/// Text under the info line, of two lines until it is tapped.
class CollectionNote extends StatefulWidget {
  const CollectionNote(this.text, {super.key});

  final String text;

  @override
  State<CollectionNote> createState() => _CollectionNoteState();
}

class _CollectionNoteState extends State<CollectionNote> {
  var _whole = false;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final style = _infoStyle(context);
      final painter = TextPainter(
        text: TextSpan(
          text: widget.text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        maxLines: 2,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: constraints.maxWidth);
      final long = painter.didExceedMaxLines;
      painter.dispose();
      return Semantics(
        button: long,
        expanded: long ? _whole : null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: long ? () => setState(() => _whole = !_whole) : null,
          child: Text(
            widget.text,
            maxLines: _whole ? null : 2,
            overflow: _whole ? null : TextOverflow.ellipsis,
            style: style,
          ),
        ),
      );
    },
  );
}

/// Icon buttons at the left and [play] at the right.
class CollectionActions extends StatelessWidget {
  const CollectionActions({
    required this.children,
    required this.play,
    super.key,
  });

  final List<Widget> children;
  final Widget play;

  @override
  Widget build(BuildContext context) => Padding(
    // The icons, not their touch areas, are in line with the text.
    padding: const EdgeInsets.fromLTRB(_side - 12, 0, _side, 10),
    child: Row(children: [...children, const Spacer(), play]),
  );
}

/// What the queue was started from; null when nothing plays or is paused, and
/// while another device plays, which doesn't say.
final playingSourceProvider = Provider<String?>(
  (ref) => ref.watch(playingElsewhereProvider)
      ? null
      : ref.watch(
          playbackProvider.select(
            (state) => state.status.isStopped ? null : state.sourceId,
          ),
        ),
);

/// The round play button of the album or playlist [id]. While that plays it
/// pauses, and once paused it goes on.
class CollectionPlayButton extends ConsumerWidget {
  const CollectionPlayButton({
    required this.id,
    required this.name,
    required this.onPlay,
    super.key,
  });

  static const double size = 56;

  final String id;
  final String name;

  /// Starts it from the beginning; null when there is nothing to play.
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final current = ref.watch(playingSourceProvider) == id;
    final playing = current && ref.watch(barPlayingProvider);
    final busy = ref.watch(setPlaybackProvider) == id;
    final press = current
        ? () => unawaited(ref.read(barControlsProvider).togglePlay())
        : onPlay;
    return Opacity(
      opacity: press == null ? 0.4 : 1,
      child: IconButton(
        onPressed: busy ? null : press,
        tooltip: playing ? s.pause : s.playNamed(name),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: size, height: size),
        style: IconButton.styleFrom(
          minimumSize: const Size.square(size),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          backgroundColor: p.accent,
          disabledBackgroundColor: p.accent,
          shape: const CircleBorder(),
        ),
        icon: busy
            ? WaitingRing(size: 24, color: p.onAccent)
            : RondoIcon(
                playing ? RondoIcons.pause : RondoIcons.play,
                size: 24,
                color: p.onAccent,
              ),
      ),
    );
  }
}

/// A song in an album or playlist: [leading], the title over the artists and
/// the format, then the marks, the length and one button.
class CollectionSongRow extends StatelessWidget {
  const CollectionSongRow({
    required this.leading,
    required this.title,
    this.artists = '',
    this.note = '',
    this.current = false,
    this.titleMark,
    this.marks = const [],
    this.length = Duration.zero,
    this.button,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTapUp,
    this.minHeight = height,
    super.key,
  });

  static const double height = 54;

  /// In the catalogue, where rows have only a title.
  static const double lowHeight = 48;

  /// A [SongNumber] or [SongCover].
  final Widget leading;
  final String title;
  final String artists;

  /// "FLAC 1024" or "added 2021", never cut off.
  final String note;

  /// It is what plays, or is paused.
  final bool current;
  final Widget? titleMark;

  /// Before the length: saved, being saved.
  final List<Widget> marks;
  final Duration length;

  /// 48 wide; its place stays empty without one, so the lengths line up.
  final Widget? button;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final GestureTapUpCallback? onSecondaryTapUp;
  final double minHeight;

  /// "4:08", "1:02:10".
  static String lengthOf(Duration length) {
    final seconds = '${length.inSeconds.remainder(60)}'.padLeft(2, '0');
    final minutes = length.inMinutes.remainder(60);
    if (length.inHours == 0) return '$minutes:$seconds';
    return '${length.inHours}:${'$minutes'.padLeft(2, '0')}:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final caption = RondoText.caption.copyWith(height: 1.35, color: p.muted);
    return GestureDetector(
      onSecondaryTapUp: onSecondaryTapUp,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: const EdgeInsets.only(left: _side, right: _side - 12),
            child: Row(
              children: [
                leading,
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: RondoText.menuRow.copyWith(
                                fontSize: 16,
                                height: 1.35,
                                color: current ? p.accent : p.text,
                              ),
                            ),
                          ),
                          if (titleMark case final mark?) ...[
                            const SizedBox(width: 8),
                            mark,
                          ],
                        ],
                      ),
                      if (artists.isNotEmpty || note.isNotEmpty)
                        LayoutBuilder(
                          builder: (context, constraints) => Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              if (artists.isNotEmpty)
                                Flexible(
                                  child: Text(
                                    artists,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: caption,
                                  ),
                                ),
                              if (note.isNotEmpty)
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: constraints.maxWidth,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      left: artists.isEmpty ? 0 : 10,
                                    ),
                                    child: Text(
                                      note,
                                      maxLines: 1,
                                      softWrap: false,
                                      style: caption.copyWith(fontSize: 12),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                for (final mark in marks) mark,
                if (length > Duration.zero)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Text(
                      lengthOf(length),
                      style: RondoText.label.copyWith(
                        fontWeight: FontWeight.w400,
                        fontFeatures: RondoText.tabular,
                        color: p.muted,
                      ),
                    ),
                  ),
                button ?? const SizedBox(width: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The number of a song in its album; the playing icon while it is [current].
class SongNumber extends StatelessWidget {
  const SongNumber(this.number, {this.current = false, super.key});

  final int number;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 22),
        child: Center(
          widthFactor: 1,
          child: current
              ? RondoIcon(
                  RondoIcons.chart,
                  size: 20,
                  color: p.accent,
                  semanticLabel: S.of(context).playingNow,
                )
              : Text(
                  '$number',
                  maxLines: 1,
                  style: RondoText.body.copyWith(
                    fontSize: 15,
                    fontFeatures: RondoText.tabular,
                    color: p.muted,
                  ),
                ),
        ),
      ),
    );
  }
}

/// The small cover of a song in a playlist.
class SongCover extends StatelessWidget {
  const SongCover(this.image, {super.key});

  static const double size = 42;

  /// Asked from the server and kept in memory at this size, not larger.
  static const int pixels = 128;

  final ImageProvider? image;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 12),
    child: CoverArt(
      size: size,
      radius: 7,
      image: switch (image) {
        final image? => ResizeImage(
          image,
          width: pixels,
          height: pixels,
          policy: ResizeImagePolicy.fit,
        ),
        null => null,
      },
    ),
  );
}

/// "FLAC 1024": what the file of [song] is, as far as the server says.
String songFormat(LibraryItem song) {
  final source = song.audioSources.firstOrNull;
  final rate = ((source?.bitRate ?? 0) / 1000).round();
  return [
    ?(source?.codec ?? source?.container)?.toUpperCase(),
    if (rate > 0) '$rate',
  ].join(' ');
}

/// A song of the library in its album ([number]) or in a playlist.
class LibraryCollectionRow extends ConsumerWidget {
  const LibraryCollectionRow({
    required this.song,
    required this.current,
    required this.onTap,
    required this.optionsBuilder,
    this.number,
    this.note,
    super.key,
  });

  final LibraryItem song;
  final bool current;
  final VoidCallback onTap;
  final List<ContextMenuAction> Function(BuildContext) optionsBuilder;

  /// Null: the row starts with the cover.
  final int? number;

  /// In place of the format.
  final String? note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final images = ref.watch(imageServiceProvider);
    final rated = ref.watch(ratingsEnabledProvider) && song.userData.rating > 0;
    ContextMenuHeader header() => ContextMenuHeader(
      title: song.name,
      subtitle: song.artistLabel,
      image: images.itemImage(song),
    );
    return CollectionSongRow(
      leading: switch (number) {
        final number? => SongNumber(number, current: current),
        null => SongCover(images.itemImageOrNull(song, size: SongCover.pixels)),
      },
      title: song.name,
      artists: song.artistLabel,
      note: note ?? songFormat(song),
      current: current,
      titleMark: rated
          ? RatingStars(
              rating: song.userData.rating,
              size: 12,
              emptyColor: AppPalette.from(context).track,
            )
          : null,
      marks: [SongSavedMark(song.id)],
      length: song.duration,
      onTap: onTap,
      onLongPress: () => unawaited(
        showLongPressContextMenuSheet(
          context,
          actions: optionsBuilder(context),
          header: header(),
        ),
      ),
      onSecondaryTapUp: (details) => showContextMenu(
        context,
        position: details.globalPosition,
        actions: optionsBuilder(context),
      ),
      button: Consumer(
        builder: (context, ref, _) => ContextMenuButton(
          actionsBuilder: optionsBuilder,
          header: header(),
        ),
      ),
    );
  }
}

/// The tick of a saved song, or the ring of one being saved.
class SongSavedMark extends ConsumerWidget {
  const SongSavedMark(this.songId, {super.key});

  final String songId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final saved =
        ref.watch(isSongDownloadedProvider(songId)).valueOrNull ?? false;
    final task = ref.watch(songDownloadTaskProvider(songId));
    Widget placed(Widget child) =>
        Padding(padding: const EdgeInsets.only(left: 8), child: child);
    Widget tick() => placed(
      RondoIcon(
        RondoIcons.checkCircle,
        size: 16,
        color: p.accent,
        semanticLabel: S.of(context).savedOnThisPhone,
      ),
    );
    if (saved) return tick();
    if (task == null) return const SizedBox.shrink();
    return ValueListenableBuilder<DownloadStatus>(
      valueListenable: task.status,
      builder: (context, status, _) {
        if (status == DownloadStatus.completed) return tick();
        if (!task.isDownloadingNow) return const SizedBox.shrink();
        return placed(
          ValueListenableBuilder<double?>(
            valueListenable: task.progress,
            builder: (context, progress, _) => SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(
                value: progress,
                backgroundColor: p.ringTrack,
                strokeWidth: 2,
              ),
            ),
          ),
        );
      },
    );
  }
}
