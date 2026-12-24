import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/utils/device_type.dart';
import 'package:jplayer/src/presentation/widgets/cover_mosaic.dart';
import 'package:jplayer/src/presentation/widgets/song_order.dart';

/// A page of songs that belong together: a playlist, a mix, the favourites
/// (boards `Playlist` and `Smart`).
///
/// The cover stands beside the title, then come Play, Shuffle and [saved],
/// then [slivers]. On a tablet held sideways the left pane has all but the
/// songs.
class SongListPage extends StatefulWidget {
  const SongListPage({
    required this.name,
    required this.onPlay,
    required this.onShuffle,
    required this.slivers,
    this.covers = const [],
    this.onCoverTap,
    this.lines = const [],
    this.intro,
    this.isPlayLoading = false,
    this.saved,
    this.belowButtons = const [],
    this.order,
    this.onSearchChanged,
    this.searchLabel,
    this.actions = const [],
    this.onLoadMore,
    this.phoneTop,
    super.key,
  });

  static const double coverSize = 148;

  final String name;

  /// One picture, or four that make one. None: the page has no cover.
  final List<ImageProvider> covers;
  final VoidCallback? onCoverTap;

  /// Under the title: "42 songs, 2 h 51", "Made by you in 2023".
  final List<String> lines;

  /// Takes the place of [lines]: the rules of a playlist as a sentence.
  final Widget? intro;

  final VoidCallback? onPlay;
  final VoidCallback? onShuffle;
  final bool isPlayLoading;

  /// The round button that keeps the songs on this phone.
  final Widget? saved;
  final List<Widget> belowButtons;
  final SongListOrder? order;
  final ValueChanged<String>? onSearchChanged;
  final String? searchLabel;

  /// Icon buttons at the top right, after the search button.
  final List<Widget> actions;
  final Future<void> Function()? onLoadMore;
  final List<Widget> slivers;

  /// Takes the place of the cover, title and buttons outside the tablet
  /// layout; the title in it gets the key, to fade in above when it is gone.
  final Widget Function(GlobalKey titleKey)? phoneTop;

  @override
  State<SongListPage> createState() => _SongListPageState();
}

class _SongListPageState extends State<SongListPage> {
  final _scroll = ScrollController();
  final _titleOpacity = ValueNotifier<double>(0);
  final _titleKey = GlobalKey();
  final _search = TextEditingController();
  var _searching = false;
  var _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _titleOpacity.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onScroll() {
    _loadMoreIfNearEnd();
    final title = _titleKey.currentContext?.findRenderObject() as RenderBox?;
    final list =
        _scroll.position.context.notificationContext?.findRenderObject()
            as RenderBox?;
    if (title == null || list == null || !title.attached) return;
    final bottom =
        title.localToGlobal(Offset.zero, ancestor: list).dy + title.size.height;
    _titleOpacity.value = 1 - min(max(bottom / title.size.height, 0), 1);
  }

  void _loadMoreIfNearEnd() {
    final loadMore = widget.onLoadMore;
    if (loadMore == null || _loadingMore) return;
    final position = _scroll.position;
    if (position.maxScrollExtent - position.pixels >= 300) return;
    _loadingMore = true;
    unawaited(loadMore().whenComplete(() => _loadingMore = false));
  }

  void _setSearching(bool searching) {
    setState(() => _searching = searching);
    if (!searching) {
      _search.clear();
      widget.onSearchChanged?.call('');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return PopScope(
      canPop: !_searching,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _setSearching(false);
      },
      child: Scaffold(
        backgroundColor: p.background,
        body: TabletLayout.of(context) ? _tablet(context) : _phone(context),
      ),
    );
  }

