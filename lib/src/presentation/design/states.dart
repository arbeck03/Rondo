import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/design/rondo_chip.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// A centred message for empty lists, offline pages and errors: a 40 px
/// muted icon, a 16/800 title, an optional muted line and one action.
class StateMessage extends StatelessWidget {
  const StateMessage({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.isError = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Draws the icon in the error colour.
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final body = message;
    final action = actionLabel;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: isError ? p.error : p.muted),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: RondoText.itemTitle.copyWith(color: p.text, height: 1.4),
            ),
            if (body != null) ...[
              const SizedBox(height: 6),
              Text(
                body,
                textAlign: TextAlign.center,
                style: RondoText.caption.copyWith(
                  fontSize: 13,
                  height: 1.45,
                  color: p.muted,
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 12),
              RondoChip(label: action, selected: true, onTap: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

/// The notice strip at the top of a page ("Offline — only downloads are
/// available" with Retry). Actions are 44 px accent text buttons.
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({
    required this.icon,
    required this.message,
    this.actions = const [],
    super.key,
  });

  final IconData icon;
  final String message;
  final List<({String label, VoidCallback onTap})> actions;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
          decoration: BoxDecoration(
            color: p.surface,
            border: Border.all(color: p.divider),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: p.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: RondoText.label.copyWith(
                    color: p.text,
                    height: 1.35,
                  ),
                ),
              ),
              for (final action in actions)
                TextButton(
                  onPressed: action.onTap,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    foregroundColor: p.accent,
                    textStyle: RondoText.label.copyWith(
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.labelLarge?.fontFamily,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  child: Text(action.label),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The 2 px progress line above the mini player and under downloads.
class ProgressLine extends StatelessWidget {
  const ProgressLine({required this.value, this.height = 2, super.key});

  /// 0 to 1; null shows an indeterminate line.
  final double? value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return SizedBox(
      height: height,
      child: LinearProgressIndicator(
        value: value?.clamp(0, 1),
        minHeight: height,
        color: p.accent,
        backgroundColor: p.raised,
        borderRadius: BorderRadius.zero,
      ),
    );
  }
}
