import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/discovered_servers_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/server_logo.dart';

enum ServerUrlFieldMode { discovering, manual, selected }

class ServerUrlField extends StatefulWidget {
  const ServerUrlField({
    required this.mode,
    required this.controller,
    required this.focusNode,
    required this.servers,
    required this.onEdit,
    required this.onSelect,
    this.selected,
    this.suffixIcon,
    this.scanning = false,
    super.key,
  });

  static const discoveringPlaceholder = 'Auto discovering...';
  static const ValueKey<String> surfaceKey = ValueKey(
    'serverUrlFieldSurface',
  );
  static const radius = 12.0;

  final ServerUrlFieldMode mode;
  final TextEditingController controller;
  final FocusNode focusNode;
  final List<DiscoveredServer> servers;
  final DiscoveredServer? selected;
  final VoidCallback onEdit;
  final ValueChanged<DiscoveredServer> onSelect;
  final Widget? suffixIcon;
  final bool scanning;

  @override
  State<ServerUrlField> createState() => _ServerUrlFieldState();
}

class _ServerUrlFieldState extends State<ServerUrlField> {
  bool _menuOpen = false;

  BorderRadius get _surfaceRadius => _menuOpen
      ? const BorderRadius.vertical(top: Radius.circular(ServerUrlField.radius))
      : BorderRadius.circular(ServerUrlField.radius);

  @override
  Widget build(BuildContext context) {
    final server = widget.selected;
    if (widget.mode != ServerUrlFieldMode.selected || server == null) {
      return RondoTextField(
        label: S.of(context).serverUrl,
        hint: widget.mode == ServerUrlFieldMode.discovering
            ? ServerUrlField.discoveringPlaceholder
            : null,
        keyboardType: TextInputType.url,
        controller: widget.controller,
        focusNode: widget.focusNode,
        textInputAction: TextInputAction.next,
        trailing: widget.mode == ServerUrlFieldMode.discovering
            ? const DiscoveringSpinner()
            : widget.suffixIcon,
      );
    }
    final p = AppPalette.from(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context).serverUrl,
          style: RondoText.label.copyWith(color: p.muted),
        ),
        const SizedBox(height: 4),
        _selectedServer(server),
      ],
    );
  }

  Widget _selectedServer(DiscoveredServer server) {
    final p = AppPalette.from(context);
    final expandable = widget.servers.length > 1;
    return Builder(
      builder: (fieldContext) => Material(
        key: ServerUrlField.surfaceKey,
        color: p.raised,
        borderRadius: _surfaceRadius,
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                mouseCursor: WidgetStateMouseCursor.clickable,
                onTap: expandable ? () => _openDropdown(fieldContext) : null,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 46),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                    child: Row(
                      children: [
                        Expanded(child: serverSummary(context, server)),
                        if (widget.scanning) const DiscoveringSpinner(),
                        if (expandable)
                          Icon(
                            Icons.keyboard_arrow_down,
                            color: p.muted,
                            size: 22,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: widget.onEdit,
              visualDensity: VisualDensity.compact,
              tooltip: S.of(context).enterServerAddress,
              icon: Icon(Icons.edit, color: p.muted, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openDropdown(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (box == null || overlay == null) return;

    final topLeft = box.localToGlobal(
      box.size.bottomLeft(Offset.zero),
      ancestor: overlay,
    );
    final bottomRight = box.localToGlobal(
      box.size.bottomRight(Offset.zero),
      ancestor: overlay,
    );

    setState(() => _menuOpen = true);
    final picked = await showMenu<DiscoveredServer>(
      context: context,
      color: AppPalette.from(context).surface,
      position: RelativeRect.fromRect(
        Rect.fromPoints(topLeft, bottomRight),
        Offset.zero & overlay.size,
      ),
      constraints: BoxConstraints(
        minWidth: box.size.width,
        maxWidth: box.size.width,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(ServerUrlField.radius),
        ),
      ),
      items: [
        for (final server in widget.servers)
          PopupMenuItem<DiscoveredServer>(
            value: server,
            padding: EdgeInsets.zero,
            child: _HoverableServer(server: server),
          ),
      ],
    );
    if (mounted) setState(() => _menuOpen = false);
    if (picked != null) widget.onSelect(picked);
  }
}

Widget serverSummary(BuildContext context, DiscoveredServer server) {
  final p = AppPalette.from(context);
  return Row(
    children: [
      SvgPicture.asset(serverLogoAsset(server.serverType), height: 22),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              server.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: RondoText.rowTitle.copyWith(color: p.text),
            ),
            Text(
              server.serverUrl,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: RondoText.caption.copyWith(color: p.muted),
            ),
          ],
        ),
      ),
    ],
  );
}

class _HoverableServer extends StatefulWidget {
  const _HoverableServer({required this.server});

  final DiscoveredServer server;

  @override
  State<_HoverableServer> createState() => _HoverableServerState();
}

class _HoverableServerState extends State<_HoverableServer> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: Container(
      color: _hovered
          ? AppPalette.from(context).text.withValues(alpha: 0.06)
          : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: serverSummary(context, widget.server),
    ),
  );
}

class DiscoveringSpinner extends StatelessWidget {
  const DiscoveringSpinner({super.key});

  @override
  Widget build(BuildContext context) => Center(
    widthFactor: 1,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: SizedBox.square(
        dimension: 18,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppPalette.from(context).muted,
        ),
      ),
    ),
  );
}
