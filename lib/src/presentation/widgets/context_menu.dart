import 'dart:async';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/metadata_link_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/external_library_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/smart_playlist_actions.dart'
    as smart_actions;
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/playlist_cover_editor.dart';
import 'package:jplayer/src/presentation/widgets/playlist_picker_sheet.dart';
import 'package:jplayer/src/presentation/widgets/resume_set_button.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:optional_features/lidarr.dart' show LidarrException;
import 'package:url_launcher/url_launcher.dart';

enum ContextMenuScope { browse, albumPage, playlistPage, nowPlaying, queue }

enum ContextMenuEntry {
  play,
  resume,
  addToPlaylist,
  playNext,
  addToQueue,
  instantMix,
  genreMix,
  download,
  like,
  goToArtist,
  goToAlbum,
  metadataLinks,
  removeFromQueue,
  removeFromPlaylist,
  deletePlaylist,
  removeMix,
  addToLidarr,
  preview,
  pin,
  editCover,
  editSmartRules,
  saveSmartAsPlaylist,
  deleteSmartPlaylist,
  addToLibrary,
  showFullAlbum,
  downloadToServer,
  deleteFromServer,
}

const contextMenuLayout =
    <ItemKind, Map<ContextMenuScope, List<ContextMenuEntry>>>{
      ItemKind.song: {
        ContextMenuScope.browse: [
          ContextMenuEntry.instantMix,
          ContextMenuEntry.addToPlaylist,
          ContextMenuEntry.playNext,
          ContextMenuEntry.addToQueue,
          ContextMenuEntry.download,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.goToArtist,
          ContextMenuEntry.goToAlbum,
          ContextMenuEntry.metadataLinks,
        ],
        ContextMenuScope.albumPage: [
          ContextMenuEntry.instantMix,
          ContextMenuEntry.addToPlaylist,
          ContextMenuEntry.playNext,
          ContextMenuEntry.addToQueue,
          ContextMenuEntry.download,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.goToArtist,
          ContextMenuEntry.metadataLinks,
        ],
        ContextMenuScope.playlistPage: [
          ContextMenuEntry.instantMix,
          ContextMenuEntry.playNext,
          ContextMenuEntry.addToQueue,
          ContextMenuEntry.download,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.goToArtist,
          ContextMenuEntry.goToAlbum,
          ContextMenuEntry.metadataLinks,
        ],
        ContextMenuScope.nowPlaying: [
          ContextMenuEntry.instantMix,
          ContextMenuEntry.addToPlaylist,
          ContextMenuEntry.download,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.goToArtist,
          ContextMenuEntry.goToAlbum,
          ContextMenuEntry.metadataLinks,
        ],
        ContextMenuScope.queue: [
          ContextMenuEntry.instantMix,
          ContextMenuEntry.addToPlaylist,
          ContextMenuEntry.download,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.goToArtist,
          ContextMenuEntry.goToAlbum,
          ContextMenuEntry.metadataLinks,
        ],
      },
      ItemKind.album: {
        ContextMenuScope.browse: [
          ContextMenuEntry.play,
          ContextMenuEntry.resume,
          ContextMenuEntry.instantMix,
          ContextMenuEntry.addToPlaylist,
          ContextMenuEntry.playNext,
          ContextMenuEntry.addToQueue,
          ContextMenuEntry.download,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.goToArtist,
          ContextMenuEntry.metadataLinks,
        ],
      },
      ItemKind.artist: {
        ContextMenuScope.browse: [
          ContextMenuEntry.play,
          ContextMenuEntry.resume,
          ContextMenuEntry.instantMix,
          ContextMenuEntry.addToPlaylist,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.metadataLinks,
        ],
      },
      ItemKind.playlist: {
        ContextMenuScope.browse: _playlistEntries,
        // The playlist's own page: the same menu, under its ⋯ button.
        ContextMenuScope.playlistPage: _playlistEntries,
      },
      ItemKind.genre: {
        ContextMenuScope.browse: [
          ContextMenuEntry.play,
          ContextMenuEntry.genreMix,
        ],
      },
    };

const _playlistEntries = [
  ContextMenuEntry.play,
  ContextMenuEntry.resume,
  ContextMenuEntry.download,
  ContextMenuEntry.like,
  ContextMenuEntry.pin,
  ContextMenuEntry.editCover,
  ContextMenuEntry.editSmartRules,
  ContextMenuEntry.saveSmartAsPlaylist,
  ContextMenuEntry.removeMix,
  ContextMenuEntry.deleteSmartPlaylist,
  ContextMenuEntry.deletePlaylist,
];

List<ContextMenuEntry> contextMenuEntries(
  LibraryItem item,
  ContextMenuScope scope,
) => contextMenuLayout[item.kind]?[scope] ?? const [];

class ContextMenuAction {
  const ContextMenuAction({
    required this.entry,
    required this.icon,
    required this.label,
    this.run,
    this.children = const [],
    this.active = false,
  });

  /// Draws the row in the accent (a song that is already a favourite).
  final bool active;

  final ContextMenuEntry entry;
  final Widget icon;
  final Widget label;
  final Future<void> Function()? run;
  final List<ContextMenuAction> children;

  bool get isSubmenu => children.isNotEmpty;

  /// Removes or deletes something; drawn in the error colour.
  bool get isDestructive => switch (entry) {
    ContextMenuEntry.removeFromQueue ||
    ContextMenuEntry.removeFromPlaylist ||
    ContextMenuEntry.deletePlaylist ||
    ContextMenuEntry.removeMix ||
    ContextMenuEntry.deleteSmartPlaylist ||
    ContextMenuEntry.deleteFromServer => true,
    _ => false,
  };

