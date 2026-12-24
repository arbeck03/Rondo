import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';

/// Draws the whole window larger or smaller (Settings › Look, *Size of
/// everything*): letters, covers, buttons and gaps alike.
///
/// The view gets another number of screen pixels to one of the app's, as if
/// the screen had another density. So pages lay themselves out for the room
/// there is, clicks and positions stay in step, and nothing is stretched.
/// [scaledMediaQuery] tells the pages the same.
mixin WindowScale on GestureBinding, RendererBinding {
  double _scale = 1;

  /// 1 is the usual size.
  double get scale => _scale;

  set scale(double value) {
    if (value == _scale) return;
    _scale = value;
    handleMetricsChanged();
  }

  /// [scale] in a window of [size]: never so large that a page gets less
  /// room than in the smallest window, and always the usual size in the mini
  /// player.
  static double fit(double scale, Size size) {
    const least = DeskMetrics.minWindow;
    // The system's own title bar may take a little of the smallest window.
    if (size.width < least.width * 0.9 || size.height < least.height * 0.85) {
      return 1;
    }
    if (scale <= 1) return scale;
    return min(
      scale,
      max(1, min(size.width / least.width, size.height / least.height)),
    );
  }

  @override
  ViewConfiguration createViewConfigurationFor(RenderView renderView) {
    final usual = super.createViewConfigurationFor(renderView);
    final by = fit(_scale, usual.logicalConstraints.biggest);
    if (by == 1) return usual;
    return ViewConfiguration(
      physicalConstraints: usual.physicalConstraints,
      logicalConstraints: usual.logicalConstraints / by,
      devicePixelRatio: usual.devicePixelRatio * by,
    );
  }

  @override
  void handlePointerEvent(PointerEvent event) {
    var by = _scale;
    if (by != 1) {
      final view = platformDispatcher.view(id: event.viewId);
      if (view != null) {
        by = fit(by, view.physicalSize / view.devicePixelRatio);
      }
    }
    super.handlePointerEvent(
      by == 1
          ? event
          : event.copyWith(
              position: event.position / by,
              delta: event.delta / by,
            ),
    );
  }
}

/// The desktop app's binding, which can scale it.
class DeskBinding extends WidgetsFlutterBinding with WindowScale {
  DeskBinding._();

  static void ensureInitialized() => DeskBinding._();
}

/// What pages are told about the window while it is drawn at [scale].
MediaQueryData scaledMediaQuery(MediaQueryData usual, double scale) {
  final by = WindowScale.fit(scale, usual.size);
  if (by == 1) return usual;
  return usual.copyWith(
    size: usual.size / by,
    devicePixelRatio: usual.devicePixelRatio * by,
    padding: usual.padding / by,
    viewPadding: usual.viewPadding / by,
    viewInsets: usual.viewInsets / by,
  );
}
