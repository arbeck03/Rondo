import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// "Jump back in" on Home (`ice-H-Full`): one resume card per set, full
/// width when there is one, side by side (the next peeking in) otherwise.
class JumpBackInStrip extends StatelessWidget {
  const JumpBackInStrip({
    required this.title,
    required this.points,
    required this.onOpen,
    required this.onResume,
    this.horizontalPadding = 20,
    super.key,
  });

  final String title;
  final List<ResumePoint> points;
  final void Function(LibraryItem) onOpen;
  final Future<void> Function(LibraryItem) onResume;
  final double horizontalPadding;

  static const _height = 96.0;
  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title, horizontalPadding: horizontalPadding),
        SizedBox(
          height: _height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final full = constraints.maxWidth - 2 * horizontalPadding;
              final width = points.length == 1 ? full : full - 40;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                itemCount: points.length,
                separatorBuilder: (_, _) => const SizedBox(width: _gap),
                itemBuilder: (context, index) => Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: width,
                    child: JumpBackInCard(
                      point: points[index],
                      onOpen: onOpen,
                      onResume: onResume,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// A set to resume: cover, name, "artist · position", how far through the
/// set it is, and an accent play button.
class JumpBackInCard extends ConsumerWidget {
  const JumpBackInCard({
    required this.point,
    required this.onOpen,
    required this.onResume,
    super.key,
  });

  final ResumePoint point;
  final void Function(LibraryItem) onOpen;
  final Future<void> Function(LibraryItem) onResume;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    final item = point.item;
    final position = point.position.inSeconds > 0
        ? formatPlaybackTime(point.position)
        : null;
    final subtitle = [
      if (item.albumArtist case final artist? when artist.isNotEmpty) artist,
      ?position,
    ].join(' · ');
    final progress = point.songCount <= 0
        ? 0.0
        : ((point.songIndex + 0.5) / point.songCount).clamp(0.0, 1.0);

    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: p.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onOpen(item),
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Row(
            children: [
              CoverArt(
                size: 72,
                image: ref.watch(imageServiceProvider).itemImage(item),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        height: 1.35,
                        color: p.text,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                          color: p.muted,
                        ),
                      ),
                    const SizedBox(height: 10),
                    Semantics(
                      label: s.trackOfCount(
                        point.songIndex + 1,
                        point.songCount,
                      ),
                      child: SizedBox(
                        height: 3,
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: p.raised,
                          color: p.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Material(
                color: p.accent,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: s.resumeItem(item.name),
                  onPressed: () => onResume(item),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 44,
                    height: 44,
                  ),
                  icon: RondoIcon(
                    RondoIcons.play,
                    size: 20,
                    color: p.onAccent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