  /// The design's icon for this kind of action.
  RondoIcons get rondoIcon => switch (entry) {
    ContextMenuEntry.play || ContextMenuEntry.resume => RondoIcons.play,
    ContextMenuEntry.addToPlaylist => RondoIcons.queue,
    ContextMenuEntry.playNext ||
    ContextMenuEntry.preview => RondoIcons.playOutline,
    ContextMenuEntry.addToQueue ||
    ContextMenuEntry.addToLibrary ||
    ContextMenuEntry.addToLidarr => RondoIcons.plus,
    ContextMenuEntry.instantMix || ContextMenuEntry.genreMix => RondoIcons.mix,
    ContextMenuEntry.download ||
    ContextMenuEntry.downloadToServer => RondoIcons.download,
    ContextMenuEntry.like => active ? RondoIcons.heartFilled : RondoIcons.heart,
    ContextMenuEntry.goToArtist => RondoIcons.speaker,
    ContextMenuEntry.goToAlbum => RondoIcons.disc,
    ContextMenuEntry.metadataLinks => RondoIcons.external,
    ContextMenuEntry.removeFromQueue ||
    ContextMenuEntry.removeFromPlaylist ||
    ContextMenuEntry.deletePlaylist ||
    ContextMenuEntry.removeMix ||
    ContextMenuEntry.deleteSmartPlaylist ||
    ContextMenuEntry.deleteFromServer => RondoIcons.trash,
    ContextMenuEntry.pin => RondoIcons.pin,
    ContextMenuEntry.editCover => RondoIcons.edit,
    ContextMenuEntry.editSmartRules => RondoIcons.sliders,
    ContextMenuEntry.saveSmartAsPlaylist => RondoIcons.playlist,
    ContextMenuEntry.showFullAlbum => RondoIcons.list,
  };

  /// A row of the design's action sheet: 22 px icon, 15 px label.
  Widget toSheetRow(BuildContext context, {VoidCallback? onSelected}) {
    final palette = AppPalette.from(context);
    final color = isDestructive
        ? palette.error
        : active
        ? palette.accent
        : palette.text;
    final iconColor = isDestructive
        ? palette.error
        : active
        ? palette.accent
        : palette.muted;
    return InkWell(
      onTap: () {
        onSelected?.call();
        isSubmenu
            ? unawaited(showContextMenuSheet(context, actions: children))
            : run?.call().ignore();
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              RondoIcon(rondoIcon, size: 22, color: iconColor),
              const SizedBox(width: 16),
              Expanded(
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                  child: label,
                ),
              ),
              if (isSubmenu)
                RondoIcon(
                  RondoIcons.chevronRight,
                  size: 20,
                  color: palette.muted,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget get menuIcon =>
      Padding(padding: const EdgeInsetsDirectional.only(end: 4), child: icon);

  Widget toMenuItem(MenuController root) => isSubmenu
      ? _HoverSubmenu(action: this, root: root)
      : MenuItemButton(
          leadingIcon: menuIcon,
          onPressed: () {
            root.close();
            run?.call().ignore();
          },
          child: label,
        );

  ListTile toListTile(BuildContext context, {VoidCallback? onSelected}) =>
      ListTile(
        leading: icon,
        title: label,
        trailing: isSubmenu ? const Icon(Icons.chevron_right) : null,
        onTap: () {
          onSelected?.call();
          isSubmenu
              ? unawaited(showContextMenuSheet(context, actions: children))
              : run?.call().ignore();
        },
      );
}

class _HoverSubmenu extends StatefulWidget {
  const _HoverSubmenu({required this.action, required this.root});

  final ContextMenuAction action;
  final MenuController root;

  @override
  State<_HoverSubmenu> createState() => _HoverSubmenuState();
}

class _HoverSubmenuState extends State<_HoverSubmenu> {
  final _controller = MenuController();
  Timer? _closeTimer;
  var _openLeft = false;
  double _panelWidth = _menuMinWidth;

  void _handleHover(bool hovering) {
    _closeTimer?.cancel();
    if (hovering) return _measureSide();
    _closeTimer = Timer(_submenuCloseDelay, () {
      if (mounted && _controller.isOpen) _controller.close();
    });
  }

  void _measureSide() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final right = box.localToGlobal(Offset(box.size.width, 0)).dx;
    final openLeft = right + _panelWidth > MediaQuery.sizeOf(context).width;
    if (openLeft != _openLeft) setState(() => _openLeft = openLeft);
  }

  @override
  Widget build(BuildContext context) => SubmenuButton(
    controller: _controller,
    onHover: _handleHover,
    onOpen: _measureSide,
    leadingIcon: widget.action.menuIcon,
    trailingIcon: const Icon(Icons.arrow_right),
    menuStyle: _openLeft
        ? _submenuStyle.copyWith(alignment: AlignmentDirectional.topStart)
        : _submenuStyle,
    alignmentOffset: _openLeft ? Offset(-_panelWidth, 0) : null,
    menuChildren: [
      MouseRegion(
        onEnter: (_) => _handleHover(true),
        onExit: (_) => _handleHover(false),
        child: _ReportWidth(
          onWidth: (width) {
            if (mounted && width != _panelWidth) {
              setState(() => _panelWidth = width);
            }
          },
          child: _MenuColumn(
            actions: widget.action.children,
            root: widget.root,
          ),
        ),
      ),
    ],
    child: widget.action.label,
  );
}

class _ReportWidth extends SingleChildRenderObjectWidget {
  const _ReportWidth({required this.onWidth, required super.child});

  final ValueChanged<double> onWidth;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReportWidth(onWidth);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderReportWidth renderObject,
  ) => renderObject.onWidth = onWidth;
}

class _RenderReportWidth extends RenderProxyBox {
  _RenderReportWidth(this.onWidth);

  ValueChanged<double> onWidth;
  double? _reported;

  @override
  void performLayout() {
    super.performLayout();
    final width = size.width;
    if (width == _reported) return;
    _reported = width;
    WidgetsBinding.instance.addPostFrameCallback((_) => onWidth(width));
  }
}

class _MenuColumn extends StatelessWidget {
  const _MenuColumn({required this.actions, required this.root});

  final List<ContextMenuAction> actions;
  final MenuController root;

  @override
  Widget build(BuildContext context) => MenuButtonTheme(
    data: MenuButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(
          Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 13),
        ),
      ),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final action in actions) action.toMenuItem(root)],
    ),
  );
}

bool hasContextMenu(LibraryItem item, ContextMenuScope scope) =>
    contextMenuEntries(item, scope).isNotEmpty;

