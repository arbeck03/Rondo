import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/core/history/listening_journal.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/current_day_provider.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/home/comes_back_row.dart';
import 'package:jplayer/src/presentation/pages/home/journal_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/widgets/listening_rings.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Albums of the library nobody has played, here or on the server; a
/// different handful every day.
final AutoDisposeProvider<List<HistoryAlbum>> unopenedAlbumsProvider =
    Provider.autoDispose((ref) {
      final history = ref.watch(listeningHistoryProvider).valueOrNull;
      if (history == null) return const [];
      final played = {for (final play in history.plays) play.song.albumId};
      final albums = [
        for (final album in history.albums.values)
          if (album.length > 1 &&
              !played.contains(album.id) &&
              album.songs.every((song) => song.userData.playCount == 0))
            album,
      ];
      return (albums..shuffle(Random(ref.watch(currentDayProvider).hashCode)))
          .take(10)
          .toList();
    });

/// A year of listening, month by month (board `Year`).
class YearPage extends ConsumerStatefulWidget {
  const YearPage({super.key});

  @override
  ConsumerState<YearPage> createState() => _YearPageState();
}

class _YearPageState extends ConsumerState<YearPage> {
  static const _shown = 5;

  int? _picked;
  final _picture = GlobalKey();

  void _say(String text) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _share(int year) async {
    final s = S.of(context);
    final boundary = _picture.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary) return;
    try {
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes!.buffer.asUint8List(),
              mimeType: 'image/png',
              name: 'rondo-$year.png',
            ),
          ],
          fileNameOverrides: ['rondo-$year.png'],
          subject: s.yourYear('$year'),
        ),
      );
    } on Object {
      if (mounted) _say(s.couldNotShare);
    }
  }

  Future<void> _hearThem(List<HistoryAlbum> albums) async {
    final s = S.of(context);
    try {
      await ref.read(setPlaybackProvider.notifier).playSongs(
        LibraryItem(
          id: 'unopened',
          name: s.stillUnopened,
          kind: ItemKind.playlist,
        ),
        [for (final album in albums) ...album.songs],
      );
    } on Object {
      if (mounted) _say(s.couldNotPlay(s.stillUnopened));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final now = ref.watch(clockProvider)();
    final history = ref.watch(listeningHistoryProvider).valueOrNull;
    final year = _picked ?? now.year;
    final journal = history?.journal(DateTime(year), DateTime(year + 1));
    final since = history?.since;
    final years = [
      if (since != null)
        for (var y = now.year; y >= since.year; y--) y,
    ];
    final unopened = ref.watch(unopenedAlbumsProvider);
    final soft = RondoText.caption.copyWith(
      fontSize: 14,
      height: 1.5,
      color: p.soft,
    );
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BackHeader(
              actions: [
                RondoIconButton(
                  icon: RondoIcons.share,
                  label: s.shareAsPicture,
                  onPressed: journal == null || journal.plays.isEmpty
                      ? null
                      : () => unawaited(_share(year)),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: ListView(
                    padding: EdgeInsets.only(bottom: barInset(context)),
                    children: [
                      RepaintBoundary(
                        key: _picture,
                        child: ColoredBox(
                          color: p.background,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  4,
                                  20,
                                  0,
                                ),
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    '$year',
                                    style: RondoText.heroTitle.copyWith(
                                      fontSize: 32,
                                      color: p.text,
                                    ),
                                  ),
                                ),
                              ),
                              if (journal != null && journal.plays.isEmpty)
                                SizedBox(
                                  height: 260,
                                  child: StateMessage(
                                    horizontalPadding: 20,
                                    icon: RondoIcons.journal,
                                    title: s.nothingPlayedThen,
                                    message: s.nothingPlayedThenText,
                                  ),
                                )
                              else ...[
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    8,
                                    20,
                                    6,
                                  ),
                                  child: Center(child: _ring(journal)),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Text(
                                    [
                                      s.monthColours,
                                      if (since != null &&
                                          since.year == year &&
                                          since.isAfter(DateTime(year, 1, 7)))
                                        s.countedSince(
                                          DateFormat(
                                            'd MMMM',
                                            'en_US',
                                          ).format(since),
                                        ),
                                    ].join(' '),
                                    style: soft,
                                  ),
                                ),
                              ],
                              if (journal != null &&
                                  journal.topAlbums.isNotEmpty) ...[
                                SectionHeader(s.cameBackMost, topMargin: 10),
                                for (final (i, count)
                                    in journal.topAlbums.take(_shown).indexed)
                                  AlbumCountRow(number: i + 1, count: count),
                              ],
                            ],
                          ),
                        ),
                      ),
                      if (years.length > 1)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                          child: Row(
                            spacing: 8,
                            children: [
                              for (final y in years)
                                RondoChip(
                                  label: '$y',
                                  selected: y == year,
                                  onTap: () => setState(() => _picked = y),
                                ),
                            ],
                          ),
                        ),
                      if (unopened.isNotEmpty) ...[
                        SectionHeader(
                          s.stillUnopened,
                          actionLabel: s.hearThem,
                          onAction: () => unawaited(_hearThem(unopened)),
                        ),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 14,
                            children: [
                              for (final album in unopened)
                                CoverTile(
                                  size: 120,
                                  title: album.item.name,
                                  subtitle: album.artist,
                                  image: ref
                                      .watch(imageServiceProvider)
                                      .itemImage(album.item),
                                  onTap: () => openAlbum(context, album.item),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ring(ListeningJournal? journal) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final length = journal?.length ?? Duration.zero;
    final time = length.inHours >= 10
        ? withThousands(s.hoursOnly(length.inHours))
        : lengthLabel(s, length) ?? s.minutesOnly(0);
    return LayoutBuilder(
      builder: (context, constraints) => Semantics(
        label: s.spanRingLabel(time),
        child: WedgeRing(
          size: constraints.maxWidth.clamp(200, 340),
          wedges: [
            for (final month in journal?.months ?? const <ListeningJournal>[])
              (
                value: month.length.inSeconds.toDouble(),
                color: topColour(ref, context, month),
                label: DateFormat('MMMMM', 'en_US').format(month.from),
              ),
          ],
          child: Padding(
            padding: const EdgeInsets.all(104),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    journal == null ? '' : time,
                    style: RondoText.heroTitle.copyWith(
                      fontSize: 32,
                      height: 1,
                      color: p.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    journal == null ? '' : s.listened,
                    style: RondoText.caption.copyWith(color: p.soft),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
