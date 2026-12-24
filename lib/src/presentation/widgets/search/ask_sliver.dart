import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/search/plain_words.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/search_words_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/search_categories.dart';
import 'package:jplayer/src/presentation/utils/smart_rule_labels.dart';
import 'package:jplayer/src/presentation/widgets/search_songs_sliver.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/presentation/widgets/smart_playlist/smart_playlist_editor.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';

/// A search in plain words (board `Ask`): what was understood as chips that
/// can be taken off, and the songs that fit.
class AskSliver extends ConsumerWidget {
  const AskSliver({required this.words, super.key});

  final PlainWords words;

  void _edit(WidgetRef ref, {SmartField? remove}) {
    final query = ref.read(searchProvider)?.trim() ?? '';
    final edit = ref.read(plainWordsEditProvider);
    final removed = edit.query == query ? edit.removed : const <SmartField>{};
    ref.read(plainWordsEditProvider.notifier).state = PlainWordsEdit(
      query: query,
      removed: {...removed, ?remove},
      asWords: remove == null,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final query = ref.watch(searchProvider)?.trim() ?? '';
    final result = ref.watch(plainWordsSongsProvider);
    final songs = result.valueOrNull ?? const <LibraryItem>[];
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  s.readThisAs,
                  style: RondoText.body.copyWith(fontSize: 14, color: p.muted),
                ),
                for (final rule in words.rules)
                  RondoChip(
                    animated: false,
                    label: smartRuleChip(s, rule),
                    trailingIcon: RondoIcons.close,
                    semanticLabel: '${s.remove} ${smartRuleChip(s, rule)}',
                    onTap: () => _edit(ref, remove: rule.field),
                  ),
              ],
            ),
          ),
        ),
        if (songs.isEmpty && result.isLoading)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SongRowsShimmer(
                device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
                count: 6,
              ),
            ),
          )
        else if (songs.isEmpty)
          SliverToBoxAdapter(
            child: SizedBox(
              height: 200,
              child: StateMessage(
                horizontalPadding: 0,
                icon: RondoIcons.search,
                title: s.noSongsFit,
                message: words.rules.length > 1 ? s.takeOffToSeeMore : null,
              ),
            ),
          )
        else ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: ButtonPair(
                first: PrimaryButton(
                  icon: RondoIcons.play,
                  label: s.playSongsCount(songs.length),
                  onPressed: () => playSearchSong(ref, songs.first, songs),
                ),
                second: SecondaryButton(
                  icon: RondoIcons.plus,
                  label: s.keepAsPlaylist,
                  expand: true,
                  onPressed: () => unawaited(
                    showSmartPlaylistEditor(context, rules: words.smartRules),
                  ),
                ),
              ),
            ),
          ),
          SearchSongsSliver(songs: songs, showMore: false),
        ],
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              s.workedOutHere,
              style: RondoText.caption.copyWith(color: p.muted),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextAction(
              label: s.searchWordsInstead(query),
              padding: 0,
              onPressed: () => _edit(ref),
            ),
          ),
        ),
      ],
    );
  }
}
