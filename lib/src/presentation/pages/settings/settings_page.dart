import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/storage_use_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/queue_cache_page.dart';
import 'package:jplayer/src/presentation/pages/settings/about_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/home_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/connections_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/look_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/privacy_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/quality_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/servers_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_section.dart';
import 'package:jplayer/src/presentation/pages/settings/sound_settings.dart';
import 'package:jplayer/src/presentation/pages/settings/storage_settings.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

export 'settings_section.dart';

Widget settingsSectionBody(SettingsSection section) => switch (section) {
  SettingsSection.servers => const ServersSettings(),
  SettingsSection.sound => const SoundSettings(),
  SettingsSection.quality => const QualitySettings(),
  SettingsSection.storage => const StorageSettings(),
  SettingsSection.look => const LookSettings(),
  SettingsSection.home => const HomeSettings(),
  SettingsSection.connections => const ConnectionsSettings(),
  SettingsSection.privacy => const PrivacySettings(),
  SettingsSection.about => const AboutSettings(),
};

/// What the search on the settings page finds, by the names on the pages.
List<(String, SettingsSection)> settingsIndex(S s) => [
  for (final section in SettingsSection.values) (section.title(s), section),
  for (final (section, names) in [
    (
      SettingsSection.servers,
      [
        s.homeAddress,
        s.awayFromHome,
        s.addAServer,
        s.logout,
        s.continueElsewhere,
        s.keepLikes,
      ],
    ),
    (
      SettingsSection.sound,
      [
        s.evenOutVolume,
        s.infinitePlayback,
        s.learnFromListening,
        s.yourTaste,
        s.lyricsSettings,
        s.findMissingLyrics,
        s.keepScreenOn,
        s.landscapeMotion,
      ],
    ),
    (
      SettingsSection.quality,
      [
        s.wifi,
        s.mobileData,
        s.savedSongs,
        s.nextSongsReady,
        s.showQualityOnPlayer,
        s.savedPlaylistsOnMobile,
        s.lookForNewMusic,
        s.refreshNow,
      ],
    ),
    (
      SettingsSection.storage,
      [
        s.savedByYou,
        s.recentListening,
        s.covers,
        s.clearRecentListening,
        s.clearCovers,
        s.neverMoreThan,
      ],
    ),
    (
      SettingsSection.look,
      [
        s.coloursFromCover,
        s.letters,
        if (kIsWeb || !Platform.isIOS) s.launcherIcon,
        s.letCoversMove,
        s.startOn,
        s.libraryOpensOn,
        s.glowAroundPlaying,
        s.tintAlbums,
        s.showMyRatings,
        s.lettersBesideLists,
      ],
    ),
    (
      SettingsSection.connections,
      [
        'Octo',
        'Lidarr',
        'ListenBrainz',
        'Last.fm',
        'fanart.tv',
      ],
    ),
  ])
    for (final name in names) (name, section),
];

/// What a section says under its name.
String _summary(BuildContext context, WidgetRef ref, SettingsSection section) {
  final s = S.of(context);
  switch (section) {
    case SettingsSection.servers:
      return s.serversNote;
    case SettingsSection.sound:
      return s.soundSummary;
    case SettingsSection.quality:
      final wifi = streamQualityLabel(s, ref.watch(streamQualityWifiProvider));
      final mobile = streamQualityLabel(
        s,
        ref.watch(streamQualityCellularProvider),
      );
      return wifi == mobile
          ? s.qualitySame(wifi)
          : s.qualityHomeAway(wifi, mobile);
    case SettingsSection.storage:
      final use = ref.watch(storageUseProvider).valueOrNull;
      return use == null
          ? ''
          : s.onThisPhoneSize(QueueCachePage.formatBytes(use.total));
    case SettingsSection.look:
      return s.lookSummary(
        AppPalette.of(ref.watch(colorThemeProvider)).name,
        appFontName(ref.watch(appFontProvider)),
      );
    case SettingsSection.home:
      return s.homeSummary;
    case SettingsSection.connections:
      return s.connectionsSummary;
    case SettingsSection.privacy:
      return s.privacySummary;
    case SettingsSection.about:
      return s.versionNumber(appInfo.version);
  }
}

