import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/history/album_history.dart';
import 'package:jplayer/src/core/history/listening_journal.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/clock_provider.dart';
import 'package:jplayer/src/domain/providers/current_day_provider.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_menu.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/journal/journal_page.dart';
import 'package:jplayer/src/presentation/desktop/pages/journal/journal_parts.dart';
import 'package:jplayer/src/presentation/desktop/pages/journal/listening_rings.dart';
import 'package:jplayer/src/presentation/desktop/pages/stats/listenbrainz_section.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Albums of the library nobody has played, here or on the server; others
/// every day.
final AutoDisposeProvider<List<HistoryAlbum>> unopenedAlbumsProvider =
    Provider.autoDispose((ref) {
      final now = ref.watch(clockProvider)();
      final history = ref.watch(journalHistoryProvider(now.year)).valueOrNull;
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
          .take(8)
          .toList();
    });

/// A year of listening (board `Year`), with what ListenBrainz counted below.
class YearView extends ConsumerStatefulWidget {
  const YearView({required this.year, super.key});

  final int year;

  @override
  ConsumerState<YearView> createState() => _YearViewState();
}

class _YearViewState extends ConsumerState<YearView> {
  static const _few = 3;
  static const _many = 10;

  final _picture = GlobalKey();

  /// While the picture is taken, the buttons on it are left out.
  var _taking = false;
  var _allAlbums = false;
  var _allArtists = false;
  var _allSongs = false;

  int get _year => widget.year;

  void _go(int year) => ref.read(journalDayProvider.notifier).state =
      year >= ref.read(clockProvider)().year ? null : DateTime(year, 12, 31);

