import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/audio/quality_extras.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/metadata_link_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// "−6.2" for a gain in dB, with a true minus sign.
String formatGain(double gain) =>
    gain.toStringAsFixed(1).replaceFirst('-', '−');

/// "Today, 22:14", "Yesterday, 22:14" or "3 March 2024".
String formatWhen(S s, DateTime when, {DateTime? now}) {
  final local = when.toLocal();
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  final day = DateUtils.dateOnly(local);
  final time = DateFormat.Hm('en_US').format(local);
  if (day == today) return s.todayAt(time);
  if (day == today.subtract(const Duration(days: 1))) {
    return s.yesterdayAt(time);
  }
  return DateFormat('d MMMM y', 'en_US').format(local);
}

/// The rows of the Info tab that the song has data for; nothing is
/// estimated.
List<(String, String)> songFacts(
  S s,
  LibraryItem song, {
  Map<String, dynamic>? extras,
  DateTime? now,
}) {
  final source =
      song.audioSources.firstOrNull ?? QualityExtras.original(extras);
  final codec = source.codec?.toUpperCase();
  final bits = source.bitDepth;
  final bitRate = source.bitRate;
  final sampleRate = source.sampleRate;
  final gains = [
    if (song.gain case final gain?) s.infoTrackGain(formatGain(gain)),
    if (song.albumGain case final gain?) s.infoAlbumGain(formatGain(gain)),
  ];
  final path = song.path;
  final lastPlayed = song.userData.lastPlayed;
  final added = song.dateAdded;
  return [
    if (codec != null && codec.isNotEmpty)
      (s.infoFormat, bits == null ? codec : s.infoBitDepth(codec, bits)),
    if (bitRate != null && bitRate > 0)
      (s.infoBitrate, '${(bitRate / 1000).round()} kbps'),
    if (sampleRate != null && sampleRate > 0)
      (
        s.infoSampleRate,
        '${(sampleRate / 1000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')} kHz',
      ),
    if (gains.isNotEmpty) (s.infoReplayGain, gains.join(' · ')),
    (s.plays, '${song.userData.playCount}'),
    if (lastPlayed != null)
      (s.infoLastPlayed, formatWhen(s, lastPlayed, now: now)),
    if (added != null)
      (s.infoAdded, DateFormat('d MMMM y', 'en_US').format(added.toLocal())),
    if (path != null && path.isNotEmpty && !path.startsWith('http'))
      (s.infoPath, path),
  ];
}

/// The Info tab of the Now panel: the playing song's file and history.
class DeskInfoTab extends ConsumerWidget {
  const DeskInfoTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final song = ref.watch(barSongProvider);
    final item = ref.watch(barMediaItemProvider);
    if (song == null) {
      return DeskEmptyState(
        icon: DeskIcons.info,
        title: s.nothingPlaying,
        message: s.nothingPlayingInfo,
      );
    }
    final images = ref.watch(imageServiceProvider);
    final facts = songFacts(s, song, extras: item?.extras);
    final links = metadataLinksFor(song.externalIds);
    final byline = [
      song.artistLabel,
      ?song.albumName,
    ].where((part) => part.isNotEmpty).join(' · ');
    final albumId = song.albumId;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 14,
            children: [
              DeskCover(
                size: 72,
                radius: DeskRadius.button,
                image: images.itemImage(song),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.bodyStrong.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: palette.text,
                      ),
                    ),
                    Text(
                      byline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: palette.muted,
                      ),
                    ),
                    if (song.octoExternal)
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: NotInLibraryBadge(),
                      )
                    else if (ref.watch(ratingsEnabledProvider))
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: _Stars(song: song),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final (label, value) in facts)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: palette.divider)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Text(
                    label,
                    style: DeskText.menu.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: palette.muted,
                    ),
                  ),
                  Expanded(
                    child: SelectableText(
                      value,
                      textAlign: TextAlign.right,
                      style: DeskText.menu.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: palette.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final link in links)
                PillButton(
                  label: link.label,
                  icon: link.label.startsWith('MusicBrainz')
                      ? DeskIcons.musicBrainz
                      : DeskIcons.external,
                  height: 34,
                  onPressed: () => unawaited(_open(context, link)),
                ),
              if (albumId != null && albumId.isNotEmpty)
                PillButton(
                  label: s.goToAlbum,
                  height: 34,
                  onPressed: () => openItem(
                    context,
                    LibraryItem(
                      id: albumId,
                      name: song.albumName ?? '',
                      kind: ItemKind.album,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _open(BuildContext context, MetadataLink link) async {
    final opened = await launchUrl(
      link.uri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      showDeskToast(context, 'Could not open ${link.label}');
    }
  }
}

class _Stars extends ConsumerWidget {
  const _Stars({required this.song});

  final LibraryItem song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final rating = song.userData.rating;
    final offline = ref.watch(isOfflineProvider);

    Future<void> rate(int value) async {
      // The first star clicked again clears the rating, as on the phone.
      final next = value == 1 && rating == 1 ? 0 : value;
      final saved = await ref.read(barControlsProvider).rate(song, next);
      if (!saved && context.mounted) {
        showDeskToast(context, s.needsConnection);
      }
    }

    return Semantics(
      label: s.ratingLabel(rating),
      container: true,
      child: Row(
        spacing: 2,
        children: [
          for (var star = 1; star <= 5; star++)
            DeskPressable(
              label: s.rateStars(star),
              radius: 4,
              selected: star <= rating,
              onPressed: offline ? null : () => unawaited(rate(star)),
              builder: (context, hovered) => DeskIcon(
                DeskIcons.starFilled,
                size: 16,
                color: star <= rating
                    ? palette.accent
                    : (hovered ? palette.muted : palette.dim),
              ),
            ),
        ],
      ),
    );
  }
}
