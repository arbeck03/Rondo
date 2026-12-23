import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_chrome_cast/flutter_chrome_cast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/cast/cast_runtime.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/platform/system_outputs.dart';
import 'package:jplayer/src/core/upnp/upnp_renderer.dart';
import 'package:jplayer/src/domain/playback/cast_playback_target.dart';
import 'package:jplayer/src/domain/playback/control_point_host_provider.dart';
import 'package:jplayer/src/domain/playback/output_controller.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/playback/speaker_clusters.dart';
import 'package:jplayer/src/domain/playback/upnp_playback_target.dart';
import 'package:jplayer/src/domain/providers/cast_devices_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/device_volume_provider.dart';
import 'package:jplayer/src/domain/providers/speaker_groups_provider.dart';
import 'package:jplayer/src/domain/providers/upnp_renderers_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/line_slider.dart';
import 'package:jplayer/src/presentation/widgets/volume_control.dart';
import 'package:optional_features/jellybox_cloud.dart';
import 'package:optional_features/upnp_quirks.dart';


typedef ActiveDevice = ({String name, IconData icon});

final activeDeviceProvider = Provider<ActiveDevice?>((ref) {
  final elsewhere = ref.watch(remoteRendererProvider);
  if (elsewhere != null) {
    return (
      name: elsewhere.name,
      icon: conductorDeviceIcon(elsewhere.platform),
    );
  }
  final target = ref.watch(playbackTargetProvider);
  if (target.kind == PlaybackTargetKind.local) {
    return null;
  }
  return (
    name: switch (target) {
      UpnpPlaybackTarget() => _speakerGroupName(ref, target),
      _ => target.name,
    },
    icon: switch (target) {
      UpnpPlaybackTarget() => rendererIcon(target.renderer),
      CastPlaybackTarget() => castDeviceIcon(target.device),
      _ => Icons.speaker,
    },
  );
});

String _speakerGroupName(Ref ref, UpnpPlaybackTarget target) {
  final group = ref.watch(
    speakerGroupsProvider.select(
      (state) => state.topology.groupOf(target.id),
    ),
  );
  final others = (group?.visibleMembers.length ?? 1) - 1;
  return others > 0 ? '${target.name} + $others' : target.name;
}

/// Hands [builder] a callback that opens the "Play on" sheet.
class PlaybackTargetMenuAnchor extends StatelessWidget {
  const PlaybackTargetMenuAnchor({required this.builder, super.key});

  final Widget Function(VoidCallback open) builder;

  @override
  Widget build(BuildContext context) =>
      builder(() => unawaited(PlaybackTargetMenu.showSheet(context)));
}

/// "Play on" (`PlayOn`): this phone, the speakers and TVs found on the
/// network, and Android's own outputs.
class PlaybackTargetMenu extends ConsumerStatefulWidget {
  const PlaybackTargetMenu({
    required this.onDone,
    super.key,
  });

  final VoidCallback onDone;

  static Future<void> showSheet(BuildContext context) => showRondoSheet<void>(
    context,
    builder: (sheetContext) => dismissOnEscape(
      sheetContext,
      PlaybackTargetMenu(onDone: () => Navigator.of(sheetContext).pop()),
    ),
  );

  @override
  ConsumerState<PlaybackTargetMenu> createState() => _PlaybackTargetMenuState();
}

