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
import 'package:jplayer/src/presentation/desktop/design/stars.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/desk_offline.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_routes.dart';
import 'package:jplayer/src/presentation/desktop/shell/now_panel.dart';
import 'package:jplayer/src/presentation/desktop/shell/stage_view.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/not_in_library_badge.dart';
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

/// The rows of the About tab that the song has data for; nothing is
/// estimated.
List<(String, String)> songFacts(
  S s,
  LibraryItem song, {
  Map<String, dynamic>? extras,
  bool? saved,
  DateTime? now,
}) {
  final source =
      song.audioSources.firstOrNull ?? QualityExtras.original(extras);
  final codec = source.codec?.toUpperCase();
  final bits = source.bitDepth;
  final bitRate = source.bitRate;
  final sampleRate = source.sampleRate;
  final rate = sampleRate == null || sampleRate <= 0
      ? null
      : '${(sampleRate / 1000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')} kHz';
  final gains = [
    if (song.gain case final gain?) s.infoTrackGain(formatGain(gain)),
    if (song.albumGain case final gain?) s.infoAlbumGain(formatGain(gain)),
  ];
  final path = song.path;
  final lastPlayed = song.userData.lastPlayed;
  final added = song.dateAdded;
  return [
    if (codec != null && codec.isNotEmpty)
      (
        s.infoFormat,
        [codec, if (bits != null && bits > 0) s.infoBits(bits), ?rate].join(
          ', ',
        ),
      ),
    if (bitRate != null && bitRate > 0)
      (s.infoBitrate, '${(bitRate / 1000).round()} kbps'),
    if (gains.isNotEmpty) (s.infoLoudness, gains.join(', ')),
    if (saved != null)
      (s.infoPlaysFrom, saved ? s.infoFromComputer : s.infoFromServer),
    if (path != null && path.isNotEmpty && !path.startsWith('http'))
      (s.infoOnServer, path),
    if (added != null)
      (s.infoAdded, DateFormat('d MMMM y', 'en_US').format(added.toLocal())),
    (s.infoPlayed, s.timesPlayed(song.userData.playCount)),
    if (lastPlayed != null)
      (s.infoLastPlayed, formatWhen(s, lastPlayed, now: now)),
  ];
}

/// The About tab of the side panel: what is heard, the playing song's file
/// and its history.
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
    final facts = songFacts(
      s,
      song,
      extras: item?.extras,
      saved: song.octoExternal
          ? null
          : ref.watch(isSongDownloadedProvider(song.id)).valueOrNull,
    );
    final links = metadataLinksFor(song.externalIds);
    final albumId = song.albumId;
    final quiet = DeskText.menu.copyWith(
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: palette.muted,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The row's own padding makes up the panel's 20.
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: NowSongRow(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (song.octoExternal) ...[
                  const SizedBox(height: 6),
                  const NotInLibraryBadge(),
                ],
                _Heard(extras: item?.extras),
                for (final (label, value) in facts)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 16,
                      children: [
                        SizedBox(width: 104, child: Text(label, style: quiet)),
                        Expanded(
                          child: SelectableText(
                            value,
                            style: quiet.copyWith(color: palette.text),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (!song.octoExternal && ref.watch(ratingsEnabledProvider))
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Transform.translate(
                      offset: const Offset(-2, 0),
                      child: DeskStars(
                        rating: song.userData.rating,
                        onChanged: ref.watch(deskOfflineProvider)
                            ? null
                            : (rating) =>
                                  unawaited(_rate(context, ref, song, rating)),
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final link in links)
                      PillButton(
                        label: link.label,
                        icon: DeskIcons.external,
                        onPressed: () => unawaited(_open(context, link)),
                      ),
                    if (albumId != null && albumId.isNotEmpty)
                      PillButton(
                        label: s.goToAlbum,
                        icon: DeskIcons.disc,
                        onPressed: () {
                          // From the full-window player the page is underneath.
                          ref.read(stageViewProvider.notifier).state = false;
                          openItem(
                            context,
                            LibraryItem(
                              id: albumId,
                              name: song.albumName ?? '',
                              kind: ItemKind.album,
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _rate(
    BuildContext context,
    WidgetRef ref,
    LibraryItem song,
    int rating,
  ) async {
    final saved = await ref.read(barControlsProvider).rate(song, rating);
    if (!saved && context.mounted) {
      showDeskToast(context, S.of(context).needsConnection);
    }
  }

  Future<void> _open(BuildContext context, MetadataLink link) async {
    final opened = await launchUrl(
      link.uri,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      showDeskToast(context, S.of(context).couldNotOpen(link.label));
    }
  }
}

/// Whether the file plays as it is, or converted on the way.
class _Heard extends StatelessWidget {
  const _Heard({required this.extras});

  final Map<String, dynamic>? extras;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final original = QualityExtras.original(extras);
    if ((original.codec ?? '').isEmpty) return const SizedBox(height: 10);
    final streamed = QualityExtras.streamed(extras);
    final converted =
        streamed != null &&
        (streamed.codec?.toLowerCase() != original.codec?.toLowerCase() ||
            (streamed.bitRate ?? 0) < (original.bitRate ?? 0));
    final bitRate = streamed?.bitRate ?? 0;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10, bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: palette.raised,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            converted
                ? s.hearConverted(
                    [
                      ?streamed.codec?.toUpperCase(),
                      if (bitRate > 0) '${(bitRate / 1000).round()} kbps',
                    ].join(' '),
                  )
                : s.hearOriginal,
            style: DeskText.playing.copyWith(color: palette.text),
          ),
          Text(
            converted ? s.hearConvertedHint : s.hearOriginalHint,
            style: DeskText.caption.copyWith(
              height: 1.45,
              color: palette.muted,
            ),
          ),
        ],
      ),
    );
  }
}
