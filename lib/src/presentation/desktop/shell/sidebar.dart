import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/brand.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/desktop/shell/server_switcher.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

class DeskSidebar extends ConsumerWidget {
  const DeskSidebar({
    required this.location,
    required this.onNavigate,
    super.key,
  });

  /// The current path.
  final String location;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final downloading = ref.watch(
      downloadActivityProvider.select((a) => a.collections.length),
    );
    final location = sidebarLocation(this.location);
    bool within(String root) =>
        location == root || location.startsWith('$root/');

    return Container(
      width: DeskMetrics.sidebarWidth,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
      decoration: BoxDecoration(
        color: palette.background,
        border: Border(right: BorderSide(color: palette.divider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 40,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                spacing: 10,
                children: [
                  RondoMark(size: 26, color: palette.accent),
                  Text(
                    'Rondo',
                    style: DeskText.sectionTitle.copyWith(color: palette.text),
                  ),
                ],
              ),
            ),
          ),
          const _ServerCard(),
          // The middle scrolls, so a short window never hides the pins.
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (final section in DeskSection.values) ...[
                  _NavRow(
                    label: section.label(s),
                    icon: section.icon,
                    selected:
                        section != DeskSection.browse && within(section.root),
                    open: within(section.root),
                    badge: section == DeskSection.downloads && downloading > 0
                        ? '$downloading'
                        : null,
                    onPressed: () => onNavigate(
                      section == DeskSection.browse
                          ? browsePath(ref)
                          : section.path,
                    ),
                  ),
                  if (section == DeskSection.browse && within(section.root))
                    for (final view in DeskBrowse.values)
                      _SubRow(
                        label: view.label(s),
                        selected: within(view.path),
                        onPressed: () => onNavigate(view.path),
                      ),
                ],
                const _Pinned(),
              ],
            ),
          ),
          const _OfflineRow(),
          _NavRow(
            label: s.tabSettings,
            icon: DeskIcons.settings,
            selected: within('/settings'),
            open: within('/settings'),
            onPressed: () => onNavigate(DeskSettingsSection.servers.path),
          ),
        ],
      ),
    );
  }
}

