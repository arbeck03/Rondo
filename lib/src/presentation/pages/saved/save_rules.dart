import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/queue_cache_page.dart';
import 'package:jplayer/src/presentation/pages/settings/quality_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_section.dart';
import 'package:jplayer/src/providers/network_type_provider.dart';

/// `SaveRules`: what is saved without asking, and how much.
Future<void> showSaveRules(BuildContext context) =>
    showRondoSheet<void>(context, builder: (_) => const _SaveRules());

class _SaveRules extends ConsumerWidget {
  const _SaveRules();

  /// What recent listening may take when it is switched on here.
  static const _firstLimit = ForwardCacheLimit.gb2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final settings = ref.read(appSettingsProvider.notifier);
    final recent = ref.watch(forwardCacheLimitProvider);
    bool on(AppSetting setting) => ref.watch(settingProvider(setting));
    String size(int bytes) => QueueCachePage.formatBytes(bytes);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(s.saveWithoutAsking),
        SettingsSwitch(
          title: s.newFavourites,
          subtitle: s.newFavouritesText,
          value: on(AppSetting.saveFavourites),
          onChanged: (value) =>
              settings.setEnabled(AppSetting.saveFavourites, value: value),
        ),
        SettingsSwitch(
          title: s.packMiddle,
          subtitle: s.middleText,
          value: on(AppSetting.saveMiddle),
          onChanged: (value) =>
              settings.setEnabled(AppSetting.saveMiddle, value: value),
        ),
        SettingsSwitch(
          title: s.keepRecentListening,
          subtitle: recent.isEnabled
              ? s.recentUpTo(size(recent.bytes))
              : s.recentOff,
          value: recent.isEnabled,
          onChanged: (value) => settings.setValue(
            AppSetting.forwardCacheLimit,
            (value ? _firstLimit : ForwardCacheLimit.off).name,
          ),
        ),
        const SheetDivider(),
        if (ref.watch(deviceHasCellularProvider))
          SettingsSwitch(
            title: s.onlyOnWifi,
            value: !on(AppSetting.downloadSyncOnCellular),
            onChanged: (value) => settings.setEnabled(
              AppSetting.downloadSyncOnCellular,
              value: !value,
            ),
          ),
        SettingsTile(
          title: s.quality,
          value: streamQualityLabel(s, ref.watch(downloadQualityProvider)),
          onTap: () {
            final router = GoRouter.of(context);
            Navigator.of(context).pop();
            unawaited(
              router.pushNamed(
                Routes.settingsSection.name,
                pathParameters: {'section': SettingsSection.quality.name},
              ),
            );
          },
        ),
        const SaveLimitRow(),
      ],
    );
  }
}

/// "Never use more than", here and in Settings, Storage.
class SaveLimitRow extends StatelessWidget {
  const SaveLimitRow({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SettingsEnumDropdown<SaveLimit>(
      label: s.neverMoreThan,
      setting: AppSetting.saveLimit,
      value: saveLimitProvider,
      options: {
        for (final limit in SaveLimit.values)
          limit: limit.isSet ? '${limit.gigabytes} GB' : s.noLimit,
      },
    );
  }
}
