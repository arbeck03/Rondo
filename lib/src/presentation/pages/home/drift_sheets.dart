import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/drift/drift_engine.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/home/drift_text.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// "What's it like today?" (board `DriftTune`).
Future<void> showDriftTune(BuildContext context, WidgetRef ref) {
  ref.read(driftProvider.notifier).refresh();
  return showRondoSheet<void>(context, builder: (_) => const DriftTuneSheet());
}

/// Lets the user choose the song, or artist, Drift starts from (board
/// `DriftSong`).
Future<LibraryItem?> showDriftFrom(
  BuildContext context, {
  required bool artists,
}) => showRondoSheet<LibraryItem>(
  context,
  builder: (_) => DriftFromSheet(artists: artists),
);

/// Why [song] plays, and what to do about it (board `DriftWhy`).
Future<void> showDriftWhy(BuildContext context, LibraryItem song) =>
    showRondoSheet<void>(context, builder: (_) => DriftWhySheet(song: song));

// ---------------------------------------------------------------------------
// Tune.

class DriftTuneSheet extends ConsumerStatefulWidget {
  const DriftTuneSheet({super.key});

  @override
  ConsumerState<DriftTuneSheet> createState() => _DriftTuneSheetState();
}

class _DriftTuneSheetState extends ConsumerState<DriftTuneSheet> {
  /// Where the ring is while it is dragged.
  DriftTune? _dragged;

