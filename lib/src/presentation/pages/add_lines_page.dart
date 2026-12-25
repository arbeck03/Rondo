import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/playlists/song_lines.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/song_finder_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/collection_parts.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

/// Finds the songs of a pasted list for [playlist], which holds [inside].
/// Gives them in the order of the list, or null when left.
Future<List<LibraryItem>?> showAddLines(
  BuildContext context,
  LibraryItem playlist, {
  List<LibraryItem> inside = const [],
}) => Navigator.of(context, rootNavigator: true).push<List<LibraryItem>>(
  MaterialPageRoute(
    builder: (_) => AddLinesPage(playlist: playlist, inside: inside),
  ),
);

/// The board `AddLines`: one song per line, each with its best match.
class AddLinesPage extends ConsumerStatefulWidget {
  const AddLinesPage({
    required this.playlist,
    this.inside = const [],
    super.key,
  });

  static const maxLines = 200;

  final LibraryItem playlist;
  final List<LibraryItem> inside;

  @override
  ConsumerState<AddLinesPage> createState() => _AddLinesPageState();
}

class _AddLinesPageState extends ConsumerState<AddLinesPage> {
  static const _typingDelay = Duration(milliseconds: 400);
  static const _atOnce = 4;
  static const _edge = 20.0;

  late final _inside = {for (final song in widget.inside) song.id};
  final _controller = TextEditingController();
  Timer? _typing;

  var _lines = const <String>[];
  var _tooLong = false;

  /// What each line means, kept while the text is changed around it.
  final _matches = <String, LineMatch>{};
  final _asked = <String>{};

  /// Which match of a line is taken, when it isn't the first.
  final _turns = <String, int>{};

  /// The server let a line down: the rest don't wait for it as well.
  var _serverSilent = false;