/// What a track that is not in the library shares with one that is. The rest
/// (mixes, pins, external links) need the media server to know the track.
const _externalEntries = {
  ContextMenuEntry.addToPlaylist,
  ContextMenuEntry.playNext,
  ContextMenuEntry.addToQueue,
  ContextMenuEntry.download,
  ContextMenuEntry.like,
  ContextMenuEntry.goToArtist,
  ContextMenuEntry.goToAlbum,
};

List<ContextMenuAction> contextMenuActions(
  BuildContext context,
  WidgetRef ref,
  LibraryItem item, {
  required ContextMenuScope scope,
  Future<void> Function(LibraryItem item)? onLike,
  ContextMenuHost? host,
  VoidCallback? onDeleted,
}) {
  final canLike =
      item.kind != ItemKind.playlist ||
      ref.read(serverCapabilitiesProvider).playlistFavourites &&
          !EphemeralPlaylistId.isEphemeral(item.id);
  final actions = _ContextMenuActions(
    context,
    ref,
    item,
    scope,
    host: host,
    onDeleted: onDeleted,
  );
  final serverFiles = ref.read(serverFilesVisibleProvider);

  return [
    if (item.octoExternal)
      serverFiles && item.kind == ItemKind.song
          ? actions.downloadToServer()
          : actions.addToLibrary(),
    for (final entry in contextMenuEntries(item, scope))
      if (!item.octoExternal || _externalEntries.contains(entry))
        switch (entry) {
          ContextMenuEntry.play => actions.play(),
          ContextMenuEntry.resume => switch (ref.read(
            resumeOfferProvider(item.id),
          )) {
            final point? => actions.resume(point),
            null => null,
          },
          ContextMenuEntry.addToPlaylist => actions.addToPlaylist(),
          ContextMenuEntry.playNext => actions.playNext(),
          ContextMenuEntry.addToQueue => actions.addToQueue(),
          ContextMenuEntry.instantMix => actions.instantMix(),
          ContextMenuEntry.genreMix => actions.genreMix(),
          ContextMenuEntry.download =>
            item.isRadioStream ||
                    (ref.read(smartPlaylistProvider(item.id))?.downloadable ==
                            false &&
                        ref.read(downloadBadgeProvider((item.kind, item.id))) ==
                            null)
                ? null
                : actions.download(),
          ContextMenuEntry.like =>
            onLike != null && canLike ? actions.like(onLike) : null,
          ContextMenuEntry.goToArtist =>
            item.effectiveArtists.isNotEmpty ? actions.goToArtist() : null,
          ContextMenuEntry.goToAlbum =>
            item.albumId != null || item.externalAlbum != null
                ? actions.goToAlbum()
                : null,
          ContextMenuEntry.metadataLinks => actions.metadataLinks(),
          ContextMenuEntry.pin =>
            ref.read(settingProvider(AppSetting.pinsEnabled)) &&
                    PinsNotifier.canPin(item)
                ? actions.pin()
                : null,
          ContextMenuEntry.removeMix =>
            isInstantMixId(item.id) ? actions.removeMix() : null,
          ContextMenuEntry.editCover =>
            PlaylistCoversNotifier.canCustomize(item.id)
                ? actions.editCover()
                : null,
          ContextMenuEntry.editSmartRules =>
            EphemeralPlaylistId.isSmart(item.id)
                ? actions.editSmartRules()
                : null,
          ContextMenuEntry.saveSmartAsPlaylist =>
            EphemeralPlaylistId.isSmart(item.id)
                ? actions.saveSmartAsPlaylist()
                : null,
          ContextMenuEntry.deleteSmartPlaylist =>
            EphemeralPlaylistId.isSmart(item.id)
                ? actions.deleteSmartPlaylist()
                : null,
          ContextMenuEntry.deletePlaylist =>
            canDeletePlaylist(item) ? actions.deletePlaylist() : null,
          ContextMenuEntry.removeFromQueue ||
          ContextMenuEntry.removeFromPlaylist ||
          ContextMenuEntry.addToLibrary ||
          ContextMenuEntry.addToLidarr ||
          ContextMenuEntry.preview ||
          ContextMenuEntry.showFullAlbum ||
          ContextMenuEntry.downloadToServer ||
          ContextMenuEntry.deleteFromServer => null,
        },
    // Last, as the one that can't be undone.
    if (serverFiles &&
        !item.octoExternal &&
        !item.isRadioStream &&
        (item.kind == ItemKind.song || item.kind == ItemKind.album) &&
        contextMenuEntries(item, scope).isNotEmpty)
      actions.deleteFromServer(),
  ].nonNulls.toList();
}

const _menuMinWidth = 224.0;
const _menuDuration = Duration(milliseconds: 150);
const _submenuCloseDelay = Duration(milliseconds: 250);
const _submenuStyle = MenuStyle(
  minimumSize: WidgetStatePropertyAll(Size(_menuMinWidth, 0)),
  alignment: AlignmentDirectional.topEnd,
  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 8)),
);

void showContextMenu(
  BuildContext context, {
  required Offset position,
  required List<ContextMenuAction> actions,
  VoidCallback? onClosed,
}) {
  if (actions.isEmpty) return;
  final overlay = Navigator.of(context).overlay!;
  final overlayBox = overlay.context.findRenderObject()! as RenderBox;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => Positioned.fill(
      child: _AnimatedMenu(
        actions: actions,
        openAt: overlayBox.globalToLocal(position),
        onClosed: () {
          entry.remove();
          onClosed?.call();
        },
        builder: (_, _, _) => const SizedBox.expand(),
      ),
    ),
  );
  overlay.insert(entry);
}

class _AnimatedMenu extends StatefulWidget {
  const _AnimatedMenu({
    required this.actions,
    required this.builder,
    this.openAt,
    this.onClosed,
  });

  final List<ContextMenuAction> actions;
  final RawMenuAnchorChildBuilder builder;
  final Offset? openAt;
  final VoidCallback? onClosed;

  @override
  State<_AnimatedMenu> createState() => _AnimatedMenuState();
}

