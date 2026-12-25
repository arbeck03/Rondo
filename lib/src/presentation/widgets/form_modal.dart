import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/form_skin.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';

Widget dismissOnEscape(BuildContext context, Widget child) =>
    _DismissOnEscape(child: child);

class _DismissOnEscape extends StatefulWidget {
  const _DismissOnEscape({required this.child});

  final Widget child;

  @override
  State<_DismissOnEscape> createState() => _DismissOnEscapeState();
}

class _DismissOnEscapeState extends State<_DismissOnEscape> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        !mounted ||
        ModalRoute.of(context)?.isCurrent != true) {
      return false;
    }
    Navigator.of(context).pop();
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

Future<T?> showAppDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showAdaptiveDialog<T>(
  context: context,
  builder: (context) => dismissOnEscape(context, builder(context)),
);

Future<T?> showFormModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  double width = 360,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
    ),
    backgroundColor: AppColors.from(context).sheet,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      side: BorderSide(color: AppPalette.from(context).divider),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        bottom: 16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            dismissOnEscape(context, builder(context)),
          ],
        ),
      ),
    ),
  );
}

class ModalFormHeader extends StatelessWidget {
  const ModalFormHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    if (FormSkin.maybeOf(context) case final skin?) {
      return skin.header(context, this);
    }
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
        ),
        HoverIconButton(
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Close',
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          hoverColor: theme.colorScheme.onSurface,
          iconSize: 24,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }
}

class ModalFormActions extends StatelessWidget {
  const ModalFormActions({
    required this.submitLabel,
    required this.onSubmit,
    this.busy = false,
    super.key,
  });

  final String submitLabel;
  final VoidCallback? onSubmit;
  final bool busy;

  static ButtonStyle buttonStyle(
    BuildContext context, {
    bool primary = false,
  }) => FormSkin.maybeOf(context) != null
      ? const ButtonStyle()
      : TextButton.styleFrom(
          backgroundColor: primary
              ? Theme.of(context).colorScheme.primary
              : null,
          foregroundColor: primary
              ? AppColors.from(context).onPrimaryFill
              : null,
          disabledForegroundColor: primary
              ? AppColors.from(context).onPrimaryFill.withValues(alpha: 0.6)
              : null,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        );

  @override
  Widget build(BuildContext context) =>
      FormSkin.maybeOf(context)?.actions(context, this) ??
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: buttonStyle(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: busy ? null : onSubmit,
            style: buttonStyle(context, primary: true),
            child: busy
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(submitLabel),
          ),
        ],
      );
}