  @override
  void dispose() {
    _typing?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onTyped(String _) {
    _typing?.cancel();
    _typing = Timer(_typingDelay, _read);
    // Nothing can be added until the text is read.
    setState(() {});
  }

  void _read() {
    final lines = songLinesOf(_controller.text);
    setState(() {
      _lines = lines.take(AddLinesPage.maxLines).toList();
      _tooLong = lines.length > AddLinesPage.maxLines;
    });
    _lookUp();
  }

  void _lookUp() {
    for (final line in _lines) {
      if (_asked.length >= _atOnce) return;
      if (_matches.containsKey(line) || !_asked.add(line)) continue;
      unawaited(_match(line));
    }
  }

  Future<void> _match(String line) async {
    final match = await ref
        .read(songFinderProvider)
        .matchLine(line, askServer: !_serverSilent);
    if (!mounted) return;
    setState(() {
      _asked.remove(line);
      _matches[line] = match;
      if (!match.sure) _serverSilent = true;
    });
    _lookUp();
  }

  void _tryAgain() {
    setState(() {
      _serverSilent = false;
      _matches.removeWhere((_, match) => !match.sure);
    });
    _lookUp();
  }

  LibraryItem? _songOf(String line) => switch (_matches[line]?.songs) {
    final songs? when songs.isNotEmpty =>
      songs[(_turns[line] ?? 0) % songs.length],
    _ => null,
  };

  /// Each song once, however many lines mean it.
  List<LibraryItem> get _songs => {
    for (final line in _lines)
      if (_songOf(line) case final song? when !_inside.contains(song.id))
        song.id: song,
  }.values.toList();

  bool get _reading =>
      (_typing?.isActive ?? false) || !_lines.every(_matches.containsKey);

  Future<void> _back() async {
    final s = S.of(context);
    final leave =
        _songs.isEmpty ||
        await showConfirmDialog(
          context,
          title: s.leaveWithoutAdding,
          message: s.leaveWithoutAddingNote,
          confirmLabel: s.leave,
          cancelLabel: s.stay,
          destructive: true,
        );
    if (leave && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(isOfflineProvider, (_, offline) {
      if (!offline) _tryAgain();
    });
    final s = S.of(context);
    final p = AppPalette.from(context);
    final media = MediaQuery.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final songs = _songs;
    final barGap = media.viewInsets.bottom > 0
        ? 8.0
        : media.padding.bottom + 22;
    final barHeight = math.max<double>(
      64,
      scaler.scale(RondoText.button.fontSize!) * RondoText.button.height! + 28,
    );
    final unsure = _lines.any((line) => !(_matches[line]?.sure ?? true));
    final offline = ref.watch(isOfflineProvider);
    return PopScope(
      canPop: songs.isEmpty,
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
              ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomScrollView(
                        slivers: [
                          SliverToBoxAdapter(child: _textBox(context)),
                          if (_tooLong)
                            _note(s.onlyFirstLines(AddLinesPage.maxLines)),
                          if (offline && !unsure && _lines.isNotEmpty)
                            _note(s.offlineSearchNote),
                          if (unsure)
                            SliverToBoxAdapter(
                              child: NoticeBanner(
                                icon: RondoIcons.warning,
                                title: offline ? s.offline : s.cantReachServer,
                                isError: true,
                                margin: const EdgeInsets.fromLTRB(
                                  16,
                                  14,
                                  16,
                                  0,
                                ),
                                actions: [
                                  (label: s.tryAgain, onTap: _tryAgain),
                                ],
                              ),
                            ),
                          if (_lines.isNotEmpty) _found(context),
                          SliverPadding(
                            padding: EdgeInsets.only(
                              bottom: barHeight + barGap + 8,
                            ),
                            sliver: SliverList.builder(
                              itemCount: _lines.length,
                              itemBuilder: (context, index) =>
                                  _row(context, _lines[index]),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (songs.isNotEmpty)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: barGap,
                        height: barHeight,
                        child: _bar(context, songs),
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

  Widget _textBox(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final style = RondoText.menuRow.copyWith(height: 1.5, color: p.text);
    return Container(
      margin: const EdgeInsets.fromLTRB(_edge, 6, _edge, 0),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.oneSongPerLine,
            style: RondoText.caption.copyWith(color: p.muted),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 5,
            maxLines: 5,
            keyboardType: TextInputType.multiline,
            autocorrect: false,
            enableSuggestions: false,
            style: style,
            onChanged: _onTyped,
            decoration: InputDecoration(
              filled: false,
              isCollapsed: true,
              contentPadding: EdgeInsets.zero,
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
              hintText: s.songLineHint,
              hintMaxLines: 1,
              hintStyle: style.copyWith(color: p.placeholder),
            ),
          ),
        ],
      ),
    );
  }

  Widget _note(String text) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(_edge, 12, _edge, 0),
      child: Text(
        text,
        style: RondoText.caption.copyWith(
          color: AppPalette.from(context).muted,
        ),
      ),
    ),
  );

  Widget _found(BuildContext context) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(_edge, 14, _edge, 4),
      child: Semantics(
        header: true,
        child: Text(
          S
              .of(context)
              .foundOfLines(
                _lines.where((line) => _songOf(line) != null).length,
                _lines.length,
              ),
          style: RondoText.chip.copyWith(
            color: AppPalette.from(context).muted,
          ),
        ),
      ),
    ),
  );

  Widget _row(BuildContext context, String line) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final match = _matches[line];
    final song = _songOf(line);
    if (match == null || song == null) {
      final state = match == null
          ? s.lookingUpLines
          : match.sure
          ? s.notInYourLibrary
          : s.lineNotLookedUp;
      return _LineRow(
        label: '$line, $state',
        leading: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: SizedBox(
            width: SongCover.size,
            child: Center(
              child: RondoIcon(RondoIcons.search, size: 20, color: p.muted),
            ),
          ),
        ),
        title: line,
        titleColor: p.muted,
        subtitle: state,
      );
    }
    final inside = _inside.contains(song.id);
    final count = match.songs.length;
    final artist = song.artistLabel;
    final album = song.albumName ?? '';
    final position = s.matchOfMatches(
      (_turns[line] ?? 0) % count + 1,
      count,
    );
    // The same song may be on several albums.
    final about = [
      if (count > 1 && inside) s.alreadyIn,
      if (artist.isNotEmpty) artist,
      if (count > 1 && album.isNotEmpty) album,
    ].join(', ');
    return _LineRow(
      label: [
        song.name,
        if (about.isNotEmpty) about,
        if (count > 1) position else if (inside) s.alreadyIn else s.stageFound,
      ].join(', '),
      leading: SongCover(
        ref
            .watch(imageServiceProvider)
            .itemImageOrNull(song, size: SongCover.pixels),
      ),
      title: song.name,
      subtitle: about,
      trailing: count > 1
          ? Semantics(
              button: true,
              label: s.anotherMatch(line),
              value: position,
              excludeSemantics: true,
              onTap: () => _next(line),
              child: InkWell(
                onTap: () => _next(line),
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: 48,
                    minWidth: 48,
                  ),
                  padding: const EdgeInsets.only(left: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        position,
                        style: RondoText.caption.copyWith(
                          color: p.text,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 6),
                      RondoIcon(RondoIcons.refresh, size: 18, color: p.text),
                    ],
                  ),
                ),
              ),
            )
          : inside
          ? Text(
              s.alreadyIn,
              style: RondoText.caption.copyWith(color: p.muted),
            )
          : RondoIcon(
              RondoIcons.check,
              size: 21,
              stroke: 2.4,
              color: p.accent,
            ),
    );
  }

  void _next(String line) => setState(
    () => _turns.update(line, (turn) => turn + 1, ifAbsent: () => 1),
  );

  Widget _bar(BuildContext context, List<LibraryItem> songs) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final reading = _reading;
    final missing = _lines.where((line) => _songOf(line) == null).length;
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(32),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  reading
                      ? s.lookingUpLines
                      : missing > 0
                      ? s.countNotFound(missing)
                      : s.allLinesFound,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: RondoText.chip.copyWith(
                    color: p.muted,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            PrimaryButton(
              label: s.addCountSongs(songs.length),
              expand: false,
              onPressed: reading
                  ? null
                  : () => Navigator.of(context).pop(songs),
            ),
          ],
        ),
      ),
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({
    required this.label,
    required this.leading,
    required this.title,
    required this.subtitle,
    this.titleColor,
    this.trailing,
  });

  /// Read out for the row, without its button.
  final String label;
  final Widget leading;
  final String title;
  final Color? titleColor;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 54),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              container: true,
              label: label,
              excludeSemantics: true,
              child: Row(
                children: [
                  leading,
                  Expanded(
                    child: TitleLines(
                      title: title,
                      subtitle: subtitle,
                      titleStyle: RondoText.menuRow,
                      titleColor: titleColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (trailing case final trailing?) ...[
            const SizedBox(width: 12),
            trailing,
          ],
        ],
      ),
    ),
  );
}
