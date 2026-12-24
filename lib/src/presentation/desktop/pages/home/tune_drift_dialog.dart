import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/drift/drift_engine.dart';
import 'package:jplayer/src/core/recommendations/song_traits.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/dialog.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/home/drift_text.dart';
import 'package:jplayer/src/presentation/desktop/pages/item_text.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

Future<void> showTuneDriftDialog(BuildContext context) =>
    showDeskDialog<void>(context, builder: (_) => const TuneDriftDialog());

/// Starts Drift and says so when nothing could be chosen.
Future<void> startDrift(
  BuildContext context,
  WidgetRef ref,
  DriftStart start, {
  LibraryItem? from,
}) async {
  final s = S.of(context);
  final result = await ref
      .read(driftProvider.notifier)
      .start(start, from: from);
  if (!context.mounted) return;
  switch (result) {
    case DriftResult.started:
      break;
    case DriftResult.nothing:
      showDeskToast(context, s.driftNothing);
    case DriftResult.unavailable:
      showDeskToast(context, s.driftUnavailable);
  }
}

/// Where Drift starts and how it feels, beside what it chose and why.
class TuneDriftDialog extends ConsumerStatefulWidget {
  const TuneDriftDialog({super.key});

  @override
  ConsumerState<TuneDriftDialog> createState() => _TuneDriftDialogState();
}

class _TuneDriftDialogState extends ConsumerState<TuneDriftDialog> {
  /// A start whose song or artist is still to be chosen.
  DriftStart? _choosing;

  /// The sliders while they are dragged.
  double? _loud;
  double? _fresh;

  @override
  void initState() {
    super.initState();
    ref.read(driftProvider.notifier).refresh();
  }

  void _start(DriftStart start, {LibraryItem? from}) {
    setState(() => _choosing = null);
    unawaited(startDrift(context, ref, start, from: from));
  }

  void _tune(DriftTune tune) =>
      unawaited(ref.read(driftProvider.notifier).setTune(tune));

  Widget _label(String text) => Text(
    text,
    style: DeskText.caption.copyWith(color: AppPalette.from(context).muted),
  );

