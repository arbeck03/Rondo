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
import 'package:jplayer/src/presentation/pages/setup/octo_step.dart';
import 'package:jplayer/src/presentation/pages/setup/setup_parts.dart';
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
      if (mounted) _finish(lib);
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

  /// Until this is done the libraries wait: Octo uses the same account.
  bool _octoDone = false;

  /// Set from the rows; the first one until then.
  LibraryItem? _picked;

  void _finish(LibraryItem library) {
    ref.read(setupUnderWayProvider.notifier).state = false;
    unawaited(_onLibraryTap(library));
  }

  @override
  Widget build(BuildContext context) {
    final setup = ref.watch(setupUnderWayProvider);
    final octo = ref.watch(octoProvider);
    if (setup && !_octoDone && octo.supported) {
      // Set up on this phone before: nothing to ask.
      if (octo.status == OctoStatus.loading) return _skeletonScaffold();
      return OctoStep(onDone: () => setState(() => _octoDone = true));
    }
    return ref
        .watch(librariesProvider)
        .when(
          data: (libraries) {
            if (libraries.length == 1) {
              _autoSelectSingleLibrary(libraries.first);
              return _skeletonScaffold();
            }
            if (libraries.isEmpty) {
              return _pickerScaffold(
                children: [
                  _stateContent(
                    icon: RondoIcons.library,
                    title: S.of(context).noLibraries,
                  ),
                ],
              );
            }
            final picked = libraries.firstWhere(
              (library) => library.id == _picked?.id,
              orElse: () => libraries.first,
            );
            return _pickerScaffold(
              onEnter: () => _finish(picked),
              children: [
                for (final library in libraries)
                  LibraryView(
                    library: library,
                    selected: library.id == picked.id,
                    onTap: () => setState(() => _picked = library),
                  ),
              ],
            );
          },
          error: (_, _) => _pickerScaffold(children: [_errorContent()]),
          loading: _skeletonScaffold,
        );
  }

  Widget _pickerScaffold({
    required List<Widget> children,
    VoidCallback? onEnter,
  }) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    final setup = ref.watch(setupUnderWayProvider);
    final octo = ref.watch(octoProvider).supported;
    final steps = octo ? 4 : 3;
    final page = SetupStep(
      step: setup ? steps : null,
      steps: steps,
      title: s.whatShouldRondoShow,
      subtitle: s.changeFromHome,
      onBack: setup && _octoDone
          ? () => setState(() => _octoDone = false)
          : null,
      actions: [
        if (onEnter != null)
          PrimaryButton(
            label: s.openMyLibrary,
            height: 56,
            onPressed: onEnter,
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (ref.watch(accountsProvider).length > 1)
              Flexible(
                child: TextAction(
                  label: s.switchServer,
                  color: p.text,
                  onPressed: () => unawaited(showServerSwitcher(context)),
                ),
              ),
            Flexible(
              child: TextAction(
                label: s.logout,
                color: p.error,
                onPressed: () {
                  ref.read(setupUnderWayProvider.notifier).state = false;
                  unawaited(ref.read(authProvider.notifier).logout());
                },
              ),
            ),
          ],
        ),
      ],
      children: children,
    );
    if (onEnter == null) return page;
    return KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: (value) {
        if (value.logicalKey == LogicalKeyboardKey.enter) onEnter();
      },
      child: page,
    );
  }

  Widget _skeletonScaffold() => const SetupStep(
    title: '',
    actions: [],
    children: [
      SizedBox(height: 66),
      _LibrarySkeletonRow(),
      _LibrarySkeletonRow(),
      _LibrarySkeletonRow(),
    ],
  );

  Widget _errorContent() {
    final isOffline = ref.watch(isOfflineProvider);
    return _stateContent(
      icon: isOffline ? RondoIcons.cloudOff : RondoIcons.warning,
      title: isOffline
          ? S.of(context).offlineLibraries
          : S.of(context).couldNotLoadLibraries,
      isError: !isOffline,
    );
  }

  Widget _stateContent({
    required RondoIcons icon,
    required String title,
    bool isError = false,
  }) => SizedBox(
    height: 320,
    child: StateMessage(
      icon: icon,
      title: title,
      isError: isError,
      actionLabel: S.of(context).retry,
      onAction: () => ref.invalidate(librariesProvider),
    ),
  );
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
      height: 88,
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: p.raised,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(width: 16),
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
    );
  }
}
