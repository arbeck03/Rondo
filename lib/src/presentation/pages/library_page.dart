import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  late final FocusNode _focusNode;

  bool _autoSelected = false;

  Future<void> _onLibraryTap(LibraryItem lib) async {
    await ref.read(currentLibraryProvider.notifier).setLibrary(lib);
    if (mounted) context.goNamed(Routes.home.name);
  }

  void _autoSelectSingleLibrary(LibraryItem lib) {
    if (_autoSelected) return;
    _autoSelected = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_onLibraryTap(lib));
    });
  }

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode(
      onKeyEvent: (node, event) {
        debugPrint(
          'Focus node ${node.debugLabel} got key event: ${event.logicalKey}',
        );
        return KeyEventResult.handled;
      },
    );
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(librariesProvider);

    return data.when(
      data: (libraries) {
        if (libraries.length == 1) {
          _autoSelectSingleLibrary(libraries.first);
          return _skeletonScaffold();
        }
        return _pickerScaffold(
          onEnter: libraries.isEmpty
              ? null
              : () => _onLibraryTap(libraries.first),
          children: [
            if (libraries.isEmpty)
              _stateContent(
                icon: Icons.library_music_outlined,
                title: S.of(context).noLibraries,
              )
            else
              for (final library in libraries)
                LibraryView(
                  library: library,
                  onTap: () => _onLibraryTap(library),
                ),
            _actions(),
          ],
        );
      },
      error: (_, _) => _pickerScaffold(
        children: [_errorContent(), _actions()],
      ),
      loading: _skeletonScaffold,
    );
  }

  Widget _pickerScaffold({
    required List<Widget> children,
    VoidCallback? onEnter,
  }) {
    final list = ListView(padding: EdgeInsets.zero, children: children);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenTitle(S.of(context).selectLibrary),
            Expanded(
              child: onEnter == null
                  ? list
                  : KeyboardListener(
                      focusNode: _focusNode,
                      onKeyEvent: (value) {
                        if (value.logicalKey == LogicalKeyboardKey.enter) {
                          onEnter();
                        }
                      },
                      child: list,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _skeletonScaffold() => Scaffold(
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: const [
                _LibrarySkeletonRow(),
                _LibrarySkeletonRow(),
                _LibrarySkeletonRow(),
                _LibrarySkeletonRow(),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _errorContent() {
    final isOffline = ref.watch(isOfflineProvider);
    return _stateContent(
      icon: isOffline ? Icons.cloud_off_outlined : Icons.error_outline,
      title: isOffline
          ? S.of(context).offlineLibraries
          : S.of(context).couldNotLoadLibraries,
      isError: !isOffline,
    );
  }

  Widget _stateContent({
    required IconData icon,
    required String title,
    bool isError = false,
  }) => SizedBox(
    height: 420,
    child: StateMessage(
      icon: icon,
      title: title,
      isError: isError,
      actionLabel: S.of(context).retry,
      onAction: () => ref.invalidate(librariesProvider),
    ),
  );

  Widget _actions() {
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        if (ref.watch(accountsProvider).length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
            child: SecondaryButton(
              label: s.switchServer,
              expand: true,
              onPressed: () => unawaited(showServerSwitcher(context)),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
          child: _logoutButton(s),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _logoutButton(S s) {
    final p = AppPalette.from(context);
    return OutlinedButton(
      onPressed: ref.read(authProvider.notifier).logout,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        foregroundColor: p.error,
        side: BorderSide(color: p.raised),
        textStyle: RondoText.button.copyWith(
          fontFamily: Theme.of(context).textTheme.labelLarge?.fontFamily,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(s.logout),
    );
  }
}

class _LibrarySkeletonRow extends StatelessWidget {
  const _LibrarySkeletonRow();

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: p.raised,
        borderRadius: BorderRadius.circular(4),
      ),
    );
    return SizedBox(
      height: 76,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: p.raised,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bar(140, 14),
                const SizedBox(height: 8),
                bar(90, 12),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
