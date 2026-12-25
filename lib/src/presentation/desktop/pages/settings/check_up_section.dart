import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/library/check_up.dart';
import 'package:jplayer/src/domain/providers/check_up_provider.dart';
import 'package:jplayer/src/domain/providers/chosen_covers_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

String _title(S s, CheckUpKind kind) => switch (kind) {
  CheckUpKind.cover => s.withoutCover,
  CheckUpKind.quality => s.lowQuality,
  CheckUpKind.gaps => s.numberGaps,
  CheckUpKind.twice => s.sameAlbumTwice,
  CheckUpKind.tags => s.noYearOrGenre,
};

String _text(S s, CheckUpKind kind, List<CheckUpFinding> findings) {
  switch (kind) {
    case CheckUpKind.cover:
      return s.withoutCoverText;
    case CheckUpKind.quality:
      return s.lowQualityText;
    case CheckUpKind.gaps:
      return s.numberGapsText;
    case CheckUpKind.tags:
      return s.noYearOrGenreText;
    case CheckUpKind.twice:
      final formats = {
        for (final finding in findings) ...finding.formats,
      }.toList()..sort();
      return formats.length == 2 &&
              findings.every((finding) => finding.formats.length == 1)
          ? s.formatsNextToEachOther(formats.first, formats.last)
          : s.sameAlbumTwiceText;
  }
}

String _detail(S s, CheckUpKind kind, CheckUpFinding finding) => switch (kind) {
  CheckUpKind.cover => '',
  CheckUpKind.quality => s.songsLow(
    s.songCount(finding.count),
    '${finding.rate}',
  ),
  CheckUpKind.gaps => s.songsMissing(
    finding.missing.length,
    finding.missing.length > 12
        ? '${finding.missing.take(12).join(', ')}…'
        : finding.missing.join(', '),
  ),
  CheckUpKind.twice => [
    if (finding.album.year case final year?) '$year',
    s.songCount(finding.album.length),
    ...finding.formats,
  ].join(', '),
  CheckUpKind.tags => switch ((finding.noYear, finding.noGenre)) {
    (true, true) => s.noYearNoGenre,
    (true, false) => s.noYear,
    _ => s.noGenre,
  },
};

/// Library check-up: what the library misses. It only points things out.
class CheckUpSection extends ConsumerStatefulWidget {
  const CheckUpSection({super.key});

  @override
  ConsumerState<CheckUpSection> createState() => _CheckUpSectionState();
}

class _CheckUpSectionState extends ConsumerState<CheckUpSection> {
  /// The list that is open.
  CheckUpKind? _open;

  @override
  void initState() {
    super.initState();
    scheduleMicrotask(() {
      if (mounted) unawaited(ref.read(coverScanProvider.notifier).run());
    });
  }

