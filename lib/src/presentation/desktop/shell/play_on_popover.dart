import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/upnp/upnp_renderer.dart';
import 'package:jplayer/src/domain/playback/cast_playback_target.dart';
import 'package:jplayer/src/domain/playback/control_point_host_provider.dart';
import 'package:jplayer/src/domain/playback/output_controller.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/playback/speaker_clusters.dart';
import 'package:jplayer/src/domain/playback/upnp_playback_target.dart';
import 'package:jplayer/src/domain/providers/cast_devices_provider.dart';
import 'package:jplayer/src/domain/providers/device_volume_provider.dart';
import 'package:jplayer/src/domain/providers/speaker_groups_provider.dart';
import 'package:jplayer/src/domain/providers/upnp_renderers_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/system/audio_output.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/playback_target_picker.dart'
    show visibleRenderers;
import 'package:optional_features/upnp_quirks.dart';

/// `D-PlayOn`: where the music plays. This computer (and its audio
/// output), then the DLNA renderers and speaker groups on the network.
///
/// Chromecast goes through Rondo's own Cast sender (core/cast/desktop).
Future<void> showPlayOnPopover(BuildContext anchor) => showDeskPopover(
  anchor,
  endInset: 60,
  label: S.of(anchor).playOn,
  builder: (context) => const PlayOnPopover(),
);

class PlayOnPopover extends ConsumerStatefulWidget {
  const PlayOnPopover({super.key});

  @override
  ConsumerState<PlayOnPopover> createState() => _PlayOnPopoverState();
}

class _PlayOnPopoverState extends ConsumerState<PlayOnPopover> {
  SpeakerGroupsNotifier? _household;
  CastDevicesNotifier? _cast;

  /// Whether the group that plays shows its members.
  var _editing = false;