  Widget _slider({
    required String label,
    required String low,
    required String high,
    required double value,
    required ValueChanged<double> onChanged,
    required ValueChanged<double> onDone,
  }) {
    final ends = DeskText.caption.copyWith(
      color: AppPalette.from(context).text,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskSlider(
          value: value,
          label: label,
          step: 0.1,
          onChanged: onChanged,
          onChangeEnd: onDone,
        ),
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(low, style: ends),
              Text(high, style: ends),
            ],
          ),
        ),
      ],
    );
  }

  Widget _left(S s, DriftState drift) {
    final shown = _choosing ?? drift.start;
    final hasSound = !(ref.watch(soundProvider)?.isEmpty ?? true);
    final tune = drift.tune;
    final from = _choosing == null ? drift.from : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _label(s.startFrom),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final start in const [
              DriftStart.everything,
              DriftStart.song,
              DriftStart.artist,
            ])
              DeskChip(
                label: driftName(s, start),
                pressed: shown == start,
                onPressed: () => start == DriftStart.everything
                    ? _start(start)
                    : setState(() => _choosing = start),
              ),
          ],
        ),
        if (from != null) ...[
          const SizedBox(height: 12),
          _SongLine(
            item: from,
            filled: true,
            trailing: DeskIconButton(
              icon: DeskIcons.close,
              label: s.removeName(from.name),
              size: 32,
              iconSize: 16,
              color: AppPalette.from(context).muted,
              onPressed: () => _start(DriftStart.everything),
            ),
          ),
        ],
        if (_choosing case final choosing?) ...[
          const SizedBox(height: 12),
          _StartPicker(
            key: ValueKey(choosing),
            artists: choosing == DriftStart.artist,
            onChosen: (item) => _start(choosing, from: item),
          ),
        ] else ...[
          const SizedBox(height: 22),
          _label(s.howItFeels),
          const SizedBox(height: 8),
          if (hasSound) ...[
            _slider(
              label: '${s.driftCalm}, ${s.driftLoud}',
              low: s.driftCalm,
              high: s.driftLoud,
              value: _loud ?? tune.loud,
              onChanged: (value) => setState(() => _loud = value),
              onDone: (value) {
                _tune(tune.copyWith(loud: value));
                setState(() => _loud = null);
              },
            ),
            const SizedBox(height: 12),
          ],
          _slider(
            label: '${s.whatIKnow}, ${s.newToMe}',
            low: s.whatIKnow,
            high: s.newToMe,
            value: _fresh ?? tune.fresh,
            onChanged: (value) => setState(() => _fresh = value),
            onDone: (value) {
              _tune(tune.copyWith(fresh: value));
              setState(() => _fresh = null);
            },
          ),
          const SizedBox(height: 12),
          DeskRowInset(
            inset: 0,
            child: DeskSettingsRow(
              title: s.onlyOnThisComputer,
              subtitle: s.onlyOnThisComputerHint,
              trailing: DeskSwitch(
                value: tune.savedOnly,
                label: s.onlyOnThisComputer,
                onChanged: (on) => _tune(tune.copyWith(savedOnly: on)),
              ),
            ),
          ),
          if (!tune.isUsual)
            Align(
              alignment: Alignment.centerLeft,
              child: PillButton(
                label: s.driftUsual,
                icon: DeskIcons.refresh,
                onPressed: () => _tune(const DriftTune()),
              ),
            ),
          const SizedBox(height: 10),
          _label(s.driftTuneResets),
        ],
      ],
    );
  }

  Widget _right(S s, DriftState drift) {
    final palette = AppPalette.from(context);
    final on = ref.watch(driftOnProvider);
    final playback = ref.watch(playbackProvider);
    final now = ref.watch(clockProvider)();
    final coming = !on
        ? const <LibraryItem>[]
        : playback.songs
              .skip((playback.currentMediaIndex ?? -1) + 1)
              .take(6)
              .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: _label(s.comingUp)),
            if (coming.isNotEmpty)
              SizedBox(width: 222, child: _label(s.whyItsHere)),
          ],
        ),
        const SizedBox(height: 6),
        if (coming.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                Text(
                  drift.busy ? s.driftChoosing : s.driftNotOn,
                  style: DeskText.body.copyWith(
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                    color: palette.muted,
                  ),
                ),
                if (!on)
                  PillButton(
                    label: s.playItem(s.drift),
                    icon: DeskIcons.play,
                    style: PillStyle.primary,
                    height: 40,
                    onPressed: drift.busy
                        ? null
                        : () => _start(drift.start, from: drift.from),
                  ),
              ],
            ),
          )
        else
          for (final song in coming)
            _SongLine(
              item: song,
              why: switch (drift.why[song.id]?.firstOrNull) {
                final reason? => driftReasonText(s, reason, now: now),
                // A song without a reason was queued by hand, or nothing
                // about it is worth saying.
                null => drift.chose(song.id) ? '' : s.youQueuedIt,
              },
              trailing: Builder(
                builder: (context) => DeskIconButton(
                  icon: DeskIcons.more,
                  label: s.optionsFor(song.name),
                  size: 32,
                  iconSize: 18,
                  color: palette.muted,
                  onPressed: () => unawaited(
                    showDeskMenu(
                      context,
                      position: menuAnchorBelowEnd(context, width: 260),
                      entries: driftWishes(context, ref, song),
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final drift = ref.watch(driftProvider);
    return DeskDialog(
      title: s.tuneDrift,
      width: 900,
      onClose: () => Navigator.of(context).pop(),
      actions: const [],
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 32,
        children: [
          SizedBox(width: 300, child: _left(s, drift)),
          Expanded(child: _right(s, drift)),
        ],
      ),
    );
  }
}

/// What can be asked of Drift about [song]: more like it, less of its artist
/// today, or never again.
List<DeskMenuEntry> driftWishes(
  BuildContext context,
  WidgetRef ref,
  LibraryItem song,
) {
  final s = S.of(context);
  final notifier = ref.read(driftProvider.notifier);
  final artist = ItemText.artist(song);
  void ask(Future<void> wish, String done) {
    unawaited(wish);
    showDeskToast(context, done);
  }

  return [
    DeskMenuItem(
      label: s.driftMoreLike,
      icon: DeskIcons.mix,
      onSelected: () =>
          ask(notifier.moreLike(song), s.driftMoreLikeDone(song.name)),
    ),
    if (artist.isNotEmpty)
      DeskMenuItem(
        label: s.driftLess(artist),
        icon: DeskIcons.volumeOff,
        onSelected: () =>
            ask(notifier.lessOfArtist(song), s.driftLessDone(artist)),
      ),
    DeskMenuItem(
      label: s.driftNever,
      icon: DeskIcons.close,
      onSelected: () => ask(
        notifier.setNever(song, never: true),
        s.driftNeverDone(song.name),
      ),
    ),
  ];
}

class _SongLine extends ConsumerWidget {
  const _SongLine({
    required this.item,
    this.trailing,
    this.why,
    this.filled = false,
  });

  final LibraryItem item;
  final Widget? trailing;
  final String? why;
  final bool filled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final artist = item.kind == ItemKind.artist;
    return Container(
      height: 62,
      padding: EdgeInsets.symmetric(horizontal: filled ? 10 : 0),
      decoration: BoxDecoration(
        color: filled ? palette.raised : null,
        borderRadius: BorderRadius.circular(DeskRadius.button),
      ),
      child: Row(
        spacing: 14,
        children: [
          DeskCover(
            size: 44,
            radius: 8,
            circle: artist,
            fallback: artist ? DeskIcons.user : DeskIcons.disc,
            image: ref
                .watch(imageServiceProvider)
                .itemImageOrNull(item, size: 132),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.body.copyWith(color: palette.text),
                ),
                if (!artist)
                  Text(
                    ItemText.artist(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: DeskText.caption.copyWith(color: palette.muted),
                  ),
              ],
            ),
          ),
          if (why case final why?)
            SizedBox(
              width: 176,
              child: Text(
                why,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: DeskText.caption.copyWith(color: palette.muted),
              ),
            ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Finds a song or artist of the library, from what is already loaded.
class _StartPicker extends ConsumerStatefulWidget {
  const _StartPicker({
    required this.artists,
    required this.onChosen,
    super.key,
  });

  final bool artists;
  final ValueChanged<LibraryItem> onChosen;

  @override
  ConsumerState<_StartPicker> createState() => _StartPickerState();
}

class _StartPickerState extends ConsumerState<_StartPicker> {
  static const _shown = 5;
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<LibraryItem> _find(Iterable<LibraryItem> songs) {
    final query = nameKey(_query.text);
    final current = ref.read(barSongProvider);
    if (query.isEmpty) {
      // What plays now is the likeliest start.
      if (current == null || current.isRadioStream) return const [];
      return [if (widget.artists) ?_artistOf(current) else current];
    }
    final starts = <LibraryItem>[];
    final holds = <LibraryItem>[];
    final seen = <String>{};
    for (final song in songs) {
      final item = widget.artists ? _artistOf(song) : song;
      if (item == null) continue;
      final name = nameKey(item.name);
      if (!name.contains(query) || !seen.add(item.id)) continue;
      (name.startsWith(query) ? starts : holds).add(item);
      if (starts.length == _shown) break;
    }
    return [...starts, ...holds].take(_shown).toList();
  }

  LibraryItem? _artistOf(LibraryItem song) {
    final artist = song.artists.firstOrNull;
    return artist == null
        ? null
        : LibraryItem(id: artist.id, name: artist.name, kind: ItemKind.artist);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final palette = AppPalette.from(context);
    final songs =
        ref.watch(recommenderProvider).valueOrNull?.library.songs ??
        const <LibraryItem>[];
    final found = _find(songs);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeskFilterField(
          controller: _query,
          hint: widget.artists ? s.findAnArtist : s.findASong,
          autofocus: true,
          width: double.infinity,
          height: 40,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) {
            if (found.isNotEmpty) widget.onChosen(found.first);
          },
        ),
        const SizedBox(height: 8),
        if (found.isEmpty && _query.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              s.driftNotFound(_query.text),
              style: DeskText.menu.copyWith(
                fontWeight: FontWeight.w400,
                color: palette.muted,
              ),
            ),
          ),
        for (final item in found)
          DeskPressable(
            label: item.kind == ItemKind.artist
                ? item.name
                : '${item.name}, ${ItemText.artist(item)}',
            onPressed: () => widget.onChosen(item),
            builder: (context, hovered) => ColoredBox(
              color: hovered ? hoverFill(palette) : Colors.transparent,
              child: ExcludeSemantics(child: _SongLine(item: item)),
            ),
          ),
      ],
    );
  }
}
