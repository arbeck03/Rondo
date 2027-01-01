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

/// Gives [child], the pages, its bottom padding while the bar floats over
/// them: [barExtent] of the screen's bottom is covered by the bar. An open
/// keyboard covers the bar, so then only what the bar sticks out remains.
class BarOverlap extends StatelessWidget {
  const BarOverlap({
    required this.barExtent,
    required this.child,
    this.removeTop = false,
    super.key,
  });

  final ValueListenable<double> barExtent;
  final Widget child;

  /// Drops the top padding, when a banner above already covers the status
  /// bar.
  final bool removeTop;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: barExtent,
    builder: (context, bar, child) {
      final media = MediaQuery.of(context);
      // Keep child Scaffolds full-height (never clipping into a black band
      // when Android's keyboard hides or tabs switch), while giving scrollable
      // lists enough bottom padding to clear whichever is taller: the bar or
      // the open keyboard. Modal sheets use the root navigator above this.
      final adjusted = media.copyWith(
        padding: media.padding.copyWith(
          bottom: max(bar, media.viewInsets.bottom),
        ),
        viewInsets: media.viewInsets.copyWith(bottom: 0),
      );
      return MediaQuery(
        data: removeTop ? adjusted.removePadding(removeTop: true) : adjusted,
        child: child!,
      );
    },
    child: child,
  );
}

/// Tells [child] only about the part of the keyboard that covers it.
///
/// For the tablet layout, where the player bar sits below the pages. The
/// shell does not resize for the keyboard: it slides over that bar. Pages still need to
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
