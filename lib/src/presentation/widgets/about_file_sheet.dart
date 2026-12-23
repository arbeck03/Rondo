import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/audio/quality_extras.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/data/services/metadata_link_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/file_facts.dart';
import 'package:url_launcher/url_launcher.dart';

/// "About this file" (`FileInfo`): what the server says about [song], and,
/// when it is the song playing now, whether the original is being heard.
Future<void> showAboutFile(BuildContext context, LibraryItem song) =>
    showRondoSheet<void>(context, builder: (_) => AboutFileSheet(song: song));

class AboutFileSheet extends ConsumerWidget {
  const AboutFileSheet({required this.song, super.key});

  final LibraryItem song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final source = song.audioSources.firstOrNull;
    final playing = ref.watch(barMediaItemProvider);
    final here = !ref.watch(playingElsewhereProvider);
    final streamed = here && playing?.id == song.id
        ? QualityExtras.streamed(playing?.extras)
        : null;
    final isPlayingHere = here && playing?.id == song.id;
    final saved =
        ref.watch(isSongDownloadedProvider(song.id)).valueOrNull ?? false;
    final loudness = _loudness(
      s,
      ref.watch(volumeNormalizationProvider),
      song,
    );
    final musicBrainz = metadataLinksFor(
      song.externalIds,
    ).where((link) => link.label.startsWith('MusicBrainz')).firstOrNull;

    final rows = [
      if (FileFacts.format(source) case final value when value.isNotEmpty)
        (s.fileFormat, value),
      if (source?.bitRate case final rate?)
        (s.fileBitrate, '${(rate / 1000).round()} kbps'),
      if (source?.size case final size?) (s.fileSize, FileFacts.size(size)),
      if (loudness != null) (s.fileLoudness, loudness),
      (
        s.filePlaysFrom,
        saved
            ? s.playsFromPhone
            : song.octoExternal
            ? s.playsFromOcto
            : s.playsFromServer,
      ),
      if (!song.octoExternal && !song.isRadioStream)
        if (song.path case final path? when path.isNotEmpty)
          (s.fileOnServer, path),
      if (song.dateAdded case final added?)
        (s.fileAdded, FileFacts.date(context, added.toLocal())),
      if (!song.octoExternal)
        (s.filePlayed, s.timesPlayed(song.userData.playCount)),
    ];

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          SheetTitle(s.aboutThisFile),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isPlayingHere && !song.isRadioStream)
                    _HeardLine(
                      original: streamed == null,
                      quality: streamed == null
                          ? ''
                          : FileFacts.short(streamed),
                    ),
                  for (final (index, (label, value)) in rows.indexed)
                    _Fact(
                      label: label,
                      value: value,
                      last: index == rows.length - 1,
                    ),
                  if (musicBrainz != null) ...[
                    const SizedBox(height: 18),
                    SecondaryButton(
                      label: s.viewOnMusicBrainz,
                      icon: RondoIcons.external,
                      expand: true,
                      onPressed: () => unawaited(
                        launchUrl(
                          musicBrainz.uri,
                          mode: LaunchMode.externalApplication,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    ).withTextColor(p.text);
  }

  /// The change in volume that is applied, or null when none is.
  static String? _loudness(S s, VolumeNormalization mode, LibraryItem song) {
    final (gain, unit) = switch (mode) {
      VolumeNormalization.off => (null, ''),
      VolumeNormalization.track => (song.gain, s.perSong),
      VolumeNormalization.album => (
        song.albumGain ?? song.gain,
        song.albumGain == null ? s.perSong : s.perAlbum,
      ),
    };
    return gain == null ? null : '${FileFacts.decibels(gain)}, $unit';
  }
}

extension on Widget {
  Widget withTextColor(Color color) => DefaultTextStyle.merge(
    style: TextStyle(color: color),
    child: this,
  );
}

class _HeardLine extends StatelessWidget {
  const _HeardLine({required this.original, required this.quality});

  final bool original;
  final String quality;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final s = S.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 14),
      child: Row(
        children: [
          RondoIcon(
            original ? RondoIcons.check : RondoIcons.info,
            size: 26,
            color: original ? p.accent : p.muted,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: original ? s.hearOriginal : s.hearCopy,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const TextSpan(text: ' '),
                  TextSpan(
                    text: original
                        ? s.hearOriginalHint
                        : s.hearCopyHint(quality),
                    style: TextStyle(color: p.muted),
                  ),
                ],
              ),
              style: RondoText.body.copyWith(
                fontSize: 16,
                height: 1.45,
                color: p.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, required this.last});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final style = RondoText.body.copyWith(fontSize: 15, height: 1.4);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          border: last
              ? null
              : Border(bottom: BorderSide(color: p.ringTrack)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              flex: 4,
              child: Text(label, style: style.copyWith(color: p.muted)),
            ),
            const SizedBox(width: 20),
            Flexible(
              flex: 5,
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: style.copyWith(
                  fontWeight: FontWeight.w500,
                  color: p.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