class _PlaybackTargetMenuState extends ConsumerState<PlaybackTargetMenu> {
  CastDevicesNotifier? _cast;
  SpeakerGroupsNotifier? _household;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cast = ref.read(castDevicesProvider.notifier);
      _cast = cast;
      cast.start();
      final household = ref.read(speakerGroupsProvider.notifier);
      _household = household;
      household.watch();
      unawaited(ref.read(upnpRenderersProvider.notifier).refresh());
    });
  }

  @override
  void dispose() {
    _cast?.stop();
    _household?.unwatch();
    super.dispose();
  }

  OutputController get _outputs => ref.read(outputControllerProvider);

  String? _failedHandoff;
  String? _connecting;

  void _selectLocal() {
    unawaited(_outputs.playHere());
    widget.onDone();
  }

  Future<void> _handOffTo(ConductorDevice device) async {
    setState(() => _failedHandoff = null);
    final taken = await _outputs.handOffTo(device);
    if (!mounted) return;
    if (taken) {
      widget.onDone();
    } else {
      setState(() => _failedHandoff = device.id);
    }
  }

  String _deviceSubtitle(ConductorDevice device, CloudState conductor) {
    if (conductor.handingOffTo == device.id) {
      return device.isOnline ? 'Connecting…' : 'Waking up…';
    }
    if (_failedHandoff == device.id) {
      return conductor.error ?? 'Could not take over';
    }
    if (device.isRenderer && _sessionFromAnotherServer) {
      return 'Playing on a different server';
    }
    if (_onAnotherServer(device)) return 'Connected to a different server';
    if (device.isRenderer) return 'Playing';
    return device.isOnline ? 'Your device' : 'Asleep';
  }

  bool _onAnotherServer(ConductorDevice device) =>
      ref.read(cloudProvider.notifier).sameBackend(device) == false;

  bool get _sessionFromAnotherServer => !ref.watch(remoteSessionOursProvider);

  void _selectRenderer(UpnpRenderer renderer) =>
      unawaited(_connectTo(UpnpPlaybackTarget(renderer)));

  void _selectCastDevice(GoogleCastDevice device) =>
      unawaited(_connectTo(CastPlaybackTarget(device)));

  Future<void> _connectTo(PlaybackTarget target) async {
    setState(() => _connecting = target.id);
    await _outputs.playOn(target);
    if (!mounted) return;
    final active = ref.read(playbackTargetProvider);
    if (active.id == target.id && active.state.status != PlaybackStatus.error) {
      widget.onDone();
      return;
    }
    setState(() => _connecting = null);
  }

  Future<void> _selectCluster(SpeakerCluster cluster) async {
    final coordinator = cluster.coordinator;
    if (coordinator != null) return _selectRenderer(coordinator);
    final location = cluster.coordinatorLocation;
    if (location == null) return;
    final placeholder = cluster.members.first.id;
    setState(() => _connecting = placeholder);
    final described = await ref
        .read(upnpControlPointProvider)
        .describe(location);
    if (!mounted) return;
    setState(() => _connecting = null);
    if (described == null) return;
    ref.read(upnpRenderersProvider.notifier).adopt(described);
    await _connectTo(UpnpPlaybackTarget(described));
  }

  void _rescan() {
    _cast?.refresh();
    unawaited(ref.read(upnpRenderersProvider.notifier).refresh());
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final active = ref.watch(playbackTargetProvider);
    final household = ref.watch(speakerGroupsProvider);
    final discovery = ref.watch(upnpRenderersProvider);
    final cast = ref.watch(castDevicesProvider);
    final conductor = ref.watch(cloudProvider);
    final host = ref.watch(controlPointHostProvider);
    final scanning = discovery.scanning || cast.scanning;
    final renderers = visibleRenderers(
      discovery.renderers,
      castDevices: cast.devices,
      host: host,
      activeId: active.id,
    );
    final elsewhere = ref.watch(remoteRendererProvider);
    final onThisDevice =
        active.kind == PlaybackTargetKind.local && elsewhere == null;
    final sharedNames = _sharedNames(renderers);
    final nothingFound =
        renderers.isEmpty &&
        cast.devices.isEmpty &&
        conductor.targets.isEmpty &&
        !scanning;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      s.playOn,
                      style: RondoText.sheetTitle.copyWith(color: p.text),
                    ),
                  ),
                ),
                if (scanning)
                  SizedBox.square(
                    dimension: 48,
                    child: Center(
                      child: WaitingRing(
                        size: 24,
                        semanticLabel: s.lookingForDevices,
                      ),
                    ),
                  )
                else
                  RondoIconButton(
                    icon: RondoIcons.refresh,
                    label: s.scanAgain,
                    color: p.muted,
                    onPressed: _rescan,
                  ),
                const SheetCloseButton(),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TargetTile(
                    icon: _thisDeviceIcon,
                    title: _thisDeviceName(context),
                    subtitle: onThisDevice ? s.playingHere : null,
                    selected: onThisDevice,
                    onTap: _selectLocal,
                  ),
                  if (onThisDevice) _volume,
                  if (!nothingFound) const SheetDivider(),
                  for (final device in conductor.targets) ...[
                    _TargetTile(
                      icon: conductorDeviceIcon(device.platform),
                      title: device.name,
                      subtitle: _deviceSubtitle(device, conductor),
                      selected: device.id == elsewhere?.id,
                      busy: conductor.handingOffTo == device.id,
                      onTap:
                          device.isRenderer ||
                              conductor.handingOffTo == device.id ||
                              _onAnotherServer(device)
                          ? null
                          : () => unawaited(_handOffTo(device)),
                    ),
                    if (device.id == elsewhere?.id) _volume,
                  ],
                  for (final device in cast.devices) ...[
                    _TargetTile(
                      icon: castDeviceIcon(device),
                      title: device.friendlyName,
                      subtitle: [
                        'Chromecast',
                        ?device.modelName,
                      ].join(' · '),
                      selected:
                          elsewhere == null &&
                          active.id == 'cast:${device.deviceID}',
                      busy: _connecting == 'cast:${device.deviceID}',
                      onTap: _connecting != null
                          ? null
                          : () => _selectCastDevice(device),
                    ),
                    if (elsewhere == null &&
                        active.id == 'cast:${device.deviceID}')
                      _volume,
                  ],
                  ..._speakerSection(
                    renderers,
                    household,
                    active: elsewhere == null ? active : null,
                    host: host,
                    sharedNames: sharedNames,
                  ),
                  for (final renderer in renderers)
                    if (!renderer.isGroupable) ...[
                      _rendererTile(
                        renderer,
                        selected: elsewhere == null && active.id == renderer.id,
                        host: host,
                        sharedNames: sharedNames,
                      ),
                      if (elsewhere == null && active.id == renderer.id)
                        _volume,
                    ],
                  if (nothingFound)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                      child: Text(
                        s.noDevices(castSupported ? 'yes' : 'no'),
                        style: RondoText.caption.copyWith(
                          fontSize: 14,
                          color: p.muted,
                        ),
                      ),
                    ),
                  if (Platform.isAndroid)
                    _TargetTile(
                      icon: Icons.volume_up,
                      title: s.otherOutputs,
                      subtitle: s.otherOutputsHint,
                      selected: false,
                      action: RondoIcon(
                        RondoIcons.external,
                        size: 18,
                        color: p.muted,
                      ),
                      onTap: _openSystemOutputs,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openSystemOutputs() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final failed = S.of(context).otherOutputsFailed;
    if (await SystemOutputs.open()) return;
    messenger?.showSnackBar(SnackBar(content: Text(failed)));
  }

  Widget get _volume => const DeviceVolumeSlider(
    padding: EdgeInsets.fromLTRB(8, 0, 20, 8),
  );

  static Set<String> _sharedNames(List<UpnpRenderer> renderers) {
    final seen = <String>{};
    return {
      for (final renderer in renderers)
        if (!seen.add(renderer.name)) renderer.name,
    };
  }

  static String _dlnaSubtitle(UpnpRenderer renderer, Set<String> sharedNames) =>
      [
        'DLNA',
        if (sharedNames.contains(renderer.name)) renderer.host,
        ?renderer.model,
      ].join(' · ');

  List<Widget> _speakerSection(
    List<UpnpRenderer> renderers,
    SpeakerGroupsState household, {
    required PlaybackTarget? active,
    required ControlPointHost host,
    required Set<String> sharedNames,
  }) {
    final clusters = speakerClusters(renderers, household.topology);
    if (clusters.isEmpty) return const [];
    final activeId = active is UpnpPlaybackTarget && active.renderer.isGroupable
        ? active.id
        : null;

    return [
      for (final cluster in clusters)
        _speakerCluster(
          cluster,
          household,
          activeId: activeId,
          isActive: activeId != null && cluster.contains(activeId),
          host: host,
          sharedNames: sharedNames,
        ),
    ];
  }

  Widget _speakerCluster(
    SpeakerCluster cluster,
    SpeakerGroupsState household, {
    required String? activeId,
    required bool isActive,
    required ControlPointHost host,
    required Set<String> sharedNames,
  }) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final first = cluster.coordinator ?? cluster.members.first;
    final together = cluster.members.length > 1;
    final blocked = castingBlockedReason(
      deviceHoldsQueue: first.holdsQueue,
      host: host,
    );
    final busy = cluster.members.any(
      (member) =>
          _connecting == member.id || household.busy.contains(member.id),
    );

    Widget? action;
    if (busy) {
      action = null;
    } else if (isActive && together) {
      action = RondoIconButton(
        icon: RondoIcons.group,
        label: s.speakerGroup,
        color: p.accent,
        onPressed: _openGroup,
      );
    } else if (activeId != null && !isActive && blocked == null) {
      action = RondoIconButton(
        icon: RondoIcons.plus,
        label: s.groupWith(first.name),
        color: p.muted,
        onPressed: () => _group(first),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TargetTile(
          icon: rendererIcon(first),
          image: first.iconUrl,
          title: groupTitle(s, [
            for (final member in cluster.members) member.name,
          ]),
          subtitle: blocked ?? _dlnaSubtitle(first, sharedNames),
          selected: isActive,
          busy: busy,
          action: action,
          onTap: blocked != null || _connecting != null
              ? null
              : isActive
              ? widget.onDone
              : () => unawaited(_selectCluster(cluster)),
        ),
        if (isActive) _volume,
      ],
    );
  }

  /// Adds [renderer] to what plays now, then shows the group's volumes.
  Future<void> _group(UpnpRenderer renderer) async {
    final joined = await ref
        .read(speakerGroupsProvider.notifier)
        .join(renderer.id);
    if (joined && mounted) _openGroup();
  }

  void _openGroup() => unawaited(
    showRondoSheet<void>(context, builder: (_) => const SpeakerGroupSheet()),
  );

  Widget _rendererTile(
    UpnpRenderer renderer, {
    required bool selected,
    required ControlPointHost host,
    required Set<String> sharedNames,
  }) {
    final blocked = castingBlockedReason(
      deviceHoldsQueue: renderer.holdsQueue,
      host: host,
    );

    return _TargetTile(
      icon: rendererIcon(renderer),
      title: renderer.name,
      subtitle: blocked ?? _dlnaSubtitle(renderer, sharedNames),
      selected: selected,
      busy: _connecting == renderer.id,
      onTap: blocked == null && _connecting == null
          ? () => _selectRenderer(renderer)
          : null,
    );
  }

  String _thisDeviceName(BuildContext context) {
    final s = S.of(context);
    if (!Platform.isAndroid && !Platform.isIOS) return s.thisDevice;
    final phone = MediaQuery.sizeOf(context).shortestSide < 600;
    return phone ? s.thisPhone : s.thisTablet;
  }

  IconData get _thisDeviceIcon {
    if (Platform.isIOS) return Icons.phone_iphone;
    if (Platform.isAndroid) return Icons.smartphone;
    return Icons.laptop_mac;
  }
}

