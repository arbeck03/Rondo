import 'package:flutter/widgets.dart';

/// How far the title with [key] has left the top of the list that
/// [controller] scrolls: 0 while it is whole, 1 when it is gone.
double scrolledAway(GlobalKey key, ScrollController controller) {
  final title = key.currentContext?.findRenderObject() as RenderBox?;
  final list =
      controller.position.context.notificationContext?.findRenderObject()
          as RenderBox?;
  // A list that builds lazily has dropped a title far above.
  if (title == null || list == null || !title.attached) {
    return controller.offset > 0 ? 1 : 0;
  }
  final bottom =
      title.localToGlobal(Offset.zero, ancestor: list).dy + title.size.height;
  return 1 - (bottom / title.size.height).clamp(0, 1).toDouble();
}
