import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/home_sections_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/home/instant_mix_card.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/cover_row.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// Behind "See all" of Recently played and Frequently played on Home.
class PlayedAlbumsPage extends ConsumerWidget {
  const PlayedAlbumsPage({required this.order, super.key});

  final PlayedOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final title = switch (order) {
      PlayedOrder.recent => s.recentlyPlayedRow,
      PlayedOrder.frequent => s.frequentlyPlayedRow,
    };
    final albums = ref.watch(playedAlbumsProvider(order));
    final mixes = order == PlayedOrder.recent
        ? ref.watch(libraryInstantMixesProvider)
        : const <InstantMix>[];
    final list = albums.valueOrNull;

    Widget message(Widget child) =>
        SliverFillRemaining(hasScrollBody: false, child: child);

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const BackHeader(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.refresh(playedAlbumsProvider(order).future),
                color: p.text,
                backgroundColor: p.raised,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: PageTitle(
                        title,
                        subtitle: list == null || list.isEmpty
                            ? null
                            : withThousands(s.albumCount(list.length)),
                      ),
                    ),
                    if (list != null && (list.isNotEmpty || mixes.isNotEmpty))
                      CoverGridSliver(
                        items: [for (final mix in mixes) mix.item, ...list],
                        itemBuilder: (item) =>
                            isInstantMixId(item.id) ? _MixCard(item) : null,
                      )
                    else if (list != null)
                      message(
                        StateMessage(
                          icon: RondoIcons.disc,
                          title: s.nothingPlayedThen,
                        ),
                      )
                    else if (albums.hasError)
                      message(
                        ref.watch(isOfflineProvider)
                            ? StateMessage(
                                icon: RondoIcons.cloudOff,
                                title: s.couldNotLoadList,
                              )
                            : StateMessage(
                                icon: RondoIcons.warning,
                                title: s.couldNotLoadList,
                                isError: true,
                                actionLabel: s.tryAgain,
                                onAction: () => ref.invalidate(
                                  playedAlbumsProvider(order),
                                ),
                              ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverToBoxAdapter(
                          child: SectionsShimmer(
                            device: DeviceType.fromScreenSize(
                              MediaQuery.sizeOf(context),
                            ),
                            cardRows: 2,
                          ),
                        ),
                      ),
                    const SliverBarInset(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MixCard extends ConsumerWidget {
  const _MixCard(this.mix);

  final LibraryItem mix;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AlbumView(
    album: mix,
    coverOverride: instantMixCover(ref, mix),
    onTap: (mix) => openInstantMix(context, ref, mix),
    optionsBuilder: (context) =>
        contextMenuActions(context, ref, mix, scope: ContextMenuScope.browse),
  );
}
