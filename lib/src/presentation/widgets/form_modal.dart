import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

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
  Widget build(BuildContext context) =>
      SheetTitle(title, padding: EdgeInsets.zero);
}

/// The buttons under a form: a quiet Cancel and the main one.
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

  /// The look of these buttons, for forms that lay out their own row.
  static ButtonStyle buttonStyle(
    BuildContext context, {
    bool primary = false,
  }) {
    final p = AppPalette.from(context);
    return TextButton.styleFrom(
      backgroundColor: primary ? p.text : p.raised,
      foregroundColor: primary ? p.background : p.text,
      disabledForegroundColor: (primary ? p.background : p.text).withValues(
        alpha: 0.6,
      ),
      minimumSize: const Size(48, 48),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    );
  }

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      Expanded(
        child: SecondaryButton(
          label: S.of(context).cancel,
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      Expanded(
        child: PrimaryButton(
          label: submitLabel,
          busy: busy,
          onPressed: onSubmit,
        ),
      ),
    ],
  );
}
