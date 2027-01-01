import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/network/outside_contacts.dart';
import 'package:jplayer/src/core/update/app_update.dart';
import 'package:jplayer/src/domain/providers/outside_contacts_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/settings/cut_off.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/when_label.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';

/// When Rondo last spoke to an address: "just now", "19:40", "Sunday".
String contactLabel(S s, DateTime? at, {required DateTime now}) {
  if (at == null) return s.neverTalked;
  final ago = now.difference(at);
  if (ago.inMinutes < 1) return s.justNow;
  if (ago.inMinutes < 60) return s.minutesAgo(ago.inMinutes);
  final days = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(at.year, at.month, at.day)).inHours;
  if (days < 12) return DateFormat('HH:mm', 'en_US').format(at);
  if (days < 24 * 7 - 12) {
    return days < 36 ? s.yesterday : DateFormat('EEEE', 'en_US').format(at);
  }
  return whenLabel(s, at, now: now);
}

/// `Privacy`: every [OutsideService], what it hears and when it last did.
class PrivacySettings extends ConsumerWidget {
  const PrivacySettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final contacts = ref.watch(outsideContactsProvider);
    final now = DateTime.now();
    final cut = ref.watch(onlyMyServerProvider);
    bool on(AppSetting setting) => ref.watch(settingProvider(setting));
    final search = on(AppSetting.catalogDiscovery);
    final lidarr = ref.watch(lidarrAccountProvider).isConnected;

    (String, String, bool, bool) entry(
      OutsideService service,
    ) => switch (service) {
      OutsideService.server => (
        Uri.tryParse(ref.watch(baseUrlProvider) ?? '')?.host ?? s.yourServer,
        s.yourServer,
        true,
        false,
      ),
      OutsideService.listenBrainz => (
        Uri.tryParse(ref.watch(listenBrainzAccountProvider).apiUrl)?.host ??
            'api.listenbrainz.org',
        s.talkPlays,
        ref.watch(listenBrainzAccountProvider).isConnected,
        true,
      ),
      OutsideService.deezer => (
        'api.deezer.com',
        s.talkSearch,
        search,
        false,
      ),
      OutsideService.lrclib => (
        'lrclib.net',
        s.talkLyrics,
        on(AppSetting.lrclibLyrics),
        false,
      ),
      OutsideService.octo => (
        s.yourOcto,
        s.talkOcto,
        ref.watch(octoProvider).enabled,
        true,
      ),
      OutsideService.lidarr => (s.yourLidarr, s.talkLidarr, lidarr, true),
      OutsideService.share => (
        Uri.tryParse(ref.watch(shareUrlProvider))?.host ?? 'Share links',
        'Makes links to your albums',
        ref.watch(shareUrlProvider).isNotEmpty,
        true,
      ),
      OutsideService.lastFm => (
        'ws.audioscrobbler.com',
        ref.watch(lastFmAccountProvider).isConnected ? s.talkPlays : 'Last.fm',
        ref.watch(lastFmAccountProvider).isConnected,
        true,
      ),
      OutsideService.fanart => (
        'webservice.fanart.tv',
        s.talkPictures,
        ref.watch(fanartAccountProvider).usesOwnKeys &&
            on(AppSetting.fanartArtistBackgrounds),
        true,
      ),
      OutsideService.musicBrainz => (
        'musicbrainz.org',
        s.talkMatches,
        // The check-up asks it whenever its list of covers is opened.
        true,
        false,
      ),
      OutsideService.coverArt => (
        'coverartarchive.org',
        s.talkCovers,
        true,
        false,
      ),
      OutsideService.deezerFiles => (
        'dzcdn.net',
        '${s.talkCovers}, ${s.talkPreviews.toLowerCase()}',
        search,
        false,
      ),
      OutsideService.movingCovers => (
        'artwork.m8tec.top',
        s.talkMoving,
        ref.watch(animatedCoversProvider) != AnimatedCovers.never,
        false,
      ),
      OutsideService.updates => (
        s.rondoDownloads,
        s.talkVersion,
        true,
        false,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CutOffNotice(),
        for (final service in OutsideService.values)
          // Builds without an address for updates (and iOS builds) never ask
          // for one.
          if (service != OutsideService.updates ||
              (appUpdateUrl.isNotEmpty && (kIsWeb || !Platform.isIOS)))
            Builder(
              builder: (_) {
                final (host, what, wanted, account) = entry(service);
                final talks =
                    wanted && (!cut || service == OutsideService.server);
                return _Address(
                  host: host,
                  what: talks
                      ? what
                      : account && !cut
                      ? s.talkNotConnected(what)
                      : s.talkOff(what),
                  when: contactLabel(s, contacts.lastOf(service), now: now),
                  talks: talks,
                );
              },
            ),
        const SizedBox(height: 14),
        SettingNote(s.privacyNearby),
        SettingNote(s.privacyOnPhone),
        if (!cut)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: SecondaryButton(
              label: s.cutEverything,
              expand: true,
              onPressed: () => unawaited(_cut(context, ref)),
            ),
          ),
      ],
    );
  }

  Future<void> _cut(BuildContext context, WidgetRef ref) async {
    final s = S.of(context);
    final settings = ref.read(appSettingsProvider.notifier);
    final confirmed = await showConfirmDialog(
      context,
      title: s.cutQuestion,
      message: s.cutText,
      confirmLabel: s.cutConfirm,
    );
    if (confirmed) {
      settings.setEnabled(AppSetting.onlyMyServer, value: true);
    }
  }
}

class _Address extends StatelessWidget {
  const _Address({
    required this.host,
    required this.what,
    required this.when,
    required this.talks,
  });

  final String host;
  final String what;
  final String when;
  final bool talks;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final small = RondoText.caption.copyWith(color: p.muted);
    return MergeSemantics(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        constraints: const BoxConstraints(minHeight: 66),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: p.divider)),
        ),
        child: Row(
          spacing: 14,
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: talks ? p.accent : null,
                border: talks ? null : Border.all(color: p.chevron, width: 2),
              ),
            ),
            Expanded(
              child: TitleLines(
                title: host.isEmpty ? what : host,
                subtitle: what,
                titleStyle: RondoText.rowTitle.copyWith(fontSize: 15),
                titleLines: 2,
                subtitleLines: 2,
              ),
            ),
            Text(when, style: small),
          ],
        ),
      ),
    );
  }
}