IconData conductorDeviceIcon(String platform) => switch (platform) {
  'ios' => Icons.phone_iphone,
  'android' => Icons.phone_android,
  'androidtv' => Icons.tv_rounded,
  'macos' => Icons.laptop_mac,
  'windows' => Icons.laptop_windows,
  'linux' => Icons.computer,
  _ => Icons.devices_other,
};

List<UpnpRenderer> visibleRenderers(
  List<UpnpRenderer> renderers, {
  required List<GoogleCastDevice> castDevices,
  required ControlPointHost host,
  String? activeId,
}) => [
  for (final renderer in renderers)
    if (renderer.id == activeId ||
        castingBlockedReason(
              deviceHoldsQueue: renderer.holdsQueue,
              host: host,
            ) ==
            null ||
        !castDevices.any((device) => _sameEndDevice(device, renderer)))
      renderer,
];

bool _sameEndDevice(GoogleCastDevice device, UpnpRenderer renderer) {
  final ip = device.ipAddress;
  if (ip != null && ip.isNotEmpty) return ip == renderer.host;
  return _plainName(device.friendlyName) == _plainName(renderer.name);
}

String _plainName(String name) =>
    name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

IconData castDeviceIcon(GoogleCastDevice device) {
  final haystack = [
    device.friendlyName,
    device.modelName ?? '',
  ].join(' ').toLowerCase();

  if (haystack.contains('tv') ||
      haystack.contains('display') ||
      haystack.contains('chromecast') ||
      haystack.contains('shield')) {
    return Icons.tv;
  }
  return Icons.speaker;
}

