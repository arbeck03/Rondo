import 'dart:async';
import 'dart:math' as math;

import 'package:jplayer/src/domain/providers/external_library_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/metadata_link_service.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/utils/smart_playlist_actions.dart'
    as smart_actions;
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/file_facts.dart';
import 'package:jplayer/src/presentation/utils/open_artist.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/landscape_player.dart';
import 'package:jplayer/src/presentation/widgets/playlist_cover_editor.dart';
import 'package:jplayer/src/presentation/widgets/playlist_picker_sheet.dart';
import 'package:jplayer/src/presentation/widgets/about_file_sheet.dart';
import 'package:jplayer/src/presentation/widgets/rating_stars.dart';
import 'package:jplayer/src/presentation/widgets/remove_saved_song.dart';
import 'package:jplayer/src/presentation/widgets/resume_set_button.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/presentation/widgets/get_sheet.dart';
import 'package:jplayer/src/core/share/share_client.dart';
import 'package:jplayer/src/domain/providers/share_provider.dart';
import 'package:optional_features/lidarr.dart' show LidarrException;
import 'package:share_plus/share_plus.dart';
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
  remember,
  watchArtist,
  preview,
  pin,
  editCover,
  editSmartRules,
  refreshSmart,
  saveSmartAsPlaylist,
  deleteSmartPlaylist,
  addToLibrary,
  showFullAlbum,
  downloadToServer,
  deleteFromServer,
  rate,
  aboutFile,
  shareLink,
  order,
  shuffle,
}

