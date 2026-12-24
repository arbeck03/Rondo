import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_song_order_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// How a page of songs is ordered: what its order line says, and what
/// tapping it opens.
class SongListOrder {
  const SongListOrder({
    required this.label,
    required this.onTap,
    required this.isDefault,
  });

  final String label;
  final VoidCallback onTap;

  /// The list's own order, which needs no line of its own.
  final bool isDefault;
}

/// Opens the order of a list whose page has no menu.
class SongListOrderButton extends StatelessWidget {
  const SongListOrderButton(this.order, {super.key});

  final SongListOrder order;

  @override
  Widget build(BuildContext context) => RondoIconButton(
    icon: RondoIcons.sort,
    label: S.of(context).orderSongs,
    onPressed: order.onTap,
  );
}

/// One choice of [showOrderSheet].
typedef OrderChoice<T> = ({T value, String label, bool reversible});

/// A sheet with the orders of a list. Tapping the arrow of the chosen one
/// turns it around.
Future<void> showOrderSheet<T>(
  BuildContext context, {
  required String title,
  required List<OrderChoice<T>> choices,
  required T selected,
  required bool descending,
  required void Function(T value, {required bool descending}) onChanged,
  required bool Function(T value) descendingByDefault,
}) => showRondoSheet<void>(
  context,
  builder: (_) => _OrderSheet<T>(
    title: title,
    choices: choices,
    selected: selected,
    descending: descending,
    onChanged: onChanged,
    descendingByDefault: descendingByDefault,
  ),
);

class _OrderSheet<T> extends StatefulWidget {
  const _OrderSheet({
    required this.title,
    required this.choices,
    required this.selected,
    required this.descending,
    required this.onChanged,
    required this.descendingByDefault,
  });

  final String title;
  final List<OrderChoice<T>> choices;
  final T selected;
  final bool descending;
  final void Function(T value, {required bool descending}) onChanged;
  final bool Function(T value) descendingByDefault;

  @override
  State<_OrderSheet<T>> createState() => _OrderSheetState<T>();
}

class _OrderSheetState<T> extends State<_OrderSheet<T>> {
  late var _selected = widget.selected;
  late var _descending = widget.descending;

  void _choose(T value, {required bool descending}) {
    setState(() {
      _selected = value;
      _descending = descending;
    });
    widget.onChanged(value, descending: descending);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 34),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            SheetTitle(widget.title),
            for (final choice in widget.choices)
              RadioRow(
                label: choice.label,
                selected: choice.value == _selected,
                onTap: () => _choose(
                  choice.value,
                  descending: widget.descendingByDefault(choice.value),
                ),
                trailing: choice.value == _selected && choice.reversible
                    ? RondoIconButton(
                        icon: _descending
                            ? RondoIcons.chevronDown
                            : RondoIcons.chevronUp,
                        label: S.of(context).reverseOrder,
                        color: p.muted,
                        onPressed: () =>
                            _choose(choice.value, descending: !_descending),
                      )
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

/// The order of the songs of playlist [id], which is remembered.
SongListOrder playlistSongListOrder(
  BuildContext context,
  WidgetRef ref,
  String id, {
  String? ownOrderLabel,
}) {
  final s = S.of(context);
  final order = ref.watch(playlistSongOrderProvider(id));
  final labels = {
    PlaylistSongSort.playlistOrder: ownOrderLabel ?? s.playlistOrder,
    PlaylistSongSort.title: s.titleLabel,
    PlaylistSongSort.artist: s.sortArtist,
    PlaylistSongSort.album: s.albumLabel,
    if (ref.watch(ratingsEnabledProvider))
      PlaylistSongSort.rating: s.sortRating,
  };
  return SongListOrder(
    label: labels[order.sort] ?? s.sortRating,
    isDefault: order.isDefault,
    onTap: () => unawaited(
      showOrderSheet<PlaylistSongSort>(
        context,
        title: s.orderSongs,
        choices: [
          for (final entry in labels.entries)
            (value: entry.key, label: entry.value, reversible: true),
        ],
        selected: order.sort,
        descending: order.descending,
        descendingByDefault: (sort) => sort == PlaylistSongSort.rating,
        onChanged: (sort, {required descending}) =>
            ref.read(playlistSongOrderProvider(id).notifier).state =
                PlaylistSongOrder(sort: sort, descending: descending),
      ),
    ),
  );
}