IconData rendererIcon(UpnpRenderer renderer) {
  final haystack = [
    renderer.name,
    renderer.model ?? '',
    renderer.device.deviceType,
  ].join(' ').toLowerCase();

  if (haystack.contains('tv') ||
      haystack.contains('display') ||
      haystack.contains('screen') ||
      haystack.contains('bravia') ||
      haystack.contains('roku')) {
    return Icons.tv;
  }
  if (haystack.contains('receiver') ||
      haystack.contains('amplifier') ||
      haystack.contains('denon') ||
      haystack.contains('yamaha') ||
      haystack.contains('marantz')) {
    return Icons.settings_input_component;
  }
  return Icons.speaker;
}

/// "Kitchen and Hallway", "Kitchen, Hallway and Bath".
String groupTitle(S s, List<String> names) => names.length < 2
    ? names.join()
    : s.and(names.sublist(0, names.length - 1).join(', '), names.last);

/// The speakers playing together (`Group`): one line for all of them, one
/// for each, and a way to let them go again.
class SpeakerGroupSheet extends ConsumerWidget {
  const SpeakerGroupSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final activeId = ref.watch(playbackTargetProvider).id;
    final household = ref.watch(speakerGroupsProvider);
    final members =
        household.topology.groupOf(activeId)?.visibleMembers.toList() ??
        const [];
    final notifier = ref.read(speakerGroupsProvider.notifier);
    final others = [
      for (final member in members)
        if (member.id != activeId) member,
    ];

