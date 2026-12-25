import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/playlists/song_basket.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/song_finder_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/pages/add_lines_page.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/device_type.dart';
import 'package:jplayer/src/presentation/utils/save_failure.dart';
import 'package:jplayer/src/presentation/widgets/collection_parts.dart';
import 'package:jplayer/src/presentation/widgets/shimmer.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Lets songs be looked up and ticked for [playlist], which holds [inside].
/// Gives the ticked songs in the order they were ticked, or null when left
/// with the back arrow.
///
/// With [save] the songs are saved before the screen closes, and it stays
/// open when that fails. [skippable] is for a playlist just made: it shows
/// "Skip", which gives no songs.
Future<List<LibraryItem>?> showAddSongs(
  BuildContext context,
  LibraryItem playlist, {
  List<LibraryItem> inside = const [],
  Future<void> Function(List<LibraryItem> songs)? save,
  bool skippable = false,
}) => Navigator.of(context, rootNavigator: true).push<List<LibraryItem>>(
  MaterialPageRoute(
    builder: (_) => AddSongsPage(
      playlist: playlist,
      inside: inside,
      save: save,
      skippable: skippable,
    ),
  ),
);

/// A line of the list. Every line knows its height, so lines can come and go
/// above what is on the screen without moving it.
sealed class _Line {
  const _Line(this.key);

  final String key;
}

class _HeadingLine extends _Line {
  const _HeadingLine(this.text, {this.pasting = false})
    : super('heading:$text');

  final String text;

  /// With "Paste a list" at its end.
  final bool pasting;
}

class _SongLine extends _Line {
  _SongLine(this.song, {this.similar = false}) : super('song:${song.id}');

  final LibraryItem song;

  /// Stands under the song it is like.
  final bool similar;
}

/// Above the songs like [song].
class _LikeLine extends _Line {
  _LikeLine(this.song) : super('like:${song.id}');

  final LibraryItem song;
}

class _AllSongsLine extends _Line {
  const _AllSongsLine(this.count) : super('all');

  final int count;
}

class _AlbumLine extends _Line {
  _AlbumLine(this.album) : super('album:${album.id}');

  final LibraryItem album;
}

/// The board `AddBasket`: search, tick, then add everything ticked.
class AddSongsPage extends ConsumerStatefulWidget {
  const AddSongsPage({
    required this.playlist,
    this.inside = const [],
    this.save,
    this.skippable = false,
    super.key,
  });

  final LibraryItem playlist;
  final List<LibraryItem> inside;
  final Future<void> Function(List<LibraryItem> songs)? save;
  final bool skippable;

  @override
  ConsumerState<AddSongsPage> createState() => _AddSongsPageState();
}

class _AddSongsPageState extends ConsumerState<AddSongsPage> {
  static const _typingDelay = Duration(milliseconds: 300);

  /// Songs shown before the albums, until "All … songs" is tapped.
  static const _firstSongs = 12;
  static const _edge = 20.0;

  late final _basket = SongBasket(
    inside: [for (final song in widget.inside) song.id],
  );
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  Timer? _typing;

  /// What is typed, and the number of the search for it: answers to an
  /// earlier one are dropped.
  var _query = '';
  var _search = 0;
  var _searching = false;
  var _failed = false;
  FoundSongs? _found;
  var _allSongs = false;

  /// Loaded once and never again, so the list stays still.
  SuggestedSongs? _suggested;

  /// The songs that were ticked when only those were asked for.
  List<LibraryItem>? _chosen;

  final _albumSongs = <String, List<LibraryItem>>{};
  final _albumsLoading = <String>{};

  var _saving = false;
  String? _failure;

  var _lines = const <_Line>[];
  var _textScaler = TextScaler.noScaling;

  /// Changes to the list that wait until no finger is on it.
  final _waiting = <VoidCallback>[];
  var _fingers = 0;

