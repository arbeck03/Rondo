import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

class IntegrationsSettings extends ConsumerWidget {
  const IntegrationsSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      const SettingsGroupHeader('ListenBrainz'),
      const ListenBrainzSettings(),
      if (ref.watch(listenBrainzAccountProvider).isConnected)
        SettingsTile(
          title: 'Listening stats',
          subtitle: 'Top artists, albums and songs from ListenBrainz',
          onTap: () => context.goNamed(branchAwareName(context, Routes.stats)),
        ),
      const SettingsGroupHeader('Last.fm'),
      const LastFmSettings(),
      const SettingsGroupHeader('fanart.tv'),
      const SettingCheckbox(
        setting: AppSetting.fanartArtistBackgrounds,
        label: 'Show fanart.tv backgrounds on artist pages',
      ),
      if (ref.watch(settingProvider(AppSetting.fanartArtistBackgrounds)))
        const FanartSettings(),
      if (ref.watch(lidarrAvailableProvider)) ...[
        const SettingsGroupHeader('Lidarr'),
        const LidarrSettings(),
        const SettingCheckbox(
          setting: AppSetting.lidarrHideAddButton,
          label: 'Hide "Add to Lidarr"',
        ),
      ],
      if (ref.watch(installedCatalogSourcesProvider).firstOrNull
          case final catalog?) ...[
        const SettingsGroupHeader('Discover'),
        SettingCheckbox(
          setting: AppSetting.catalogDiscovery,
          label: 'Discover music on ${catalog.brand.name}',
        ),
        SettingNote(catalog.brand.description),
        if (ref.watch(settingProvider(AppSetting.catalogDiscovery))) ...[
          const SettingCheckbox(
            setting: AppSetting.catalogPreviews,
            label: 'Play 30-second previews',
          ),
          const SettingNote(
            'Previews stream from Deezer, which sees which track you '
            'preview.',
          ),
        ],
      ],
    ],
  );
}
