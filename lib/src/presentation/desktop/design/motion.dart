import 'package:flutter/widgets.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';

/// Plays once when it first shows: fades in while rising [rise] pixels and
/// growing from [scale]. Pages and the search dropdown come in this way.
class DeskEntrance extends StatefulWidget {
  const DeskEntrance({
    required this.child,
    this.rise = 6,
    this.scale = 1,
    this.alignment = Alignment.topCenter,
    this.duration = DeskMotion.standard,
    super.key,
  });

  final Widget child;
  final double rise;
  final double scale;
  final Alignment alignment;
  final Duration duration;

  @override
  State<DeskEntrance> createState() => _DeskEntranceState();
}

class _DeskEntranceState extends State<DeskEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..forward();

  late final Animation<double> _eased = CurvedAnimation(
    parent: _controller,
    curve: DeskMotion.curve,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _eased,
    builder: (context, child) {
      final t = _eased.value;
      if (t == 1) return child!;
      return Opacity(
        opacity: Curves.easeOut.transform(_controller.value),
        child: Transform.translate(
          offset: Offset(0, widget.rise * (1 - t)),
          child: Transform.scale(
            scale: widget.scale + (1 - widget.scale) * t,
            alignment: widget.alignment,
            child: child,
          ),
        ),
      );
    },
    child: widget.child,
  );
}

/// How dialogs come and go: a fade with a slight zoom, like a system alert.
Widget deskDialogTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final eased = CurvedAnimation(
    parent: animation,
    curve: DeskMotion.curve,
    reverseCurve: Curves.easeIn,
  );
  return FadeTransition(
    opacity: eased,
    child: ScaleTransition(
      scale: Tween(begin: 0.96, end: 1.0).animate(eased),
      child: child,
    ),
  );
}

/// For text that changes in place, such as the playing song's title: the old
/// text fades out first and only then the new one fades in, so the two never
/// show on top of each other. A transitionBuilder for [AnimatedSwitcher];
/// leave the switcher's curves linear, or the halves overlap.
Widget deskFadeThrough(Widget child, Animation<double> animation) =>
    FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: const Interval(0.5, 1, curve: Curves.easeOut),
      ),
      child: child,
    );