  SongFinder get _finder => ref.read(songFinderProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_suggest());
  }

  @override
  void dispose() {
    _typing?.cancel();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _suggest() async {
    SuggestedSongs suggested;
    try {
      suggested = await _finder.suggestions(widget.inside);
    } on Object {
      suggested = (songs: const [], lately: true);
    }
    if (mounted) _whenStill(() => _suggested = suggested);
  }

  // -------------------------------------------------------------------------
  // The list.

  bool get _still =>
      _fingers == 0 &&
      !(_scroll.hasClients && _scroll.position.isScrollingNotifier.value);

  /// Runs [change] when the list is neither touched nor moving.
  void _whenStill(VoidCallback change) {
    _waiting.add(change);
    if (_still) _runWaiting();
  }

  void _runWaiting() {
    if (!mounted || _waiting.isEmpty || !_still) return;
    final changes = [..._waiting];
    _waiting.clear();
    _change(() {
      for (final change in changes) {
        change();
      }
    });
  }

  /// Rebuilds the list after [mutate]; what is on the screen stays where it
  /// is when lines above it come or go.
  void _change(VoidCallback mutate) {
    final before = _lines;
    setState(mutate);
    _lines = _lay();
    if (!_scroll.hasClients) return;
    final starts = <String, double>{};
    var top = 0.0;
    for (final line in _lines) {
      starts[line.key] = top;
      top += _heightOf(line);
    }
    top = 0;
    for (final line in before) {
      final height = _heightOf(line);
      final now = starts[line.key];
      // The first line on the screen, at least half of it, still there.
      if (now != null && top + height / 2 >= _scroll.offset) {
        if (now != top) _scroll.position.correctBy(now - top);
        return;
      }
      top += height;
    }
  }

  /// Shows another list from its start.
  void _show(VoidCallback mutate) {
    setState(mutate);
    _lines = _lay();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  List<_Line> _lay() {
    final s = S.of(context);
    if (_chosen case final chosen?) {
      return [
        _HeadingLine(s.chosenTapToLeaveOut),
        for (final song in chosen) _SongLine(song),
      ];
    }
    if (_query.isEmpty) {
      final suggested = _suggested;
      if (suggested == null) return const [];
      if (suggested.songs.isEmpty) {
        return [_HeadingLine(s.searchToAdd, pasting: true)];
      }
      return [
        _HeadingLine(
          suggested.lately ? s.playedTheseLately : s.goWellWithPlaylist,
          pasting: true,
        ),
        ..._withSimilar(_unique(suggested.songs)),
      ];
    }
    final found = _found;
    if (found == null) return const [];
    final songs = _unique(found.songs);
    // One more than the line that would hide it.
    final cut = !_allSongs && songs.length > _firstSongs + 1;
    return [
      ..._withSimilar(cut ? songs.take(_firstSongs).toList() : songs),
      if (cut) _AllSongsLine(songs.length),
      if (found.albums.isNotEmpty) ...[
        _HeadingLine(s.wholeAlbums),
        for (final album in _unique(found.albums)) _AlbumLine(album),
      ],
    ];
  }

  /// [songs] with what is like them under them. One indent only, however
  /// far it goes on.
  List<_Line> _withSimilar(List<LibraryItem> songs) {
    final shown = {for (final song in songs) song.id};
    final lines = <_Line>[];
    void add(LibraryItem song, {required bool similar}) {
      lines.add(_SongLine(song, similar: similar));
      final under = [
        for (final other in _basket.similarTo(song.id))
          if (shown.add(other.id)) other,
      ];
      if (under.isEmpty) return;
      lines.add(_LikeLine(song));
      for (final other in under) {
        add(other, similar: true);
      }
    }

    for (final song in songs) {
      add(song, similar: false);
    }
    return lines;
  }

  static List<LibraryItem> _unique(List<LibraryItem> items) {
    final seen = <String>{};
    return [
      for (final item in items)
        if (seen.add(item.id)) item,
    ];
  }

  double _textHeight(TextStyle style) =>
      _textScaler.scale(style.fontSize!) * style.height!;

  double get _rowHeight => math.max(
    54,
    _textHeight(RondoText.menuRow) + _textHeight(RondoText.caption) + 9,
  );

  /// Room for two lines of the heading once the text is larger, next to a
  /// button of 48.
  double get _pastingHeight => math.max(
    48,
    _textHeight(RondoText.chip) * (_textScaler.scale(10) > 11 ? 2 : 1) + 18,
  );

  double _heightOf(_Line line) => switch (line) {
    _HeadingLine(pasting: true) => _pastingHeight,
    _HeadingLine() => math.max(38, _textHeight(RondoText.chip) + 18),
    _SongLine() || _AlbumLine() => _rowHeight,
    _LikeLine() =>
      _textHeight(RondoText.caption.copyWith(fontWeight: FontWeight.w600)) + 10,
    _AllSongsLine() => math.max(48, _textHeight(RondoText.chip) + 16),
  };

  // -------------------------------------------------------------------------
  // Searching.

  void _onTyped(String text) {
    final query = text.trim();
    if (query == _query && _chosen == null) return;
    if (query.isEmpty) return _clear();
    _typing?.cancel();
    if (query == _query) return _show(() => _chosen = null);
    _search++;
    _typing = Timer(_typingDelay, () => unawaited(_find()));
    final fresh = _found == null || _chosen != null;
    void typed() {
      _query = query;
      _chosen = null;
      _searching = true;
      _failed = false;
    }

    // The last results stay until the next ones are here.
    fresh ? _show(typed) : setState(typed);
  }

  void _clear() {
    _typing?.cancel();
    _search++;
    _show(() {
      _query = '';
      _chosen = null;
      _found = null;
      _searching = false;
      _failed = false;
    });
  }

  Future<void> _find() async {
    if (_query.isEmpty) return;
    _typing?.cancel();
    final search = ++_search;
    if (!_searching) setState(() => _searching = true);
    FoundSongs? found;
    try {
      found = await _finder.search(_query);
    } on Object {
      found = null;
    }
    if (!mounted || search != _search) return;
    _whenStill(() {
      if (search != _search) return;
      _searching = false;
      _failed = found == null;
      _found = found;
      _allSongs = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
      });
    });
  }

  // -------------------------------------------------------------------------
  // Ticking.

  void _toggle(LibraryItem song) {
    if (_saving || _basket.isInside(song.id)) return;
    var ticked = false;
    _change(() {
      ticked = _basket.toggle(song);
      _afterTick();
    });
    if (ticked && _chosen == null) unawaited(_findSimilar(song));
  }

  /// Puts songs like [song] under it once they are found.
  Future<void> _findSimilar(LibraryItem song) async {
    if (_basket.similarTo(song.id).isNotEmpty) return;
    // The tick is drawn before anything is worked out.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_basket.has(song.id)) return;
    List<LibraryItem> songs;
    try {
      songs = await _finder.similarTo(
        song,
        exclude: [
          ...widget.inside,
          ..._basket.songs,
          for (final line in _lines)
            if (line is _SongLine) line.song,
        ],
      );
    } on Object {
      return;
    }
    if (!mounted || songs.isEmpty) return;
    _whenStill(() {
      final shown = {
        for (final line in _lines)
          if (line is _SongLine) line.song.id,
      };
      _basket.showSimilar(song, [
        for (final other in songs)
          if (!shown.contains(other.id)) other,
      ]);
    });
  }

  /// Ticks the songs of a pasted list.
  Future<void> _paste() async {
    if (_saving) return;
    final songs = await showAddLines(
      context,
      widget.playlist,
      inside: widget.inside,
    );
    if (songs == null || !mounted) return;
    _change(() {
      _basket.tickAll(songs);
      _afterTick();
    });
  }

  void _afterTick() {
    _failure = null;
    // Nothing chosen: there is nothing left to show, nor a way back.
    if (_basket.isEmpty) _chosen = null;
  }

  Future<void> _toggleAlbum(LibraryItem album) async {
    if (_saving || _albumsLoading.contains(album.id)) return;
    if (!_albumSongs.containsKey(album.id)) {
      setState(() => _albumsLoading.add(album.id));
      List<LibraryItem>? songs;
      try {
        songs = await _finder.songsOf(album);
      } on Object {
        songs = null;
      }
      if (!mounted) return;
      setState(() => _albumsLoading.remove(album.id));
      if (songs == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.of(context).somethingWentWrong)),
        );
        return;
      }
      _albumSongs[album.id] = songs;
      if (_saving) return;
    }
    final songs = _albumSongs[album.id]!;
    _change(() {
      if (_leftOf(songs).isEmpty) {
        _basket.untickAll(songs);
      } else {
        _basket.tickAll(songs);
      }
      _afterTick();
    });
  }

  /// Those of [songs] that could still be ticked.
  List<LibraryItem> _leftOf(List<LibraryItem> songs) => [
    for (final song in songs)
      if (!_basket.has(song.id) && !_basket.isInside(song.id)) song,
  ];

  void _showChosen() => _chosen == null
      ? _show(() => _chosen = _basket.songs)
      : _show(() => _chosen = null);

  // -------------------------------------------------------------------------
  // Leaving.

  Future<bool> _mayLeave() async {
    if (_basket.isEmpty) return true;
    final s = S.of(context);
    return showConfirmDialog(
      context,
      title: s.leaveWithoutAdding,
      message: s.leaveWithoutAddingNote,
      confirmLabel: s.leave,
      cancelLabel: s.stay,
      destructive: true,
    );
  }

  Future<void> _back() async {
    if (_saving || !await _mayLeave() || !mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _skip() async {
    if (_saving || !await _mayLeave() || !mounted) return;
    Navigator.of(context).pop(const <LibraryItem>[]);
  }

  Future<void> _add() async {
    if (_saving || _basket.isEmpty) return;
    final songs = _basket.songs;
    final save = widget.save;
    if (save != null) {
      FocusScope.of(context).unfocus();
      setState(() {
        _saving = true;
        _failure = null;
      });
      try {
        await save(songs);
      } on Object catch (error) {
        if (!mounted) return;
        setState(() {
          _saving = false;
          _failure = saveFailureText(S.of(context), error);
        });
        return;
      }
      if (!mounted) return;
    }
    Navigator.of(context).pop(songs);
  }

  // -------------------------------------------------------------------------

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _textScaler = MediaQuery.textScalerOf(context);
    _lines = _lay();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(isOfflineProvider, (_, offline) {
      if (!offline && _failed && _query.isNotEmpty) unawaited(_find());
    });
    final s = S.of(context);
    final p = AppPalette.from(context);
    final media = MediaQuery.of(context);
    final barGap = media.viewInsets.bottom > 0
        ? 8.0
        : media.padding.bottom + 22;
    final barHeight = math.max<double>(64, _textHeight(RondoText.button) + 28);
    return PopScope(
      canPop: _basket.isEmpty && !_saving,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) unawaited(_back());
      },
      child: Scaffold(
        backgroundColor: p.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BackHeader(
                title: s.addToNamed(widget.playlist.name),
                onBack: () => unawaited(_back()),
                actions: [
                  if (widget.skippable)
                    TextAction(
                      label: s.skip,
                      onPressed: _saving ? null : () => unawaited(_skip()),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(_edge, 6, _edge, 6),
                child: RondoSearchField(
                  controller: _controller,
                  hint: s.addSongsHint,
                  autofocus: true,
                  compact: true,
                  onChanged: _onTyped,
                  onSubmitted: (_) => unawaited(_find()),
                  onCleared: _clear,
                ),
              ),
              if (_failure case final failure?)
                NoticeBanner(
                  icon: RondoIcons.warning,
                  title: s.couldNotAddSongs,
                  message: failure,
                  isError: true,
                  actions: [
                    (label: s.tryAgain, onTap: () => unawaited(_add())),
                  ],
                ),
              if (_chosen == null &&
                  _query.isNotEmpty &&
                  (_found?.onPhoneOnly ?? false))
                Padding(
                  padding: const EdgeInsets.fromLTRB(_edge, 2, _edge, 4),
                  child: Text(
                    ref.watch(isOfflineProvider)
                        ? s.offlineSearchNote
                        : s.silentSearchNote,
                    style: RondoText.caption.copyWith(color: p.muted),
                  ),
                ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Listener(
                        onPointerDown: (_) => _fingers++,
                        onPointerUp: (_) => _lifted(),
                        onPointerCancel: (_) => _lifted(),
                        child: AbsorbPointer(
                          absorbing: _saving,
                          child: _content(context, barHeight + barGap + 8),
                        ),
                      ),
                    ),
                    if (!_basket.isEmpty)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: barGap,
                        height: barHeight,
                        child: _bar(context),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, double bottom) {
    final s = S.of(context);
    if (_lines.isEmpty) {
      final Widget child;
      if (_query.isEmpty ? _suggested == null : _searching) {
        child = Column(
          children: [
            if (_query.isEmpty)
              SizedBox(
                height: _pastingHeight,
                child: _HeadingRow('', onPaste: () => unawaited(_paste())),
              ),
            SongRowsShimmer(
              device: DeviceType.fromScreenSize(MediaQuery.sizeOf(context)),
              count: 8,
              edgePadding: _edge,
            ),
          ],
        );
      } else if (_failed) {
        final offline = ref.watch(isOfflineProvider);
        child = StateMessage(
          icon: RondoIcons.warning,
          title: offline ? s.offline : s.cantReachServer,
          message: offline ? s.searchNeedsConnection : s.checkConnection,
          actionLabel: s.tryAgain,
          onAction: () => unawaited(_find()),
          horizontalPadding: _edge,
          isError: true,
        );
      } else {
        child = Padding(
          padding: const EdgeInsets.symmetric(horizontal: _edge, vertical: 22),
          child: Semantics(
            liveRegion: true,
            child: Text(
              s.nothingFoundFor(_query),
              style: RondoText.body.copyWith(
                fontSize: 15,
                color: AppPalette.from(context).muted,
              ),
            ),
          ),
        );
      }
      return SingleChildScrollView(
        padding: EdgeInsets.only(bottom: bottom),
        child: child,
      );
    }
    return NotificationListener<ScrollEndNotification>(
      onNotification: (_) {
        scheduleMicrotask(_runWaiting);
        return false;
      },
      child: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverPadding(
            // Always room for the bar, so it never hides the last line.
            padding: EdgeInsets.only(bottom: bottom),
            sliver: SliverVariedExtentList.builder(
              itemCount: _lines.length,
              itemExtentBuilder: (index, _) =>
                  index < _lines.length ? _heightOf(_lines[index]) : null,
              findChildIndexCallback: (key) {
                final index = _lines.indexWhere(
                  (line) => ValueKey(line.key) == key,
                );
                return index < 0 ? null : index;
              },
              itemBuilder: (context, index) {
                final line = _lines[index];
                return KeyedSubtree(
                  key: ValueKey(line.key),
                  child: _line(context, line),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _lifted() {
    _fingers = math.max(0, _fingers - 1);
    // After the tap this finger may have been.
    scheduleMicrotask(_runWaiting);
  }

  Widget _line(BuildContext context, _Line line) => switch (line) {
    _HeadingLine(:final text, :final pasting) => _HeadingRow(
      text,
      onPaste: pasting ? () => unawaited(_paste()) : null,
    ),
    _SongLine(:final song, :final similar) => _TickRow(
      song: song,
      similar: similar,
      ticked: _basket.has(song.id),
      inside: _basket.isInside(song.id),
      onTap: () => _toggle(song),
    ),
    _LikeLine(:final song) => _Indented(
      child: Align(
        alignment: Alignment.bottomLeft,
        child: Padding(
          padding: const EdgeInsets.only(right: _edge, bottom: 2),
          child: Semantics(
            header: true,
            child: Text(
              S.of(context).likeSong(song.name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: RondoText.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: AppPalette.from(context).muted,
              ),
            ),
          ),
        ),
      ),
    ),
    _AllSongsLine(:final count) => Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _edge - 8),
        child: TextAction(
          label: S.of(context).allFoundSongs(count),
          color: AppPalette.from(context).text,
          onPressed: () => _change(() => _allSongs = true),
        ),
      ),
    ),
    _AlbumLine(:final album) => _albumRow(context, album),
  };

  Widget _albumRow(BuildContext context, LibraryItem album) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final songs = _albumSongs[album.id];
    final left = songs == null ? null : _leftOf(songs);
    final inside = songs?.every((song) => _basket.isInside(song.id)) ?? false;
    final (label, color) = switch (left) {
      _ when inside => (s.alreadyIn, p.muted),
      null => (s.addWholeAlbum, p.text),
      [] => (s.wholeAlbumAdded, p.accent),
      final left when left.length == songs!.length => (s.addWholeAlbum, p.text),
      final left => (s.addRestOfAlbum(left.length), p.text),
    };
    final count = album.songCount ?? songs?.length;
    final about = [
      if (album.artistLabel.isNotEmpty) album.artistLabel,
      if (count != null) s.songCount(count),
    ].join(', ');
    return Semantics(
      button: true,
      enabled: !inside,
      label: '${s.addAllFrom(album.name)}, $about, $label',
      onTap: inside ? null : () => unawaited(_toggleAlbum(album)),
      excludeSemantics: true,
      child: InkWell(
        onTap: inside ? null : () => unawaited(_toggleAlbum(album)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _edge),
          child: Row(
            children: [
              SongCover(
                ref
                    .watch(imageServiceProvider)
                    .itemImageOrNull(album, size: SongCover.pixels),
              ),
              Expanded(
                child: TitleLines(
                  title: album.name,
                  subtitle: about,
                  titleStyle: RondoText.menuRow,
                ),
              ),
              const SizedBox(width: 12),
              if (_albumsLoading.contains(album.id))
                WaitingRing(size: 20, color: p.text)
              else
                Text(label, style: RondoText.chip.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bar(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    final songs = _basket.songs;
    final last = songs.skip(math.max(0, songs.length - 5)).toList();
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(32),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                toggled: _chosen != null,
                label: s.showChosenSongs,
                onTap: _showChosen,
                excludeSemantics: true,
                child: InkWell(
                  onTap: _saving ? null : _showChosen,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 14),
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        for (final (index, song) in last.indexed)
                          Positioned(
                            left: index * 18,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(color: p.surface, spreadRadius: 2),
                                ],
                              ),
                              child: CoverArt(
                                size: 38,
                                radius: 8,
                                image: images.itemImageOrNull(
                                  song,
                                  size: SongCover.pixels,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            PrimaryButton(
              label: s.addCountSongs(songs.length),
              expand: false,
              busy: _saving,
              onPressed: () => unawaited(_add()),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeadingRow extends StatelessWidget {
  const _HeadingRow(this.text, {this.onPaste});

  final String text;

  /// Shows "Paste a list" at the end.
  final VoidCallback? onPaste;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final paste = onPaste;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 0, paste == null ? 20 : 4, 4),
            child: Semantics(
              header: true,
              child: Text(
                text,
                maxLines: paste == null ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                style: RondoText.chip.copyWith(color: p.muted),
              ),
            ),
          ),
        ),
        if (paste != null)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: paste,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                alignment: Alignment.bottomRight,
                foregroundColor: p.text,
              ),
              child: Text(S.of(context).pasteList, style: RondoText.chip),
            ),
          ),
      ],
    );
  }
}

/// Set in from the edge along a thin line: songs like the one above.
class _Indented extends StatelessWidget {
  const _Indented({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(left: 28),
    padding: const EdgeInsets.only(left: 12),
    decoration: BoxDecoration(
      border: Border(
        left: BorderSide(color: AppPalette.from(context).track, width: 2),
      ),
    ),
    child: child,
  );
}

/// A song with a circle to tick at its end.
class _TickRow extends ConsumerWidget {
  const _TickRow({
    required this.song,
    required this.ticked,
    required this.inside,
    required this.onTap,
    this.similar = false,
  });

  final LibraryItem song;

  /// Set in, under the song it is like.
  final bool similar;
  final bool ticked;

  /// The playlist has it already.
  final bool inside;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final tap = inside ? null : onTap;
    final row = Padding(
      padding: EdgeInsets.only(left: similar ? 0 : 20, right: 20),
      child: Row(
        children: [
          SongCover(
            ref
                .watch(imageServiceProvider)
                .itemImageOrNull(song, size: SongCover.pixels),
          ),
          Expanded(
            child: TitleLines(
              title: song.name,
              subtitle: song.artistLabel,
              titleStyle: RondoText.menuRow,
            ),
          ),
          const SizedBox(width: 12),
          if (inside)
            Text(
              s.alreadyIn,
              style: RondoText.caption.copyWith(color: p.muted),
            )
          else
            SelectionMark(selected: ticked),
        ],
      ),
    );
    return Semantics(
      container: true,
      label: [
        song.name,
        if (song.artistLabel.isNotEmpty) song.artistLabel,
        if (inside) s.alreadyIn,
      ].join(', '),
      checked: inside ? null : ticked,
      enabled: !inside,
      onTap: tap,
      excludeSemantics: true,
      child: InkWell(
        onTap: tap,
        child: similar ? _Indented(child: row) : row,
      ),
    );
  }
}
