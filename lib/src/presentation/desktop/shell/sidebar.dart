import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/navigation/desk_routes.dart';
import 'package:jplayer/src/presentation/desktop/pages/desk_offline.dart';
import 'package:jplayer/src/presentation/desktop/shell/pins.dart';
import 'package:jplayer/src/presentation/desktop/shell/server_switcher.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// The sections, the pins and, at the foot, the server and Settings. In a
/// small window it is the [rail]: icons only, their names as tooltips.
class DeskSidebar extends ConsumerWidget {
  const DeskSidebar({
    required this.location,
    required this.onNavigate,
    this.rail = false,
    super.key,
  });

  /// The current path.
  final String location;
  final ValueChanged<String> onNavigate;
  final bool rail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final downloading = ref.watch(
      downloadActivityProvider.select((a) => a.collections.length),
    );
    final location = sidebarLocation(this.location);
    bool within(String root) =>
        location == root || location.startsWith('$root/');
    final inSettings = within('/settings');
    void openSettings() => onNavigate(DeskSettingsSection.servers.path);

    return Container(
      width: rail ? DeskMetrics.railWidth : DeskMetrics.sidebarWidth,
      padding: EdgeInsets.fromLTRB(12, rail ? 6 : 10, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The middle scrolls, so a short window never hides the pins.
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              // The focus ring of a row stands out past it.
              clipBehavior: Clip.none,
              children: [
                for (final section in DeskSection.values)
                  _NavRow(
                    label: section.label(s),
                    icon: section.icon,
                    selected: within(section.root),
                    rail: rail,
                    badge: section == DeskSection.downloads && downloading > 0
                        ? '$downloading'
                        : null,
                    onPressed: () => onNavigate(
                      section == DeskSection.browse
                          ? browsePath(ref)
                          : section.path,
                    ),
                  ),
                _Pinned(rail: rail),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (rail) ...[
            const _ServerButton(rail: true),
            const SizedBox(height: 2),
            DeskIconButton(
              icon: DeskIcons.settings,
              label: s.tabSettings,
              size: 48,
              iconSize: 21,
              radius: DeskRadius.button,
              toggled: inSettings,
              color: _ink(context, inSettings),
              background: _fill(context, inSettings),
              onPressed: openSettings,
            ),
          ] else
            Row(
              spacing: 2,
              children: [
                const Expanded(child: _ServerButton()),
                DeskIconButton(
                  icon: DeskIcons.settings,
                  label: s.tabSettings,
                  size: 40,
                  toggled: inSettings,
                  color: _ink(context, inSettings),
                  background: _fill(context, inSettings),
                  onPressed: openSettings,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

Color _ink(BuildContext context, bool selected) {
  final palette = AppPalette.from(context);
  return selected ? palette.text : palette.muted;
}

Color? _fill(BuildContext context, bool filled) =>
    filled ? AppPalette.from(context).surface : null;

/// The server in use; it opens the switcher. The dot is lit while the server
/// is in reach.
class _ServerButton extends ConsumerWidget {
  const _ServerButton({this.rail = false});

  final bool rail;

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
    final offline = ref.watch(deskOfflineProvider);
    final name = account?.displayName ?? s.noServer;
    final dot = Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: offline || account == null ? palette.dim : palette.accent,
      ),
    );

    return Builder(
      builder: (anchor) => DeskPressable(
        label: '${s.switchServer}: $name${offline ? ', ${s.offlineMode}' : ''}',
        tooltip: rail ? name : null,
        onPressed: account == null
            ? null
            : () => unawaited(showServerSwitcher(anchor)),
        builder: (context, hovered) => Container(
          height: rail ? 48 : 44,
          padding: rail
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: _fill(context, hovered),
            borderRadius: BorderRadius.circular(DeskRadius.button),
          ),
          child: rail
              ? Stack(
                  alignment: Alignment.center,
                  children: [
                    DeskIcon(DeskIcons.server, size: 21, color: palette.muted),
                    Positioned(right: 9, top: 11, child: dot),
                  ],
                )
              : Row(
                  spacing: 10,
                  children: [
                    dot,
                    Expanded(
                      child: Text(
                        offline && account != null ? s.offlineLabel : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DeskText.menu.copyWith(color: palette.muted),
                      ),
                    ),
                    DeskIcon(
                      DeskIcons.chevronUp,
                      size: 15,
                      color: palette.muted,
                    ),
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
    required this.rail,
    required this.onPressed,
    this.badge,
  });

  final String label;
  final DeskIcons icon;

  /// This section, or a page in it, is open.
  final bool selected;
  final bool rail;
  final VoidCallback onPressed;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final ink = _ink(context, selected);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: DeskPressable(
        onPressed: onPressed,
        selected: selected,
        label: rail ? label : null,
        tooltip: rail ? label : null,
        builder: (context, hovered) => Container(
          height: rail ? 44 : 42,
          padding: rail
              ? EdgeInsets.zero
              // The longest label still fits beside its badge.
              : EdgeInsets.only(left: 14, right: badge == null ? 14 : 8),
          decoration: BoxDecoration(
            color: _fill(context, selected || hovered),
            borderRadius: BorderRadius.circular(DeskRadius.button),
          ),
          child: rail
              ? Stack(
                  alignment: Alignment.center,
                  children: [
                    DeskIcon(icon, size: 21, color: ink),
                    if (badge != null)
                      Positioned(
                        right: 2,
                        top: 2,
                        child: DeskBadge(badge!, accent: true),
                      ),
                  ],
                )
              : Row(
                  children: [
                    DeskIcon(icon, size: 21, color: ink),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DeskText.body.copyWith(color: ink),
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(width: 4),
                      DeskBadge(badge!, accent: true),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _Pinned extends ConsumerWidget {
  const _Pinned({required this.rail});

  final bool rail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    // Settings › Home can turn pins off.
    if (!ref.watch(settingProvider(AppSetting.pinsEnabled))) {
      return const SizedBox.shrink();
    }
    final pins = ref.watch(pinsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (rail)
          const SizedBox(height: 10)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 18, 4, 4),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      s.pinned,
                      style: DeskText.caption.copyWith(color: palette.muted),
                    ),
                  ),
                ),
                DeskIconButton(
                  icon: DeskIcons.plus,
                  label: s.pinSomething,
                  size: 28,
                  iconSize: 16,
                  color: palette.muted,
                  onPressed: () => unawaited(showPinPicker(context)),
                ),
              ],
            ),
          ),
        if (pins.isEmpty && !rail)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Text(
              s.pinnedEmpty,
              style: DeskText.caption.copyWith(color: palette.muted),
            ),
          ),
        for (final pin in pins) _PinRow(pin: pin, rail: rail),
      ],
    );
  }
}

class _PinRow extends ConsumerWidget {
  const _PinRow({required this.pin, required this.rail});

  final PinnedItem pin;
  final bool rail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final images = ref.watch(imageServiceProvider);
    final kind = switch (pin.kind) {
      ItemKind.artist => s.pinnedArtist,
      ItemKind.playlist => s.pinnedPlaylist,
      ItemKind.genre => s.pinnedGenre,
      _ => s.pinnedAlbum,
    };
    final client = ref.watch(mediaServerClientProvider);
    final cover = DeskCover(
      size: 32,
      radius: DeskRadius.smallCover,
      circle: pin.kind == ItemKind.artist,
      image: images.checkedArtworkOrNull(
        pin.imageUrl,
        size: (32 * MediaQuery.devicePixelRatioOf(context)).round(),
        item: pin.kind == ItemKind.album || pin.kind == ItemKind.song
            ? () => client.getItem(pin.itemId, kind: pin.kind)
            : null,
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: DeskPressable(
        label: '${pin.name}, $kind',
        tooltip: rail ? pin.name : null,
        onPressed: () => unawaited(openPin(context, ref, pin)),
        onSecondaryTap: (position) => unawaited(
          showDeskMenu(
            context,
            position: position,
            entries: [
              DeskMenuItem(
                label: s.openPin,
                icon: DeskIcons.openOut,
                onSelected: () => unawaited(openPin(context, ref, pin)),
              ),
              DeskMenuItem(
                label: s.unpin,
                icon: DeskIcons.pin,
                onSelected: () => unawaited(
                  ref.read(pinsProvider.notifier).unpin(pin.itemId),
                ),
              ),
            ],
          ),
        ),
        builder: (context, hovered) => Container(
          height: rail ? 44 : 46,
          padding: rail
              ? EdgeInsets.zero
              : const EdgeInsets.only(left: 10, right: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _fill(context, hovered),
            borderRadius: BorderRadius.circular(DeskRadius.button),
          ),
          child: rail
              ? cover
              : Row(
                  spacing: 12,
                  children: [
                    cover,
                    Expanded(
                      child: ExcludeSemantics(
                        child: Text(
                          pin.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DeskText.menu.copyWith(color: palette.text),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