  Widget _phone(BuildContext context) => SafeArea(
    bottom: false,
    child: Column(
      children: [
        _header(context, onBack: null),
        Expanded(
          child: CustomScrollView(
            controller: _scroll,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              if (!_searching)
                SliverToBoxAdapter(
                  child: widget.phoneTop?.call(_titleKey) ?? _top(context),
                ),
              SliverToBoxAdapter(child: _orderLine(context)),
              ...widget.slivers,
              const SliverBarInset(),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _tablet(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return TabletTwoPane(
      side: SingleChildScrollView(
        padding: EdgeInsets.only(top: 12 + top, bottom: 32, right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [_header(context, onBack: null), _top(context)],
        ),
      ),
      content: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverToBoxAdapter(child: SizedBox(height: 24 + top)),
          SliverToBoxAdapter(child: _orderLine(context)),
          ...widget.slivers,
          const SliverBarInset(),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, {required VoidCallback? onBack}) {
    final s = S.of(context);
    if (_searching) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 20, 0),
        child: Row(
          children: [
            RondoIconButton(
              icon: RondoIcons.back,
              label: s.closeSearch,
              onPressed: () => _setSearching(false),
            ),
            Expanded(
              child: RondoSearchField(
                controller: _search,
                hint: widget.searchLabel ?? s.searchInPlaylist,
                autofocus: true,
                onChanged: (query) =>
                    widget.onSearchChanged?.call(query.trim()),
                onCleared: () => widget.onSearchChanged?.call(''),
              ),
            ),
          ],
        ),
      );
    }
    return ValueListenableBuilder(
      valueListenable: _titleOpacity,
      builder: (context, opacity, _) => BackHeader(
        title: TabletLayout.of(context) ? null : widget.name,
        titleOpacity: opacity,
        onBack: onBack,
        actions: [
          if (widget.onSearchChanged != null)
            RondoIconButton(
              icon: RondoIcons.search,
              label: widget.searchLabel ?? s.searchInPlaylist,
              onPressed: () => _setSearching(true),
            ),
          ...widget.actions,
        ],
      ),
    );
  }

  Widget _top(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final device = DeviceType.fromScreenSize(MediaQuery.sizeOf(context));
    final tablet = TabletLayout.of(context);
    final large = MediaQuery.textScalerOf(context).scale(16) > 24;
    final hasCover = widget.covers.isNotEmpty;
    final beside = hasCover && !tablet && !large;
    final coverSize = tablet
        ? 300.0
        : device.isMobile
        ? SongListPage.coverSize
        : 220.0;
    final cover = Semantics(
      button: widget.onCoverTap != null,
      label: widget.onCoverTap == null ? null : s.editCoverOf(widget.name),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: widget.onCoverTap,
        child: SizedBox.square(
          dimension: coverSize,
          child: CoverMosaic(images: widget.covers, borderRadius: 14),
        ),
      ),
    );
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            widget.name,
            key: _titleKey,
            style: RondoText.screenTitle.copyWith(
              fontSize: hasCover ? 30 : 34,
              height: 1.1,
              color: p.text,
            ),
          ),
        ),
        if (widget.intro case final intro?) ...[
          const SizedBox(height: 10),
          intro,
        ] else if (widget.lines.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            widget.lines.join('\n'),
            style: RondoText.body.copyWith(height: 1.45, color: p.muted),
          ),
        ],
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (beside)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                cover,
                const SizedBox(width: 18),
                Expanded(child: title),
              ],
            )
          else ...[
            if (hasCover) ...[
              Align(alignment: Alignment.centerLeft, child: cover),
              const SizedBox(height: 18),
            ],
            title,
          ],
          const SizedBox(height: 18),
          _buttons(context),
          ...widget.belowButtons,
        ],
      ),
    );
  }

  Widget _buttons(BuildContext context) {
    final s = S.of(context);
    return Row(
      children: [
        Expanded(
          child: ButtonPair(
            first: PrimaryButton(
              label: s.play,
              icon: RondoIcons.play,
              busy: widget.isPlayLoading,
              onPressed: widget.onPlay,
            ),
            second: SecondaryButton(
              label: s.shuffle,
              icon: RondoIcons.shuffle,
              expand: true,
              onPressed: widget.isPlayLoading ? null : widget.onShuffle,
            ),
          ),
        ),
        if (widget.saved case final saved?) ...[
          const SizedBox(width: 10),
          saved,
        ],
      ],
    );
  }

  /// Only there when the songs are not in the list's own order; the ⋯ menu
  /// has the choice otherwise.
  Widget _orderLine(BuildContext context) {
    final order = widget.order;
    if (order == null || order.isDefault) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: OrderButton(label: order.label, onTap: order.onTap),
      ),
    );
  }
}

/// "↓↑ Newest first": the order of a list, which can be tapped to change it.
class OrderButton extends StatelessWidget {
  const OrderButton({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Semantics(
      button: true,
      label: '${S.of(context).order}: $label',
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RondoIcon(RondoIcons.sort, size: 18, color: p.muted),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: RondoText.body.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
