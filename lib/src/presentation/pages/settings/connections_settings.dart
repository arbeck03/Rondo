import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/providers/on_the_way_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/settings/cut_off.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

/// `Integrations`.
class ConnectionsSettings extends ConsumerWidget {
  const ConnectionsSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final octo = ref.watch(octoProvider);
    final listenBrainz = ref.watch(listenBrainzAccountProvider);
    final lastFm = ref.watch(lastFmAccountProvider);
    final lidarr = ref.watch(lidarrAccountProvider);
    final fanart = ref.watch(fanartAccountProvider);
    final coming = ref.watch(
      onTheWayProvider.select(
        (list) => list.requests
            .where((album) => album.stage != WayStage.arrived)
            .length,
      ),
    );
    final pictures = ref.watch(
      settingProvider(AppSetting.fanartArtistBackgrounds),
    );
    void open(Widget sheet) => unawaited(ServiceSheet.show(context, sheet));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CutOffNotice(),
        if (octo.supported)
          _Service(
            icon: RondoIcons.plug,
            name: 'Octo',
            text: octo.status == OctoStatus.needsPassword
                ? s.needsAttention
                : s.playsWhatYouDontOwn,
            isOn: octo.isReady,
            isTrouble: octo.status == OctoStatus.needsPassword,
            onTap: () => open(const OctoSheet()),
          ),
        _Service(
          icon: RondoIcons.share,
          name: 'Share links',
          text: ref.watch(shareUrlProvider).isEmpty
              ? 'Play an album in any browser, from your server'
              : Uri.tryParse(ref.watch(shareUrlProvider))?.host ?? s.connected,
          isOn: ref.watch(shareUrlProvider).isNotEmpty,
          onTap: () => open(const ShareSheet()),
        ),
        _Service(
          icon: RondoIcons.chart,
          name: 'ListenBrainz',
          text: listenBrainz.isConnected
              ? s.connectedAs(listenBrainz.userName ?? '')
              : listenBrainz.status == ListenBrainzStatus.tokenRejected
              ? s.needsAttention
              : s.countsWhatYouPlay,
          isOn: listenBrainz.isConnected,
          isTrouble: listenBrainz.status == ListenBrainzStatus.tokenRejected,
          onTap: () => open(const ListenBrainzSheet()),
        ),
        _Service(
          icon: RondoIcons.mix,
          name: 'Last.fm',
          text: lastFm.isConnected
              ? s.connectedAs(lastFm.userName ?? '')
              : lastFm.status == LastFmStatus.sessionRejected
              ? s.needsAttention
              : s.countsWhatYouPlay,
          isOn: lastFm.isConnected,
          isTrouble: lastFm.status == LastFmStatus.sessionRejected,
          onTap: () => open(const LastFmSheet()),
        ),
        if (ref.watch(lidarrAvailableProvider))
          _Service(
            icon: RondoIcons.download,
            name: 'Lidarr',
            text: lidarr.isConnected
                ? coming == 0
                      ? s.connected
                      : s.connectedOnTheWay(coming)
                : lidarr.status == LidarrStatus.rejected
                ? s.needsAttention
                : s.findsAlbumsYouWant,
            isOn: lidarr.isConnected,
            isTrouble: lidarr.status == LidarrStatus.rejected,
            onTap: () => open(const LidarrSheet()),
          ),
        _Service(
          icon: RondoIcons.image,
          name: 'fanart.tv',
          text: fanart.usesOwnKeys ? s.yourOwnKey : s.picturesOfArtists,
          isOn: fanart.usesOwnKeys && pictures,
          onTap: () => open(const FanartSheet()),
        ),
        const SheetDivider(),
        if (listenBrainz.isConnected)
          SettingsTile(
            title: s.listeningStats,
            subtitle: s.listeningStatsText,
            onTap: () => unawaited(
              context.pushNamed(branchAwareName(context, Routes.stats)),
            ),
          ),
        if (ref.watch(installedCatalogSourcesProvider).isNotEmpty) ...[
          SettingCheckbox(
            setting: AppSetting.catalogDiscovery,
            label: s.lookBeyond,
            note: s.lookBeyondText,
          ),
          if (ref.watch(settingProvider(AppSetting.catalogDiscovery)))
            SettingCheckbox(
              setting: AppSetting.catalogPreviews,
              label: s.playPreviews,
              note: s.streamsFromDeezer,
            ),
        ],
        SettingCheckbox(
          setting: AppSetting.lrclibLyrics,
          label: s.findMissingLyrics,
          note: s.asksLrclib,
        ),
        // Reachable without a Lidarr too: its buttons lead to connecting one.
        if (ref.watch(lidarrAvailableProvider) && !lidarr.isConnected)
          const LidarrButtonSwitch(),
      ],
    );
  }
}

class _Service extends StatelessWidget {
  const _Service({
    required this.icon,
    required this.name,
    required this.text,
    required this.isOn,
    required this.onTap,
    this.isTrouble = false,
  });

  final RondoIcons icon;
  final String name;
  final String text;
  final bool isOn;
  final bool isTrouble;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 80),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          spacing: 14,
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: RondoIcon(
                isTrouble ? RondoIcons.warning : icon,
                size: 21,
                color: isTrouble
                    ? p.error
                    : isOn
                    ? p.accent
                    : p.text,
              ),
            ),
            Expanded(
              child: TitleLines(
                title: name,
                subtitle: text,
                titleLines: 2,
                subtitleLines: 3,
              ),
            ),
            SecondaryButton(
              label: isOn || isTrouble ? s.manage : s.connect,
              height: 48,
              onPressed: onTap,
            ),
          ],
        ),
      ),
    );
  }
}