  void _set(DriftTune tune) {
    setState(() => _dragged = null);
    unawaited(ref.read(driftProvider.notifier).setTune(tune));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final stored = ref.watch(driftProvider.select((state) => state.tune));
    final tune = _dragged ?? stored;
    final withMood = ref.watch(
      soundProvider.select((sound) => sound != null && !sound.isEmpty),
    );
    final word = _wordOf(s, tune, withMood: withMood);
    // The middles of the pad, but for Walk, which leans a little.
    final presets = [
      (s.driftUsual, const DriftTune()),
      if (withMood) ...[
        (s.driftFocus, const DriftTune(loud: 0.24, fresh: 0.19)),
        (s.driftWalk, const DriftTune(loud: 0.71, fresh: 0.45)),
        (s.driftParty, const DriftTune(loud: 0.9, fresh: 0.17)),
      ],
      (s.driftExplore, const DriftTune(fresh: 0.9)),
    ];
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            SheetTitle(s.driftTuneTitle, subtitle: s.driftTuneText),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: DriftPad(
                tune: tune,
                withMood: withMood,
                word: word,
                onDragged: (value) => setState(() => _dragged = value),
                onChanged: _set,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  word,
                  style: RondoText.rowTitle.copyWith(color: p.text),
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                spacing: 7,
                children: [
                  for (final (label, value) in presets)
                    RondoChip(
                      label: label,
                      padding: 15,
                      selected:
                          tune.loud == value.loud && tune.fresh == value.fresh,
                      onTap: () =>
                          _set(value.copyWith(savedOnly: tune.savedOnly)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            SettingsSwitch(
              title: s.driftSavedOnly,
              subtitle: s.driftSavedOnlyNote,
              value: tune.savedOnly,
              onChanged: (value) => _set(tune.copyWith(savedOnly: value)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 16),
              child: Text(
                s.driftTuneResets,
                style: RondoText.caption.copyWith(
                  height: 1.5,
                  color: p.placeholder,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: PrimaryButton(
                label: s.done,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _wordOf(S s, DriftTune tune, {required bool withMood}) {
    final known = tune.fresh < 0.38
        ? s.driftMostlyKnown
        : tune.fresh > 0.62
        ? s.driftMostlyNew
        : s.driftMixed;
    if (!withMood) return known[0].toUpperCase() + known.substring(1);
    final mood = tune.loud < 0.38
        ? s.driftCalm
        : tune.loud > 0.62
        ? s.driftLoud
        : s.driftAnyMood;
    return s.driftWord(mood, known);
  }
}

/// The pad: calm at the top, loud at the bottom, known at the left and new at
/// the right. Without the songs' sound there is only known and new.
class DriftPad extends StatelessWidget {
  const DriftPad({
    required this.tune,
    required this.withMood,
    required this.word,
    required this.onDragged,
    required this.onChanged,
    super.key,
  });

  /// How close the ring comes to the edges.
  static const _edge = 0.08;
  static const _knob = 44.0;

  final DriftTune tune;
  final bool withMood;
  final String word;
  final ValueChanged<DriftTune> onDragged;
  final ValueChanged<DriftTune> onChanged;

  static double _place(double value) => _edge + value * (1 - 2 * _edge);
  static double _value(double place) =>
      ((place - _edge) / (1 - 2 * _edge)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final height = withMood ? 270.0 : 120.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, height);
        DriftTune at(Offset point) => tune.copyWith(
          fresh: _value(point.dx / size.width),
          loud: withMood ? _value(point.dy / size.height) : null,
        );
        DriftTune moved({double fresh = 0, double loud = 0}) => tune.copyWith(
          fresh: (tune.fresh + fresh).clamp(0.0, 1.0),
          loud: (tune.loud + loud).clamp(0.0, 1.0),
        );
        return Semantics(
          slider: true,
          label: '${s.driftKnown}, ${s.driftNew}',
          value: word,
          increasedValue: s.driftNew,
          decreasedValue: s.driftKnown,
          onIncrease: () => onChanged(moved(fresh: 0.1)),
          onDecrease: () => onChanged(moved(fresh: -0.1)),
          customSemanticsActions: {
            if (withMood) ...{
              CustomSemanticsAction(label: s.driftCalmer): () =>
                  onChanged(moved(loud: -0.1)),
              CustomSemanticsAction(label: s.driftLouder): () =>
                  onChanged(moved(loud: 0.1)),
            },
          },
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) => onChanged(at(details.localPosition)),
            // The pad takes every drag on it; the sheet stays where it is.
            onPanDown: (_) {},
            onPanStart: (details) => onDragged(at(details.localPosition)),
            onPanUpdate: (details) => onDragged(at(details.localPosition)),
            onPanEnd: (_) => onChanged(tune),
            onPanCancel: () {},
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox.fromSize(
                size: size,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _PadPainter(withMood: withMood),
                      ),
                    ),
                    if (withMood) ...[
                      _word(s.driftCalm, Alignment.topCenter),
                      _word(s.driftLoud, Alignment.bottomCenter),
                    ],
                    _word(s.driftKnown, Alignment.centerLeft),
                    _word(s.driftNew, Alignment.centerRight),
                    Positioned(
                      left: _place(tune.fresh) * size.width - _knob / 2,
                      top:
                          (withMood ? _place(tune.loud) : 0.5) * size.height -
                          _knob / 2,
                      child: const CustomPaint(
                        size: Size.square(_knob),
                        painter: _KnobPainter(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _word(String text, Alignment alignment) => Align(
    alignment: alignment,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Text(
        text,
        style: RondoText.chip.copyWith(color: _KnobPainter.ink),
      ),
    ),
  );
}

/// The four colours of the pad, dark in every palette.
class _PadPainter extends CustomPainter {
  const _PadPainter({required this.withMood});

  final bool withMood;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = const Color(0xFF0B0D0F));
    final corners = [
      (rect.bottomRight, const Color(0xCCB0308A), 0.7),
      (rect.bottomLeft, const Color(0xCCC4502F), 0.7),
      (rect.topRight, const Color(0xAA35B07A), 0.65),
      (rect.topLeft, const Color(0xCC2C7F8C), 0.7),
    ];
    for (final (center, colour, reach) in corners.skip(withMood ? 0 : 2)) {
      final radius = size.bottomRight(Offset.zero).distance * reach;
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [colour, colour.withAlpha(0)],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
  }

  @override
  bool shouldRepaint(_PadPainter old) => old.withMood != withMood;
}

/// The app's own ring with its dot.
class _KnobPainter extends CustomPainter {
  const _KnobPainter();

  static const ink = Color(0xFFF3F6F8);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 84)
      ..translate(-8, -8)
      ..drawArc(
        Rect.fromCircle(center: const Offset(50, 50), radius: 32),
        -1.5707963,
        -4.7123890,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 13
          ..strokeCap = StrokeCap.round
          ..color = ink,
      )
      ..drawCircle(const Offset(76, 24), 12, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_KnobPainter old) => false;
}

// ---------------------------------------------------------------------------
// Start from a song or an artist.

class DriftFromSheet extends ConsumerStatefulWidget {
  const DriftFromSheet({required this.artists, super.key});

  final bool artists;

  @override
  ConsumerState<DriftFromSheet> createState() => _DriftFromSheetState();
}

class _DriftFromSheetState extends ConsumerState<DriftFromSheet> {
  static const _limit = 40;

  final _query = TextEditingController();

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  /// An artist of the library under the picture of one of their songs: it
  /// needs no request for each artist.
  static LibraryItem _artist(Recommender recommender, String key) {
    final song = recommender.library.byArtist[key]!.first;
    return song.copyWith(
      name: recommender.library.artistNames[key] ?? key,
      kind: ItemKind.artist,
    );
  }

  List<(String, List<LibraryItem>)> _songs(S s, List<LibraryItem> library) {
    final now = ref.watch(barSongProvider);
    final plays =
        ref.watch(listeningHistoryProvider).valueOrNull?.plays ?? const [];
    final shown = <String>{};
    List<LibraryItem> fresh(Iterable<LibraryItem> songs, int count) => [
      for (final song in songs)
        if (song.kind == ItemKind.song && !song.isRadioStream)
          if (shown.add(song.id)) song,
    ].take(count).toList();
    final byId = {for (final song in library) song.id: song};
    final loved = [
      for (final song in library)
        if (song.userData.isFavorite) song,
    ];
    final undated = DateTime(0);
    loved.sort(
      (a, b) => (b.userData.likedAt ?? undated).compareTo(
        a.userData.likedAt ?? undated,
      ),
    );
    return [
      (s.driftOnNow, fresh([?now], 1)),
      (
        s.driftPlayedLately,
        fresh([for (final play in plays.reversed) ?byId[play.song.id]], 4),
      ),
      (s.favourites, fresh(loved, 20)),
    ];
  }

  List<(String, List<LibraryItem>)> _artists(S s, Recommender recommender) {
    final now = ref.watch(barSongProvider);
    final current = now == null ? null : recommender.mainArtistOf(now);
    final byArtist = recommender.library.byArtist;
    return [
      (
        s.driftOnNow,
        [
          if (current != null && byArtist.containsKey(current))
            _artist(recommender, current),
        ],
      ),
      (
        s.driftPlayedMost,
        [
          for (final key in recommender.profile.topArtists())
            if (key != current && byArtist.containsKey(key))
              _artist(recommender, key),
        ],
      ),
    ];
  }

  /// Those with every word of the query in them, the ones that start with it
  /// first.
  List<LibraryItem> _search(
    Iterable<LibraryItem> items,
    String query,
  ) {
    final words = query.toLowerCase().split(RegExp(r'\s+'));
    final first = <LibraryItem>[];
    final rest = <LibraryItem>[];
    for (final item in items) {
      final name = item.name.toLowerCase();
      final text = widget.artists
          ? name
          : '$name ${item.artistLabel.toLowerCase()}';
      if (!words.every(text.contains)) continue;
      (name.startsWith(words.first) ? first : rest).add(item);
      if (first.length >= _limit) break;
    }
    return [...first, ...rest].take(_limit).toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final artists = widget.artists;
    final library =
        ref.watch(librarySongsProvider).valueOrNull ?? const <LibraryItem>[];
    final recommender = artists
        ? ref.watch(recommenderProvider).valueOrNull
        : null;
    final query = _query.text.trim();
    final List<(String?, List<LibraryItem>)> groups;
    if (query.isEmpty) {
      groups = !artists
          ? _songs(s, library)
          : recommender == null
          ? const []
          : _artists(s, recommender);
    } else {
      final found = _search(
        artists
            ? [
                if (recommender != null)
                  for (final key in recommender.library.byArtist.keys)
                    _artist(recommender, key),
              ]
            : library,
        query,
      );
      groups = [(null, found)];
    }
    final rows = <Object>[
      for (final (title, items) in groups)
        if (items.isNotEmpty) ...[?title, ...items],
    ];
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            Flexible(
              child: CustomScrollView(
                shrinkWrap: true,
                slivers: [
                  SliverToBoxAdapter(
                    child: SheetTitle(
                      artists ? s.driftArtistTitle : s.driftSongTitle,
                      subtitle: artists ? s.driftArtistText : s.driftSongText,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                      child: RondoSearchField(
                        controller: _query,
                        hint: artists ? s.driftSearchArtists : s.searchSongs,
                      ),
                    ),
                  ),
                  if (rows.isEmpty && query.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                        child: Text(
                          s.driftNotFound(query),
                          textAlign: TextAlign.center,
                          style: RondoText.body.copyWith(
                            color: AppPalette.from(context).muted,
                          ),
                        ),
                      ),
                    ),
                  SliverList.builder(
                    itemCount: rows.length,
                    itemBuilder: (_, index) => switch (rows[index]) {
                      final LibraryItem item => _FromRow(item: item),
                      final title => _GroupTitle('$title'),
                    },
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
    child: Semantics(
      header: true,
      child: Text(
        title,
        style: RondoText.button.copyWith(color: AppPalette.from(context).muted),
      ),
    ),
  );
}

class _FromRow extends ConsumerWidget {
  const _FromRow({required this.item});

  final LibraryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final artist = item.kind == ItemKind.artist;
    final pictured = artist ? item.copyWith(kind: ItemKind.song) : item;
    return InkWell(
      onTap: () => Navigator.of(context).pop(item),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Row(
            children: [
              CoverArt(
                size: 48,
                radius: artist ? 24 : 8,
                image: ref.watch(imageServiceProvider).itemImage(pictured),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: TitleLines(
                  title: item.name,
                  subtitle: artist ? null : item.artistLabel,
                ),
              ),
              const SizedBox(width: 12),
              RondoIcon(RondoIcons.play, size: 18, color: p.muted),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Why.

class DriftWhySheet extends ConsumerWidget {
  const DriftWhySheet({required this.song, super.key});

  final LibraryItem song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final why =
        ref.watch(driftProvider.select((state) => state.why[song.id])) ??
        const <DriftReason>[];
    final now = ref.watch(clockProvider)();
    final drift = ref.read(driftProvider.notifier);
    final artist =
        song.artists.firstOrNull?.name ?? song.albumArtist ?? song.artistLabel;
    final messenger = ScaffoldMessenger.maybeOf(context);

    void act(
      Future<void> Function() action,
      String done, {
      VoidCallback? undo,
    }) {
      Navigator.of(context).pop();
      unawaited(action());
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(done),
            action: undo == null
                ? null
                : SnackBarAction(label: s.driftUndo, onPressed: undo),
          ),
        );
    }

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            SheetItemHeader(
              title: song.name,
              subtitle: song.artistLabel,
              leading: CoverArt(
                size: 60,
                radius: 10,
                image: ref.watch(imageServiceProvider).itemImage(song),
              ),
            ),
            if (why.isNotEmpty) ...[
              _GroupTitle(s.driftWhy),
              for (final reason in why)
                _Reason(driftReasonText(s, reason, now: now)),
              const SizedBox(height: 10),
            ],
            Container(
              height: 1,
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              color: p.divider,
            ),
            SheetRow(
              icon: RondoIcons.plus,
              label: s.driftMoreLike,
              subtitle: s.driftMoreLikeNote,
              onTap: () => act(
                () => drift.moreLike(song),
                s.driftMoreLikeDone(song.name),
              ),
            ),
            if (artist.isNotEmpty)
              SheetRow(
                icon: RondoIcons.chevronDown,
                label: s.driftLess(artist),
                subtitle: s.driftLessNote,
                onTap: () => act(
                  () => drift.lessOfArtist(song),
                  s.driftLessDone(artist),
                ),
              ),
            SheetRow(
              icon: RondoIcons.close,
              label: s.driftNever,
              subtitle: s.driftNeverNote,
              onTap: () => act(
                () => drift.setNever(song, never: true),
                s.driftNeverDone(song.name),
                undo: () => unawaited(drift.setNever(song, never: false)),
              ),
            ),
            SheetRow(
              icon: RondoIcons.playlist,
              label: s.driftWhatsNext,
              onTap: () {
                Navigator.of(context).pop();
                requestPlayer(ref, queue: true);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Reason extends StatelessWidget {
  const _Reason(this.text);

  final ({RondoIcons icon, String title, String? note}) text;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: RondoIcon(text.icon, size: 21, color: p.muted),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: TitleLines(
              title: text.title,
              subtitle: text.note,
              titleStyle: RondoText.menuRow,
              titleLines: 3,
              subtitleLines: 2,
            ),
          ),
        ],
      ),
    );
  }
}
