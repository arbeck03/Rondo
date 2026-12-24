import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/history/comes_back.dart';
import 'package:jplayer/src/domain/providers/listening_history_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/home/comes_back_row.dart';
import 'package:jplayer/src/presentation/pages/home/comes_back_text.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_section.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Every album due another listen, with the fact behind it (board
/// `ComesBack`).
class ComesBackPage extends ConsumerStatefulWidget {
  const ComesBackPage({super.key});

  @override
  ConsumerState<ComesBackPage> createState() => _ComesBackPageState();
}

class _ComesBackPageState extends ConsumerState<ComesBackPage> {
  var _busy = false;

  Future<void> _playAny(List<ComeBack> entries) async {
    final album = entries[Random().nextInt(entries.length)].album;
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final result = await ref
          .read(setPlaybackProvider.notifier)
          .playAlbum(album);
      if (result == SetPlaybackResult.empty) {
        messenger.showSnackBar(
          SnackBar(content: Text(s.nothingToPlay(album.name))),
        );
      }
    } on Object {
      messenger.showSnackBar(
        SnackBar(content: Text(s.couldNotPlay(album.name))),
      );
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final entries = ref.watch(comesBackProvider);
    final list = entries.valueOrNull ?? const <ComeBack>[];
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BackHeader(
              actions: [
                RondoIconButton(
                  icon: RondoIcons.info,
                  label: s.whatThisUses,
                  color: p.soft,
                  onPressed: () => unawaited(
                    context.pushNamed(
                      Routes.settingsSection.name,
                      pathParameters: {'section': SettingsSection.privacy.name},
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: PageTitle(
                      s.comesBack,
                      subtitle: ref.watch(isOfflineProvider)
                          ? s.comesBackOffline
                          : s.comesBackPageNote,
                    ),
                  ),
                  if (list.isEmpty && entries.isLoading)
                    const SliverToBoxAdapter(child: _Waiting())
                  else if (list.isEmpty)
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 300,
                        child: StateMessage(
                          horizontalPadding: 20,
                          icon: RondoIcons.journal,
                          title: s.comesBackEmpty,
                          message: s.comesBackEmptyText,
                        ),
                      ),
                    )
                  else ...[
                    SliverList.builder(
                      itemCount: list.length,
                      itemBuilder: (_, index) => _Row(entry: list[index]),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                        child: SecondaryButton(
                          icon: RondoIcons.shuffle,
                          label: s.playOneAtRandom,
                          expand: true,
                          busy: _busy,
                          onPressed: () => unawaited(_playAny(list)),
                        ),
                      ),
                    ),
                  ],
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

class _Row extends ConsumerWidget {
  const _Row({required this.entry});

  final ComeBack entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final album = entry.album;
    final soft = RondoText.caption.copyWith(color: p.soft, height: 1.4);
    final artist = album.albumArtist ?? album.artistLabel;
    final detail = comeBackDetail(s, entry);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => openAlbum(context, album),
        onLongPress: () => showAlbumMenu(context, ref, album),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            children: [
              CoverArt(
                size: 104,
                radius: 12,
                image: ref.watch(imageServiceProvider).itemImage(album),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comeBackTitle(s, entry, now: ref.watch(clockProvider)()),
                      style: RondoText.rowTitle.copyWith(
                        fontSize: 18,
                        height: 1.25,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      album.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: RondoText.body.copyWith(
                        fontSize: 15,
                        color: p.text,
                      ),
                    ),
                    if (artist.isNotEmpty)
                      Text(
                        artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: soft,
                      ),
                    if (detail.isNotEmpty) Text(detail, style: soft),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < 4; i++)
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            spacing: 16,
            children: [
              ShimmerBox(width: 104, height: 104, radius: 12),
              Expanded(child: ShimmerBox(height: 40, radius: 8)),
            ],
          ),
        ),
    ],
  );
}
