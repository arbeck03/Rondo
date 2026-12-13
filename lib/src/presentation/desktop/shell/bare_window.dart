import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/presentation/desktop/shell/title_bar.dart';
import 'package:jplayer/src/presentation/desktop/window/desktop_window.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The window before sign-in: a title bar without history or search.
class DeskBareWindow extends ConsumerWidget {
  const DeskBareWindow({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final window = ref.watch(desktopWindowProvider);
    return Material(
      color: AppPalette.from(context).background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (window.style != TitleBarStyleKind.system)
            DeskTitleBar.bare(window: window),
          Expanded(child: child),
        ],
      ),
    );
  }
}
