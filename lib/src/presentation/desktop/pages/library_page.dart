import 'dart:async';

import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/backend/library_query.dart';
import 'package:jplayer/src/presentation/desktop/design/content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/design/pressable.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/desktop/pages/welcome_layout.dart';
import 'package:jplayer/src/presentation/desktop/shell/server_switcher.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

/// The newest albums of a library, for the covers beside its name.
final AutoDisposeFutureProviderFamily<List<LibraryItem>, String>
_libraryCoversProvider = FutureProvider.autoDispose
    .family<List<LibraryItem>, String>((ref, libraryId) async {
      if (ref.watch(currentUserProvider) == null) return const [];
      final albums = await ref
          .watch(mediaServerClientProvider)
          .getAlbums(LibraryQuery(libraryId: libraryId, limit: 4));
      return albums.items;
    });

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
            title: s.whichMusic,
            subtitle: s.whichMusicHint,
          ),
          const SizedBox(height: 18),
          ...libraries.when(
            loading: () => [
              for (var i = 0; i < 3; i++)
                Container(
                  height: 104,
                  margin: const EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(26),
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
                  library: library,
                  selected: library.id == chosen?.id,
                  onPressed: () => setState(() => _chosen = library.id),
                ),
            ],
          ),
          const SizedBox(height: 26),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (libraries.hasError)
                PillButton(
                  label: s.retry,
                  icon: DeskIcons.refresh,
                  height: 48,
                  onPressed: () => ref.invalidate(librariesProvider),
                )
              else
                PillButton(
                  label: s.startListening,
                  icon: DeskIcons.play,
                  style: PillStyle.primary,
                  height: 48,
                  onPressed: chosen == null ? null : () => _open(chosen),
                ),
              if (accounts.length > 1)
                Builder(
                  builder: (context) => PillButton(
                    label: s.switchServer,
                    height: 48,
                    onPressed: () => showServerSwitcher(context),
                  ),
                ),
              if (account != null)
                PillButton(
                  label: s.logOut,
                  style: PillStyle.ghost,
                  height: 48,
                  onPressed: () => confirmLogOut(context, ref, account),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LibraryRow extends ConsumerWidget {
  const _LibraryRow({
    required this.library,
    required this.selected,
    required this.onPressed,
  });

  final LibraryItem library;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.from(context);
    final images = ref.watch(imageServiceProvider);
    final covers = [
      for (final album
          in ref.watch(_libraryCoversProvider(library.id)).valueOrNull ??
              const <LibraryItem>[])
        ?images.itemImageOrNull(album),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: DeskPressable(
        onPressed: onPressed,
        selected: selected,
        radius: 26,
        builder: (context, hovered) => Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected
                ? palette.raised
                : hovered
                ? Color.alphaBlend(hoverFill(palette), palette.surface)
                : palette.surface,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Row(
            spacing: 18,
            children: [
              SizedBox.square(dimension: 76, child: DeskMosaic(images: covers)),
              Expanded(
                child: Text(
                  library.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DeskText.body.copyWith(
                    fontSize: 18,
                    color: palette.text,
                  ),
                ),
              ),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? palette.accent : null,
                  border: selected
                      ? null
                      : Border.all(color: palette.muted, width: 2),
                ),
                child: selected
                    ? Center(
                        child: DeskIcon(
                          DeskIcons.check,
                          size: 16,
                          color: palette.onAccent,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
