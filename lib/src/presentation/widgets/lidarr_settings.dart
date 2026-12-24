import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/widgets/lidarr_connect_form.dart';
import 'package:jplayer/src/presentation/widgets/service_sheet.dart';

/// Lidarr: signing in, and once connected where its albums go.
class LidarrSheet extends ConsumerWidget {
  const LidarrSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final account = ref.watch(lidarrAccountProvider);
    if (!account.isConnected) {
      return ServiceSheet(
        title: s.connectService('Lidarr'),
        text: s.lidarrText,
        children: const [
          ServiceFields(children: [LidarrConnectForm()]),
        ],
      );
    }
    return ServiceSheet(
      title: 'Lidarr',
      children: [
        ServiceFields(
          children: [
            ServiceOutcome(
              [account.url, ?account.version].join(', '),
            ),
          ],
        ),
        const _Placement(),
        SettingCheckbox(
          setting: AppSetting.lidarrSearchOnAdd,
          label: s.lidarrSearchNow,
        ),
        const LidarrButtonSwitch(),
        const SizedBox(height: 14),
        ServiceFields(
          children: [
            SecondaryButton(
              label: s.disconnect,
              expand: true,
              onPressed: () => unawaited(
                ref.read(lidarrAccountProvider.notifier).disconnect(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Whether music that isn't in the library offers to get it.
class LidarrButtonSwitch extends StatelessWidget {
  const LidarrButtonSwitch({super.key});

  @override
  Widget build(BuildContext context) => SettingCheckbox(
    setting: AppSetting.lidarrHideAddButton,
    label: S.of(context).lidarrShowGet,
    inverted: true,
  );
}

class _Placement extends ConsumerWidget {
  const _Placement();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return switch (ref.watch(lidarrOptionsProvider)) {
      AsyncData(value: final options?) => _choices(s, ref, options),
      AsyncError() => SettingNote(s.lidarrReadFailed),
      _ => SettingNote(s.lidarrReading),
    };
  }

  Widget _choices(S s, WidgetRef ref, LidarrOptions options) {
    final settings = ref.watch(appSettingsProvider.notifier);
    final placement = ref.watch(lidarrPlacementProvider).valueOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingDropdown<String>(
          label: s.lidarrFolder,
          value: placement?.rootFolder.path ?? '',
          options: {
            for (final folder in options.rootFolders) folder.path: folder.label,
          },
          onChanged: (path) =>
              settings.setValue(AppSetting.lidarrRootFolder, path),
        ),
        SettingDropdown<int>(
          label: s.lidarrQuality,
          value: placement?.qualityProfile?.id ?? 0,
          options: {
            for (final profile in options.qualityProfiles)
              profile.id: profile.name,
          },
          onChanged: (id) =>
              settings.setValue(AppSetting.lidarrQualityProfile, '$id'),
        ),
        SettingDropdown<int>(
          label: s.lidarrMetadata,
          value: placement?.metadataProfile?.id ?? 0,
          options: {
            for (final profile in options.metadataProfiles)
              profile.id: profile.name,
          },
          onChanged: (id) =>
              settings.setValue(AppSetting.lidarrMetadataProfile, '$id'),
        ),
      ],
    );
  }
}