  Future<void> _save(CheckUp check) async {
    final s = S.of(context);
    try {
      final location = await getSaveLocation(
        suggestedName: 'rondo-check-up.txt',
        confirmButtonText: s.save,
      );
      if (location == null) return;
      await File(location.path).writeAsString(
        checkUpText(
          check.findings,
          title: (kind) => _title(s, kind),
          detail: (kind, finding) => _detail(s, kind, finding),
        ),
      );
      if (mounted) showDeskToast(context, s.listSaved);
    } on Object catch (error) {
      debugPrint('[CheckUp] list not saved: $error');
      if (mounted) showDeskToast(context, s.listNotSaved, problem: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final check = ref.watch(checkUpProvider);
    final result = check.valueOrNull;
    if (result == null && check.isLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 60),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (result == null || result.albums == 0) {
      return Padding(
        padding: const EdgeInsets.only(top: 40),
        child: DeskEmptyState(
          icon: DeskIcons.pulse,
          title: s.checkUpNoLibrary,
          message: s.checkUpNoLibraryText,
        ),
      );
    }
    if (_open case final kind?) {
      return _Findings(
        kind: kind,
        findings: result.findings[kind] ?? const [],
        onBack: () => setState(() => _open = null),
      );
    }

    final scan = ref.watch(coverScanProvider);
    // Never "100%" while something is wrong.
    final percent = result.good * 100 ~/ result.albums;
    final nothing = result.good == result.albums;
    final kinds = [
      for (final kind in CheckUpKind.values)
        if (result.findings[kind] case final list?
            when list.isNotEmpty || kind == CheckUpKind.cover && scan.running)
          (kind, list),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 28,
          children: [
            _ShapeRing(value: result.good / result.albums, percent: percent),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nothing
                        ? s.allInOrder
                        : percent >= 80
                        ? s.inGoodShape
                        : s.someWorkToDo,
                    style: DeskText.sectionTitle.copyWith(color: palette.text),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.albumsHaveAll('${result.good}', '${result.albums}'),
                    style: DeskText.body.copyWith(
                      fontWeight: FontWeight.w400,
                      height: 1.45,
                      color: palette.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (kinds.isNotEmpty) ...[
          const SizedBox(height: 14),
          DeskSettingsGroup(
            children: [
              for (final (kind, list) in kinds)
                DeskSettingsRow(
                  leading: SizedBox(
                    width: 58,
                    child: Text(
                      '${list.length}',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: DeskText.sectionTitle.copyWith(
                        fontSize: 24,
                        letterSpacing: -0.72,
                        color: palette.text,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  title: _title(s, kind),
                  subtitle: kind == CheckUpKind.cover && scan.running
                      ? s.coversLooked(
                          '${scan.looked.length}',
                          '${result.albums}',
                        )
                      : _text(s, kind, list),
                  trailing: list.isEmpty
                      ? null
                      : DeskIcon(
                          DeskIcons.chevronRight,
                          size: 18,
                          color: palette.muted,
                        ),
                  onPressed: list.isEmpty
                      ? null
                      : () => setState(() => _open = kind),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          spacing: 18,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (!nothing)
              PillButton(
                label: s.saveListAsText,
                icon: DeskIcons.external,
                height: 40,
                onPressed: () => unawaited(_save(result)),
              ),
            Text(
              s.onlyPointsOut,
              style: DeskText.menu.copyWith(
                fontWeight: FontWeight.w400,
                color: palette.muted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// How much of the library has everything, as a ring from the top.
class _ShapeRing extends StatelessWidget {
  const _ShapeRing({required this.value, required this.percent});

  final double value;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return CustomPaint(
      size: const Size.square(132),
      painter: _ShapePainter(
        value: value,
        color: palette.text,
        track: palette.raised,
      ),
      child: SizedBox.square(
        dimension: 132,
        child: Center(
          child: Text(
            '$percent%',
            style: DeskText.pageTitle.copyWith(
              fontSize: 32,
              height: 1,
              letterSpacing: -1.28,
              color: palette.text,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  const _ShapePainter({
    required this.value,
    required this.color,
    required this.track,
  });

  final double value;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 13.0;
    final radius = (size.shortestSide - width) / 2;
    final center = size.center(Offset.zero);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, line..color = track);
    if (value <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * value.clamp(0, 1),
      false,
      line..color = color,
    );
  }

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.value != value || old.color != color || old.track != track;
}

/// The albums of one kind of finding, on this page instead of the overview.
class _Findings extends ConsumerWidget {
  const _Findings({
    required this.kind,
    required this.findings,
    required this.onBack,
  });

  final CheckUpKind kind;
  final List<CheckUpFinding> findings;
  final VoidCallback onBack;

  /// Rows are built all at once inside the settings page, so not thousands.
  static const _most = 200;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    final covers = kind == CheckUpKind.cover;
    final muted = DeskText.menu.copyWith(
      fontWeight: FontWeight.w400,
      color: palette.muted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 10,
          children: [
            DeskIconButton(
              icon: DeskIcons.back,
              label: s.back,
              color: palette.text,
              onPressed: onBack,
            ),
            Expanded(
              child: Text(
                '${_title(s, kind)}, ${findings.length}',
                style: DeskText.sectionTitle.copyWith(color: palette.text),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            findings.isEmpty
                ? s.nothingLeftHere
                : covers
                ? s.pickCoverText
                : _text(s, kind, findings),
            style: muted,
          ),
        ),
        const SizedBox(height: 14),
        if (findings.isNotEmpty)
          DeskSettingsGroup(
            children: [
              for (final finding in findings.take(covers ? 25 : _most))
                if (covers)
                  _CoverRow(
                    key: ValueKey(finding.album.id),
                    finding: finding,
                  )
                else
                  DeskSettingsRow(
                    leading: DeskCover(
                      size: 44,
                      image: images.itemImageOrNull(
                        finding.album.item,
                        size: 132,
                      ),
                      radius: DeskRadius.smallCover,
                    ),
                    title: finding.album.item.name,
                    subtitle: [
                      if (finding.album.artist.isNotEmpty) finding.album.artist,
                      _detail(s, kind, finding),
                    ].join('. '),
                    trailing: DeskIcon(
                      DeskIcons.chevronRight,
                      size: 18,
                      color: palette.muted,
                    ),
                    onPressed: () => openItem(context, finding.album.item),
                  ),
            ],
          ),
        if (findings.length > (covers ? 25 : _most))
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
            child: Text(
              s.andMore(findings.length - (covers ? 25 : _most)),
              style: muted,
            ),
          ),
      ],
    );
  }
}

/// An album without a cover and the ones MusicBrainz has for it.
class _CoverRow extends ConsumerStatefulWidget {
  const _CoverRow({required this.finding, super.key});

  final CheckUpFinding finding;

  @override
  ConsumerState<_CoverRow> createState() => _CoverRowState();
}

class _CoverRowState extends ConsumerState<_CoverRow> {
  /// MusicBrainz is asked per album, when the listener wants it.
  var _asked = false;
  String? _picking;

  Future<void> _pick(String url) async {
    if (_picking != null) return;
    final s = S.of(context);
    final album = widget.finding.album;
    final covers = ref.read(chosenCoversProvider.notifier);
    setState(() => _picking = url);
    var kept = false;
    try {
      final bytes = await ref.read(coverFetcherProvider)(Uri.parse(url));
      kept = bytes != null && await covers.set(album.id, bytes);
    } on Object catch (error) {
      debugPrint('[CheckUp] cover not fetched: $error');
    }
    if (!mounted) return;
    showDeskToast(
      context,
      kept ? s.coverChosen(album.item.name) : s.coverNotSaved,
      problem: !kept,
    );
    setState(() => _picking = null);
  }

  Widget _choices(S s, AppPalette palette) {
    final album = widget.finding.album;
    final choices = ref.watch(
      coverChoicesProvider((artist: album.artist, album: album.item.name)),
    );
    final muted = DeskText.caption.copyWith(color: palette.muted);
    return switch (choices) {
      AsyncData(:final value) when value.isEmpty => Text(
        s.noCoverFound,
        style: muted,
      ),
      AsyncData(:final value) => Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final url in value)
            DeskPressable(
              label: s.useThisCover,
              radius: DeskRadius.smallCover,
              onPressed: _picking == null ? () => unawaited(_pick(url)) : null,
              builder: (context, hovered) => Opacity(
                opacity: _picking == null || _picking == url ? 1 : 0.4,
                child: DeskCover(
                  size: 104,
                  radius: DeskRadius.smallCover,
                  image: ref
                      .watch(imageServiceProvider)
                      .artworkImage(Uri.parse(url)),
                ),
              ),
            ),
        ],
      ),
      AsyncError() => Text(s.coverSearchFailed, style: muted),
      _ => Text(s.searching, style: muted),
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final album = widget.finding.album;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSettingsRow(
          leading: const DeskCover(size: 44, radius: DeskRadius.smallCover),
          title: album.item.name,
          subtitle: [
            if (album.artist.isNotEmpty) album.artist,
            if (album.year case final year?) '$year',
          ].join(', '),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              QuietButton(
                label: s.skipCover,
                onPressed: () => unawaited(
                  ref.read(coverScanProvider.notifier).skip(album.id),
                ),
              ),
              if (!_asked)
                PillButton(
                  label: s.findCover,
                  onPressed: () => setState(() => _asked = true),
                ),
            ],
          ),
        ),
        if (_asked)
          Padding(
            padding: const EdgeInsets.fromLTRB(82, 4, 24, 14),
            child: Align(
              alignment: Alignment.centerLeft,
              child: _choices(s, palette),
            ),
          ),
      ],
    );
  }
}