  /// The target being connected to.
  String? _connecting;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final household = ref.read(speakerGroupsProvider.notifier);
      _household = household;
      household.watch();
      final cast = ref.read(castDevicesProvider.notifier);
      _cast = cast;
      cast.start();
      unawaited(ref.read(upnpRenderersProvider.notifier).refresh());
    });
  }

  @override
  void dispose() {
    _household?.unwatch();
    _cast?.stop();
    super.dispose();
  }

  OutputController get _outputs => ref.read(outputControllerProvider);

  void _close() {
    if (mounted) Navigator.of(context).pop();
  }

  void _selectLocal() {
    unawaited(_outputs.playHere());
    _close();
  }

  Future<void> _connectTo(PlaybackTarget target) async {
    setState(() => _connecting = target.id);
    await _outputs.playOn(target);
    if (!mounted) return;
    final active = ref.read(playbackTargetProvider);
    if (active.id == target.id && active.state.status != PlaybackStatus.error) {
      _close();
      return;
    }
    setState(() => _connecting = null);
  }

  Future<void> _selectCluster(SpeakerCluster cluster) async {
    final coordinator = cluster.coordinator;
    if (coordinator != null) {
      return _connectTo(UpnpPlaybackTarget(coordinator));
    }
    final location = cluster.coordinatorLocation;
    if (location == null) return;
    setState(() => _connecting = cluster.members.first.id);
    final described = await ref
        .read(upnpControlPointProvider)
        .describe(location);
    if (!mounted) return;
    setState(() => _connecting = null);
    if (described == null) return;
    ref.read(upnpRenderersProvider.notifier).adopt(described);
    await _connectTo(UpnpPlaybackTarget(described));
  }

  Future<void> _pickOutput(BuildContext anchor) {
    final s = S.of(context);
    final outputs = ref.read(audioOutputProvider);
    return showDeskMenu(
      anchor,
      position: menuAnchorBelow(anchor),
      width: 300,
      entries: [
        for (final device in outputs.devices)
          DeskMenuItem(
            label: device.name == 'auto'
                ? s.systemDefaultOutput
                : audioOutputName(device),
            checked: device.name == outputs.current.name,
            onSelected: () => unawaited(
              ref.read(audioOutputProvider.notifier).select(device),
            ),
          ),
        if (outputs.devices.isEmpty)
          DeskMenuItem(label: s.systemDefaultOutput, checked: true),
      ],
    );
  }

  static String _dlnaSubtitle(UpnpRenderer renderer, Set<String> shared) => [
    'DLNA',
    if (shared.contains(renderer.name)) renderer.host,
    ?renderer.model,
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final active = ref.watch(playbackTargetProvider);
    final household = ref.watch(speakerGroupsProvider);
    final discovery = ref.watch(upnpRenderersProvider);
    final host = ref.watch(controlPointHostProvider);
    final outputs = ref.watch(audioOutputProvider);
    final cast = ref.watch(castDevicesProvider);
    final scanning = discovery.scanning || cast.scanning;
    // A receiver that speaks both Cast and DLNA is listed once, as Cast.
    final renderers = visibleRenderers(
      discovery.renderers,
      castDevices: cast.devices,
      host: host,
      activeId: active.id,
    );
    final local = active.kind == PlaybackTargetKind.local;
    final seen = <String>{};
    final shared = {
      for (final renderer in renderers)
        if (!seen.add(renderer.name)) renderer.name,
    };
    final clusters = speakerClusters(renderers, household.topology);
    final activeId = !local && active is UpnpPlaybackTarget ? active.id : null;

    String? blocked(UpnpRenderer renderer) =>
        castingBlockedReason(deviceHoldsQueue: renderer.holdsQueue, host: host);

    Widget rendererRow(
      UpnpRenderer renderer, {
      required String subtitle,
      required VoidCallback? onPressed,
      bool selected = false,
      Widget? action,
    }) => _TargetRow(
      icon: DeskIcons.playOn,
      title: renderer.name,
      subtitle: blocked(renderer) ?? subtitle,
      selected: selected,
      busy: _connecting == renderer.id || household.busy.contains(renderer.id),
      action: action,
      onPressed: blocked(renderer) != null || _connecting != null
          ? null
          : onPressed,
    );

    final network = <Widget>[
      for (final device in cast.devices) ...[
        _TargetRow(
          icon: DeskIcons.playOn,
          title: device.friendlyName,
          subtitle: 'Chromecast',
          selected: active.id == 'cast:${device.deviceID}',
          busy: _connecting == 'cast:${device.deviceID}',
          onPressed: _connecting != null
              ? null
              : active.id == 'cast:${device.deviceID}'
              ? _close
              : () => unawaited(_connectTo(CastPlaybackTarget(device))),
        ),
        if (active.id == 'cast:${device.deviceID}') const _VolumeRow(),
      ],
      for (final cluster in clusters)
        _cluster(
          cluster,
          household,
          activeId: activeId,
          row: rendererRow,
          shared: shared,
        ),
      for (final renderer in renderers)
        if (!renderer.isGroupable)
          rendererRow(
            renderer,
            subtitle: _dlnaSubtitle(renderer, shared),
            selected: renderer.id == activeId,
            onPressed: renderer.id == activeId
                ? _close
                : () => unawaited(_connectTo(UpnpPlaybackTarget(renderer))),
          ),
    ];

    return Container(
      width: 380,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height - 140,
      ),
      padding: const EdgeInsets.fromLTRB(10, 20, 10, 16),
      decoration: BoxDecoration(
        color: palette.elevated,
        borderRadius: BorderRadius.circular(DeskRadius.panel),
        border: Border.all(color: palette.divider),
        boxShadow: DeskShadow.floating(palette),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          s.playOn,
                          style: DeskText.dialogTitle.copyWith(
                            fontSize: 20,
                            color: palette.text,
                          ),
                        ),
                      ),
                    ),
                    if (scanning)
                      SizedBox.square(
                        dimension: 36,
                        child: Center(
                          child: SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: palette.muted,
                            ),
                          ),
                        ),
                      )
                    else
                      DeskIconButton(
                        icon: DeskIcons.refresh,
                        label: s.scanAgain,
                        iconSize: 18,
                        color: palette.muted,
                        onPressed: () {
                          _cast?.refresh();
                          unawaited(
                            ref.read(upnpRenderersProvider.notifier).refresh(),
                          );
                        },
                      ),
                  ],
                ),
              ),
              _TargetRow(
                icon: DeskIcons.monitor,
                title: s.thisComputer,
                subtitle: local ? s.playingHere : null,
                selected: local,
                onPressed: local ? _close : _selectLocal,
              ),
              if (local) const _VolumeRow(),
              Padding(
                padding: const EdgeInsets.fromLTRB(68, 0, 10, 8),
                child: Builder(
                  builder: (anchor) => Semantics(
                    label: s.changeOutput,
                    child: DeskSelect(
                      label: outputs.automatic
                          ? s.systemDefaultOutput
                          : audioOutputName(outputs.current),
                      width: 282,
                      onPressed: () => unawaited(_pickOutput(anchor)),
                    ),
                  ),
                ),
              ),
              Container(
                height: 1,
                margin: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                color: palette.divider,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
                child: Row(
                  spacing: 8,
                  children: [
                    Text(
                      s.onYourNetwork,
                      style: DeskText.caption.copyWith(color: palette.muted),
                    ),
                    DeskBadge(s.beta),
                  ],
                ),
              ),
              ...network,
              if (renderers.isEmpty && cast.devices.isEmpty && !scanning)
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
                  child: Text(
                    s.noCastOrDlnaDevices,
                    style: DeskText.caption.copyWith(color: palette.muted),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cluster(
    SpeakerCluster cluster,
    SpeakerGroupsState household, {
    required String? activeId,
    required Set<String> shared,
    required Widget Function(
      UpnpRenderer renderer, {
      required String subtitle,
      required VoidCallback? onPressed,
      bool selected,
      Widget? action,
    })
    row,
  }) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final isActive = activeId != null && cluster.contains(activeId);
    final together = cluster.members.length > 1;
    final notifier = ref.read(speakerGroupsProvider.notifier);
    if (!together) {
      final renderer = cluster.members.single;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row(
            renderer,
            subtitle: _dlnaSubtitle(renderer, shared),
            selected: renderer.id == activeId,
            onPressed: isActive
                ? _close
                : () => unawaited(_selectCluster(cluster)),
            action: activeId != null && !isActive
                ? _GroupPill(
                    text: s.group,
                    label: s.addToGroup(renderer.name),
                    onPressed: () => unawaited(notifier.join(renderer.id)),
                  )
                : null,
          ),
          if (isActive) const _VolumeRow(),
        ],
      );
    }
    final names = cluster.members.map((r) => r.name).toList();
    return Container(
      padding: EdgeInsets.only(bottom: isActive ? 6 : 0),
      decoration: BoxDecoration(
        color: isActive ? palette.raised.withValues(alpha: 0.5) : null,
        borderRadius: BorderRadius.circular(DeskRadius.button),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TargetRow(
            icon: DeskIcons.playOn,
            title: names.join(', '),
            subtitle: s.dlnaSpeakerGroup,
            selected: isActive,
            busy: cluster.members.any(
              (r) => _connecting == r.id || household.busy.contains(r.id),
            ),
            onPressed: _connecting != null
                ? null
                : isActive
                ? _close
                : () => unawaited(_selectCluster(cluster)),
            action: isActive
                ? _GroupPill(
                    text: _editing ? s.done : s.edit,
                    label: s.editGroup,
                    onPressed: () => setState(() => _editing = !_editing),
                  )
                : null,
          ),
          if (isActive) ...[
            _VolumeRow(label: s.groupVolume),
            if (_editing)
              for (final member in cluster.members)
                _MemberVolume(
                  renderer: member,
                  volume: household.volumes[member.id],
                  onLeave: member.id == activeId
                      ? null
                      : () => unawaited(notifier.leave(member.id)),
                ),
          ],
        ],
      ),
    );
  }
}