const contextMenuLayout =
    <ItemKind, Map<ContextMenuScope, List<ContextMenuEntry>>>{
      ItemKind.song: {
        ContextMenuScope.browse: _songEntries,
        ContextMenuScope.albumPage: _albumSongEntries,
        ContextMenuScope.playlistPage: _songEntries,
        ContextMenuScope.nowPlaying: _songEntries,
        ContextMenuScope.queue: _songEntries,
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
          ContextMenuEntry.shareLink,
        ],
        ContextMenuScope.albumPage: [
          ContextMenuEntry.instantMix,
          ContextMenuEntry.addToPlaylist,
          ContextMenuEntry.playNext,
          ContextMenuEntry.addToQueue,
          ContextMenuEntry.pin,
          ContextMenuEntry.goToArtist,
          ContextMenuEntry.metadataLinks,
          ContextMenuEntry.shareLink,
        ],
      },
      ItemKind.artist: {
        ContextMenuScope.browse: [
          ContextMenuEntry.play,
          ContextMenuEntry.resume,
          ContextMenuEntry.shuffle,
          ContextMenuEntry.instantMix,
          ContextMenuEntry.playNext,
          ContextMenuEntry.addToQueue,
          ContextMenuEntry.download,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.watchArtist,
          ContextMenuEntry.addToPlaylist,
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

/// A song's menu (`SongMenu`): the first four are the big tiles.
const _songEntries = [
  ContextMenuEntry.like,
  ContextMenuEntry.playNext,
  ContextMenuEntry.addToPlaylist,
  ContextMenuEntry.download,
  ContextMenuEntry.rate,
  ContextMenuEntry.addToQueue,
  ContextMenuEntry.instantMix,
  ContextMenuEntry.goToAlbum,
  ContextMenuEntry.goToArtist,
  ContextMenuEntry.pin,
  ContextMenuEntry.metadataLinks,
  ContextMenuEntry.shareLink,
  ContextMenuEntry.aboutFile,
];

const _albumSongEntries = [
  ContextMenuEntry.like,
  ContextMenuEntry.playNext,
  ContextMenuEntry.addToPlaylist,
  ContextMenuEntry.download,
  ContextMenuEntry.rate,
  ContextMenuEntry.addToQueue,
  ContextMenuEntry.instantMix,
  ContextMenuEntry.goToArtist,
  ContextMenuEntry.pin,
  ContextMenuEntry.metadataLinks,
  ContextMenuEntry.shareLink,
  ContextMenuEntry.aboutFile,
];

/// Shown as big tiles at the top of a menu, in this order.
const _tileEntries = [
  ContextMenuEntry.like,
  ContextMenuEntry.playNext,
  ContextMenuEntry.addToPlaylist,
  ContextMenuEntry.download,
];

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
    this.tile,
    this.row,
  });

  /// How the action looks as one of the tiles at the top of a sheet.
  final Widget Function(VoidCallback onTap)? tile;

  /// Drawn in place of the usual row; such an action is only in sheets.
  final WidgetBuilder? row;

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
    ContextMenuEntry.addToPlaylist => RondoIcons.plus,
    ContextMenuEntry.addToQueue => RondoIcons.queue,
    ContextMenuEntry.playNext => RondoIcons.chevronUp,
    ContextMenuEntry.preview => RondoIcons.playOutline,
    ContextMenuEntry.addToLibrary ||
    ContextMenuEntry.addToLidarr => RondoIcons.plus,
    ContextMenuEntry.remember => RondoIcons.bookmark,
    ContextMenuEntry.watchArtist => RondoIcons.bell,
    ContextMenuEntry.instantMix || ContextMenuEntry.genreMix => RondoIcons.mix,
    ContextMenuEntry.download ||
    ContextMenuEntry.downloadToServer => RondoIcons.download,
    ContextMenuEntry.like => active ? RondoIcons.heartFilled : RondoIcons.heart,
    ContextMenuEntry.goToArtist => RondoIcons.user,
    ContextMenuEntry.goToAlbum => RondoIcons.disc,
    ContextMenuEntry.metadataLinks => RondoIcons.external,
    ContextMenuEntry.removeFromQueue ||
    ContextMenuEntry.removeFromPlaylist ||
    ContextMenuEntry.deletePlaylist ||
    ContextMenuEntry.removeMix ||
    ContextMenuEntry.deleteSmartPlaylist ||
    ContextMenuEntry.deleteFromServer => RondoIcons.trash,
    ContextMenuEntry.pin => RondoIcons.pin,
    ContextMenuEntry.editCover => RondoIcons.image,
    ContextMenuEntry.editSmartRules => RondoIcons.sliders,
    ContextMenuEntry.refreshSmart => RondoIcons.refresh,
    ContextMenuEntry.saveSmartAsPlaylist => RondoIcons.playlist,
    ContextMenuEntry.showFullAlbum => RondoIcons.list,
    ContextMenuEntry.rate => RondoIcons.star,
    ContextMenuEntry.order => RondoIcons.sort,
    ContextMenuEntry.shuffle => RondoIcons.shuffle,
    ContextMenuEntry.aboutFile => RondoIcons.file,
    ContextMenuEntry.shareLink => RondoIcons.share,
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
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Row(
            children: [
              RondoIcon(rondoIcon, size: 22, color: iconColor),
              const SizedBox(width: 16),
              Expanded(
                child: DefaultTextStyle.merge(
                  style: RondoText.menuRow.copyWith(color: color),
                  child: label,
                ),
              ),
              if (isSubmenu) const RowChevron(),
            ],
          ),
        ),
      ),
    );
  }

  Widget get menuIcon =>
      Padding(padding: const EdgeInsetsDirectional.only(end: 4), child: icon);

  Widget toMenuItem(MenuController root) => row != null
      ? const SizedBox.shrink()
      : isSubmenu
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
  ContextMenuEntry.shareLink,
  ContextMenuEntry.aboutFile,
};

