import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/library/check_up.dart';
import 'package:jplayer/src/domain/providers/check_up_provider.dart';
import 'package:jplayer/src/domain/providers/chosen_covers_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/home/comes_back_row.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:share_plus/share_plus.dart';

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

/// `Health`: what the library misses. It only points things out.
class CheckUpPage extends ConsumerStatefulWidget {
  const CheckUpPage({super.key});

  @override
  ConsumerState<CheckUpPage> createState() => _CheckUpPageState();
}

class _CheckUpPageState extends ConsumerState<CheckUpPage> {
  @override
  void initState() {
    super.initState();
    unawaited(
      Future<void>(() async {
        if (mounted) await ref.read(coverScanProvider.notifier).run();
      }),
    );
  }

  Future<void> _send(CheckUp check) async {
    final s = S.of(context);
    final text = checkUpText(
      check.findings,
      title: (kind) => _title(s, kind),
      detail: (kind, finding) => _detail(s, kind, finding),
    );
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            utf8.encode(text),
            mimeType: 'text/plain',
            name: 'rondo-check-up.txt',
          ),
        ],
        fileNameOverrides: const ['rondo-check-up.txt'],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final check = ref.watch(checkUpProvider);
    final result = check.valueOrNull;
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const BackHeader(),
            Expanded(
              child: switch (result) {
                null when check.isLoading => const Center(
                  child: WaitingRing(size: 40),
                ),
                null || (albums: 0, good: _, findings: _) => PageState(
                  title: s.checkUpNoLibrary,
                  message: s.checkUpNoLibraryText,
                ),
                final result => _body(result),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(CheckUp check) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final part = check.good / check.albums;
    final scan = ref.watch(coverScanProvider);
    final looked = scan.looked.length;
    // Never "100%" while something is wrong.
    final percent = (part * 100).floor();
    final nothing = check.good == check.albums;
    final ring = ProgressRing(
      value: part,
      size: 112,
      semanticLabel: s.checkUp,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$percent%',
              textScaler: MediaQuery.textScalerOf(
                context,
              ).clamp(maxScaleFactor: 1.2),
              style: RondoText.artistName.copyWith(
                fontSize: 30,
                color: p.text,
              ),
            ),
          ),
        ),
      ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            nothing
                ? s.allInOrder
                : percent >= 80
                ? s.inGoodShape
                : s.someWorkToDo,
            style: RondoText.artistName.copyWith(
              fontSize: 28,
              height: 1.1,
              color: p.text,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          s.albumsHaveAll('${check.good}', '${check.albums}'),
          style: RondoText.label.copyWith(
            fontWeight: FontWeight.w400,
            height: 1.5,
            color: p.muted,
          ),
        ),
      ],
    );
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + barInset(context)),
      children: [
        if (MediaQuery.textScalerOf(context).scale(1) > 1.3) ...[
          Align(alignment: AlignmentDirectional.centerStart, child: ring),
          const SizedBox(height: 16),
          words,
        ] else
          Row(
            spacing: 22,
            children: [
              ring,
              Expanded(child: words),
            ],
          ),
        const SizedBox(height: 20),
        for (final kind in CheckUpKind.values)
          if (check.findings[kind] case final list?)
            if (list.isNotEmpty || (kind == CheckUpKind.cover && scan.running))
              _KindRow(
                count: list.length,
                title: _title(s, kind),
                subtitle: kind == CheckUpKind.cover && scan.running
                    ? s.coversLooked('$looked', '${check.albums}')
                    : _text(s, kind, list),
                onTap: list.isEmpty
                    ? null
                    : () => unawaited(
                        context.pushNamed(
                          Routes.healthList.name,
                          extra: {'kind': kind},
                        ),
                      ),
              ),
        const SizedBox(height: 16),
        Text(
          s.onlyPointsOut,
          style: RondoText.label.copyWith(
            fontWeight: FontWeight.w400,
            height: 1.5,
            color: p.muted,
          ),
        ),
        if (!nothing)
          SheetRow(
            icon: RondoIcons.share,
            label: s.sendList,
            subtitle: s.asTextFile,
            horizontalPadding: 0,
            onTap: () => unawaited(_send(check)),
          ),
      ],
    );
  }
}

