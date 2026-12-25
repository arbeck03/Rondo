import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/network/outside_contacts.dart';
import 'package:jplayer/src/core/update/update_check.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/providers/outside_contacts_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';

/// When an address was last spoken to: "Now", "12 minutes ago", "Yesterday".
@visibleForTesting
String contactLabel(S s, DateTime? at, {required DateTime now}) {
  if (at == null) return s.never;
  final ago = now.difference(at);
  if (ago.inMinutes < 1) return s.contactNow;
  if (ago.inMinutes < 60) return s.contactMinutes(ago.inMinutes);
  final days =
      (DateTime(
                now.year,
                now.month,
                now.day,
              ).difference(DateTime(at.year, at.month, at.day)).inHours /
              24)
          .round();
  if (days == 0) return s.contactHours(ago.inHours);
  if (days == 1) return s.contactYesterday;
  return s.contactDays(days);
}

/// Every address Rondo talks to with a switch, and what it remembers here.
class PrivacySection extends ConsumerStatefulWidget {
  const PrivacySection({super.key});

  @override
  ConsumerState<PrivacySection> createState() => _PrivacySectionState();
}

class _PrivacySectionState extends ConsumerState<PrivacySection> {
  /// Keeps "12 minutes ago" true while the page is open.
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  Future<void> _forget() async {
    final s = S.of(context);
    final confirmed = await confirmDesk(
      context,
      title: s.forgetPlaysQuestion,
      message: s.forgetPlaysMessage,
      confirmLabel: s.forget,
      cancelLabel: s.cancel,
    );
    if (!confirmed || !mounted) return;
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await container.read(playHistoryDatabaseProvider).deleteAll();
      await container
          .read(songSkipsDatabaseProvider)
          .prune(DateTime.now().add(const Duration(days: 1)));
      await container.read(resumePointDatabaseProvider).deleteAll();
    } on Object catch (error) {
      debugPrint('[Privacy] forgetting failed: $error');
      if (mounted) showDeskToast(context, s.forgetFailed, problem: true);
      return;
    }
    container.read(playHistoryChangedProvider.notifier).state++;
    container.read(resumePointsChangedProvider.notifier).state++;
    container
      ..invalidate(sessionFeedbackProvider)
      ..invalidate(recommenderProvider);
    if (mounted) showDeskToast(context, s.playsForgotten);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final contacts = ref.watch(outsideContactsProvider);
    final now = ref.watch(clockProvider)();
    String hostOf(String? url, String fallback) =>
        switch (Uri.tryParse(url ?? '')?.host) {
          final host? when host.isNotEmpty => host,
          _ => fallback,
        };

    final updates = ref.watch(updateCheckProvider);
    final octo = ref.watch(octoProvider);
    // Accounts that aren't connected are never spoken to, so not listed.
    final entries = <(OutsideService, String, String)>[
      (
        OutsideService.server,
        hostOf(ref.watch(baseUrlProvider), s.settingsServers),
        s.talkServer,
      ),
      if (octo.supported &&
          (octo.enabled || contacts.lastOf(OutsideService.octo) != null))
        (
          OutsideService.octo,
          hostOf(octo.url, 'Octo'),
          s.talkOcto,
        ),
      if (ref.watch(listenBrainzAccountProvider) case final account
          when account.isConnected)
        (
          OutsideService.listenBrainz,
          hostOf(account.apiUrl, 'api.listenbrainz.org'),
          s.talkPlays,
        ),
      if (ref.watch(lastFmAccountProvider).isConnected)
        (OutsideService.lastFm, 'ws.audioscrobbler.com', s.talkPlays),
      if (ref.watch(lidarrAccountProvider) case final account
          when account.isConnected)
        (
          OutsideService.lidarr,
          hostOf(account.url, 'Lidarr'),
          s.talkLidarr,
        ),
      (OutsideService.lrclib, 'lrclib.net', s.talkLyrics),
      if (ref.watch(installedCatalogSourcesProvider).isNotEmpty) ...[
        (OutsideService.deezer, 'api.deezer.com', s.talkSearch),
        (OutsideService.deezerFiles, 'dzcdn.net', s.talkDeezerFiles),
      ],
      (OutsideService.musicBrainz, 'musicbrainz.org', s.talkNames),
      (OutsideService.coverArt, 'coverartarchive.org', s.talkCovers),
      if (ref.watch(fanartAccountProvider).usesOwnKeys)
        (OutsideService.fanart, 'webservice.fanart.tv', s.talkPictures),
      if (updateCheckAvailable)
        (OutsideService.updates, 'api.github.com', s.talkVersion),
    ];

    // Octo and the update check have a switch elsewhere: it is the same one.
    bool on(OutsideService service) => switch (service) {
      OutsideService.updates => updates.automatic,
      OutsideService.octo => octo.enabled,
      _ => ref.watch(outsideServiceOnProvider(service)),
    };
    void turn(OutsideService service, bool value) => switch (service) {
      OutsideService.updates => unawaited(
        ref.read(updateCheckProvider.notifier).setAutomatic(automatic: value),
      ),
      OutsideService.octo => unawaited(
        ref.read(octoProvider.notifier).save(enabled: value, url: octo.url),
      ),
      _ => setOutsideService(ref, service, on: value),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSettingsGroup(
          children: [
            for (final (service, host, what) in entries)
              DeskSettingsRow(
                title: host,
                subtitle: what,
                trailing: _Contact(
                  when: contactLabel(s, contacts.lastOf(service), now: now),
                  trailing: service == OutsideService.server
                      ? null
                      : DeskSwitch(
                          value: on(service),
                          label: '$host, $what',
                          onChanged: (value) => turn(service, value),
                        ),
                ),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
          child: Text(
            s.privacyNearby,
            style: DeskText.caption.copyWith(
              color: AppPalette.from(context).muted,
            ),
          ),
        ),
        settingsGroupGap,
        DeskSettingsGroup(
          children: [
            DeskSettingSwitch(
              setting: AppSetting.keepJournal,
              title: s.keepJournal,
              subtitle: s.onThisComputerOnly,
            ),
            DeskSettingsRow(
              title: s.forgetPlays,
              subtitle: s.forgetPlaysHint,
              trailing: PillButton(
                label: s.forget,
                style: PillStyle.danger,
                onPressed: () => unawaited(_forget()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// When it was last spoken to, and its switch or that it is needed.
class _Contact extends StatelessWidget {
  const _Contact({required this.when, required this.trailing});

  final String when;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final style = DeskText.caption.copyWith(
      color: AppPalette.from(context).muted,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 124, child: Text(when, style: style)),
        const SizedBox(width: 14),
        SizedBox(
          width: 48,
          child: Align(
            alignment: Alignment.centerRight,
            child: trailing ?? Text(S.of(context).needed, style: style),
          ),
        ),
      ],
    );
  }
}