List<ContextMenuAction> contextMenuActions(
  BuildContext context,
  WidgetRef ref,
  LibraryItem item, {
  required ContextMenuScope scope,
  Future<void> Function(LibraryItem item)? onLike,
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
          ContextMenuEntry.shuffle => actions.shuffle(),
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
          ContextMenuEntry.download when item.kind == ItemKind.artist =>
            actions.saveArtist(),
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
          ContextMenuEntry.watchArtist =>
            ref.read(lidarrClientProvider) != null &&
                    ref.read(lidarrAddVisibleProvider)
                ? actions.watchArtist()
                : null,
          ContextMenuEntry.rate =>
            ref.read(ratingsEnabledProvider) && !item.isRadioStream
                ? actions.rate()
                : null,
          ContextMenuEntry.aboutFile =>
            item.isRadioStream ? null : actions.aboutFile(),
          ContextMenuEntry.shareLink =>
            item.isRadioStream || ref.read(shareMakerProvider) == null
                ? null
                : actions.shareLink(),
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
          ContextMenuEntry.order ||
          ContextMenuEntry.refreshSmart ||
          ContextMenuEntry.removeFromQueue ||
          ContextMenuEntry.removeFromPlaylist ||
          ContextMenuEntry.addToLibrary ||
          ContextMenuEntry.addToLidarr ||
          ContextMenuEntry.remember ||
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
    this.round = false,
  });

  final String title;
  final String? subtitle;
  final ImageProvider? image;

  /// Drawn artwork in place of [image], such as a genre's [GenreArt].
  final Widget? artwork;

  /// A circle: an artist's picture.
  final bool round;
}