class _KindRow extends StatelessWidget {
  const _KindRow({
    required this.count,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final int count;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 78),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: p.divider)),
          ),
          child: Row(
            spacing: 16,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 52),
                child: Text(
                  '$count',
                  style: RondoText.artistName.copyWith(
                    fontSize: 26,
                    color: p.text,
                  ),
                ),
              ),
              Expanded(
                child: TitleLines(
                  title: title,
                  subtitle: subtitle,
                  titleLines: 2,
                  subtitleLines: 2,
                ),
              ),
              if (onTap != null)
                RondoIcon(RondoIcons.chevronRight, size: 18, color: p.chevron),
            ],
          ),
        ),
      ),
    );
  }
}

/// `HealthFix` for covers, and a plain list for the rest.
class CheckUpListPage extends ConsumerWidget {
  const CheckUpListPage({required this.kind, super.key});

  final CheckUpKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final list =
        ref.watch(checkUpProvider).valueOrNull?.findings[kind] ??
        const <CheckUpFinding>[];
    final covers = kind == CheckUpKind.cover;
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const BackHeader(),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: PageTitle(
                      covers && list.isNotEmpty
                          ? s.countWithoutCover(list.length)
                          : _title(s, kind),
                      subtitle: list.isEmpty
                          ? s.nothingLeftHere
                          : covers
                          ? s.pickCoverText
                          : _text(s, kind, list),
                    ),
                  ),
                  SliverList.builder(
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final finding = list[index];
                      return covers
                          ? _CoverRow(
                              key: ValueKey(finding.album.id),
                              finding: finding,
                            )
                          : _FindingRow(kind: kind, finding: finding);
                    },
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

class _FindingRow extends ConsumerWidget {
  const _FindingRow({required this.kind, required this.finding});

  final CheckUpKind kind;
  final CheckUpFinding finding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final album = finding.album;
    return InkWell(
      onTap: () => openAlbum(context, album.item),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          spacing: 14,
          children: [
            CoverArt(
              size: 56,
              radius: 10,
              image: ref.watch(imageServiceProvider).itemImage(album.item),
            ),
            Expanded(
              child: TitleLines(
                title: album.item.name,
                subtitle: [
                  if (album.artist.isNotEmpty) album.artist,
                  _detail(s, kind, finding),
                ].join('\n'),
                subtitleLines: 3,
              ),
            ),
          ],
        ),
      ),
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
  String? _picking;

  Future<void> _pick(String url) async {
    if (_picking != null) return;
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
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
    messenger.showSnackBar(
      SnackBar(
        content: Text(kept ? s.coverChosen(album.item.name) : s.coverNotSaved),
      ),
    );
    if (mounted) setState(() => _picking = null);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final album = widget.finding.album;
    final choices = ref.watch(
      coverChoicesProvider((artist: album.artist, album: album.item.name)),
    );
    final muted = RondoText.caption.copyWith(color: p.muted);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.divider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 14,
            children: [
              Container(
                width: 60,
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: RondoIcon(RondoIcons.image, size: 24, color: p.chevron),
              ),
              Expanded(
                child: TitleLines(
                  title: album.item.name,
                  subtitle: [
                    if (album.artist.isNotEmpty) album.artist,
                    if (album.year case final year?) '$year',
                  ].join(', '),
                ),
              ),
              TextAction(
                label: s.skipCover,
                onPressed: () => unawaited(
                  ref.read(coverScanProvider.notifier).skip(album.id),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(74, 12, 0, 0),
            child: switch (choices) {
              AsyncData(:final value) when value.isEmpty => Text(
                s.noCoverFound,
                style: muted,
              ),
              AsyncData(:final value) => Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final url in value)
                    Semantics(
                      button: true,
                      label: s.useThisCover,
                      child: InkWell(
                        onTap: () => unawaited(_pick(url)),
                        borderRadius: BorderRadius.circular(10),
                        child: Opacity(
                          opacity: _picking == null || _picking == url
                              ? 1
                              : 0.4,
                          child: CoverArt(
                            size: 84,
                            radius: 10,
                            image: ref
                                .watch(imageServiceProvider)
                                .artworkImage(Uri.parse(url)),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              AsyncError() => Text(s.coverSearchFailed, style: muted),
              _ => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                child: Row(
                  spacing: 10,
                  children: [
                    for (var i = 0; i < 3; i++)
                      const CoverArt(size: 84, radius: 10),
                  ],
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}
