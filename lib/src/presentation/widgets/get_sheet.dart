import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/catalog_provider.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/domain/providers/on_the_way_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/lidarr_connect_form.dart';
import 'package:optional_features/lidarr.dart';
import 'package:url_launcher/url_launcher.dart';

/// Asks Lidarr for an album or an artist (boards `Get` and `GetNone`). For an
/// artist, [everything] gets all their albums; without it Lidarr only watches
/// for new ones.
Future<void> showGetSheet(
  BuildContext context,
  LidarrTarget target, {
  bool everything = true,
}) async {
  final sent = await showRondoSheet<String>(
    context,
    builder: (_) => GetSheet(target: target, everything: everything),
  );
  if (sent == null || !context.mounted) return;
  final s = S.of(context);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(s.sentToLidarr(sent)),
      action: SnackBarAction(
        label: s.onTheWay,
        onPressed: () {
          if (context.mounted) openOnTheWay(context);
        },
      ),
    ),
  );
}

void openOnTheWay(BuildContext context) => unawaited(
  context.pushNamed(branchAwareName(context, Routes.onTheWay)),
);

class GetSheet extends ConsumerStatefulWidget {
  const GetSheet({required this.target, this.everything = true, super.key});

  final LidarrTarget target;
  final bool everything;

  @override
  ConsumerState<GetSheet> createState() => _GetSheetState();
}

class _GetSheetState extends ConsumerState<GetSheet> {
  LidarrAddPlan? _plan;
  String? _error;
  var _selected = 0;
  var _watch = false;
  var _sending = false;
  var _connecting = false;

  LidarrTarget get _target => widget.target;

  bool get _isAlbum => _target is LidarrAlbumTarget;

  CatalogAlbum? get _album => switch (_target) {
    LidarrAlbumTarget(:final album) => album,
    LidarrArtistTarget() => null,
  };

  CatalogArtist? get _artist => switch (_target) {
    LidarrArtistTarget(:final artist) => artist,
    LidarrAlbumTarget() => null,
  };

