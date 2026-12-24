import 'package:jplayer/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/motion.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Shows [builder] over the scrim. Escape and a click outside close it, and
/// focus stays inside.
Future<T?> showDeskDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showGeneralDialog<T>(
  context: context,
  barrierDismissible: true,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  barrierColor: AppPalette.from(context).scrim,
  transitionDuration: DeskMotion.standard,
  transitionBuilder: deskDialogTransition,
  pageBuilder: (context, _, _) => Builder(builder: builder),
);

/// The dialog card of board row 8: icon disc, title, text and actions.
class DeskDialog extends StatelessWidget {
  const DeskDialog({
    required this.title,
    required this.actions,
    this.icon,
    this.message,
    this.child,
    this.onClose,
    this.width = 420,
    super.key,
  });

  final String title;
  final String? message;
  final DeskIcons? icon;
  final Widget? child;
  final List<Widget> actions;
  final double width;

  /// Shows a close button beside the title.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.from(context);
    return Center(
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        label: title,
        explicitChildNodes: true,
        child: Container(
          width: width,
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(DeskRadius.dialog),
            border: Border.all(color: palette.divider),
            boxShadow: DeskShadow.floating(palette),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (icon != null)
                    Container(
                      width: 44,
                      height: 44,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: palette.raised,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: DeskIcon(icon!, size: 22, color: palette.text),
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: DeskText.dialogTitle.copyWith(
                            color: palette.text,
                          ),
                        ),
                      ),
                      if (onClose != null)
                        DeskIconButton(
                          icon: DeskIcons.close,
                          label: S.of(context).close,
                          size: 36,
                          iconSize: 20,
                          onPressed: onClose,
                        ),
                    ],
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      message!,
                      style: DeskText.body.copyWith(
                        color: palette.muted,
                        fontWeight: FontWeight.w400,
                        height: 1.5,
                      ),
                    ),
                  ],
                  if (child != null) ...[const SizedBox(height: 14), child!],
                  const SizedBox(height: 22),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Wrap(spacing: 10, runSpacing: 10, children: actions),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks before a destructive action; true when confirmed.
Future<bool> confirmDesk(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  DeskIcons icon = DeskIcons.trash,
  bool danger = true,
}) async =>
    await showDeskDialog<bool>(
      context,
      builder: (context) => DeskDialog(
        title: title,
        message: message,
        icon: icon,
        actions: [
          PillButton(
            label: cancelLabel,
            height: 44,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          PillButton(
            label: confirmLabel,
            height: 44,
            style: danger ? PillStyle.danger : PillStyle.primary,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    ) ??
    false;
