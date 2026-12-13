import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/shell/now/info_tab.dart';
import 'package:jplayer/src/presentation/desktop/shell/now/lyrics_tab.dart';
import 'package:jplayer/src/presentation/desktop/shell/now/queue_tab.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

enum NowTab { queue, lyrics, info }

/// The open tab of the Now panel; null while it is closed.
class NowPanelNotifier extends Notifier<NowTab?> {
  @override
  NowTab? build() => null;

  void toggle(NowTab tab) => state = state == tab ? null : tab;

  void show(NowTab tab) => state = tab;

  void close() => state = null;
}

final nowPanelProvider = NotifierProvider<NowPanelNotifier, NowTab?>(
  NowPanelNotifier.new,
);

class DeskNowPanel extends ConsumerWidget {
  const DeskNowPanel({required this.tab, super.key});

  final NowTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final panel = ref.read(nowPanelProvider.notifier);

    return Semantics(
      container: true,
      label: s.nowPanel,
      explicitChildNodes: true,
      child: Container(
        width: DeskMetrics.nowPanelWidth - 2 * DeskMetrics.floatGap,
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(DeskRadius.panel),
          border: Border.all(color: palette.divider),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: DeskSegmented(
                      expand: true,
                      value: tab,
                      onChanged: panel.show,
                      segments: {
                        NowTab.queue: s.queue,
                        NowTab.lyrics: s.lyrics,
                        NowTab.info: s.songInfo,
                      },
                    ),
                  ),
                  DeskIconButton(
                    icon: DeskIcons.close,
                    label: s.closePanel,
                    size: 32,
                    iconSize: 16,
                    onPressed: panel.close,
                  ),
                ],
              ),
            ),
            Expanded(
              child: switch (tab) {
                NowTab.queue => const DeskQueueTab(),
                NowTab.lyrics => const DeskLyricsTab(),
                NowTab.info => const DeskInfoTab(),
              },
            ),
          ],
        ),
      ),
    );
  }
}
