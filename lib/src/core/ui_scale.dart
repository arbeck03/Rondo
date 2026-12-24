import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Draws the whole app larger or smaller (`Size of everything`): letters,
/// covers, buttons and gaps alike.
///
/// The view gets another number of screen pixels to one of the app's, as if
/// the phone had another density. So pages lay themselves out for the room
/// there is, touches and positions stay in step, and nothing is stretched.
/// [scaledMediaQuery] tells the pages the same.
mixin UiScale on GestureBinding, RendererBinding {
  /// The narrowest a page is laid out for when things are made larger.
  static const double narrowest = 300;

  double _uiScale = 1;

  /// 1 is the usual size.
  double get uiScale => _uiScale;

  set uiScale(double value) {
    if (value == _uiScale) return;
    _uiScale = value;
    handleMetricsChanged();
  }

  /// [scale] on a screen of [size], small screens growing less.
  static double fit(double scale, Size size) =>
      scale <= 1 || size.shortestSide <= 0
      ? scale
      : min(scale, max(1, size.shortestSide / narrowest));

  @override
  ViewConfiguration createViewConfigurationFor(RenderView renderView) {
    final usual = super.createViewConfigurationFor(renderView);
    final scale = fit(_uiScale, usual.logicalConstraints.biggest);
    if (scale == 1) return usual;
    return ViewConfiguration(
      physicalConstraints: usual.physicalConstraints,
      logicalConstraints: usual.logicalConstraints / scale,
      devicePixelRatio: usual.devicePixelRatio * scale,
    );
  }

  @override
  void handlePointerEvent(PointerEvent event) {
    var scale = _uiScale;
    if (scale != 1) {
      final view = platformDispatcher.view(id: event.viewId);
      if (view != null) {
        scale = fit(scale, view.physicalSize / view.devicePixelRatio);
      }
    }
    super.handlePointerEvent(
      scale == 1
          ? event
          : event.copyWith(
              position: event.position / scale,
              delta: event.delta / scale,
            ),
    );
  }
}

/// The app's binding, which can scale it.
class RondoBinding extends WidgetsFlutterBinding with UiScale {
  RondoBinding._();

  static void ensureInitialized() => RondoBinding._();
}

/// What pages are told about the screen while the app is drawn at [scale].
MediaQueryData scaledMediaQuery(MediaQueryData usual, double scale) {
  final by = UiScale.fit(scale, usual.size);
  if (by == 1) return usual;
  return usual.copyWith(
    size: usual.size / by,
    devicePixelRatio: usual.devicePixelRatio * by,
    padding: usual.padding / by,
    viewPadding: usual.viewPadding / by,
    viewInsets: usual.viewInsets / by,
    systemGestureInsets: usual.systemGestureInsets / by,
  );
}