    Future<void> ungroup() async {
      final navigator = Navigator.of(context);
      for (final member in others) {
        await notifier.leave(member.id);
      }
      navigator.pop();
    }

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          SheetTitle(
            groupTitle(s, [for (final member in members) member.name]),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (others.isNotEmpty)
                    Text(
                      s.groupHint(members.length),
                      style: RondoText.caption.copyWith(
                        fontSize: 14,
                        height: 1.5,
                        color: p.muted,
                      ),
                    ),
                  Consumer(
                    builder: (context, ref, _) {
                      final volume = ref.watch(deviceVolumeProvider);
                      final all = ref.read(deviceVolumeProvider.notifier);
                      return _NamedVolume(
                        name: s.together,
                        level: volume.effectiveLevel,
                        onChanged: (value, {required settle}) =>
                            all.setLevel(value, settle: settle),
                      );
                    },
                  ),
                  const SheetDivider(indent: 0),
                  for (final member in members)
                    _NamedVolume(
                      name: member.name,
                      level: switch (household.volumes[member.id]) {
                        final volume? => volume / 100,
                        null => null,
                      },
                      onChanged: (value, {required settle}) => notifier
                          .setMemberVolume(member.id, value, settle: settle),
                      // With two, "Ungroup" does the same.
                      onLeave:
                          others.length < 2 ||
                              member.id == activeId ||
                              household.busy.contains(member.id)
                          ? null
                          : () => unawaited(notifier.leave(member.id)),
                    ),
                  const SizedBox(height: 14),
                  Row(
                    spacing: 10,
                    children: [
                      if (others.isNotEmpty)
                        Expanded(
                          child: SecondaryButton(
                            label: s.ungroup,
                            expand: true,
                            onPressed: household.busy.isEmpty ? ungroup : null,
                          ),
                        ),
                      Expanded(
                        child: PrimaryButton(
                          label: s.done,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NamedVolume extends StatelessWidget {
  const _NamedVolume({
    required this.name,
    required this.level,
    required this.onChanged,
    this.onLeave,
  });

  final String name;

  /// Null while the speaker hasn't said.
  final double? level;
  final Future<void> Function(double value, {required bool settle}) onChanged;
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final known = level;
    final leave = onLeave;
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RondoText.button.copyWith(color: p.text),
                ),
              ),
              if (known != null)
                ExcludeSemantics(
                  child: Text(
                    '${(known * 100).round()}',
                    style: RondoText.caption.copyWith(
                      fontSize: 14,
                      color: p.muted,
                    ),
                  ),
                ),
              if (leave != null)
                RondoIconButton(
                  icon: RondoIcons.minus,
                  label: s.leaveGroup(name),
                  size: 20,
                  color: p.muted,
                  onPressed: leave,
                ),
            ],
          ),
          SizedBox(
            height: 48,
            child: LineSlider(
              value: known ?? 0,
              semanticLabel: s.volumeOf(name),
              onChanged: known == null
                  ? null
                  : (value) => unawaited(onChanged(value, settle: false)),
              onChangeEnd: (value) => unawaited(onChanged(value, settle: true)),
            ),
          ),
        ],
      ),
    );
  }
}

