import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// Vertical pull-to-refresh with a deliberately strong threshold so scrolling
/// back to the top never triggers a refresh accidentally.
///
/// Works with both Android's clamping overscroll and iOS's bouncing overscroll.
class StrongPullToRefresh extends StatefulWidget {
  const StrongPullToRefresh({
    required this.onRefresh,
    required this.child,
    this.armDistance = 145,
    this.topOffset,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  /// Effective pull distance (in logical pixels after drag resistance) that
  /// must be exceeded before releasing triggers [onRefresh].
  final double armDistance;

  /// Distance from the top of this widget where the indicator rests. Defaults
  /// to below the status bar + top bar (`padding.top + 60`).
  final double? topOffset;

  @override
  State<StrongPullToRefresh> createState() => _StrongPullToRefreshState();
}

class _StrongPullToRefreshState extends State<StrongPullToRefresh> {
  var _pull = 0.0;
  var _dragging = false;
  var _startedAtTop = false;
  var _refreshing = false;
  var _armed = false;

  bool get _isArmed => _pull >= widget.armDistance;

  bool _onNotification(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    if (notification.metrics.axis != Axis.vertical) return false;

    switch (notification) {
      case ScrollStartNotification(dragDetails: _?, :final metrics):
        _dragging = true;
        _startedAtTop = metrics.pixels <= metrics.minScrollExtent + 1.0;
        if (!_refreshing) _setPull(0);
      case ScrollUpdateNotification(:final dragDetails, :final metrics):
        if (!_dragging) break;
        if (dragDetails == null) {
          _release();
          break;
        }
        // Only arm when the user started pulling while already at the top.
        if (!_startedAtTop) break;
        final overshoot = metrics.minScrollExtent - metrics.pixels;
        if (overshoot > 0) {
          // iOS bouncing physics already applies resistance; apply gentle
          // additional damping so the threshold still feels deliberate.
          _setPull(overshoot * 0.85);
        } else if (metrics.pixels > metrics.minScrollExtent + 2.0) {
          _setPull(0);
        }
      case OverscrollNotification(
        dragDetails: _?,
        :final overscroll,
        :final metrics,
      ):
        if (!_dragging || !_startedAtTop || overscroll >= 0) break;
        // Android clamping physics reports raw negative overscroll deltas;
        // damp them strongly so a casual flick never reaches [armDistance].
        final ratio = (_pull / (metrics.viewportDimension * 0.6)).clamp(
          0.0,
          1.0,
        );
        final delta = -overscroll * 0.55 * pow(1 - ratio, 1.4);
        _setPull(_pull + delta);
      case ScrollEndNotification():
        if (_dragging) _release();
      default:
        break;
    }
    return false;
  }

  void _setPull(double value) {
    if (_refreshing) return;
    final clamped = value.clamp(0.0, widget.armDistance * 1.25);
    final nowArmed = clamped >= widget.armDistance;
    if (nowArmed && !_armed) {
      unawaited(HapticFeedback.mediumImpact());
    }
    if ((clamped - _pull).abs() < 0.5 && nowArmed == _armed) return;
    setState(() {
      _pull = clamped;
      _armed = nowArmed;
    });
  }

  void _release() {
    _dragging = false;
    _startedAtTop = false;
    if (_refreshing) return;
    if (_isArmed) {
      unawaited(_runRefresh());
    } else if (_pull > 0 || _armed) {
      setState(() {
        _pull = 0;
        _armed = false;
      });
    }
  }

  Future<void> _runRefresh() async {
    setState(() {
      _refreshing = true;
      _armed = true;
      _pull = widget.armDistance;
    });
    try {
      await widget.onRefresh();
    } on Object {
      // Keep the screen usable if a refresh call fails.
    } finally {
      if (mounted) {
        setState(() {
          _refreshing = false;
          _armed = false;
          _pull = 0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final progress = (_pull / widget.armDistance).clamp(0.0, 1.0);
    // Keep the indicator hidden during tiny accidental nudges (< 15% of arm).
    final visible = _refreshing || progress > 0.15;
    final top =
        widget.topOffset ?? (MediaQuery.paddingOf(context).top + 56.0);
    final visualOpacity = _refreshing
        ? 1.0
        : ((progress - 0.15) / 0.35).clamp(0.0, 1.0);
    final offsetY = _refreshing ? 0.0 : -16.0 * (1 - progress);

    return NotificationListener<ScrollNotification>(
      onNotification: _onNotification,
      child: Stack(
        children: [
          widget.child,
          if (visible)
            Positioned(
              top: top + offsetY,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Center(
                  child: Opacity(
                    opacity: visualOpacity,
                    child: Container(
                      width: 42,
                      height: 42,
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: p.surface.withValues(alpha: 0.94),
                        shape: BoxShape.circle,
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x44000000),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: CircularProgressIndicator(
                        strokeWidth: 2.6,
                        value: _refreshing ? null : progress,
                        color: _armed || _refreshing ? p.accent : p.text,
                        backgroundColor: p.track,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