/// `Settings`.
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  SettingsSection _selected = SettingsSection.servers;
  final _query = TextEditingController();
  bool _searching = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _toggleSearch() => setState(() {
    _searching = !_searching;
    _query.clear();
  });

  void _open(SettingsSection section, {required bool pane}) {
    if (pane) {
      setState(() => _selected = section);
      return;
    }
    context.pushNamed(
      Routes.settingsSection.name,
      pathParameters: {'section': section.name},
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final mobile = DeviceType.fromScreenSize(
      MediaQuery.sizeOf(context),
    ).isMobile;
    if (!TabletLayout.of(context) && mobile) {
      return Scaffold(
        backgroundColor: p.background,
        body: SafeArea(bottom: false, child: _list(pane: false)),
      );
    }
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: p.background,
      body: TabletTwoPane(
        side: Padding(
          padding: EdgeInsets.only(top: top),
          child: _list(pane: true),
        ),
        content: SingleChildScrollView(
          key: ValueKey(_selected),
          padding: EdgeInsets.fromLTRB(16, 24 + top, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_selected.pageTitle(S.of(context)) case final title?)
                PageTitle(title, subtitle: _selected.note(S.of(context))),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: settingsSectionBody(_selected),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list({required bool pane}) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final canLeave = ModalRoute.of(context)?.canPop ?? false;
    final query = _query.text.trim().toLowerCase();
    final search = RondoIconButton(
      icon: _searching ? RondoIcons.close : RondoIcons.search,
      label: _searching ? s.clearSearch : s.searchSettings,
      color: p.text,
      onPressed: _toggleSearch,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canLeave)
          BackHeader(actions: [search])
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: search,
            ),
          ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              pane ? 12 : 0,
              0,
              pane ? 12 : 0,
              pane ? 24 : barInset(context),
            ),
            children: [
              PageTitle(s.settings),
              if (_searching)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: RondoTextField(
                    label: s.searchSettings,
                    controller: _query,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              if (query.isEmpty) ...[
                _ServerCard(
                  onTap: () => _open(SettingsSection.servers, pane: pane),
                ),
                for (final section in SettingsSection.values)
                  if (section != SettingsSection.servers)
                    SettingsTile(
                      icon: section.icon,
                      title: section.title(s),
                      subtitle: _summary(context, ref, section),
                      highlighted: pane && section == _selected,
                      onTap: () => _open(section, pane: pane),
                    ),
                SettingsTile(
                  icon: RondoIcons.checkCircle,
                  title: s.checkUp,
                  subtitle: s.checkUpSummary,
                  onTap: () => context.pushNamed(Routes.health.name),
                ),
              ] else
                ..._found(s, query, pane: pane),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _found(S s, String query, {required bool pane}) {
    final found = [
      for (final (name, section) in settingsIndex(s))
        if (name.toLowerCase().contains(query)) (name, section),
    ];
    final checkUp = s.checkUp.toLowerCase().contains(query);
    return [
      if (checkUp)
        SettingsTile(
          title: s.checkUp,
          onTap: () => context.pushNamed(Routes.health.name),
        ),
      if (found.isEmpty && !checkUp)
        Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            s.nothingInSettings(_query.text.trim()),
            style: RondoText.body.copyWith(
              color: AppPalette.from(context).muted,
            ),
          ),
        ),
      for (final (name, section) in found)
        SettingsTile(
          title: name,
          subtitle: name == section.title(s) ? null : section.title(s),
          onTap: () => _open(section, pane: pane),
        ),
    ];
  }
}

/// The server in use and how it answers, at the top of the settings.
class _ServerCard extends ConsumerWidget {
  const _ServerCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final activeId = ref.watch(currentServerIdProvider);
    final account = ref
        .watch(accountsProvider)
        .where((account) => account.serverId == activeId)
        .firstOrNull;
    final connection = ref.watch(serverConnectionProvider);
    final took = ref.watch(serverAnswerTimeProvider)?.inMilliseconds;
    final online = connection != ServerConnection.offline;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Material(
        color: p.surface,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              spacing: 16,
              children: [
                ProgressRing(
                  value: online ? 1 : 0,
                  color: p.accent,
                  size: 52,
                  child: RondoIcon(RondoIcons.server, size: 20, color: p.text),
                ),
                Expanded(
                  child: TitleLines(
                    title: account?.displayName ?? s.servers,
                    subtitle: switch (connection) {
                      ServerConnection.offline => s.noAnswerNow,
                      ServerConnection.tunnel => s.throughTunnel,
                      ServerConnection.direct =>
                        took == null ? s.atHome : s.atHomeAnswers(took),
                      ServerConnection.remote =>
                        took == null ? s.awayFromHome : s.awayAnswers(took),
                    },
                    titleStyle: RondoText.rowTitle.copyWith(fontSize: 17),
                    titleLines: 2,
                    subtitleLines: 2,
                  ),
                ),
                RondoIcon(RondoIcons.chevronRight, size: 18, color: p.chevron),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SettingsSectionPage extends StatelessWidget {
  const SettingsSectionPage({required this.section, super.key});

  final SettingsSection section;

  @override
  Widget build(BuildContext context) => SettingsFrame(
    title: section.pageTitle(S.of(context)),
    subtitle: section.note(S.of(context)),
    child: settingsSectionBody(section),
  );
}

/// A page under Settings: back arrow, large title, [child] below.
class SettingsFrame extends StatelessWidget {
  const SettingsFrame({
    required this.title,
    required this.child,
    this.subtitle,
    super.key,
  });

  final String? title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppPalette.from(context).background,
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          const BackHeader(),
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (title case final title?)
                            PageTitle(title, subtitle: subtitle),
                          child,
                        ],
                      ),
                    ),
                  ),
                ),
                const SliverBarInset(),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
