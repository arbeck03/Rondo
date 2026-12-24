import 'dart:async';
import 'package:jplayer/src/presentation/desktop/pages/catalog/on_the_way.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/octo_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/fanart_keys_form.dart';
import 'package:jplayer/src/presentation/widgets/lastfm_connect_form.dart';
import 'package:jplayer/src/presentation/widgets/lidarr_connect_form.dart';
import 'package:jplayer/src/presentation/widgets/listenbrainz_connect_form.dart';

/// The services Rondo can work with, all optional. Discord is left out of
/// the desktop app.
class ConnectionsSection extends ConsumerWidget {
  const ConnectionsSection({super.key});

  static void _form(BuildContext context, Widget child) =>
      unawaited(showDeskForm<void>(context, builder: (_) => child));

  /// A dialog with a service's own settings.
  static void _manage(BuildContext context, String title, Widget child) =>
      unawaited(
        showDeskDialog<void>(
          context,
          builder: (context) => DeskDialog(
            title: title,
            width: 560,
            onClose: () => Navigator.of(context).pop(),
            actions: const [],
            child: child,
          ),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final octo = ref.watch(octoProvider);
    final listenBrainz = ref.watch(listenBrainzAccountProvider);
    final lastFm = ref.watch(lastFmAccountProvider);
    final lidarr = ref.watch(lidarrAccountProvider);
    final fanart = ref.watch(fanartAccountProvider);
    final fanartOn = ref.watch(
      settingProvider(AppSetting.fanartArtistBackgrounds),
    );
    final catalog = ref.watch(installedCatalogSourcesProvider).firstOrNull;
    final onTheWay = lidarr.isConnected
        ? ref.watch(onTheWayProvider).valueOrNull?.length ?? 0
        : 0;

    DeskSettingsRow service({
      required DeskIcons icon,
      required String name,
      required String detail,
      required bool connected,
      required VoidCallback? onPressed,
      bool problem = false,
    }) => DeskSettingsRow(
      leading: DeskRowIcon(icon),
      title: name,
      subtitle: detail,
      subtitleColor: problem ? palette.error : null,
      trailing: Semantics(
        label: name,
        child: DeskRowButton(
          label: connected ? s.manage : s.connect,
          primary: !connected,
          onPressed: onPressed,
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSettingsGroup(
          children: [
            if (octo.supported && octo.status != OctoStatus.loading)
              service(
                icon: DeskIcons.mix,
                name: 'Octo',
                detail: s.octoHint,
                connected: octo.enabled,
                onPressed: () => context.go(DeskSettingsSection.servers.path),
              ),
            if (listenBrainz.status != ListenBrainzStatus.loading)
              service(
                icon: DeskIcons.stats,
                name: 'ListenBrainz',
                detail: switch (listenBrainz.status) {
                  ListenBrainzStatus.connected => s.connectedAs(
                    listenBrainz.userName ?? '',
                  ),
                  ListenBrainzStatus.tokenRejected =>
                    listenBrainz.error ?? s.notConnected,
                  _ => s.countsWhatYouPlay,
                },
                problem:
                    listenBrainz.status == ListenBrainzStatus.tokenRejected,
                connected: listenBrainz.isConnected,
                onPressed: listenBrainz.isConnected
                    ? () => _manage(
                        context,
                        'ListenBrainz',
                        const _ListenBrainzManage(),
                      )
                    : listenBrainz.status == ListenBrainzStatus.connecting
                    ? null
                    : () => _form(context, const ListenBrainzConnectForm()),
              ),
            if (lastFm.status != LastFmStatus.loading)
              service(
                icon: DeskIcons.stats,
                name: 'Last.fm',
                detail: switch (lastFm.status) {
                  LastFmStatus.connected => s.connectedAs(
                    lastFm.userName ?? '',
                  ),
                  LastFmStatus.sessionRejected =>
                    lastFm.error ?? s.notConnected,
                  _ => s.countsWhatYouPlay,
                },
                problem: lastFm.status == LastFmStatus.sessionRejected,
                connected: lastFm.status == LastFmStatus.connected,
                onPressed: lastFm.status == LastFmStatus.connected
                    ? () => _manage(context, 'Last.fm', const _LastFmManage())
                    : lastFm.status == LastFmStatus.connecting
                    ? null
                    : () => _form(context, const LastFmConnectForm()),
              ),
            if (ref.watch(lidarrAvailableProvider) &&
                lidarr.status != LidarrStatus.loading)
              service(
                icon: DeskIcons.download,
                name: 'Lidarr',
                detail: switch (lidarr.status) {
                  LidarrStatus.connected => [
                    s.connected,
                    if (onTheWay > 0) s.countOnTheWay(onTheWay),
                  ].join(', '),
                  LidarrStatus.rejected => lidarr.error ?? s.notConnected,
                  _ => s.lidarrHint,
                },
                problem: lidarr.status == LidarrStatus.rejected,
                connected: lidarr.isConnected,
                onPressed: lidarr.isConnected
                    ? () => _manage(context, 'Lidarr', const _LidarrGroup())
                    : lidarr.status == LidarrStatus.connecting
                    ? null
                    : () => _form(context, const LidarrConnectForm()),
              ),
            if (fanart.status != FanartStatus.loading)
              service(
                icon: DeskIcons.eye,
                name: 'fanart.tv',
                detail: fanart.status == FanartStatus.rejected
                    ? fanart.error ?? s.fanartNeedsKey
                    : s.picturesOfArtists,
                problem: fanart.status == FanartStatus.rejected,
                connected: fanartOn,
                onPressed: () =>
                    _manage(context, 'fanart.tv', const _FanartManage()),
              ),
          ],
        ),
        settingsGroupGap,
        DeskSettingsGroup(
          label: s.outsideYourLibrary,
          children: [
            if (catalog != null) ...[
              DeskSettingSwitch(
                setting: AppSetting.catalogDiscovery,
                title: s.lookBeyondLibrary,
                subtitle: s.lookBeyondLibraryHint(catalog.brand.name),
              ),
              if (ref.watch(settingProvider(AppSetting.catalogDiscovery)))
                DeskSettingSwitch(
                  setting: AppSetting.catalogPreviews,
                  title: s.playPreviews,
                  subtitle: s.playPreviewsHint,
                ),
            ],
            DeskSettingSwitch(
              setting: AppSetting.lidarrHideAddButton,
              title: s.offerToGetAlbums,
              subtitle: s.offerToGetAlbumsHint,
              inverted: true,
            ),
          ],
        ),
      ],
    );
  }
}

/// The dialogs' rows sit on the dialog itself, without a card of their own.
class _Rows extends StatelessWidget {
  const _Rows({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DeskRowInset(
    inset: 0,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class _ListenBrainzManage extends ConsumerWidget {
  const _ListenBrainzManage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final account = ref.watch(listenBrainzAccountProvider);
    return _Rows(
      children: [
        DeskSettingsRow(
          title: s.connectedAs(account.userName ?? ''),
          subtitle: s.countsWhatYouPlay,
          trailing: DeskRowButton(
            label: s.disconnect,
            onPressed: () {
              unawaited(
                ref.read(listenBrainzAccountProvider.notifier).disconnect(),
              );
              Navigator.of(context).pop();
            },
          ),
        ),
        DeskSettingsRow(
          title: s.listeningStats,
          subtitle: s.listeningStatsHint,
          trailing: DeskRowButton(
            label: s.open,
            onPressed: () {
              final router = GoRouter.of(context);
              Navigator.of(context).pop();
              router.go(DeskSection.stats.path);
            },
          ),
        ),
      ],
    );
  }
}

class _LastFmManage extends ConsumerWidget {
  const _LastFmManage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final account = ref.watch(lastFmAccountProvider);
    return _Rows(
      children: [
        DeskSettingsRow(
          title: s.connectedAs(account.userName ?? ''),
          subtitle: s.countsWhatYouPlay,
          trailing: DeskRowButton(
            label: s.disconnect,
            onPressed: () {
              unawaited(ref.read(lastFmAccountProvider.notifier).disconnect());
              Navigator.of(context).pop();
            },
          ),
        ),
      ],
    );
  }
}

class _FanartManage extends ConsumerWidget {
  const _FanartManage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final fanart = ref.watch(fanartAccountProvider);
    final fanartOn = ref.watch(
      settingProvider(AppSetting.fanartArtistBackgrounds),
    );
    void form(Widget child) => ConnectionsSection._form(context, child);
    return _Rows(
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
    );
  }
}

/// Everything about the user's Lidarr, in the dialog its Manage opens.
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

    return _Rows(
      children: [
        if (connected)
          DeskSettingsRow(
            title: s.onTheWay,
            subtitle: s.onTheWayExplained,
            trailing: DeskRowButton(
              label: s.open,
              onPressed: () {
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                router.go(onTheWayPath);
              },
            ),
          ),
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
      ],
    );
  }
}
