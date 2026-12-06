import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Reports its child's height after each layout in which it changed.
class SizeReporter extends SingleChildRenderObjectWidget {
  const SizeReporter({required this.onHeight, super.child, super.key});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSizeReporter(onHeight);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderSizeReporter).onHeight = onHeight;
}

class _RenderSizeReporter extends RenderProxyBox {
  _RenderSizeReporter(this.onHeight);

  ValueChanged<double> onHeight;
  double? _reported;

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (height == _reported) return;
    _reported = height;
    WidgetsBinding.instance.addPostFrameCallback((_) => onHeight(height));
  }
}

/// Tells [child] only about the part of the keyboard that covers it.
///
/// The shell does not resize for the keyboard: the keyboard slides over the
/// tab bar and mini player, which sit below the pages. Pages still need to
/// make room for the rest of the keyboard, so their bottom view inset becomes
/// the keyboard height minus [coveredBelow], the height of what sits under
/// them. Resizing the whole shell instead squeezed a page between the
/// keyboard and the lifted tab bar and mini player, too small for Browse.
class KeyboardOverlap extends StatelessWidget {
  const KeyboardOverlap({
    required this.coveredBelow,
    required this.child,
    this.removeTop = false,
    super.key,
  });

  final ValueListenable<double> coveredBelow;
  final Widget child;

  /// Drops the top padding, when a banner above already covers the status
  /// bar. Done here, on the adjusted data: a `MediaQuery.removePadding` built
  /// from a context above would bring back the full keyboard inset.
  final bool removeTop;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: coveredBelow,
    builder: (context, below, child) {
      final media = MediaQuery.of(context);
      final keyboard = media.viewInsets.bottom;
      final adjusted = media.copyWith(
        viewInsets: media.viewInsets.copyWith(
          bottom: max(0, keyboard - below),
        ),
      );
      return MediaQuery(
        data: removeTop ? adjusted.removePadding(removeTop: true) : adjusted,
        child: child!,
      );
    },
    child: child,
  );
}
