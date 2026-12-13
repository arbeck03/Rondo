import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/welcome_layout.dart';
import 'package:jplayer/src/presentation/desktop/shell/server_switcher.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// Choose the library of the server just signed in to.
class DeskLibraryPage extends ConsumerStatefulWidget {
  const DeskLibraryPage({super.key});

  @override
  ConsumerState<DeskLibraryPage> createState() => _DeskLibraryPageState();
}

class _DeskLibraryPageState extends ConsumerState<DeskLibraryPage> {
  String? _chosen;
  var _autoSelected = false;

  Future<void> _open(LibraryItem library) =>
      ref.read(currentLibraryProvider.notifier).setLibrary(library);

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    final s = S.of(context);
    final libraries = ref.watch(librariesProvider);
    final serverId = ref.watch(currentServerIdProvider);
    final accounts = ref.watch(accountsProvider);
    final account = accounts.where((a) => a.serverId == serverId).firstOrNull;
    final list = libraries.valueOrNull ?? const <LibraryItem>[];
    final chosen =
        list.where((l) => l.id == _chosen).firstOrNull ?? list.firstOrNull;

    // A server with one library needs no choice.
    if (list.length == 1 && !_autoSelected) {
      _autoSelected = true;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_open(list.first)),
      );
    }

    return DeskWelcomeLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          DeskWelcomeTitle(
            title: s.selectLibraryTitle,
            subtitle: account == null
                ? null
                : [account.displayName, ?account.userName].join(' · '),
          ),
          const SizedBox(height: 20),
          ...libraries.when(
            loading: () => [
              for (var i = 0; i < 3; i++)
                Container(
                  height: 56,
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(DeskRadius.menu),
                  ),
                ),
            ],
            error: (_, _) => [
              DeskErrorLine(
                ref.watch(isOfflineProvider)
                    ? s.offlineLibraries
                    : s.couldNotLoadLibraries,
              ),
              const SizedBox(height: 12),
            ],
            data: (list) => [
              if (list.isEmpty) DeskErrorLine(s.noLibrariesFound),
              for (final library in list)
                _LibraryRow(
                  name: library.name,
                  selected: library.id == chosen?.id,
                  onPressed: () => setState(() => _chosen = library.id),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: PillButton(
                  label: s.continueLabel,
                  style: PillStyle.primary,
                  height: 44,
                  expand: true,
                  onPressed: chosen == null ? null : () => _open(chosen),
                ),
              ),
              if (accounts.length > 1)
                Builder(
                  builder: (context) => PillButton(
                    label: s.switchServer,
                    height: 44,
                    onPressed: () => showServerSwitcher(
                      context,
                      ref,
                      position: menuAnchorBelow(context),
                    ),
                  ),
                ),
              if (account != null)
                PillButton(
                  label: s.logOut,
                  style: PillStyle.ghost,
                  height: 44,
                  onPressed: () => confirmLogOut(context, ref, account),
                ),
            ],
          ),
          if (libraries.hasError) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: PillButton(
                label: s.retry,
                icon: DeskIcons.refresh,
                onPressed: () => ref.invalidate(librariesProvider),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LibraryRow extends StatelessWidget {
  const _LibraryRow({
    required this.name,
    required this.selected,
    required this.onPressed,
  });

  final String name;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DeskPressable(
        onPressed: onPressed,
        selected: selected,
        radius: DeskRadius.menu,
        builder: (context, hovered) => Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: selected
                ? palette.selection
                : hovered
                ? Color.alphaBlend(hoverFill(palette), palette.surface)
                : palette.surface,
            borderRadius: BorderRadius.circular(DeskRadius.menu),
            border: Border.all(
              color: selected ? palette.accent : palette.divider,
            ),
          ),
          child: Row(
            spacing: 14,
            children: [
              DeskIcon(DeskIcons.folder, size: 20, color: palette.text),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.bodyStrong.copyWith(
                    fontSize: 15,
                    color: palette.text,
                  ),
                ),
              ),
              if (selected)
                DeskIcon(DeskIcons.check, size: 18, color: palette.text),
            ],
          ),
        ),
      ),
    );
  }
}