class _ServerCard extends ConsumerWidget {
  const _ServerCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final serverId = ref.watch(currentServerIdProvider);
    final account = ref
        .watch(accountsProvider)
        .where((a) => a.serverId == serverId)
        .firstOrNull;
    // Keeps the libraries loaded for the switcher.
    ref.watch(librariesProvider);
    final details = [
      ?account?.libraryName,
      ?productLabel(account?.productName),
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 14),
      child: DeskPressable(
        label: s.switchServer,
        radius: DeskRadius.menu,
        onPressed: account == null
            ? null
            : () => showServerSwitcher(
                context,
                ref,
                // 6 px under the card, which has 14 px of margin below.
                position: menuAnchorBelow(context, gap: -8),
              ),
        builder: (context, hovered) => Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: hovered
                ? Color.alphaBlend(hoverFill(palette), palette.surface)
                : palette.surface,
            borderRadius: BorderRadius.circular(DeskRadius.menu),
            border: Border.all(color: palette.divider),
          ),
          child: Row(
            spacing: 10,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: palette.raised,
                  borderRadius: BorderRadius.circular(DeskRadius.button),
                ),
                child: Center(
                  child: DeskIcon(
                    DeskIcons.server,
                    size: 18,
                    color: palette.accent,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      account?.displayName ?? s.noServer,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.chip.copyWith(color: palette.text),
                    ),
                    Text(
                      account == null ? s.notSignedIn : details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.caption.copyWith(color: palette.muted),
                    ),
                  ],
                ),
              ),
              DeskIcon(DeskIcons.unfold, size: 16, color: palette.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.label,
    required this.icon,
    required this.selected,
    required this.open,
    required this.onPressed,
    this.badge,
  });

  final String label;
  final DeskIcons icon;

  /// Filled: this row is the page.
  final bool selected;

  /// Lit: this row or one under it is the page.
  final bool open;
  final VoidCallback onPressed;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final ink = open ? palette.text : palette.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: DeskPressable(
        onPressed: onPressed,
        selected: selected,
        builder: (context, hovered) => Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected
                ? palette.raised
                : hovered
                ? hoverFill(palette)
                : null,
            borderRadius: BorderRadius.circular(DeskRadius.button),
          ),
          child: Row(
            spacing: 12,
            children: [
              DeskIcon(icon, size: 19, color: open ? palette.accent : ink),
              Expanded(
                child: Text(
                  label,
                  style: (open ? DeskText.bodyStrong : DeskText.body).copyWith(
                    color: ink,
                  ),
                ),
              ),
              if (badge != null) DeskBadge(badge!, accent: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubRow extends StatelessWidget {
  const _SubRow({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: DeskPressable(
        onPressed: onPressed,
        selected: selected,
        builder: (context, hovered) => Container(
          height: 32,
          padding: const EdgeInsets.only(left: 43, right: 12),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: selected
                ? palette.raised
                : hovered
                ? hoverFill(palette)
                : null,
            borderRadius: BorderRadius.circular(DeskRadius.button),
          ),
          child: Text(
            label,
            style: (selected ? DeskText.chip : DeskText.menu).copyWith(
              color: selected ? palette.text : palette.muted,
            ),
          ),
        ),
      ),
    );
  }
}

class _Pinned extends ConsumerWidget {
  const _Pinned();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    // Settings › Home can turn pins off.
    if (!ref.watch(settingProvider(AppSetting.pinsEnabled))) {
      return const SizedBox.shrink();
    }
    final pins = ref.watch(pinsProvider);
    final images = pins.isEmpty ? null : ref.watch(imageServiceProvider);
    final pixels = (30 * MediaQuery.devicePixelRatioOf(context)).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 18, 10, 4),
          child: Semantics(
            header: true,
            child: Text(
              s.pinned.toUpperCase(),
              style: DeskText.overline.copyWith(color: palette.muted),
            ),
          ),
        ),
        if (pins.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text(
              s.pinnedEmpty,
              style: DeskText.caption.copyWith(color: palette.muted),
            ),
          ),
        for (final pin in pins)
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              spacing: 10,
              children: [
                DeskCover(
                  size: 30,
                  radius: DeskRadius.smallCover,
                  circle: pin.kind == ItemKind.artist,
                  image: images?.artworkImageOrNull(
                    pin.imageUrl,
                    size: pixels,
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pin.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DeskText.menu.copyWith(color: palette.text),
                      ),
                      Text(
                        switch (pin.kind) {
                          ItemKind.artist => s.pinnedArtist,
                          ItemKind.playlist => s.pinnedPlaylist,
                          ItemKind.genre => s.pinnedGenre,
                          _ => s.pinnedAlbum,
                        },
                        style: DeskText.caption.copyWith(
                          color: palette.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _OfflineRow extends ConsumerWidget {
  const _OfflineRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final offline = ref.watch(manualOfflineProvider);
    // On, the row is lit like the current page.
    final ink = offline ? palette.text : palette.muted;
    return Container(
      height: 40,
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: offline ? palette.raised : null,
        borderRadius: BorderRadius.circular(DeskRadius.button),
      ),
      child: Row(
        spacing: 12,
        children: [
          DeskIcon(DeskIcons.offline, size: 18, color: ink),
          Expanded(
            child: Text(
              s.offlineMode,
              style: DeskText.menu.copyWith(color: ink),
            ),
          ),
          DeskSwitch(
            value: offline,
            label: s.offlineMode,
            onChanged: (value) {
              final settings = ref.read(appSettingsProvider.notifier);
              if (value) {
                settings.setEnabled(AppSetting.offlineModeToggle, value: true);
              }
              settings.setEnabled(AppSetting.manualOffline, value: value);
            },
          ),
        ],
      ),
    );
  }
}