  @override
  void initState() {
    super.initState();
    if (ref.read(lidarrClientProvider) != null) unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final plan = await ref.read(lidarrAdderProvider).plan(_target);
      if (mounted) setState(() => _plan = plan);
    } on Object catch (error) {
      if (mounted) setState(() => _error = _describe(error));
    }
  }

  static String _describe(Object error) =>
      error is LidarrException ? error.message : '$error';

  Future<void> _send() async {
    final plan = _plan;
    final placement = ref.read(lidarrPlacementProvider).valueOrNull;
    if (plan == null || placement == null || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final adder = ref.read(lidarrAdderProvider);
    final search = ref.read(settingProvider(AppSetting.lidarrSearchOnAdd));
    try {
      final String name;
      if (plan.albums.isNotEmpty) {
        final album = plan.albums[_selected];
        name = album.title;
        if (album.isAdded) {
          await adder.monitorAlbum(
            album.id,
            search: search,
            title: album.title,
            catalog: _album,
          );
        } else {
          await adder.addAlbum(
            album,
            defaults: placement.defaults,
            search: search,
            monitorArtist: _watch,
            catalog: _album,
          );
        }
      } else {
        final artist = plan.artists[_selected];
        name = artist.name;
        await adder.addArtist(
          artist,
          defaults: placement.defaults,
          search: search,
          everything: widget.everything,
          watch: !widget.everything || _watch,
          catalog: _artist,
        );
      }
      if (mounted) Navigator.of(context).pop(name);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = _describe(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final connected = ref.watch(lidarrClientProvider) != null;
    final plan = _plan;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 34),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            SheetTitle(
              s.getNamed(_target.title),
              subtitle: connected && plan != null && plan.candidateCount > 0
                  ? _found(s, plan)
                  : null,
            ),
            if (!connected)
              ..._notConnected(s)
            else if (_error != null && plan == null)
              _Problem(
                title: s.didntWork,
                body: _error!,
                action: PrimaryButton(
                  label: s.tryAgain,
                  height: 42,
                  expand: false,
                  onPressed: () => unawaited(_load()),
                ),
              )
            else if (plan == null)
              _Asking(
                label: _isAlbum ? s.askingAboutAlbum : s.askingAboutArtist,
              )
            else if (plan.candidateCount == 0)
              _unknown(s)
            else
              ..._choice(s, plan),
          ],
        ),
      ),
    );
  }

  // ---- what Lidarr found ---------------------------------------------------

  /// Other versions of the album asked for, not other albums.
  bool _sameAlbum(LidarrAddPlan plan) {
    final wanted = normalizeCatalogName(
      catalogEditionlessTitle(_target.title),
    );
    final by = normalizeCatalogName(_album?.artistName ?? '');
    return plan.albums.isNotEmpty &&
        plan.albums.every(
          (album) =>
              normalizeCatalogName(catalogEditionlessTitle(album.title)) ==
                  wanted &&
              (by.isEmpty ||
                  normalizeCatalogName(album.artist?.name ?? by) == by),
        );
  }

  String _found(S s, LidarrAddPlan plan) {
    if (_watching(plan)) {
      return s.lidarrWatchesAlready(plan.artists[_selected].name);
    }
    if (_getting(plan)) return s.lidarrGetsIt;
    if (plan.albums.isNotEmpty && plan.albums[_selected].isDownloaded) {
      return s.lidarrHasIt;
    }
    if (plan.candidateCount > 1) {
      return _sameAlbum(plan)
          ? s.lidarrFoundVersions(plan.candidateCount)
          : s.lidarrFoundOthers;
    }
    return switch (_target) {
      LidarrAlbumTarget() => s.lidarrFoundOne,
      LidarrArtistTarget(:final artist) =>
        widget.everything
            ? s.getAllNote(artist.name)
            : s.watchNote(artist.name),
    };
  }

  /// Watching was asked for, and Lidarr does already.
  bool _watching(LidarrAddPlan plan) =>
      !widget.everything &&
      plan.artists.isNotEmpty &&
      plan.artists[_selected].watchesNew;

  Future<void> _stopWatching(LidarrArtist artist) async {
    setState(() => _sending = true);
    try {
      await ref.read(lidarrAdderProvider).stopWatching(artist);
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = _describe(error);
      });
    }
  }

  bool _getting(LidarrAddPlan plan) {
    if (plan.albums.isEmpty) return false;
    final album = plan.albums[_selected];
    return album.isAdded && album.monitored && !album.isDownloaded;
  }

  List<Widget> _choice(S s, LidarrAddPlan plan) {
    final p = AppPalette.from(context);
    final placement = ref.watch(lidarrPlacementProvider);
    final place = placement.valueOrNull;
    final album = plan.albums.isEmpty ? null : plan.albums[_selected];
    final artistName =
        album?.artist?.name ??
        _album?.artistName ??
        (plan.artists.isEmpty ? '' : plan.artists[_selected].name);
    final done = album != null && (album.isDownloaded || _getting(plan));
    return [
      const SizedBox(height: 4),
      for (var index = 0; index < plan.candidateCount; index++)
        _version(s, plan, index),
      if (_watching(plan)) ...[
        if (_error case final error?) _errorLine(p, error),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: SecondaryButton(
            label: s.stopWatching,
            expand: true,
            busy: _sending,
            onPressed: () => unawaited(_stopWatching(plan.artists[_selected])),
          ),
        ),
      ] else if (done) ...[
        const SizedBox(height: 12),
        if (_getting(plan))
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: PrimaryButton(
              label: s.onTheWay,
              large: true,
              onPressed: () {
                if (_album case final catalog?) {
                  ref.read(lidarrAdderProvider).follow(album.id, catalog);
                }
                final navigator = Navigator.of(context);
                final page = navigator.context;
                navigator.pop();
                openOnTheWay(page);
              },
            ),
          ),
      ] else ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Divider(height: 1, color: p.divider),
        ),
        // Lidarr can only be told about an artist it doesn't have yet.
        if (widget.everything && !(album?.artist?.isAdded ?? false))
          SettingsSwitch(
            title: s.getTheirNew,
            subtitle: s.getTheirNewNote(artistName),
            value: _watch,
            onChanged: _sending
                ? null
                : (value) => setState(() => _watch = value),
          ),
        SettingsTile(
          title: s.quality,
          subtitle: place == null ? null : s.goesTo(place.rootFolder.path),
          value: place?.qualityProfile?.name,
          onTap: place == null || _sending
              ? null
              : () => unawaited(_placement(s, place)),
        ),
        if (placement.hasError || (placement.hasValue && place == null))
          _errorLine(
            p,
            placement.hasError ? _describe(placement.error!) : s.lidarrNoFolder,
          ),
        if (_error case final error?) _errorLine(p, error),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: PrimaryButton(
            label: s.sendToLidarr,
            large: true,
            busy: _sending,
            onPressed: place == null ? null : () => unawaited(_send()),
          ),
        ),
      ],
    ];
  }

  Widget _errorLine(AppPalette p, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
    child: Text(text, style: RondoText.caption.copyWith(color: p.error)),
  );

  Widget _version(S s, LidarrAddPlan plan, int index) {
    final p = AppPalette.from(context);
    final album = plan.albums.isEmpty ? null : plan.albums[index];
    final artist = album == null ? plan.artists[index] : null;
    final title = album?.title ?? artist!.name;
    final several = plan.candidateCount > 1;
    final sameAlbum = several && _sameAlbum(plan);
    final subtitle = album == null
        ? artist!.disambiguation ?? ''
        : [
            if (!sameAlbum && several) ?album.artist?.name,
            if (album.releaseDate case final date?) '${date.year}',
            if (album.songCount > 0) s.songCount(album.songCount),
          ].join(', ');
    // The picture is the catalogue's, so only what has its name gets it.
    final same =
        normalizeCatalogName(title) == normalizeCatalogName(_target.title);
    final picture = same ? _album?.coverUrl ?? _artist?.pictureUrl : null;
    final selected = index == _selected;
    return Semantics(
      inMutuallyExclusiveGroup: several,
      checked: several ? selected : null,
      child: InkWell(
        onTap: several && !_sending
            ? () => setState(() => _selected = index)
            : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 76),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                if (several) ...[
                  RadioDot(selected: selected),
                  const SizedBox(width: 14),
                ],
                CoverArt(
                  size: 56,
                  radius: _isAlbum ? 10 : 28,
                  image: picture == null
                      ? null
                      : ArtworkCache.imageProvider(picture, maxPixels: 250),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: RondoText.rowTitle.copyWith(color: p.text),
                      ),
                      if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: RondoText.caption.copyWith(color: p.muted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The quality, then the folder when Lidarr has more than one.
  Future<void> _placement(S s, LidarrPlacement place) async {
    final options = await ref.read(lidarrOptionsProvider.future);
    if (options == null || !mounted) return;
    final settings = ref.read(appSettingsProvider.notifier);
    final quality = await showPickerSheet<int>(
      context,
      title: s.quality,
      options: [
        for (final profile in options.qualityProfiles)
          PickerOption(profile.id, profile.name),
      ],
      selected: place.defaults.qualityProfileId,
    );
    if (quality == null || !mounted) return;
    settings.setValue(AppSetting.lidarrQualityProfile, '$quality');
    if (options.rootFolders.length > 1) {
      final folder = await showPickerSheet<String>(
        context,
        title: s.folder,
        options: [
          for (final folder in options.rootFolders)
            PickerOption(folder.path, folder.path),
        ],
        selected: place.rootFolder.path,
      );
      if (folder != null) {
        settings.setValue(AppSetting.lidarrRootFolder, folder);
      }
    }
    ref.invalidate(lidarrPlacementProvider);
  }

  // ---- what went wrong -----------------------------------------------------

  Widget _unknown(S s) {
    final album = _album;
    final remembered =
        album != null && ref.watch(isRememberedProvider(album.key));
    final words = [?album?.artistName, _target.title].join(' ');
    return _Problem(
      title: _isAlbum ? s.lidarrUnknownAlbum : s.lidarrUnknownArtist,
      body: _isAlbum ? s.lidarrUnknownAlbumNote : s.lidarrUnknownArtistNote,
      action: album == null
          ? null
          : SecondaryButton(
              label: remembered ? s.rememberedIt : s.rememberIt,
              icon: remembered ? RondoIcons.check : null,
              height: 42,
              onPressed: () {
                final list = ref.read(onTheWayProvider.notifier);
                remembered ? list.forget(album) : list.remember(album);
              },
            ),
      second: TextAction(
        label: s.openMusicBrainz,
        color: AppPalette.from(context).text,
        onPressed: () => unawaited(
          launchUrl(
            Uri.https('musicbrainz.org', '/search', {
              'query': words,
              'type': _isAlbum ? 'release_group' : 'artist',
            }),
            mode: LaunchMode.externalApplication,
          ),
        ),
      ),
    );
  }

  List<Widget> _notConnected(S s) => _connecting
      ? [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: LidarrConnectForm(
              onConnected: () => unawaited(_load()),
            ),
          ),
        ]
      : [
          _Problem(
            title: s.lidarrNotConnected,
            body: s.lidarrNotConnectedNote,
            action: PrimaryButton(
              label: s.connectLidarr,
              height: 42,
              expand: false,
              onPressed: () => setState(() => _connecting = true),
            ),
          ),
        ];
}

class _Asking extends StatelessWidget {
  const _Asking({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
    child: Row(
      children: [
        const WaitingRing(size: 34),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            label,
            style: RondoText.menuRow.copyWith(
              color: AppPalette.from(context).text,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Problem extends StatelessWidget {
  const _Problem({
    required this.title,
    required this.body,
    this.action,
    this.second,
  });

  final String title;
  final String body;
  final Widget? action;
  final Widget? second;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: RondoText.rowTitle.copyWith(fontSize: 17, color: p.text),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: RondoText.body.copyWith(
              fontSize: 14,
              height: 1.5,
              color: p.muted,
            ),
          ),
          if (action != null || second != null) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [?action, ?second],
            ),
          ],
        ],
      ),
    );
  }
}