  /// Saves the year as a picture: the desktop has no share sheet.
  Future<void> _share() async {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final title = DeskText.pageTitle.copyWith(
      color: palette.text,
      fontFamily: DefaultTextStyle.of(context).style.fontFamily,
    );
    setState(() => _taking = true);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final boundary = _picture.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary) {
      return setState(() => _taking = false);
    }
    try {
      const scale = 2.0;
      const edge = 40.0;
      const top = 100.0;
      final page = await boundary.toImage(pixelRatio: scale);
      if (mounted) setState(() => _taking = false);
      final width = page.width + 2 * edge * scale;
      final height = page.height + (top + edge) * scale;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)
        ..drawRect(
          Offset.zero & Size(width, height),
          Paint()..color = palette.background,
        )
        ..drawImage(page, const Offset(edge, top) * scale, Paint())
        ..scale(scale);
      TextPainter(
          text: TextSpan(text: s.yourYear('$_year'), style: title),
          textDirection: TextDirection.ltr,
        )
        ..layout()
        ..paint(canvas, const Offset(edge, 32))
        ..dispose();
      final picture = recorder.endRecording();
      final image = await picture.toImage(width.ceil(), height.ceil());
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      picture.dispose();
      page.dispose();
      final location = await getSaveLocation(
        suggestedName: 'rondo-$_year.png',
        confirmButtonText: s.save,
      );
      if (location == null) return;
      await File(location.path).writeAsBytes(bytes!.buffer.asUint8List());
      if (mounted) showDeskToast(context, s.pictureSaved);
    } on Object catch (error) {
      debugPrint('[Journal] picture not saved: $error');
      if (mounted) setState(() => _taking = false);
      if (mounted) showDeskToast(context, s.couldNotSavePicture);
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
      if (mounted) showDeskToast(context, s.couldNotPlay(s.stillUnopened));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final now = ref.watch(clockProvider)();
    final journal = ref.watch(
      journalProvider((DateTime(_year), DateTime(_year + 1))),
    );
    final history = ref.watch(journalHistoryProvider(_year)).valueOrNull;
    final connected = ref.watch(listenBrainzAccountProvider).userName != null;
    // ListenBrainz may know older years than this computer: go on back until
    // one is empty.
    final older =
        (history?.since?.year ?? _year) < _year ||
        (connected && (journal?.plays.isNotEmpty ?? false));
    final empty = journal != null && journal.plays.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 10,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    '$_year',
                    style: DeskText.pageTitle.copyWith(color: palette.text),
                  ),
                ),
                const SizedBox(width: 14),
                DeskIconButton(
                  icon: DeskIcons.back,
                  label: '${_year - 1}',
                  size: 40,
                  onPressed: older ? () => _go(_year - 1) : null,
                ),
                if (_year < now.year)
                  DeskIconButton(
                    icon: DeskIcons.forward,
                    label: '${_year + 1}',
                    size: 40,
                    onPressed: () => _go(_year + 1),
                  ),
              ],
            ),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                const JournalViews(),
                PillButton(
                  label: s.shareAsPicture,
                  icon: DeskIcons.openOut,
                  onPressed: journal == null || empty
                      ? null
                      : () => unawaited(_share()),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final right = empty
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: DeskEmptyState(
                      icon: DeskIcons.journal,
                      title: s.nothingPlayedThen,
                      message: s.nothingPlayedThenText,
                    ),
                  )
                : _right(journal, connected: connected);
            final left = SizedBox(width: 400, child: _left(journal, history));
            // The picture is this part of the page.
            return RepaintBoundary(
              key: _picture,
              child: constraints.maxWidth >= 760
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 52,
                      children: [
                        left,
                        Expanded(child: right),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 26,
                      children: [
                        Center(child: left),
                        right,
                      ],
                    ),
            );
          },
        ),
        const SizedBox(height: 40),
        const ListenBrainzSection(),
      ],
    );
  }

  Widget _left(ListeningJournal? journal, ListeningHistory? history) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final since = history?.since;
    final unopened = _year == ref.watch(clockProvider)().year
        ? ref.watch(unopenedAlbumsProvider)
        : const <HistoryAlbum>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ring(journal),
        const SizedBox(height: 6),
        Text(
          [
            s.monthColours,
            if (since != null &&
                since.year == _year &&
                since.isAfter(DateTime(_year, 1, 7)))
              s.countedSince(journalDate('d MMMM', since)),
          ].join(' '),
          style: DeskText.menu.copyWith(
            fontWeight: FontWeight.w400,
            height: 1.5,
            color: palette.muted,
          ),
        ),
        if (unopened.isNotEmpty) ...[
          const SizedBox(height: 14),
          DeskSectionHeader(
            title: s.stillUnopened,
            actionLabel: _taking ? null : s.hearThem,
            onAction: () => unawaited(_hearThem(unopened)),
          ),
          const SizedBox(height: 4),
          Row(
            spacing: 12,
            children: [
              for (final album in unopened.take(4))
                Tooltip(
                  message: '${album.item.name}, ${album.artist}',
                  excludeFromSemantics: true,
                  child: DeskPressable(
                    label: '${album.item.name}, ${album.artist}',
                    radius: 12,
                    onPressed: () => openItem(context, album.item),
                    onSecondaryTap: (position) => unawaited(
                      showItemMenu(
                        context,
                        ref,
                        album.item,
                        position: position,
                      ),
                    ),
                    builder: (context, hovered) => DeskCover(
                      size: 88,
                      radius: 12,
                      image: ref
                          .watch(imageServiceProvider)
                          .itemImage(album.item),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _ring(ListeningJournal? journal) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final time = listeningLabel(
      s,
      journal?.length ?? Duration.zero,
      whole: true,
    );
    return Semantics(
      label: s.spanRingLabel(time),
      child: WedgeRing(
        wedges: [
          for (final month in journal?.months ?? const <ListeningJournal>[])
            (
              value: month.length.inSeconds.toDouble(),
              color: topColour(context, ref, month),
              label: journalDate('MMMMM', month.from),
            ),
        ],
        child: SizedBox(
          width: 140,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  journal == null ? '' : time,
                  style: DeskText.hero.copyWith(
                    fontSize: 38,
                    height: 1,
                    color: palette.text,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  journal == null ? '' : s.listened,
                  style: DeskText.menu.copyWith(
                    fontWeight: FontWeight.w400,
                    color: palette.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _right(ListeningJournal? journal, {required bool connected}) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    if (journal == null) return const SizedBox();
    final albums = journal.topAlbums;
    final artists = journal.topArtists;
    final songs = journal.topSongs;
    Widget list(
      String title,
      int length, {
      required bool all,
      required VoidCallback toggle,
      required Widget Function(int index) row,
    }) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSectionHeader(
          title: title,
          actionLabel: length <= _few || _taking
              ? null
              : all
              ? s.showLess
              : s.seeAll,
          onAction: toggle,
        ),
        for (var i = 0; i < min(length, all ? _many : _few); i++) row(i),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final back = list(
              s.cameBackMost,
              albums.length,
              all: _allAlbums,
              toggle: () => setState(() => _allAlbums = !_allAlbums),
              row: (i) => AlbumCountRow(number: i + 1, count: albums[i]),
            );
            final people = list(
              s.artists,
              artists.length,
              all: _allArtists,
              toggle: () => setState(() => _allArtists = !_allArtists),
              row: (i) => ArtistCountRow(number: i + 1, count: artists[i]),
            );
            return constraints.maxWidth >= 520
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 36,
                    children: [
                      Expanded(child: back),
                      Expanded(child: people),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 18,
                    children: [back, people],
                  );
          },
        ),
        const SizedBox(height: 18),
        DeskSectionHeader(title: s.whenYouListen),
        HoursGrid(hours: journal.hours),
        const SizedBox(height: 14),
        Row(
          spacing: 10,
          children: [
            DeskIcon(DeskIcons.info, size: 16, color: palette.muted),
            Expanded(
              child: Text(
                (connected ? s.journalCounts : s.journalCountsHere)(
                  s
                      .songCount(journal.plays.length)
                      .replaceFirst(
                        '${journal.plays.length}',
                        NumberFormat.decimalPattern().format(
                          journal.plays.length,
                        ),
                      ),
                ),
                style: DeskText.menu.copyWith(
                  fontWeight: FontWeight.w400,
                  color: palette.muted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        list(
          s.songs,
          songs.length,
          all: _allSongs,
          toggle: () => setState(() => _allSongs = !_allSongs),
          row: (i) => SongCountRow(
            number: i + 1,
            count: songs[i],
            album: journal.albums[songs[i].song.albumId]?.item,
          ),
        ),
      ],
    );
  }
}