class _AnimatedMenuState extends State<_AnimatedMenu>
    with SingleTickerProviderStateMixin {
  final _controller = MenuController();
  late final _animation = AnimationController(
    vsync: this,
    duration: _menuDuration,
  );
  late final _curve = CurvedAnimation(
    parent: _animation,
    curve: Curves.easeOut,
  );

  @override
  void initState() {
    super.initState();
    if (widget.openAt case final position?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.open(position: position);
      });
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawMenuAnchor(
    controller: _controller,
    onOpenRequested: (_, showOverlay) {
      showOverlay();
      if (!_animation.status.isForwardOrCompleted) _animation.forward();
    },
    onCloseRequested: (hideOverlay) {
      if (!_animation.status.isForwardOrCompleted) return;
      unawaited(_animation.reverse().whenComplete(hideOverlay));
    },
    onClose: widget.onClosed,
    overlayBuilder: _buildPanel,
    builder: widget.builder,
  );

  Widget _buildPanel(BuildContext context, RawMenuOverlayInfo info) =>
      Positioned.fill(
        child: CustomSingleChildLayout(
          delegate: _MenuLayout(info.anchorRect, info.position),
          child: TapRegion(
            groupId: info.tapRegionGroupId,
            consumeOutsideTaps: true,
            onTapOutside: (_) => _controller.close(),
            child: FocusScope(
              autofocus: true,
              child: FadeTransition(
                opacity: _curve,
                child: ScaleTransition(
                  scale: _curve,
                  alignment: Alignment.topLeft,
                  child: Material(
                    elevation: 3,
                    color: Theme.of(context).colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(4),
                    clipBehavior: Clip.antiAlias,
                    child: IntrinsicWidth(
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: _menuMinWidth,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: _MenuColumn(
                          actions: widget.actions,
                          root: _controller,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout(this.anchorRect, this.position);

  final Rect anchorRect;
  final Offset? position;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(constraints.biggest);

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final origin = position == null
        ? anchorRect.bottomLeft
        : anchorRect.topLeft + position!;
    final flip = position == null ? anchorRect.topRight : origin;
    final x = origin.dx + childSize.width > size.width
        ? flip.dx - childSize.width
        : origin.dx;
    final y = origin.dy + childSize.height > size.height
        ? flip.dy - childSize.height
        : origin.dy;
    return Offset(
      x.clamp(0, math.max(0, size.width - childSize.width)),
      y.clamp(0, math.max(0, size.height - childSize.height)),
    );
  }

  @override
  bool shouldRelayout(_MenuLayout oldDelegate) =>
      anchorRect != oldDelegate.anchorRect || position != oldDelegate.position;
}

Future<void> showLongPressContextMenuSheet(
  BuildContext context, {
  required List<ContextMenuAction> actions,
  ContextMenuHeader? header,
}) {
  if (actions.isEmpty) return Future.value();
  HapticFeedback.mediumImpact().ignore();
  return showContextMenuSheet(context, actions: actions, header: header);
}

/// The item an action sheet is about, shown above its actions.
class ContextMenuHeader {
  const ContextMenuHeader({
    required this.title,
    this.subtitle,
    this.image,
    this.artwork,
  });

  final String title;
  final String? subtitle;
  final ImageProvider? image;

  /// Drawn artwork in place of [image], such as a genre's [GenreArt].
  final Widget? artwork;
}

Future<void> showContextMenuSheet(
  BuildContext context, {
  required List<ContextMenuAction> actions,
  ContextMenuHeader? header,
}) async {
  if (actions.isEmpty) return;
  final palette = AppPalette.from(context);
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
    ),
    builder: (sheetContext) => dismissOnEscape(
      sheetContext,
      SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            if (header != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: Row(
                  children: [
                    if (header.artwork case final artwork?)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: SizedBox.square(dimension: 52, child: artwork),
                      )
                    else
                      CoverArt(size: 52, image: header.image, radius: 6),
                    const SizedBox(width: 14),
                    Expanded(
                      child: TitleLines(
                        title: header.title,
                        subtitle: header.subtitle,
                        titleStyle: RondoText.itemTitle,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: palette.divider),
            ],
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final action in actions)
                      action.toSheetRow(
                        context,
                        onSelected: () => Navigator.of(sheetContext).pop(),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The ⋯ button of a row or header (design: 22 px dots, muted, 44 px).
class ContextMenuButton extends StatelessWidget {
  const ContextMenuButton({
    required this.actionsBuilder,
    this.header,
    this.color,
    super.key,
  });

  final List<ContextMenuAction> Function(BuildContext context) actionsBuilder;
  final ContextMenuHeader? header;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final title = header?.title;
    return IconButton(
      tooltip: title == null ? s.moreOptions : s.optionsFor(title),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      icon: RondoIcon(
        RondoIcons.more,
        size: 22,
        color: color ?? AppPalette.from(context).muted,
      ),
      onPressed: () => showContextMenuSheet(
        context,
        actions: actionsBuilder(context),
        header: header,
      ),
    );
  }
}

/// Where the menu's actions open pages and show messages. The phone uses
/// its own routes and snack bars; the desktop passes its own.
abstract class ContextMenuHost {
  const ContextMenuHost();

  /// [target] is a [LibraryItem], or a [CatalogAlbum] or catalogue artist
  /// for the catalogue routes.
  void open(Routes route, Object target);

  void notify(String message);

  /// The playlists to add [item] to, or null when cancelled. The phone's
  /// sheet picks one; a host may offer several.
  Future<List<LibraryItem>?> pickPlaylists(
    BuildContext context,
    LibraryItem item,
  ) => _pickOnePlaylist(context);

  /// Which of [songs] go into [playlistId]; the phone adds them all.
  Future<List<LibraryItem>> songsToAdd(
    WidgetRef ref,
    String playlistId,
    List<LibraryItem> songs,
  ) async => songs;

  /// Opens the cover editor for [playlist]; the phone's is a sheet.
  Future<void> editCover(BuildContext context, LibraryItem playlist) =>
      showPlaylistCoverEditor(context, playlist);

  /// Opens the rules of the smart playlist [playlist].
  Future<void> editSmartRules(
    BuildContext context,
    WidgetRef ref,
    LibraryItem playlist,
  ) => smart_actions.editSmartPlaylist(context, ref, playlist.id);

  /// Saves the songs of the smart playlist [playlist] as a normal one.
  Future<void> saveSmartAsPlaylist(
    BuildContext context,
    WidgetRef ref,
    LibraryItem playlist,
  ) => smart_actions.saveSmartAsPlaylist(context, ref, playlist.id);

  /// Asks before a destructive action; true when confirmed.
  Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) => showConfirmDialog(
    context,
    title: title,
    message: message,
    confirmLabel: confirmLabel,
    destructive: true,
  );
}

/// The phone's defaults, for the actions that ask before they run.
class _PhoneHost extends ContextMenuHost {
  const _PhoneHost();

  @override
  void open(Routes route, Object target) {}

  @override
  void notify(String message) {}
}

Future<List<LibraryItem>?> _pickOnePlaylist(BuildContext context) async {
  final playlist = await showPlaylistPicker(context);
  return playlist == null ? null : [playlist];
}

/// A playlist on the server that this user may delete: not one the app
/// makes (Liked songs, mixes, smart and daily playlists) and not one shared
/// read-only by someone else.
bool canDeletePlaylist(LibraryItem item) =>
    item.kind == ItemKind.playlist &&
    !item.readOnly &&
    !item.octoExternal &&
    !EphemeralPlaylistId.isEphemeral(item.id);

/// Deletes [playlist] on the server and everything the app keeps for it:
/// its downloads, custom cover and pin.
Future<void> deleteServerPlaylist(WidgetRef ref, LibraryItem playlist) async {
  await ref.read(mediaServerClientProvider).deletePlaylist(playlist.id);
  if (await ref
      .read(downloadDatabaseProvider)
      .isPlaylistDownloaded(playlist.id)) {
    await ref.read(downloadManagerProvider).deletePlaylist(playlist.id);
  }
  await ref
      .read(playlistCoversProvider.notifier)
      .remove(playlist.id)
      .catchError((Object _) {});
  final pins = ref.read(pinsProvider.notifier);
  if (pins.isPinned(playlist.id)) await pins.unpin(playlist.id);
  ref.invalidate(playlistsProvider);
}

class _ContextMenuActions {
  const _ContextMenuActions(
    this.context,
    this.ref,
    this.item,
    this.scope, {
    this.host,
    this.onDeleted,
  });

  final BuildContext context;
  final WidgetRef ref;
  final LibraryItem item;
  final ContextMenuScope scope;
  final ContextMenuHost? host;

  /// Called after [item] was deleted, e.g. to leave its page.
  final VoidCallback? onDeleted;

  bool get _mounted => context.mounted;

  bool get _insidePlayer =>
      scope == ContextMenuScope.nowPlaying || scope == ContextMenuScope.queue;

  void _showSnackBar(String message) {
    if (host case final host?) return host.notify(message);
    if (!_mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  bool _guardOffline() {
    if (!ref.read(isOfflineProvider)) return false;
    _showSnackBar('Not available offline');
    return true;
  }

  void _navigate(Routes route, String key, Object target) {
    if (host case final host?) return host.open(route, target);
    if (!_mounted) return;
    final extra = {key: target};
    if (_insidePlayer) {
      final router = GoRouter.of(context);
      Navigator.of(context).pop();
      router.goNamed(route.name, extra: extra);
    } else {
      unawaited(
        context.pushNamed(branchAwareName(context, route), extra: extra),
      );
    }
  }

  ContextMenuAction play() => ContextMenuAction(
    entry: ContextMenuEntry.play,
    icon: const Icon(Icons.play_arrow),
    label: Text(switch (item.kind) {
      ItemKind.album => 'Play album',
      ItemKind.artist => 'Play artist',
      ItemKind.playlist =>
        isInstantMixId(item.id) ? 'Play mix' : 'Play playlist',
      ItemKind.genre => 'Play genre',
      _ => 'Play',
    }),
    run: () async {
      final notifier = ref.read(setPlaybackProvider.notifier);
      final mix = isInstantMixId(item.id)
          ? ref.read(instantMixesProvider.notifier).byId(item.id)
          : null;
      try {
        final result = await switch (item.kind) {
          ItemKind.album => notifier.playAlbum(item),
          ItemKind.artist => notifier.playArtist(item),
          ItemKind.genre => notifier.playGenre(item),
          ItemKind.playlist when mix != null => notifier.playInstantMix(mix),
          ItemKind.playlist => notifier.playPlaylist(item),
          _ => Future.value(SetPlaybackResult.busy),
        };
        if (result == SetPlaybackResult.empty) {
          _showSnackBar('Nothing to play in "${item.name}"');
        }
      } on Object {
        _showSnackBar('Could not start playing "${item.name}"');
      }
    },
  );

  ContextMenuAction resume(ResumePoint point) => ContextMenuAction(
    entry: ContextMenuEntry.resume,
    icon: const Icon(Icons.play_circle_outline),
    label: Text('Resume · ${point.songName}'),
    run: () => resumeSet(context, ref, point),
  );

  ContextMenuAction addToPlaylist() => ContextMenuAction(
    entry: ContextMenuEntry.addToPlaylist,
    icon: const Icon(CupertinoIcons.text_badge_plus),
    label: const Text('Add to playlist'),
    run: () async {
      if (item.octoExternal && _guardOffline()) return;
      final playlists =
          await (host?.pickPlaylists(context, item) ??
              _pickOnePlaylist(context));
      if (playlists == null || playlists.isEmpty || !_mounted) return;
      final List<List<LibraryItem>> batches;
      try {
        batches = item.kind == ItemKind.artist
            ? await _artistAlbumSongs()
            : [await _queueableSongs()];
      } on Object {
        _showSnackBar('Could not add "${item.name}" to playlist');
        return;
      }
      final client = ref.read(mediaServerClientProvider);
      var added = 0;
      for (final playlist in playlists) {
        var addedHere = 0;
        try {
          for (final batch in batches) {
            final songs =
                await host?.songsToAdd(ref, playlist.id, batch) ?? batch;
            if (songs.isEmpty) continue;
            if (songs.any((song) => song.octoExternal)) {
              // One at a time, to keep the order; each may need copying first.
              _showSnackBar('Copying to your library…');
              final external = ref.read(externalLibraryProvider);
              for (final song in songs) {
                if (song.octoExternal) {
                  if (!await external.addToPlaylist(playlist.id, song)) {
                    throw StateError('Not added');
                  }
                } else {
                  await client.addPlaylistItems(
                    playlistId: playlist.id,
                    itemIds: [song.id],
                  );
                }
                addedHere++;
              }
              continue;
            }
            await client.addPlaylistItems(
              playlistId: playlist.id,
              itemIds: [for (final song in songs) song.id],
            );
            addedHere += songs.length;
          }
        } on Object {
          if (addedHere > 0) {
            ref.read(downloadSyncProvider).syncPlaylist(playlist.id);
          }
          _showSnackBar('Could not add "${item.name}" to playlist');
          return;
        }
        if (addedHere > 0) {
          ref.read(downloadSyncProvider).syncPlaylist(playlist.id);
        }
        added = addedHere;
      }
      if (added == 0) {
        _showSnackBar('Nothing to add from "${item.name}"');
        return;
      }
      final edits = ref.read(pendingChangesProvider.notifier);
      final waiting = playlists.any(
        (playlist) => edits.hasPlaylistEdits(playlist.id),
      );
      _showSnackBar(switch (playlists.length) {
        _ when waiting => 'Added. The server gets it when it is back.',
        1 when item.kind == ItemKind.song => 'Successfully added to playlist',
        1 => 'Added $added songs to playlist',
        final count => 'Added to $count playlists',
      });
    },
  );

  static const _playlistReleaseTypes = {'album', 'ep', 'single'};
  static const _albumSongsConcurrency = 4;

  Future<List<List<LibraryItem>>> _artistAlbumSongs() async {
    final page = await ref
        .read(mediaServerClientProvider)
        .getAlbums(
          LibraryQuery(
            sort: ItemSort.releaseDate,
            direction: SortDirection.descending,
            artistIds: [item.id],
          ),
        );
    final albums = [
      for (final section in releaseTypeSections(page.items))
        if (_playlistReleaseTypes.contains(section.primary)) ...section.albums,
    ];
    final playback = ref.read(setPlaybackProvider.notifier);
    return [
      for (final chunk in albums.slices(_albumSongsConcurrency))
        ...await Future.wait([
          for (final album in chunk) playback.albumSongs(album.id),
        ]),
    ];
  }

  ContextMenuAction removeMix() => ContextMenuAction(
    entry: ContextMenuEntry.removeMix,
    icon: const Icon(Icons.delete_outline),
    label: const Text('Remove mix'),
    run: () async {
      ref.read(instantMixesProvider.notifier).remove(item.id);
      _showSnackBar('Removed "${item.name}"');
    },
  );

  ContextMenuAction editCover() => ContextMenuAction(
    entry: ContextMenuEntry.editCover,
    icon: const Icon(Icons.palette_outlined),
    label: const Text('Edit cover'),
    run: () async {
      if (!_mounted) return;
      await (host?.editCover(context, item) ??
          showPlaylistCoverEditor(context, item));
    },
  );

  ContextMenuAction editSmartRules() => ContextMenuAction(
    entry: ContextMenuEntry.editSmartRules,
    icon: const Icon(Icons.tune),
    label: const Text('Edit rules'),
    run: () async {
      if (!_mounted) return;
      await (host ?? const _PhoneHost()).editSmartRules(context, ref, item);
    },
  );

  ContextMenuAction saveSmartAsPlaylist() => ContextMenuAction(
    entry: ContextMenuEntry.saveSmartAsPlaylist,
    icon: const Icon(Icons.playlist_add),
    label: const Text('Save as playlist'),
    run: () async {
      if (!_mounted) return;
      await (host ?? const _PhoneHost()).saveSmartAsPlaylist(
        context,
        ref,
        item,
      );
    },
  );

  ContextMenuAction deletePlaylist() => ContextMenuAction(
    entry: ContextMenuEntry.deletePlaylist,
    icon: const Icon(Icons.delete_outline),
    label: const Text('Delete playlist'),
    run: () async {
      if (!_mounted || _guardOffline()) return;
      final confirmed = await (host ?? const _PhoneHost()).confirm(
        context,
        title: 'Delete "${item.name}"?',
        message:
            'The playlist is deleted from the server. '
            'The songs stay in your library.',
        confirmLabel: 'Delete',
      );
      if (!confirmed) return;
      try {
        await deleteServerPlaylist(ref, item);
      } on Object {
        _showSnackBar('Could not delete "${item.name}"');
        return;
      }
      _showSnackBar('Deleted "${item.name}"');
      onDeleted?.call();
    },
  );

  ContextMenuAction deleteSmartPlaylist() => ContextMenuAction(
    entry: ContextMenuEntry.deleteSmartPlaylist,
    icon: const Icon(Icons.delete_outline),
    label: const Text('Delete smart playlist'),
    run: () async {
      if (!_mounted) return;
      final deleted = await smart_actions.deleteSmartPlaylist(
        context,
        ref,
        item,
        confirm: host?.confirm,
      );
      if (deleted && host != null) onDeleted?.call();
    },
  );

  ContextMenuAction playNext() => ContextMenuAction(
    entry: ContextMenuEntry.playNext,
    icon: const Icon(Icons.playlist_play),
    label: const Text('Play next'),
    run: () => _enqueue(playNext: true),
  );

  ContextMenuAction addToQueue() => ContextMenuAction(
    entry: ContextMenuEntry.addToQueue,
    icon: const Icon(Icons.playlist_add),
    label: const Text('Add to queue'),
    run: () => _enqueue(playNext: false),
  );

  Future<void> _enqueue({required bool playNext}) async {
    final List<LibraryItem> songs;
    try {
      songs = await _queueableSongs();
    } on Object {
      _showSnackBar('Could not queue ${item.name}');
      return;
    }
    if (songs.isEmpty) {
      _showSnackBar('Nothing to queue in "${item.name}"');
      return;
    }
    final notifier = ref.read(playbackProvider.notifier);
    final set = item.kind == ItemKind.song ? null : item;
    final queued = playNext
        ? await notifier.playNextAll(songs, set: set)
        : await notifier.addAllToQueue(songs, set: set);
    if (!queued) {
      _showSnackBar('Could not queue ${item.name}');
    } else if (playNext) {
      _showSnackBar('Playing next');
    } else {
      _showSnackBar('Added to queue');
    }
  }

  Future<List<LibraryItem>> _queueableSongs() async {
    final playback = ref.read(setPlaybackProvider.notifier);
    return switch (item.kind) {
      ItemKind.song => [item],
      ItemKind.album => playback.albumSongs(item.id),
      ItemKind.playlist => playback.playlistSongs(item.id),
      _ => const [],
    };
  }

  ContextMenuAction instantMix() => ContextMenuAction(
    entry: ContextMenuEntry.instantMix,
    icon: const _SvgIcon(SvgPictures.compassIcon),
    label: Text(switch (item.kind) {
      ItemKind.album => 'Start album mix',
      ItemKind.artist => 'Start artist mix',
      _ => 'Start song mix',
    }),
    run: () async {
      if (_guardOffline()) return;
      try {
        final mix = await ref.read(instantMixesProvider.notifier).create(item);
        if (mix == null) {
          _showSnackBar('No mix available for "${item.name}"');
          return;
        }
        _navigate(Routes.instantMix, 'mix', mix.item);
        await ref.read(setPlaybackProvider.notifier).playInstantMix(mix);
      } on Object {
        _showSnackBar('Could not start an instant mix for "${item.name}"');
      }
    },
  );

  ContextMenuAction genreMix() => ContextMenuAction(
    entry: ContextMenuEntry.genreMix,
    icon: const _SvgIcon(SvgPictures.compassIcon),
    label: Text(
      ref.read(serverCapabilitiesProvider).soundSearch
          ? 'Start genre radio'
          : 'Start genre mix',
    ),
    run: () async {
      if (_guardOffline()) return;
      try {
        final mix = await ref
            .read(instantMixesProvider.notifier)
            .createGenreMix(item);
        if (mix == null) {
          _showSnackBar('No songs found for "${item.name}"');
          return;
        }
        _navigate(Routes.instantMix, 'mix', mix.item);
        await ref.read(setPlaybackProvider.notifier).playInstantMix(mix);
      } on Object {
        _showSnackBar('Could not start a mix for "${item.name}"');
      }
    },
  );

  ContextMenuAction download() => ContextMenuAction(
    entry: ContextMenuEntry.download,
    icon: _DownloadState(item: item, builder: _downloadIcon),
    label: _DownloadState(item: item, builder: _downloadLabel),
    run: () async {
      final manager = ref.read(downloadManagerProvider);
      final database = ref.read(downloadDatabaseProvider);
      final client = ref.read(mediaServerClientProvider);
      final downloading = ref.read(downloadProgressProvider(item.id)) != null;
      void removed() => _showSnackBar('Removed "${item.name}" from downloads');
      switch (item.kind) {
        case ItemKind.song:
          if (await database.isSongDownloaded(item.id)) {
            await manager.deleteSong(item.id);
            removed();
          } else {
            await manager.downloadSong(item);
          }
        case ItemKind.album:
          if (downloading || await database.isAlbumDownloaded(item.id)) {
            await manager.deleteAlbum(item.id);
            removed();
          } else {
            if (_guardOffline()) return;
            final page = await client.getSongs(item.id);
            await manager.downloadAlbum(item, page.items);
          }
        case ItemKind.playlist:
          if (downloading || await database.isPlaylistDownloaded(item.id)) {
            await manager.deletePlaylist(item.id);
            removed();
          } else {
            if (_guardOffline()) return;
            final songs = await ref
                .read(playlistSongsSourceProvider)
                .songsOf(item.id);
            await manager.downloadPlaylist(item, songs);
          }
        case _:
          return;
      }
    },
  );

  static Widget _downloadIcon(bool isDownloaded) =>
      Icon(isDownloaded ? Icons.delete_outline : JPlayer.download);

  static Widget _downloadLabel(bool isDownloaded) =>
      Text(isDownloaded ? 'Remove download' : 'Download');

  ContextMenuAction like(Future<void> Function(LibraryItem item) onLike) {
    final isFavorite = item.userData.isFavorite;
    return ContextMenuAction(
      entry: ContextMenuEntry.like,
      active: isFavorite,
      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
      label: Text(isFavorite ? 'Remove from favourites' : 'Add to favourites'),
      run: () async {
        // A song from Octo is saved by its server at once.
        if (item.octoExternal && _guardOffline()) return;
        await onLike(item);
      },
    );
  }

  ContextMenuAction pin() => ContextMenuAction(
    entry: ContextMenuEntry.pin,
    icon: _PinState(item: item, builder: _pinIcon),
    label: _PinState(item: item, builder: _pinLabel),
    run: () => ref.read(pinsProvider.notifier).toggle(item),
  );

  static Widget _pinIcon(bool isPinned) =>
      Icon(isPinned ? Icons.push_pin : Icons.push_pin_outlined);

  static Widget _pinLabel(bool isPinned) =>
      Text(isPinned ? 'Unpin from home' : 'Pin to home');

  ContextMenuAction addToLibrary() => ContextMenuAction(
    entry: ContextMenuEntry.addToLibrary,
    icon: const Icon(Icons.library_add_outlined),
    label: const Text('Add to library'),
    run: () async {
      if (_guardOffline()) return;
      final host = this.host;
      final messenger = host == null
          ? ScaffoldMessenger.maybeOf(context)
          : null;
      final added = await ref.read(externalLibraryProvider).addSong(item);
      final message = added
          ? addedToLibraryMessage
          : 'Could not add "${item.name}"';
      if (host != null) return host.notify(message);
      messenger?.showSnackBar(SnackBar(content: Text(message)));
    },
  );

  ContextMenuAction downloadToServer() => ContextMenuAction(
    entry: ContextMenuEntry.downloadToServer,
    icon: const Icon(Icons.cloud_download_outlined),
    label: const Text('Download to server'),
    run: () async {
      if (_guardOffline()) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      final result = await ref.read(serverFilesProvider).downloadSongs([item]);
      final message = result.started > 0
          ? serverDownloadMessage(result.started)
          : 'Could not download "${item.name}" to the server';
      if (host case final host?) return host.notify(message);
      messenger?.showSnackBar(SnackBar(content: Text(message)));
    },
  );

  ContextMenuAction deleteFromServer() {
    final album = item.kind == ItemKind.album;
    return ContextMenuAction(
      entry: ContextMenuEntry.deleteFromServer,
      icon: const Icon(Icons.delete_forever_outlined),
      label: Text(
        album ? 'Delete files from server' : 'Delete file from server',
      ),
      run: () async {
        if (_guardOffline() || !_mounted) return;
        final messenger = ScaffoldMessenger.maybeOf(context);
        final confirmed = await (host ?? const _PhoneHost()).confirm(
          context,
          title: album
              ? 'Delete the files of "${item.name}"?'
              : 'Delete the file of "${item.name}"?',
          message: album
              ? 'The songs of this album are deleted from the server. Lidarr '
                    'keeps the album and its monitoring as they are.'
              : 'The song is deleted from the server. Lidarr keeps its album '
                    'and monitoring as they are.',
          confirmLabel: 'Delete',
        );
        if (!confirmed) return;
        void say(String text) {
          if (host case final host?) return host.notify(text);
          messenger
            ?..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(text)));
        }

        try {
          final songs = album
              ? (await ref.read(mediaServerClientProvider).getSongs(item.id))
                    .items
              : [item];
          if (songs.isEmpty) return say('No songs in "${item.name}"');
          say(album ? 'Deleting ${songs.length} files…' : 'Deleting…');
          final result = await ref.read(serverFilesProvider).deleteSongs(songs);
          say(serverDeleteMessage(result, item.name));
        } on LidarrException catch (error) {
          say('Could not delete: ${error.message}');
        } on Object {
          say('Could not delete "${item.name}"');
        }
      },
    );
  }

  /// The library's page of the artist when it has one, else the browsed one.
  Future<void> _goToExternalArtist() async {
    final name = item.effectiveArtists.first.name;
    final source = item.externalAlbum?['source'] as String?;
    final catalog = source == null
        ? null
        : ref.read(catalogSourceProvider(source));
    final owned = await libraryArtistNamed(
      ref.read(mediaServerClientProvider),
      name,
    );
    if (owned != null) return _navigate(Routes.artist, 'artist', owned);
    final wanted = normalizeCatalogName(name);
    final found = await catalog?.searchArtists(name);
    final artist = found?.firstWhereOrNull(
      (artist) => normalizeCatalogName(artist.name) == wanted,
    );
    if (artist == null) return _showSnackBar('No page for "$name"');
    _navigate(Routes.catalogArtist, 'artist', artist);
  }

  ContextMenuAction goToArtist() => ContextMenuAction(
    entry: ContextMenuEntry.goToArtist,
    icon: const Icon(CupertinoIcons.person),
    label: const Text('Go to artist'),
    run: () async {
      if (item.octoExternal) return _goToExternalArtist();
      final artistId = item.effectiveArtists.first.id;
      final target = await ref
          .read(mediaServerClientProvider)
          .getItem(artistId, kind: ItemKind.artist);
      _navigate(Routes.artist, 'artist', target);
    },
  );

  ContextMenuAction goToAlbum() => ContextMenuAction(
    entry: ContextMenuEntry.goToAlbum,
    icon: const Icon(Icons.album_outlined),
    label: const Text('Go to album'),
    run: () async {
      final browsed = item.externalAlbum;
      if (browsed != null) {
        _navigate(Routes.catalogAlbum, 'album', CatalogAlbum.fromJson(browsed));
        return;
      }
      final target = await ref
          .read(mediaServerClientProvider)
          .getItem(item.albumId!, kind: ItemKind.album);
      if (!_mounted) return;
      _navigate(Routes.album, 'album', target);
    },
  );

  ContextMenuAction? metadataLinks() {
    final links = metadataLinksFor(item.externalIds);
    if (links.isEmpty) return null;
    return ContextMenuAction(
      entry: ContextMenuEntry.metadataLinks,
      icon: const Icon(Icons.link),
      label: const Text('View on'),
      children: [
        for (final link in links)
          ContextMenuAction(
            entry: ContextMenuEntry.metadataLinks,
            icon: link.icon == null
                ? const Icon(Icons.open_in_new)
                : _SvgIcon(link.icon!),
            label: Text(link.label),
            run: () async {
              final opened = await launchUrl(
                link.uri,
                mode: LaunchMode.externalApplication,
              );
              if (!opened) _showSnackBar('Could not open ${link.label}');
            },
          ),
      ],
    );
  }
}

class _SvgIcon extends StatelessWidget {
  const _SvgIcon(this.asset);

  final String asset;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return SvgPicture.asset(
      asset,
      width: theme.size,
      height: theme.size,
      colorFilter: ColorFilter.mode(theme.color!, BlendMode.srcIn),
    );
  }
}

class _PinState extends ConsumerWidget {
  const _PinState({required this.item, required this.builder});

  final LibraryItem item;
  final Widget Function(bool isPinned) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      builder(ref.watch(isPinnedProvider(item.id)));
}

class _DownloadState extends ConsumerWidget {
  const _DownloadState({required this.item, required this.builder});

  final LibraryItem item;
  final Widget Function(bool isDownloaded) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (item.kind case ItemKind.album || ItemKind.playlist) {
      final badge = ref.watch(downloadBadgeProvider((item.kind, item.id)));
      return builder(badge != null);
    }
    return builder(
      ref.watch(isSongDownloadedProvider(item.id)).valueOrNull ?? false,
    );
  }
}