/// One place to play: icon box, two lines, an optional action, and a tick
/// when it is playing there.
class _TargetRow extends StatelessWidget {
  const _TargetRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onPressed,
    this.selected = false,
    this.busy = false,
    this.action,
  });

  final DeskIcons icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final bool busy;
  final Widget? action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final enabled = onPressed != null;
    return DeskPressable(
      onPressed: onPressed,
      selected: selected,
      label: [title, ?subtitle].join(', '),
      builder: (context, hovered) => Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: hovered && enabled ? hoverFill(palette) : null,
          borderRadius: BorderRadius.circular(DeskRadius.button),
        ),
        child: Row(
          spacing: 14,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: palette.raised,
                borderRadius: BorderRadius.circular(DeskRadius.button),
              ),
              child: DeskIcon(
                icon,
                size: 21,
                color: selected ? palette.accent : palette.text,
              ),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.body.copyWith(
                      color: selected
                          ? palette.accent
                          : enabled
                          ? palette.text
                          : palette.muted,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.caption.copyWith(color: palette.muted),
                    ),
                ],
              ),
            ),
            if (busy)
              SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: palette.muted,
                ),
              )
            else if (action != null)
              action!
            else if (selected)
              DeskIcon(DeskIcons.check, size: 20, color: palette.accent),
          ],
        ),
      ),
    );
  }
}

