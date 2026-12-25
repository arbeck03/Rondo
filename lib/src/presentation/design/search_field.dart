import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/design/buttons.dart';
import 'package:jplayer/src/presentation/design/icons/rondo_icons.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// The rounded search field: 54 px, a magnifier on the left and a cross
/// that empties it on the right.
class RondoSearchField extends StatelessWidget {
  const RondoSearchField({
    required this.controller,
    required this.hint,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.onCleared,
    this.autofocus = false,
    this.compact = false,
    super.key,
  });

  static const double height = 54;

  final TextEditingController controller;
  final String hint;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onCleared;
  final bool autofocus;

  /// 48 px high, under a page's header.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    return Container(
      constraints: BoxConstraints(minHeight: compact ? 48 : height),
      padding: EdgeInsets.only(left: compact ? 16 : 18, right: compact ? 2 : 4),
      decoration: BoxDecoration(
        color: p.raised,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: Row(
        children: [
          RondoIcon(
            RondoIcons.search,
            size: compact ? 20 : 21,
            color: p.muted,
          ),
          SizedBox(width: compact ? 10 : 12),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: autofocus,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: RondoText.input.copyWith(color: p.text),
              decoration: InputDecoration(
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  vertical: compact ? 12 : 14,
                ),
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: hint,
                hintMaxLines: 1,
                hintStyle: RondoText.input.copyWith(color: p.placeholder),
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox(width: 8)
                : RondoIconButton(
                    icon: RondoIcons.close,
                    label: S.of(context).clear,
                    size: compact ? 18 : 20,
                    color: p.muted,
                    onPressed: () {
                      controller.clear();
                      onCleared?.call();
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
