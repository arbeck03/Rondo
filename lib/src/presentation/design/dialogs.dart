import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/buttons.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// A question with two answers side by side ("Stay", "Log out"). The confirm
/// button is the main one, or an outlined error-coloured one when
/// [destructive].
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    required this.title,
    required this.confirmLabel,
    this.message,
    this.cancelLabel,
    this.destructive = false,
    super.key,
  });

  final String title;
  final String? message;
  final String confirmLabel;
  final String? cancelLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return RondoDialog(
      title: title,
      message: message,
      actions: [
        SecondaryButton(
          label: cancelLabel ?? S.of(context).cancel,
          expand: true,
          height: 50,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        if (destructive)
          DestructiveButton(
            label: confirmLabel,
            expand: true,
            height: 50,
            onPressed: () => Navigator.of(context).pop(true),
          )
        else
          PrimaryButton(
            label: confirmLabel,
            height: 50,
            onPressed: () => Navigator.of(context).pop(true),
          ),
      ],
    );
  }
}

/// The dialog block of the design: a 22/600 title, a muted explanation and
/// buttons of equal width under it.
class RondoDialog extends StatelessWidget {
  const RondoDialog({
    required this.title,
    required this.actions,
    this.message,
    this.content,
    super.key,
  });

  final String title;
  final String? message;
  final Widget? content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final body = message;
    // Two buttons side by side break their labels at large text sizes.
    final stacked = MediaQuery.textScalerOf(context).scale(15) > 22;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: RondoText.sheetTitle.copyWith(color: p.text),
                ),
              ),
              if (body != null) ...[
                const SizedBox(height: 10),
                Text(body, style: RondoText.body.copyWith(color: p.muted)),
              ],
              if (content case final content?) ...[
                const SizedBox(height: 16),
                content,
              ],
              const SizedBox(height: 22),
              if (stacked)
                Column(spacing: 10, children: actions)
              else
                Row(
                  spacing: 10,
                  children: [
                    for (final action in actions) Expanded(child: action),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows a [ConfirmDialog]; true when the user confirmed.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String? message,
  String? cancelLabel,
  bool destructive = false,
  Key? dialogKey,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        key: dialogKey,
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        destructive: destructive,
      ),
    ) ??
    false;
