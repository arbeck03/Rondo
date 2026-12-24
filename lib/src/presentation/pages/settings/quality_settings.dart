import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/providers/network_type_provider.dart';

String streamQualityLabel(S s, StreamQuality quality) => switch (quality) {
  StreamQuality.original => s.qualityOriginal,
  StreamQuality.kbps320 => s.qualityExcellent,
  StreamQuality.kbps256 => s.qualityGreat,
  StreamQuality.kbps192 => s.qualityVeryGood,
  StreamQuality.kbps128 => s.qualityGood,
  StreamQuality.kbps96 => s.qualityFair,
  StreamQuality.kbps64 => s.qualityTight,
};

const _kbps = {
  StreamQuality.kbps320: 320,
  StreamQuality.kbps256: 256,
  StreamQuality.kbps192: 192,
  StreamQuality.kbps128: 128,
  StreamQuality.kbps96: 96,
  StreamQuality.kbps64: 64,
};

/// The rate and what an hour of it takes.
String streamQualityText(S s, StreamQuality quality) {
  final rate = _kbps[quality];
  if (rate == null) return s.qualityOriginalText;
  return s.qualityRate('$rate', '${(rate * 3600 / 8 / 1000).round()}');
}

enum _Where { wifi, mobile, saved }

/// `Quality`.
class QualitySettings extends ConsumerStatefulWidget {
  const QualitySettings({super.key});

  @override
  ConsumerState<QualitySettings> createState() => _QualitySettingsState();
}

class _QualitySettingsState extends ConsumerState<QualitySettings> {
  /// What "Get the next songs ready" keeps when it is switched on.
  static const _firstLimit = ForwardCacheLimit.gb2;

  _Where _where = _Where.wifi;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final settings = ref.read(appSettingsProvider.notifier);
    final (setting, provider) = switch (_where) {
      _Where.wifi => (AppSetting.streamQualityWifi, streamQualityWifiProvider),
      _Where.mobile => (
        AppSetting.streamQualityCellular,
        streamQualityCellularProvider,
      ),
      _Where.saved => (AppSetting.downloadQuality, downloadQualityProvider),
    };
    final selected = ref.watch(provider);
    final ahead = ref.watch(forwardCacheLimitProvider).isEnabled;
    final window = ref.watch(forwardCacheWindowProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SegmentedControl<_Where>(
            values: [
              _Where.wifi,
              if (ref.watch(deviceHasCellularProvider)) _Where.mobile,
              _Where.saved,
            ],
            selected: _where,
            labelOf: (where) => switch (where) {
              _Where.wifi => s.wifi,
              _Where.mobile => s.mobileData,
              _Where.saved => s.savedSongs,
            },
            onSelected: (where) => setState(() => _where = where),
          ),
        ),
        const SizedBox(height: 8),
        for (final quality in StreamQuality.values)
          RadioRow(
            label: streamQualityLabel(s, quality),
            subtitle: streamQualityText(s, quality),
            selected: quality == selected,
            onTap: () => settings.setValue(setting, quality.name),
          ),
        SettingNote(
          _where == _Where.saved ? s.convertsBeforeSaving : s.convertsOnTheFly,
        ),
        const SheetDivider(),
        SettingsSwitch(
          title: s.nextSongsReady,
          subtitle: s.nextSongsReadyText(window.minutes),
          value: ahead,
          onChanged: (on) => settings.setValue(
            AppSetting.forwardCacheLimit,
            (on ? _firstLimit : ForwardCacheLimit.off).name,
          ),
        ),
        if (ahead)
          SettingsEnumDropdown<ForwardCacheWindow>(
            label: s.howFarAhead,
            setting: AppSetting.forwardCacheWindow,
            value: forwardCacheWindowProvider,
            options: {
              for (final window in ForwardCacheWindow.values)
                window: s.minutesLong(window.minutes),
            },
          ),
        SettingCheckbox(
          setting: AppSetting.playerQuality,
          label: s.showQualityOnPlayer,
        ),
        if (ref.watch(deviceHasCellularProvider))
          SettingCheckbox(
            setting: AppSetting.downloadSyncOnCellular,
            label: s.savedPlaylistsOnMobile,
            note: s.savedPlaylistsOnMobileText,
          ),
        SettingsEnumDropdown<ContentUpdateInterval>(
          label: s.lookForNewMusic,
          setting: AppSetting.contentUpdateInterval,
          value: contentUpdateIntervalProvider,
          options: {
            ContentUpdateInterval.min1: s.everyMinute,
            ContentUpdateInterval.min5: s.everyMinutes(5),
            ContentUpdateInterval.min15: s.everyMinutes(15),
            ContentUpdateInterval.min30: s.everyMinutes(30),
            ContentUpdateInterval.never: s.never,
          },
        ),
        SheetRow(
          icon: RondoIcons.refresh,
          label: s.refreshNow,
          onTap: () {
            ref.refreshHomeSections();
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(s.homeRefreshed)));
          },
        ),
      ],
    );
  }
}
