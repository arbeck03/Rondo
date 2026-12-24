import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/resume_points_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

String resumePointLabel(ResumePoint point) =>
    '${point.songName} · ${_clock(point.position)}';

String _clock(Duration duration) {
  final minutes = duration.inMinutes;
  final seconds = duration.inSeconds % Duration.secondsPerMinute;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

Future<void> resumeSet(
  BuildContext context,
  WidgetRef ref,
  ResumePoint point,
) async {
  final playback = ref.read(playbackProvider);
  if (playback.sourceId == point.item.id && !playback.status.isStopped) {
    if (!playback.status.isPlaying) {
      await ref.read(playbackProvider.notifier).resume();
    }
    return;
  }
  final name = point.item.name;
  SetPlaybackResult result;
  try {
    result = await ref.read(setPlaybackProvider.notifier).resume(point);
  } on Object {
    result = SetPlaybackResult.empty;
  }
  if (result == SetPlaybackResult.empty && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Nothing to resume in "$name"')));
  }
}

class ResumeSetButton extends ConsumerWidget {
  const ResumeSetButton({required this.item, super.key});

  final LibraryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final point = ref.watch(resumeOfferProvider(item.id));
    if (point == null) return const SizedBox.shrink();
    final p = AppPalette.from(context);
    final busy = ref.watch(setPlaybackProvider) == item.id;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: InkWell(
        onTap: busy ? null : () => unawaited(resumeSet(context, ref, point)),
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              RondoIcon(RondoIcons.playOutline, size: 20, color: p.text),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  S
                      .of(context)
                      .resumeAt(point.songName, _clock(point.position)),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: RondoText.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: p.text,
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
