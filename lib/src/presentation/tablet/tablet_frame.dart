import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/server_in_use.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// Whether the queue stands next to the pages on a tablet.
final tabletQueueShownProvider = StateProvider<bool>((_) => false);

/// The tablet around a page (`TabletHome`): the places on the left, the queue
/// on the right when it is on, and the player bar below.
class TabletFrame extends ConsumerWidget {
  const TabletFrame({
    required this.items,
    required this.selected,
    required this.onSelected,
    required this.page,
    required this.player,
    super.key,
  });

  final List<TabletRailItem> items;
  final int selected;
  final ValueChanged<int> onSelected;
  final Widget page;

  /// The player bar.
  final Widget player;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showQueue =
        ref.watch(tabletQueueShownProvider) &&
        ref.watch(barHasQueueProvider) &&
        TabletLayout.queueFits(context);
    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TabletNavRail(
                items: items,
                selected: selected,
                onSelected: onSelected,
                footer: const ServerInUse(),
              ),
              Expanded(child: page),
              if (showQueue) const _QueuePanel(),
            ],
          ),
        ),
        player,
      ],
    );
  }
}

class _QueuePanel extends ConsumerWidget {
  const _QueuePanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    final padding = MediaQuery.paddingOf(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(4, padding.top + 40, 24, 12),
      child: SizedBox(
        width: TabletLayout.queueWidth - 28,
        child: Material(
          color: p.surface,
          borderRadius: BorderRadius.circular(28),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        s.queue,
                        style: RondoText.sectionTitle.copyWith(color: p.text),
                      ),
                    ),
                    Text(
                      queueSummary(s, ref),
                      style: RondoText.caption.copyWith(
                        fontSize: 14,
                        color: p.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const Expanded(
                child: NowPlayingQueueView(
                  padding: EdgeInsets.fromLTRB(20, 0, 10, 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