/// The volume of where the music plays now.
class _VolumeRow extends ConsumerWidget {
  const _VolumeRow({this.label});

  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final volume = ref.watch(deviceVolumeProvider);
    final notifier = ref.read(deviceVolumeProvider.notifier);
    return _SliderRow(
      label: label ?? s.volume,
      labelColor: label == null ? null : palette.text,
      value: volume.effectiveLevel,
      onChanged: (value) => unawaited(notifier.setLevel(value, settle: false)),
      onChangeEnd: (value) => unawaited(notifier.setLevel(value)),
    );
  }
}

class _MemberVolume extends ConsumerWidget {
  const _MemberVolume({
    required this.renderer,
    required this.volume,
    required this.onLeave,
  });

  final UpnpRenderer renderer;
  final int? volume;
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final notifier = ref.read(speakerGroupsProvider.notifier);
    return _SliderRow(
      label: renderer.name,
      labelColor: palette.muted,
      value: (volume ?? 0) / 100,
      enabled: volume != null,
      onChanged: (value) => unawaited(
        notifier.setMemberVolume(renderer.id, value, settle: false),
      ),
      onChangeEnd: (value) =>
          unawaited(notifier.setMemberVolume(renderer.id, value)),
      trailing: onLeave == null
          ? null
          : _GroupButton(
              label: s.removeFromGroup(renderer.name),
              icon: DeskIcons.close,
              onPressed: onLeave!,
            ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.labelColor,
    this.onChangeEnd,
    this.enabled = true,
    this.trailing,
  });

  final String label;

  /// Null shows a speaker in place of the words.
  final Color? labelColor;
  final double value;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;
  final bool enabled;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final slider = DeskSlider(
      value: value.clamp(0, 1),
      label: label,
      color: palette.text,
      onChanged: enabled ? onChanged : null,
      onChangeEnd: onChangeEnd,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(68, 0, 10, 6),
      child: SizedBox(
        height: 32,
        child: Row(
          spacing: 12,
          children: [
            if (labelColor == null)
              DeskIcon(DeskIcons.volume, size: 17, color: palette.muted)
            else
              SizedBox(
                width: 102,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.caption.copyWith(color: labelColor),
                ),
              ),
            Expanded(child: slider),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// "Group" and "Edit" on a speaker's row.
class _GroupPill extends StatelessWidget {
  const _GroupPill({
    required this.text,
    required this.label,
    required this.onPressed,
  });

  final String text;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: PillButton(label: text, height: 34, onPressed: onPressed),
  );
}

class _GroupButton extends StatelessWidget {
  const _GroupButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final DeskIcons icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DeskIconButton(
    icon: icon,
    label: label,
    size: 26,
    iconSize: 14,
    onPressed: onPressed,
  );
}
