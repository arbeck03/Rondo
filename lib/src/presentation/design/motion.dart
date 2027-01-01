import 'package:flutter/material.dart';

/// Motion timings for layout-reflow transitions when parallel async blocks
/// arrive after a screen is already visible.
abstract final class RondoMotion {
  /// Quick, decisive vertical glide for blocks opening or shifting space.
  static const Duration reflow = Duration(milliseconds: 210);

  /// Subtle fade paired with [reflow] so newly arriving content blends in
  /// cleanly as its vertical space opens.
  static const Duration fade = Duration(milliseconds: 150);

  static const Curve curve = Curves.easeOutCubic;
}

/// Keeps a vertical slot mounted so asynchronous content (a search hero card
/// arriving above albums, a home section finishing its query, or an artist's
/// latest release) smoothly opens its space and glides neighbouring blocks
/// up or down instead of snapping.
///
/// Content already present on initial mount renders immediately at full height
/// and opacity with zero wrapper overhead. Motion only plays when content
/// arrives or resizes after mount (or when [animateOnMount] is true for
/// sections inserted into an already settled screen). Respects reduced motion.
class SmoothSlot extends StatefulWidget {
  const SmoothSlot({
    required this.child,
    this.duration = RondoMotion.reflow,
    this.fadeDuration = RondoMotion.fade,
    this.curve = RondoMotion.curve,
    this.crossfade = true,
    this.animateOnMount = false,
    super.key,
  });

  /// Content to show, or `null` when the slot is collapsed.
  final Widget? child;

  final Duration duration;
  final Duration fadeDuration;
  final Curve curve;

  /// Whether newly arriving content also fades in gently while opening.
  final bool crossfade;

  /// When true and [child] is non-null on initial mount, opens smoothly from
  /// collapsed height on mount.
  final bool animateOnMount;

  @override
  State<SmoothSlot> createState() => _SmoothSlotState();
}

class _SmoothSlotState extends State<SmoothSlot> with TickerProviderStateMixin {
  AnimationController? _reveal;
  late Animation<double> _heightFactor;
  late Animation<double> _opacity;
  var _hadChild = false;
  var _animateHeight = false;
  var _tickersEnabled = true;

  @override
  void initState() {
    super.initState();
    _hadChild = widget.child != null;
    if (_hadChild && widget.animateOnMount) {
      _startReveal(height: true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = TickerMode.of(context);
    if (enabled != _tickersEnabled) {
      _tickersEnabled = enabled;
      // Switching away from an IndexedStack tab mutes tickers; never leave
      // a reveal stuck mid-flight when coming back to the tab.
      if (!enabled && (_reveal?.isAnimating ?? false)) {
        _reveal?.value = 1;
      }
    }
  }

  void _startReveal({required bool height}) {
    if (!_tickersEnabled) {
      _reveal?.value = 1;
      return;
    }
    _animateHeight = height;
    final duration = height ? widget.duration : widget.fadeDuration;
    final controller =
        (_reveal ??= AnimationController(
            vsync: this,
            duration: duration,
          )..addStatusListener((status) {
            if (status == AnimationStatus.completed && mounted) {
              setState(() {});
            }
          }))
          ..duration = duration;
    // Start at a tiny non-zero factor so sliver viewports keep the arriving
    // block laid out from frame 0 while visually opening from 0 px.
    _heightFactor = Tween<double>(begin: 0.001, end: 1).animate(
      CurvedAnimation(parent: controller, curve: widget.curve),
    );
    final fadeRatio = !height || duration.inMicroseconds <= 0
        ? 1.0
        : (widget.fadeDuration.inMicroseconds / duration.inMicroseconds).clamp(
            0.1,
            1.0,
          );
    _opacity = CurvedAnimation(
      parent: controller,
      curve: Interval(0, fadeRatio, curve: Curves.easeOut),
    );
    controller.forward(from: 0);
  }

  @override
  void didUpdateWidget(SmoothSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    final hasChild = widget.child != null;
    if (!_hadChild && hasChild) {
      _startReveal(height: true);
    } else if (_hadChild && !hasChild) {
      _reveal?.stop();
      _reveal?.value = 0;
    } else if (hasChild &&
        widget.crossfade &&
        oldWidget.child?.key != null &&
        widget.child?.key != null &&
        oldWidget.child?.key != widget.child?.key) {
      // Content identity swapped in place (e.g. album hero replaced by artist
      // hero): fade in cleanly while AnimatedSize handles any height delta.
      _startReveal(height: false);
    }
    _hadChild = hasChild;
  }

  @override
  void dispose() {
    _reveal?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    if (child == null) return const SizedBox.shrink();

    final still =
        MediaQuery.disableAnimationsOf(context) || !TickerMode.of(context);
    if (still) return child;

    final reveal = _reveal;
    if (reveal != null && reveal.isAnimating) {
      if (_animateHeight) {
        Widget animated = AnimatedBuilder(
          animation: _heightFactor,
          builder: (context, inner) => ClipRect(
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: _heightFactor.value,
              child: inner,
            ),
          ),
          child: child,
        );
        if (widget.crossfade) {
          animated = FadeTransition(opacity: _opacity, child: animated);
        }
        return animated;
      }
      return AnimatedSize(
        duration: widget.duration,
        reverseDuration: widget.duration,
        curve: widget.curve,
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        child: FadeTransition(opacity: _opacity, child: child),
      );
    }

    // Settled state: AnimatedSize with Clip.none handles live height changes
    // (e.g. shimmer -> loaded carousel, or hero swap) without clipping
    // anti-aliased edges when idle.
    return AnimatedSize(
      duration: widget.duration,
      reverseDuration: widget.duration,
      curve: widget.curve,
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      child: child,
    );
  }
}
