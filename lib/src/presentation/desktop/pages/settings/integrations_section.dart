import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/fanart_keys_form.dart';
import 'package:jplayer/src/presentation/widgets/lastfm_connect_form.dart';
import 'package:jplayer/src/presentation/widgets/lidarr_connect_form.dart';
import 'package:jplayer/src/presentation/widgets/listenbrainz_connect_form.dart';

/// `D-SetIntegrations`: scrobbling, fanart.tv, Lidarr and Discover. Discord
/// is left out of the desktop app.
class IntegrationsSection extends ConsumerWidget {
  const IntegrationsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final listenBrainz = ref.watch(listenBrainzAccountProvider);
    final lastFm = ref.watch(lastFmAccountProvider);
    final fanartOn = ref.watch(
      settingProvider(AppSetting.fanartArtistBackgrounds),
    );
    final fanart = ref.watch(fanartAccountProvider);
    final lidarrAvailable = ref.watch(lidarrAvailableProvider);
    final catalog = ref.watch(installedCatalogSourcesProvider).firstOrNull;

    void form(Widget child) =>
        unawaited(showDeskForm<void>(context, builder: (_) => child));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSettingsGroup(
          label: s.scrobbling,
          children: [
            if (listenBrainz.status != ListenBrainzStatus.loading)
              DeskSettingsRow(
                title: 'ListenBrainz',
                subtitle: switch (listenBrainz.status) {
                  ListenBrainzStatus.connected => s.connectedAs(
                    listenBrainz.userName ?? '',
                  ),
                  ListenBrainzStatus.tokenRejected =>
                    listenBrainz.error ?? s.notConnected,
                  _ => s.notConnected,
                },
                subtitleColor:
                    listenBrainz.status == ListenBrainzStatus.tokenRejected
                    ? palette.error
                    : null,
                trailing: listenBrainz.isConnected
                    ? DeskRowButton(
                        label: s.disconnect,
                        onPressed: () => unawaited(
                          ref
                              .read(listenBrainzAccountProvider.notifier)
                              .disconnect(),
                        ),
                      )
                    : DeskRowButton(
                        label: s.connect,
                        onPressed:
                            listenBrainz.status == ListenBrainzStatus.connecting
                            ? null
                            : () => form(const ListenBrainzConnectForm()),
                      ),
              ),
            if (listenBrainz.isConnected)
              DeskSettingsRow(
                title: s.listeningStats,
                subtitle: s.listeningStatsHint,
                trailing: DeskRowButton(
                  label: s.open,
                  onPressed: () => context.go(DeskSection.stats.path),
                ),
              ),
            if (lastFm.status != LastFmStatus.loading)
              DeskSettingsRow(
                title: 'Last.fm',
                subtitle: switch (lastFm.status) {
                  LastFmStatus.connected => s.connectedAs(
                    lastFm.userName ?? '',
                  ),
                  LastFmStatus.sessionRejected =>
                    lastFm.error ?? s.notConnected,
                  _ => s.notConnected,
                },
                subtitleColor: lastFm.status == LastFmStatus.sessionRejected
                    ? palette.error
                    : null,
                trailing: lastFm.status == LastFmStatus.connected
                    ? DeskRowButton(
                        label: s.disconnect,
                        onPressed: () => unawaited(
                          ref.read(lastFmAccountProvider.notifier).disconnect(),
                        ),
                      )
                    : DeskRowButton(
                        label: s.connect,
                        onPressed: lastFm.status == LastFmStatus.connecting
                            ? null
                            : () => form(const LastFmConnectForm()),
                      ),
              ),
          ],
        ),
        settingsGroupGap,
        DeskSettingsGroup(
          label: 'fanart.tv',
          children: [
            DeskSettingSwitch(
              setting: AppSetting.fanartArtistBackgrounds,
              title: s.fanartBackgrounds,
            ),
            if (fanartOn && fanart.status != FanartStatus.loading)
              DeskSettingsRow(
                title: s.fanartKeys,
                subtitle: switch (fanart.status) {
                  FanartStatus.ownKeys => s.usingYourFanartKey,
                  FanartStatus.rejected => fanart.error ?? s.fanartNeedsKey,
                  _ => s.fanartNeedsKey,
                },
                subtitleColor: fanart.status == FanartStatus.rejected
                    ? palette.error
                    : null,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    DeskRowButton(
                      label: fanart.status == FanartStatus.ownKeys
                          ? s.change
                          : s.useYourOwnKeys,
                      onPressed: fanart.status == FanartStatus.checking
                          ? null
                          : () => form(const FanartKeysForm()),
                    ),
                    if (fanart.status == FanartStatus.ownKeys)
                      DeskRowButton(
                        label: s.removeKeys,
                        onPressed: () => unawaited(
                          ref.read(fanartAccountProvider.notifier).forgetKeys(),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
        if (lidarrAvailable) ...[
          settingsGroupGap,
          const _LidarrGroup(),
        ],
        if (catalog != null) ...[
          settingsGroupGap,
          DeskSettingsGroup(
            label: s.discover,
            children: [
              DeskSettingSwitch(
                setting: AppSetting.catalogDiscovery,
                title: s.discoverMusicOn(catalog.brand.name),
                subtitle: catalog.brand.description,
              ),
              if (ref.watch(settingProvider(AppSetting.catalogDiscovery)))
                DeskSettingSwitch(
                  setting: AppSetting.catalogPreviews,
                  title: s.playPreviews,
                  subtitle: s.playPreviewsHint,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _LidarrGroup extends ConsumerWidget {
  const _LidarrGroup();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final account = ref.watch(lidarrAccountProvider);
    final settings = ref.read(appSettingsProvider.notifier);
    final connected = account.status == LidarrStatus.connected;
    final options = connected ? ref.watch(lidarrOptionsProvider) : null;
    final placement = connected
        ? ref.watch(lidarrPlacementProvider).valueOrNull
        : null;

    Widget choice<T>(
      String title,
      T value,
      Map<T, String> options,
      ValueChanged<T> onChanged,
    ) => DeskSettingsRow(
      title: title,
      trailing: DeskChoice<T>(
        label: title,
        value: value,
        options: options,
        width: 200,
        onChanged: onChanged,
      ),
    );

    return DeskSettingsGroup(
      label: 'Lidarr',
      children: [
        if (account.status != LidarrStatus.loading)
          DeskSettingsRow(
            title: 'Lidarr',
            subtitle: switch (account.status) {
              LidarrStatus.connected =>
                account.version == null
                    ? account.url
                    : '${account.url} (v${account.version})',
              LidarrStatus.rejected => account.error ?? s.notConnected,
              _ => s.notConnected,
            },
            subtitleColor: account.status == LidarrStatus.rejected
                ? palette.error
                : null,
            trailing: connected
                ? DeskRowButton(
                    label: s.disconnect,
                    onPressed: () => unawaited(
                      ref.read(lidarrAccountProvider.notifier).disconnect(),
                    ),
                  )
                : DeskRowButton(
                    label: s.connect,
                    onPressed: account.status == LidarrStatus.connecting
                        ? null
                        : () => unawaited(
                            showDeskForm<void>(
                              context,
                              builder: (_) => const LidarrConnectForm(),
                            ),
                          ),
                  ),
          ),
        if (connected) ...[
          DeskSettingSwitch(
            setting: AppSetting.lidarrSearchOnAdd,
            title: s.lidarrSearchOnAdd,
          ),
          ...switch (options) {
            AsyncData(value: final options?) => [
              choice<String>(
                s.rootFolder,
                placement?.rootFolder.path ?? '',
                {for (final f in options.rootFolders) f.path: f.label},
                (value) =>
                    settings.setValue(AppSetting.lidarrRootFolder, value),
              ),
              choice<int>(
                s.qualityProfile,
                placement?.qualityProfile?.id ?? 0,
                {for (final p in options.qualityProfiles) p.id: p.name},
                (value) => settings.setValue(
                  AppSetting.lidarrQualityProfile,
                  '$value',
                ),
              ),
              choice<String>(
                s.newArtistsMonitor,
                settings.valueOf(AppSetting.lidarrArtistMonitor),
                {
                  'all': s.monitorAllAlbums,
                  'future': s.monitorFutureAlbums,
                  'none': s.monitorNothing,
                },
                (value) =>
                    settings.setValue(AppSetting.lidarrArtistMonitor, value),
              ),
              choice<int>(
                s.metadataProfile,
                placement?.metadataProfile?.id ?? 0,
                {for (final p in options.metadataProfiles) p.id: p.name},
                (value) => settings.setValue(
                  AppSetting.lidarrMetadataProfile,
                  '$value',
                ),
              ),
            ],
            AsyncError(:final error) => [
              DeskSettingsRow(
                title: s.couldNotReadLidarr,
                subtitle: '$error',
                subtitleColor: palette.error,
              ),
            ],
            _ => [DeskSettingsRow(title: s.readingLidarr)],
          },
        ],
        DeskSettingSwitch(
          setting: AppSetting.lidarrHideAddButton,
          title: s.hideAddToLidarr,
        ),
      ],
    );
  }
}