Future<void> showContextMenuSheet(
  BuildContext context, {
  required List<ContextMenuAction> actions,
  ContextMenuHeader? header,
}) async {
  if (actions.isEmpty) return;
  var tiles = [
    for (final entry in _tileEntries)
      ...actions.where(
        (action) => action.entry == entry && action.tile != null,
      ),
  ];
  // One or two would be stretched to the whole width; those stay rows.
  // An artist's menu is rows only (board `ArtistMenu`).
  if (tiles.length < 3 ||
      actions.any((action) => action.entry == ContextMenuEntry.shuffle) &&
          // An album's has Shuffle too, and the way to its artist.
          !actions.any(
            (action) => action.entry == ContextMenuEntry.goToArtist,
          )) {
    tiles = const [];
  }
  final rows = [
    for (final action in actions)
      if (!tiles.contains(action)) action,
  ];
  // Under the tiles, and under the stars when there are any.
  final dividerAt = tiles.isEmpty
      ? -1
      : rows.firstOrNull?.entry == ContextMenuEntry.rate
      ? 1
      : 0;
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
            if (header != null)
              SheetItemHeader(
                leading: header.artwork == null
                    ? CoverArt(
                        size: 56,
                        image: header.image,
                        radius: header.round ? 28 : 12,
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox.square(
                          dimension: 56,
                          child: header.artwork,
                        ),
                      ),
                title: header.title,
                subtitle: header.subtitle,
              ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (tiles.isNotEmpty)
                      SheetTiles(
                        children: [
                          for (final action in tiles)
                            action.tile!(() {
                              Navigator.of(sheetContext).pop();
                              action.run?.call().ignore();
                            }),
                        ],
                      ),
                    for (final (index, action) in rows.indexed) ...[
                      if (index == dividerAt) const SheetDivider(),
                      action.row?.call(sheetContext) ??
                          action.toSheetRow(
                            context,
                            onSelected: () => Navigator.of(sheetContext).pop(),
                          ),
                    ],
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

/// The ⋯ button of a row or header (22 px dots, muted, 48 px target).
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
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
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

/// "3 songs added to Night drive", after adding [songs] to each playlist.
String addedToPlaylistsMessage(int songs, List<LibraryItem> playlists) =>
    S.current.addedToPlaylists(
      S.current.songCount(songs),
      playlists.length == 1
          ? playlists.single.name
          : S.current.playlistCount(playlists.length),
    );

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
    this.onDeleted,
  });

  final BuildContext context;
  final WidgetRef ref;
  final LibraryItem item;
  final ContextMenuScope scope;

  /// Called after [item] was deleted, e.g. to leave its page.
  final VoidCallback? onDeleted;

  bool get _mounted => context.mounted;

  bool get _insidePlayer =>
      scope == ContextMenuScope.nowPlaying || scope == ContextMenuScope.queue;

  void _showSnackBar(String message) {
    if (!_mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  bool _guardOffline() {
    if (!ref.read(isOfflineProvider)) return false;
    _showSnackBar('Not available offline');
    return true;
  }

  void _navigate(Routes route, String key, Object target) {
    if (!_mounted) return;
    final extra = {key: target};
    if (context.findAncestorWidgetOfExactType<LandscapePlayer>() != null) {
      // The landscape player lies over the app's pages, not on one of them.
      ref.read(landscapePlayerCollapsedProvider.notifier).state = true;
      GoRouter.of(context).goNamed(route.name, extra: extra);
    } else if (_insidePlayer) {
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

  ContextMenuAction shuffle() => ContextMenuAction(
    entry: ContextMenuEntry.shuffle,
    icon: const RondoIcon(RondoIcons.shuffle),
    label: Text(S.of(context).shuffleEverything),
    run: () async {
      final notifier = ref.read(setPlaybackProvider.notifier);
      try {
        final result = await notifier.shufflePlay(
          item,
          () => notifier.artistSongs(item.id),
        );
        if (result == SetPlaybackResult.empty) {
          _showSnackBar(S.current.nothingToPlayIn(item.name));
        }
      } on Object {
        _showSnackBar(S.current.couldNotPlay(item.name));
      }
    },
  );

  /// Saves every album of the artist that isn't on this phone yet, after
  /// saying how much that is.
  ContextMenuAction saveArtist() => ContextMenuAction(
    entry: ContextMenuEntry.download,
    icon: const RondoIcon(RondoIcons.download),
    label: Text(
      switch (item.albumCount) {
        final count? when count > 0 => S.of(context).saveAllAlbums(count),
        _ => S.of(context).saveOnThisPhone,
      },
    ),
    run: () async {
      if (_guardOffline()) return;
      final s = S.current;
      final client = ref.read(mediaServerClientProvider);
      final database = ref.read(downloadDatabaseProvider);
      final manager = ref.read(downloadManagerProvider);
      final messenger = ScaffoldMessenger.maybeOf(context);
      void say(String text) =>
          messenger?.showSnackBar(SnackBar(content: Text(text)));
      final missing = <(LibraryItem, List<LibraryItem>)>[];
      try {
        final page = await client.getAlbums(
          LibraryQuery(
            sort: ItemSort.releaseDate,
            direction: SortDirection.descending,
            artistIds: [item.id],
          ),
        );
        final albums = [
          for (final album in page.items)
            if (!await database.isAlbumDownloaded(album.id)) album,
        ];
        for (final chunk in albums.slices(_albumSongsConcurrency)) {
          final songs = await Future.wait([
            for (final album in chunk) client.getSongs(album.id),
          ]);
          for (final (i, album) in chunk.indexed) {
            missing.add((album, songs[i].items));
          }
        }
      } on Object {
        return say(s.couldNotLoadSongs);
      }
      if (missing.isEmpty) return say(s.everythingSaved(item.name));
      if (!_mounted) return;
      final sizes = [
        for (final (_, songs) in missing)
          for (final song in songs) song.audioSources.firstOrNull?.size,
      ];
      final albums = s.albumCount(missing.length);
      final confirmed = await showConfirmDialog(
        context,
        title: s.saveArtistTitle(item.name),
        message: sizes.contains(null) || sizes.isEmpty
            ? s.saveArtistNoteNoSize(albums)
            : s.saveArtistNote(albums, FileFacts.size(sizes.nonNulls.sum)),
        confirmLabel: s.save,
      );
      if (!confirmed) return;
      say(s.savingAlbums(missing.length));
      var failed = 0;
      for (final (album, songs) in missing) {
        try {
          await manager.downloadAlbum(album, songs);
        } on Object {
          failed++;
        }
      }
      if (failed > 0) {
        say(s.couldNotSaveSome('$failed', '${missing.length}'));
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
    tile: (onTap) => SheetTile(
      icon: RondoIcons.plus,
      label: S.of(context).addTo,
      onTap: onTap,
    ),
    run: () async {
      if (item.octoExternal && _guardOffline()) return;
      final playlists = await showPlaylistPicker(
        context,
        title: item.name,
        songId: item.kind == ItemKind.song ? item.id : null,
      );
      if (playlists == null || !_mounted) return;
      final List<List<LibraryItem>> batches;
      try {
        batches = item.kind == ItemKind.artist
            ? await _artistAlbumSongs()
            : [await _queueableSongs()];
      } on Object {
        _showSnackBar(S.current.couldNotAdd(item.name));
        return;
      }
      final client = ref.read(mediaServerClientProvider);
      var added = 0;
      var target = playlists.first;
      try {
        for (final playlist in playlists)
          for (final songs in batches) {
            target = playlist;
            if (songs.isEmpty) continue;
            if (songs.any((song) => song.octoExternal)) {
              // One at a time, to keep the order; each may need copying first.
              _showSnackBar(S.current.copyingToLibrary);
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
                added++;
              }
              continue;
            }
            await client.addPlaylistItems(
              playlistId: playlist.id,
              itemIds: [for (final song in songs) song.id],
            );
            added += songs.length;
          }
      } on Object {
        if (added > 0) {
          for (final playlist in playlists) {
            ref.read(downloadSyncProvider).syncPlaylist(playlist.id);
          }
        }
        _showSnackBar(S.current.couldNotAddTo(item.name, target.name));
        return;
      }
      if (added == 0) {
        _showSnackBar(S.current.nothingToAdd(item.name));
        return;
      }
      for (final playlist in playlists) {
        ref.read(downloadSyncProvider).syncPlaylist(playlist.id);
      }
      final waiting = playlists.any(
        (playlist) => ref
            .read(pendingChangesProvider.notifier)
            .hasPlaylistEdits(playlist.id),
      );
      _showSnackBar(
        waiting
            ? S.current.addedWaiting
            : addedToPlaylistsMessage(added ~/ playlists.length, playlists),
      );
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
    icon: const Icon(Icons.image_outlined),
    label: Text(S.current.changeCover),
    run: () async {
      if (!_mounted) return;
      await showPlaylistCoverEditor(context, item);
    },
  );

  ContextMenuAction editSmartRules() => ContextMenuAction(
    entry: ContextMenuEntry.editSmartRules,
    icon: const Icon(Icons.tune),
    label: const Text('Edit rules'),
    run: () async {
      if (!_mounted) return;
      await smart_actions.editSmartPlaylist(context, ref, item.id);
    },
  );

  ContextMenuAction saveSmartAsPlaylist() => ContextMenuAction(
    entry: ContextMenuEntry.saveSmartAsPlaylist,
    icon: const Icon(Icons.playlist_add),
    label: const Text('Save as playlist'),
    run: () async {
      if (!_mounted) return;
      await smart_actions.saveSmartAsPlaylist(context, ref, item.id);
    },
  );

  ContextMenuAction deletePlaylist() => ContextMenuAction(
    entry: ContextMenuEntry.deletePlaylist,
    icon: const Icon(Icons.delete_outline),
    label: const Text('Delete playlist'),
    run: () async {
      if (!_mounted || _guardOffline()) return;
      final confirmed = await showConfirmDialog(
        context,
        title: 'Delete ${item.name}?',
        message:
            'The playlist is deleted from the server. '
            'The songs stay in your library.',
        confirmLabel: 'Delete',
        destructive: true,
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
      await smart_actions.deleteSmartPlaylist(context, ref, item);
    },
  );

  ContextMenuAction playNext() => ContextMenuAction(
    entry: ContextMenuEntry.playNext,
    icon: const Icon(Icons.playlist_play),
    label: Text(
      item.kind == ItemKind.artist
          ? S.of(context).playAfterThisSong
          : 'Play next',
    ),
    tile: (onTap) => SheetTile(
      icon: RondoIcons.chevronUp,
      label: S.of(context).playNext,
      onTap: onTap,
    ),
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
      ItemKind.artist => playback.artistSongs(item.id),
      _ => const [],
    };
  }

  ContextMenuAction instantMix() => ContextMenuAction(
    entry: ContextMenuEntry.instantMix,
    icon: const _SvgIcon(SvgPictures.compassIcon),
    label: Text(switch (item.kind) {
      ItemKind.album => 'Start album mix',
      ItemKind.artist => S.of(context).mixFromArtist,
      _ => S.of(context).playSongsLikeThis,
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
    tile: (onTap) => _DownloadState(
      item: item,
      builder: (saved) => SheetTile(
        icon: saved ? RondoIcons.checkCircle : RondoIcons.download,
        label: saved ? S.of(context).saved : S.of(context).save,
        on: saved,
        onTap: onTap,
      ),
    ),
    run: () async {
      final manager = ref.read(downloadManagerProvider);
      final database = ref.read(downloadDatabaseProvider);
      final client = ref.read(mediaServerClientProvider);
      final messenger = ScaffoldMessenger.maybeOf(context);
      final downloading = ref.read(downloadProgressProvider(item.id)) != null;
      void removed() => messenger?.showSnackBar(
        SnackBar(content: Text(S.of(context).removedFromPhone(item.name))),
      );
      switch (item.kind) {
        case ItemKind.song:
          if (await database.isSongDownloaded(item.id)) {
            if (!_mounted) return;
            if (await confirmRemoveSavedSong(context, ref, item)) removed();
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
      label: Text(
        isFavorite ? 'Remove from favourites' : 'Add to favourites',
      ),
      tile: (onTap) => SheetTile(
        icon: isFavorite ? RondoIcons.heartFilled : RondoIcons.heart,
        label: isFavorite ? S.of(context).loved : S.of(context).love,
        on: isFavorite,
        onTap: onTap,
      ),
      run: () async {
        // A song from Octo is saved by its server at once.
        if (item.octoExternal && _guardOffline()) return;
        await onLike(item);
      },
    );
  }

  /// "Your rating" with its stars, which work without closing the menu.
  ContextMenuAction rate() => ContextMenuAction(
    entry: ContextMenuEntry.rate,
    icon: const Icon(Icons.star_border),
    label: Text(S.of(context).yourRating),
    row: (context) => _RatingRow(item: item),
  );

  ContextMenuAction aboutFile() => ContextMenuAction(
    entry: ContextMenuEntry.aboutFile,
    icon: const Icon(Icons.info_outline),
    label: Text(S.of(context).aboutThisFile),
    run: () async {
      if (_mounted) await showAboutFile(context, item);
    },
  );

  /// A web link that plays this album from the listener's own server, for
  /// anyone, with no account.
  ContextMenuAction shareLink() => ContextMenuAction(
    entry: ContextMenuEntry.shareLink,
    icon: const RondoIcon(RondoIcons.share, size: 22),
    label: const Text('Share link'),
    run: () async {
      final maker = ref.read(shareMakerProvider);
      if (maker == null) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      void say(String text) => messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
      try {
        final link = await maker.link(item);
        await SharePlus.instance.share(
          ShareParams(text: link.toString(), subject: item.name),
        );
      } on ShareException catch (error) {
        say(switch (error.error) {
          ShareError.auth => 'The share service didn’t accept your login',
          ShareError.notSupported => 'This can’t be shared as a link',
          ShareError.unavailable => 'Couldn’t reach the share service',
        });
      } on Object {
        say('Couldn’t make the link');
      }
    },
  );

  ContextMenuAction pin() => ContextMenuAction(
    entry: ContextMenuEntry.pin,
    icon: _PinState(item: item, builder: _pinIcon),
    label: _PinState(
      item: item,
      builder: _pinLabel,
    ),
    run: () => ref.read(pinsProvider.notifier).toggle(item),
  );

  static Widget _pinIcon(bool isPinned) =>
      Icon(isPinned ? Icons.push_pin : Icons.push_pin_outlined);

  static Widget _pinLabel(bool isPinned) =>
      Text(isPinned ? S.current.takeOffHome : S.current.keepOnHome);

  /// Lidarr gets what the artist releases from now on.
  ContextMenuAction watchArtist() => ContextMenuAction(
    entry: ContextMenuEntry.watchArtist,
    icon: const RondoIcon(RondoIcons.bell, size: 22),
    label: Text(S.current.watchTheirNew),
    run: () async {
      if (_guardOffline()) return;
      final musicBrainzId = libraryArtistKey(item).musicBrainzId;
      await showGetSheet(
        context,
        LidarrArtistTarget(
          CatalogArtist(
            source: musicBrainzId == null
                ? ''
                : MusicBrainzCatalogSource.sourceId,
            id: musicBrainzId ?? '',
            name: item.name,
          ),
        ),
        everything: false,
      );
    },
  );

  ContextMenuAction addToLibrary() => ContextMenuAction(
    entry: ContextMenuEntry.addToLibrary,
    icon: const Icon(Icons.library_add_outlined),
    label: const Text('Add to library'),
    run: () async {
      if (_guardOffline()) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      final added = await ref.read(externalLibraryProvider).addSong(item);
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            added ? addedToLibraryMessage : 'Could not add "${item.name}"',
          ),
        ),
      );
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
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            result.started > 0
                ? serverDownloadMessage(result.started)
                : 'Could not download "${item.name}" to the server',
          ),
        ),
      );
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
        final confirmed = await showConfirmDialog(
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
          destructive: true,
        );
        if (!confirmed) return;
        void say(String text) => messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(text)));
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
    final name =
        item.effectiveArtists.firstOrNull?.name ??
        item.albumArtist ??
        item.artistLabel;
    if (name.trim().isEmpty) return;
    final source = item.externalAlbum?['source'] as String?;
    final artistId =
        (item.externalAlbum?['additionalData']
            as Map<String, dynamic>?)?['artistId']
            as String?;
    final found = await resolveArtistTarget(
      ref,
      artistName: name,
      external: true,
      catalogSourceId: source,
      catalogArtistId: artistId,
    );
    if (found.owned case final owned?) {
      return _navigate(Routes.artist, 'artist', owned);
    }
    final artist = found.catalog;
    if (artist == null) return _showSnackBar(S.current.noPageFor(name));
    _navigate(Routes.catalogArtist, 'artist', artist);
  }

  ContextMenuAction goToArtist() => ContextMenuAction(
    entry: ContextMenuEntry.goToArtist,
    icon: const Icon(CupertinoIcons.person),
    label: const Text('Go to artist'),
    run: () async {
      if (item.octoExternal) return _goToExternalArtist();
      final artist = item.effectiveArtists.firstOrNull;
      final name = artist?.name ?? item.albumArtist ?? item.artistLabel;
      final found = await resolveArtistTarget(
        ref,
        artistId: artist?.id,
        artistName: name,
      );
      if (found.owned case final owned?) {
        return _navigate(Routes.artist, 'artist', owned);
      }
      if (found.catalog case final catalog?) {
        return _navigate(Routes.catalogArtist, 'artist', catalog);
      }
      if (name.trim().isNotEmpty) {
        _showSnackBar(S.current.noPageFor(name));
      }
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

class _RatingRow extends ConsumerStatefulWidget {
  const _RatingRow({required this.item});

  final LibraryItem item;

  @override
  ConsumerState<_RatingRow> createState() => _RatingRowState();
}

class _RatingRowState extends ConsumerState<_RatingRow> {
  late var _rating =
      ref.read(givenRatingsProvider)[widget.item.id] ??
      widget.item.userData.rating;

  Future<void> _rate(int rating) async {
    final saved = await ref
        .read(barControlsProvider)
        .rate(widget.item.copyWith.userData(rating: _rating), rating);
    if (saved) {
      if (mounted) setState(() => _rating = rating);
      return;
    }
    if (mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('This action needs a connection')),
      );
    }
    throw StateError('Rating not saved');
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Expanded(
              child: Text(
                S.of(context).yourRating,
                style: RondoText.menuRow.copyWith(color: p.text),
              ),
            ),
            RatingStars(
              rating: _rating,
              size: 24,
              spacing: 6,
              color: p.text,
              emptyColor: p.muted,
              touchPadding: const EdgeInsets.symmetric(vertical: 12),
              onChanged: _rate,
            ),
          ],
        ),
      ),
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