/// One device: its glyph in a 44 px box, its name and how it is reached.
class _TargetTile extends StatelessWidget {
  const _TargetTile({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
    this.image,
    this.subtitle,
    this.busy = false,
    this.action,
  });

  final IconData icon;
  final Uri? image;
  final String title;
  final String? subtitle;
  final bool selected;
  final bool busy;
  final Widget? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final disabled = onTap == null && !busy;
    final tint = selected
        ? p.accent
        : disabled
        ? p.muted
        : p.text;

    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            enabled: !disabled,
            selected: selected,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: p.raised,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: _TileIcon(icon: icon, image: image, tint: tint),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: TitleLines(
                          title: title,
                          subtitle: subtitle,
                          titleColor: tint,
                          titleLines: 2,
                        ),
                      ),
                      if (busy)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: WaitingRing(size: 24),
                        )
                      else if (selected)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: action == null
                              ? const ActiveDeviceMark()
                              : null,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (action case final action? when !busy)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: SizedBox.square(
              dimension: 48,
              child: Center(child: action),
            ),
          ),
      ],
    );
  }
}

/// The tick on the device that is playing.
class ActiveDeviceMark extends StatelessWidget {
  const ActiveDeviceMark({super.key});

  @override
  Widget build(BuildContext context) => RondoIcon(
    RondoIcons.check,
    size: 22,
    stroke: 2.4,
    color: AppPalette.from(context).accent,
  );
}

/// A device's glyph: the design's icon for its kind, or the Material one
/// for kinds the design does not draw. [icon] names the kind.
class DeviceGlyph extends StatelessWidget {
  const DeviceGlyph(this.icon, {this.color, super.key});

  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final rondo = _rondoDeviceIcon(icon);
    return rondo == null
        ? Icon(icon, color: color, size: 22)
        : RondoIcon(rondo, size: 22, color: color);
  }
}

class _TileIcon extends StatelessWidget {
  const _TileIcon({required this.icon, required this.tint, this.image});

  final IconData icon;
  final Uri? image;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final fallback = DeviceGlyph(icon, color: tint);
    final picture = image;
    return picture == null
        ? fallback
        : SizedBox.square(
            dimension: 28,
            child: Image.network(
              '$picture',
              errorBuilder: (_, _, _) => fallback,
            ),
          );
  }
}

/// The design's icon for a device kind, when there is one.
RondoIcons? _rondoDeviceIcon(IconData icon) {
  if (icon == Icons.smartphone ||
      icon == Icons.phone_android ||
      icon == Icons.phone_iphone ||
      icon == Icons.phone_android_rounded) {
    return RondoIcons.phone;
  }
  if (icon == Icons.laptop ||
      icon == Icons.computer ||
      icon == Icons.desktop_windows ||
      icon == Icons.laptop_mac) {
    return RondoIcons.laptop;
  }
  if (icon == Icons.tv || icon == Icons.connected_tv) return RondoIcons.tv;
  if (icon == Icons.cast ||
      icon == Icons.cast_connected ||
      icon == Icons.airplay ||
      icon == Icons.bluetooth_audio ||
      icon == Icons.headphones) {
    return RondoIcons.cast;
  }
  if (icon == Icons.volume_up) return RondoIcons.volume;
  if (icon == Icons.speaker ||
      icon == Icons.speaker_group ||
      icon == Icons.speaker_outlined ||
      icon == Icons.surround_sound) {
    return RondoIcons.device;
  }
  return null;
}
