import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/catalog/on_the_way.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:optional_features/lidarr.dart';

/// Asks Lidarr for an album or artist: which version, in what quality, and
/// whether to follow the artist from now on.
Future<void> showDeskLidarrDialog(
  BuildContext context,
  LidarrTarget target,
) => showDeskDialog<void>(
  context,
  builder: (context) => _LidarrAddDialog(target: target),
);

class _LidarrAddDialog extends ConsumerStatefulWidget {
  const _LidarrAddDialog({required this.target});

  final LidarrTarget target;

  @override
  ConsumerState<_LidarrAddDialog> createState() => _LidarrAddDialogState();
}

class _LidarrAddDialogState extends ConsumerState<_LidarrAddDialog> {
  LidarrAddPlan? _plan;
  String? _error;
  var _selected = 0;
  var _monitorArtist = true;
  var _submitting = false;
  var _confirmingMonitor = false;

  @override
  void initState() {
    super.initState();
    if (ref.read(lidarrClientProvider) != null) unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _plan = null;
      _error = null;
    });
    try {
      final plan = await ref.read(lidarrAdderProvider).plan(widget.target);
      if (!mounted) return;
      setState(() => _plan = plan);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = _describe(error));
    }
  }

  void _onAdd() {
    final plan = _plan;
    if (plan == null) return;
    final confirmed = ref.read(
      settingProvider(AppSetting.lidarrMonitorArtistConfirmed),
    );
    if (_artistIsNew(plan) && _monitorArtist && !confirmed) {
      setState(() => _confirmingMonitor = true);
      return;
    }
    unawaited(_submit());
  }

  void _confirmMonitor() {
    ref
        .read(appSettingsProvider.notifier)
        .setEnabled(AppSetting.lidarrMonitorArtistConfirmed, value: true);
    setState(() => _confirmingMonitor = false);
    unawaited(_submit());
  }

  Future<void> _submit() async {
    final plan = _plan;
    final placement = ref.read(lidarrPlacementProvider).valueOrNull;
    if (plan == null || placement == null || _submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final s = S.of(context);
    final adder = ref.read(lidarrAdderProvider);
    final search = ref.read(settingProvider(AppSetting.lidarrSearchOnAdd));
    try {
      final outcome = plan.albums.isNotEmpty
          ? await adder.addAlbum(
              plan.albums[_selected],
              defaults: placement.defaults,
              search: search,
              monitorArtist: _monitorArtist,
            )
          : await adder.addArtist(
              plan.artists[_selected],
              defaults: placement.defaults,
              search: search,
            );
      if (!mounted) return;
      final name = plan.albums.isNotEmpty
          ? plan.albums[_selected].title
          : plan.artists[_selected].name;
      final router = GoRouter.maybeOf(context);
      Navigator.of(context).pop();
      showDeskToast(
        context,
        switch (outcome) {
          LidarrAddOutcome.added => s.lidarrAdded(name),
          LidarrAddOutcome.alreadyAdded => s.lidarrAlreadyAdded(name),
        },
        actionLabel: router == null ? null : s.onTheWay,
        onAction: () => router?.go(onTheWayPath),
      );
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = _describe(error);
      });
    }
  }

  Future<void> _monitor(int albumId) async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final s = S.of(context);
    final search = ref.read(settingProvider(AppSetting.lidarrSearchOnAdd));
    try {
      await ref.read(lidarrAdderProvider).monitorAlbum(albumId, search: search);
      if (!mounted) return;
      Navigator.of(context).pop();
      showDeskToast(context, s.lidarrMonitors(widget.target.title));
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = _describe(error);
      });
    }
  }

  static String _describe(Object error) => error is LidarrException
      ? error.message
      : 'Lidarr request failed: $error';

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final connected = ref.watch(lidarrClientProvider) != null;
    final placement = ref.watch(lidarrPlacementProvider);
    final plan = _plan;
    final status = switch (widget.target) {
      LidarrAlbumTarget(:final album) =>
        ref.watch(lidarrAlbumStatusProvider(lidarrAlbumKey(album))).valueOrNull,
      LidarrArtistTarget() => null,
    };
    final inLidarr =
        plan != null &&
        plan.exact &&
        _alreadyAdded(plan) &&
        status != null &&
        status.state != LidarrEntityState.notAdded;
    final unmonitoredId = inLidarr && status.state == LidarrEntityState.added
        ? status.albumId
        : null;

    final close = PillButton(
      label: plan == null || plan.candidateCount == 0 || inLidarr
          ? s.close
          : s.cancel,
      height: 44,
      onPressed: _submitting ? null : () => Navigator.of(context).pop(),
    );

    return DeskDialog(
      title: _confirmingMonitor
          ? s.lidarrMonitorArtist
          : s.getItem(widget.target.title),
      onClose: _submitting ? null : () => Navigator.of(context).pop(),
      width: 500,
      actions: _confirmingMonitor
          ? [
              PillButton(
                label: s.goBack,
                height: 44,
                onPressed: () => setState(() => _confirmingMonitor = false),
              ),
              PillButton(
                label: s.confirm,
                height: 44,
                style: PillStyle.primary,
                onPressed: _confirmMonitor,
              ),
            ]
          : !connected
          ? [close]
          : plan == null || plan.candidateCount == 0
          ? [close]
          : unmonitoredId != null
          ? [
              close,
              PillButton(
                label: s.lidarrMonitor,
                height: 44,
                style: PillStyle.primary,
                onPressed: _submitting
                    ? null
                    : () => unawaited(_monitor(unmonitoredId)),
              ),
            ]
          : inLidarr
          ? [close]
          : [
              close,
              PillButton(
                label: s.sendToLidarr,
                height: 44,
                style: PillStyle.primary,
                onPressed: _submitting || placement.valueOrNull == null
                    ? null
                    : _onAdd,
              ),
            ],
      child: _body(s, palette, plan, placement, connected, status, inLidarr),
    );
  }

  Widget _body(
    S s,
    AppPalette palette,
    LidarrAddPlan? plan,
    AsyncValue<LidarrPlacement?> placement,
    bool connected,
    LidarrEntityStatus? status,
    bool inLidarr,
  ) {
    final muted = DeskText.menu.copyWith(
      color: palette.muted,
      fontWeight: FontWeight.w400,
      fontSize: 15,
      height: 1.45,
    );
    if (!connected) return Text(s.lidarrConnectFirst, style: muted);
    if (_confirmingMonitor) {
      final artist = plan?.albums[_selected].artist?.name;
      return Text(
        '${s.lidarrMonitorArtistHint}. '
        '${s.lidarrAllAlbums}${artist == null ? '' : ', $artist'}',
        style: muted,
      );
    }
    if (plan == null) {
      if (_error case final error?) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(error, style: muted),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: PillButton(
                label: s.retry,
                icon: DeskIcons.refresh,
                onPressed: () => unawaited(_load()),
              ),
            ),
          ],
        );
      }
      return Row(
        spacing: 12,
        children: [
          const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          Expanded(
            child: Text(s.lidarrLookingUp(widget.target.title), style: muted),
          ),
        ],
      );
    }
    if (plan.candidateCount == 0) {
      return Text(s.lidarrCouldNotFind(widget.target.title), style: muted);
    }
    if (inLidarr && status != null) {
      return Text(_statusLine(s, status), style: muted);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          plan.candidateCount > 1
              ? s.lidarrFoundVersions(plan.candidateCount)
              : s.lidarrFoundOne,
          style: muted,
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 240),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, row) in _candidates(plan, s).indexed)
                  _CandidateRow(
                    title: row.title,
                    subtitle: row.subtitle,
                    cover: index == 0 || plan.exact ? _cover : null,
                    circle: plan.albums.isEmpty,
                    selected: index == _selected,
                    onPressed: _submitting
                        ? null
                        : () => setState(() => _selected = index),
                  ),
              ],
            ),
          ),
        ),
        Container(
          height: 1,
          margin: const EdgeInsets.symmetric(vertical: 12),
          color: palette.divider,
        ),
        if (_artistIsNew(plan))
          _Line(
            title: s.getNewAlbumsToo,
            detail: s.lidarrWatches(
              plan.albums[_selected].artist?.name ?? s.artist,
            ),
            trailing: DeskSwitch(
              value: _monitorArtist,
              label: s.getNewAlbumsToo,
              onChanged: _submitting
                  ? null
                  : (value) => setState(() => _monitorArtist = value),
            ),
          ),
        _Line(
          title: s.quality,
          detail: _placementSummary(s, placement, plan),
          trailing: placement.valueOrNull?.qualityProfile == null
              ? const SizedBox.shrink()
              : Builder(
                  builder: (anchor) => DeskSelect(
                    label: placement.valueOrNull!.qualityProfile!.name,
                    onPressed: _submitting
                        ? null
                        : () => unawaited(_pickQuality(anchor, placement)),
                  ),
                ),
        ),
        if (_error case final error?) ...[
          const SizedBox(height: 10),
          Text(
            error,
            style: DeskText.caption.copyWith(color: palette.error),
          ),
        ],
      ],
    );
  }

  /// The catalogue's cover of what is asked for.
  String? get _cover => switch (widget.target) {
    LidarrAlbumTarget(:final album) => album.coverUrl,
    LidarrArtistTarget(:final artist) => artist.pictureUrl,
  };

  /// The choice is Lidarr's quality in Settings, so it holds next time too.
  Future<void> _pickQuality(
    BuildContext anchor,
    AsyncValue<LidarrPlacement?> placement,
  ) async {
    final options = ref.read(lidarrOptionsProvider).valueOrNull;
    if (options == null) return;
    await showDeskMenu(
      anchor,
      position: menuAnchorBelow(anchor),
      entries: [
        for (final profile in options.qualityProfiles)
          DeskMenuItem(
            label: profile.name,
            checked: profile.id == placement.valueOrNull?.qualityProfile?.id,
            onSelected: () {
              ref
                  .read(appSettingsProvider.notifier)
                  .setValue(AppSetting.lidarrQualityProfile, '${profile.id}');
              ref.invalidate(lidarrPlacementProvider);
            },
          ),
      ],
    );
  }

  String _statusLine(S s, LidarrEntityStatus status) {
    final title = widget.target.title;
    return switch (status.state) {
      LidarrEntityState.monitored => s.lidarrMonitors(title),
      LidarrEntityState.downloading => s.lidarrDownloading(
        title,
        ((status.progress ?? 0) * 100).round(),
      ),
      LidarrEntityState.downloaded => s.lidarrDownloaded(title),
      LidarrEntityState.added ||
      LidarrEntityState.notAdded => s.lidarrUnmonitored(title),
    };
  }

  bool _alreadyAdded(LidarrAddPlan plan) => plan.albums.isNotEmpty
      ? plan.albums[_selected].isAdded
      : plan.artists[_selected].isAdded;

  bool _artistIsNew(LidarrAddPlan plan) =>
      plan.albums.isNotEmpty &&
      !plan.albums[_selected].isAdded &&
      !(plan.albums[_selected].artist?.isAdded ?? true);

  List<({String title, String subtitle})> _candidates(
    LidarrAddPlan plan,
    S s,
  ) => [
    for (final album in plan.albums)
      (
        title: album.title,
        subtitle: [
          ?album.artist?.name,
          ?album.albumType,
          if (album.releaseDate case final date?) '${date.year}',
          if (album.trackCount > 0) s.songCount(album.trackCount),
          if (album.isAdded) s.lidarrAlreadyAdded(album.title),
        ].join(', '),
      ),
    for (final artist in plan.artists)
      (
        title: artist.name,
        subtitle: [
          ?artist.disambiguation,
          if (artist.isAdded) s.lidarrAlreadyAdded(artist.name),
        ].join(', '),
      ),
  ];

  String _placementSummary(
    S s,
    AsyncValue<LidarrPlacement?> placement,
    LidarrAddPlan plan,
  ) {
    final value = placement.valueOrNull;
    return switch (placement) {
      AsyncError() => s.lidarrCouldNotReadFolders,
      AsyncData() when value == null => s.lidarrChooseRootFolder,
      AsyncData() => [
        s.lidarrGoesTo(value!.rootFolder.path),
        if (widget.target is LidarrArtistTarget) s.lidarrAllAlbums,
      ].join(', '),
      _ => s.lidarrReadingSettings,
    };
  }
}

