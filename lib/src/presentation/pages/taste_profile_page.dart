import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/recommendations/recommender.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';

/// What the recommender thinks the user likes: top artists, genre groups
/// (one Daily Mix each), decades and songs held back after skips. Lets the
/// owner check the profile against their own feel.
class TasteProfilePage extends ConsumerWidget {
  const TasteProfilePage({super.key});

  static const Map<GenreFamily, String> familyLabels = {
    GenreFamily.metal: 'Metal',
    GenreFamily.hipHop: 'Hip-hop',
    GenreFamily.punk: 'Punk & industrial',
    GenreFamily.electronic: 'Electronic',
    GenreFamily.ambient: 'Ambient & chill',
    GenreFamily.classical: 'Classical',
    GenreFamily.jazz: 'Jazz',
    GenreFamily.blues: 'Blues',
    GenreFamily.soul: 'Soul & R&B',
    GenreFamily.reggae: 'Reggae',
    GenreFamily.latin: 'Latin',
    GenreFamily.country: 'Country',
    GenreFamily.folk: 'Folk',
    GenreFamily.indie: 'Indie & alternative',
    GenreFamily.rock: 'Rock',
    GenreFamily.pop: 'Pop',
    GenreFamily.other: 'Other',
  };

  void _rebuild(WidgetRef ref) => ref
    ..invalidate(librarySongsProvider)
    ..invalidate(recommenderProvider);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final recommender = ref.watch(recommenderProvider);
    return Scaffold(
      backgroundColor: AppPalette.from(context).background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BackHeader(
              title: s.yourTaste,
              actions: [
                RondoIconButton(
                  icon: RondoIcons.refresh,
                  label: s.rebuildTaste,
                  onPressed: () => _rebuild(ref),
                ),
              ],
            ),
            Expanded(
              child: recommender.when(
                loading: () => Semantics(
                  label: s.readingListening,
                  child: SongRowsShimmer(
                    device: DeviceType.fromScreenSize(
                      MediaQuery.sizeOf(context),
                    ),
                    count: 7,
                    edgePadding: 20,
                  ),
                ),
                error: (error, _) => SingleChildScrollView(
                  child: StateMessage(
                    icon: RondoIcons.warning,
                    title: s.tasteFailed,
                    isError: true,
                    actionLabel: s.tryAgain,
                    onAction: () => _rebuild(ref),
                  ),
                ),
                data: (recommender) => recommender == null
                    ? StateMessage(
                        icon: RondoIcons.chart,
                        title: s.tasteOff,
                        message: s.tasteOffText,
                      )
                    : _Profile(recommender),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile(this.recommender);

  final Recommender recommender;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final profile = recommender.profile;
    final library = recommender.library;
    final artists = profile.topArtists(15);
    final groups = recommender.tasteGroups(3);
    final families = profile.topFamilies().take(8).toList();
    final decades = profile.decadeWeights.keys.toList()..sort();
    final skipped =
        (profile.skipWeights.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value)))
            .take(10)
            .where((entry) => library.byId.containsKey(entry.key))
            .toList();

    return ListView(
      padding: EdgeInsets.only(bottom: barInset(context)),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Text(
            '${profile.totalPlays} plays of ${library.length} library songs '
            'in the last year'
            '${profile.outsidePlays > 0 ? ' and ${profile.outsidePlays} of songs outside it' : ''}'
            ' · ${profile.starred.length} liked · '
            '${profile.keySkipWeights.length} songs skipped lately',
            style: RondoText.caption.copyWith(color: p.muted, height: 1.4),
          ),
        ),
        if (!recommender.hasEnoughHistory)
          const _Note(
            'Daily playlists switch from genre mixes to your own mixes after '
            '${Recommender.minPlaysForMixes} plays.',
          ),
        const SectionHeader('Top artists'),
        if (artists.isEmpty) const _Note('Nothing played yet.'),
        for (final artist in artists)
          _Bar(
            label: library.artistNames[artist] ?? artist,
            value: profile.artist(artist),
          ),
        const SectionHeader('Genres'),
        if (groups.isNotEmpty)
          _Note(
            'Daily Mixes: '
            '${[for (final (i, g) in groups.indexed) '${i + 1} · ${TasteProfilePage.familyLabels[g]}'].join(', ')}',
          ),
        for (final family in families)
          _Bar(
            label: TasteProfilePage.familyLabels[family] ?? family.name,
            value: profile.family(family),
          ),
        if (decades.isNotEmpty) const SectionHeader('Decades'),
        for (final decade in decades)
          _Bar(label: '${decade}s', value: profile.decade(decade)),
        const SectionHeader('Skipped lately'),
        const _Note(
          'Skipped songs come up less often for about a month. A skip does '
          'not count against the artist.',
        ),
        for (final entry in skipped)
          if (library.byId[entry.key] case final song?)
            _Bar(
              label: '${song.name} · ${song.artistLabel}',
              value: math.min(1, entry.value / 3),
            ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: RondoText.rowTitle.copyWith(color: p.text),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: value.clamp(0, 1),
              minHeight: 4,
              backgroundColor: p.raised,
              color: p.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
    child: Text(
      text,
      style: RondoText.caption.copyWith(
        color: AppPalette.from(context).muted,
        height: 1.4,
      ),
    ),
  );
}
