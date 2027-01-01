import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/recommendations_provider.dart';
import 'package:jplayer/src/domain/providers/search_words_provider.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/tablet/tablet_layout.dart';
import 'package:jplayer/src/presentation/widgets/search/ask_sliver.dart';
import 'package:jplayer/src/presentation/widgets/search/lyrics_results.dart';
import 'package:jplayer/src/presentation/widgets/search/search_filter_bar.dart';
import 'package:jplayer/src/presentation/widgets/search/search_history_sliver.dart';
import 'package:jplayer/src/presentation/widgets/search/search_scope_results_sliver.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';

/// The Search tab: the field, then what was looked for before, or the
/// results of what is typed (`Search`, `Results`).
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  Timer? _debounce;
  var _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Runs [query] now, without the typing delay.
  void _run(String query) {
    final trimmed = query.trim();
    _debounce?.cancel();
    setState(() => _query = trimmed);
    ref.read(searchProvider.notifier).state = trimmed;
    ref.read(searchHistoryProvider.notifier).addQuery(trimmed);
  }

  void _onChanged(String text) {
    final next = text.trim();
    final committed = ref.read(searchProvider)?.trim() ?? '';
    final wasEmpty = _query.isEmpty;
    final wasPending = _query != committed;
    _query = next;
    if (wasEmpty != next.isEmpty || wasPending != (next != committed)) {
      setState(() {});
    }
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) ref.read(searchProvider.notifier).state = next;
    });
  }

  /// A recent search: tapping the row searches it, holding it puts it in the
  /// field to keep typing.
  void _onRecentPicked(String query, {required bool run}) {
    _controller.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    if (run) {
      _focus.unfocus();
      _run(query);
    } else {
      _focus.requestFocus();
      _onChanged(query);
    }
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    setState(() => _query = '');
    ref.read(searchProvider.notifier).state = null;
    ref.read(searchScopeProvider.notifier).state = SearchScope.all;
    ref.read(searchFiltersProvider.notifier).state = const SearchFilters();
  }

  /// Back empties the field first, then leaves for Home.
  void _onBack() {
    if (_controller.text.isNotEmpty) return _clear();
    _focus.unfocus();
    StatefulNavigationShell.maybeOf(
      context,
    )?.goBranch(ShellBranch.home.index);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(searchTabReselectedProvider, (_, _) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
      _focus.requestFocus();
    });
    ref.listen(searchForProvider, (_, words) {
      if (words == null) return;
      // Not while the provider is still telling its listeners.
      scheduleMicrotask(() {
        if (!mounted) return;
        ref.invalidate(searchForProvider);
        _onRecentPicked(words, run: true);
      });
    });
    // Read ahead, so the first search in plain words is understood at once,
    // and the background search index warms up before typing finishes.
    ref
      ..listen(librarySongsProvider, (_, _) {})
      ..listen(librarySearchEngineProvider, (_, _) {});
    final s = S.of(context);
    final edge = TabletLayout.of(context) ? TabletLayout.edge : 20.0;
    final pending = _query != (ref.watch(searchProvider)?.trim() ?? '');
    final scope = ref.watch(searchScopeProvider);
    final words = _query.isEmpty || pending
        ? null
        : ref.watch(plainWordsProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_query.isEmpty)
                ScreenTitle(s.tabSearch)
              else
                const SizedBox(height: 24),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: edge),
                child: RondoSearchField(
                  controller: _controller,
                  focusNode: _focus,
                  hint: s.searchHint,
                  onChanged: _onChanged,
                  onSubmitted: _run,
                  onCleared: _clear,
                ),
              ),
              Expanded(
                child: CustomScrollView(
                  controller: _scroll,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    if (_query.isEmpty)
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(edge, 10, edge, 0),
                        sliver: SearchHistorySliver(
                          onQueryPicked: _onRecentPicked,
                        ),
                      )
                    else if (words != null)
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(edge, 10, edge, 0),
                        sliver: AskSliver(words: words),
                      )
                    else ...[
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(edge, 10, edge, 0),
                        sliver: const SliverToBoxAdapter(
                          child: SearchFilterBar(),
                        ),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: edge),
                        sliver: scope == SearchScope.lyrics
                            ? LyricsResultsSliver(isPending: pending)
                            : scope.category != null
                            ? SearchScopeResultsSliver(
                                category: scope.category!,
                                isPending: pending,
                              )
                            : SearchResultsSliver(isPending: pending),
                      ),
                    ],
                    const SliverBarInset(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