/// A setting of the dialog: what it does, and its control.
class _Line extends StatelessWidget {
  const _Line({
    required this.title,
    required this.detail,
    required this.trailing,
  });

  final String title;
  final String detail;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Row(
        spacing: 14,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: DeskText.body.copyWith(color: palette.text)),
                Text(
                  detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.caption.copyWith(color: palette.muted),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _CandidateRow extends StatelessWidget {
  const _CandidateRow({
    required this.title,
    required this.subtitle,
    required this.cover,
    required this.circle,
    required this.selected,
    required this.onPressed,
  });

  final String title;
  final String subtitle;
  final String? cover;
  final bool circle;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return DeskPressable(
      onPressed: onPressed,
      selected: selected,
      radius: DeskRadius.item,
      label: subtitle.isEmpty ? title : '$title, $subtitle',
      builder: (context, hovered) => Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected
              ? palette.raised
              : hovered
              ? hoverFill(palette)
              : null,
          borderRadius: BorderRadius.circular(DeskRadius.item),
        ),
        child: Row(
          spacing: 14,
          children: [
            DeskCover(
              size: 56,
              circle: circle,
              image: cover == null ? null : CachedNetworkImageProvider(cover!),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 1,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.body.copyWith(color: palette.text),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DeskText.caption.copyWith(color: palette.muted),
                    ),
                ],
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? palette.accent : palette.dim,
                  width: selected ? 7 : 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
