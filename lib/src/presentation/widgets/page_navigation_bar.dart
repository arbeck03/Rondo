import 'package:flutter/material.dart';

class PageNavigationBar extends StatelessWidget implements PreferredSizeWidget {
  const PageNavigationBar({
    required this.height,
    required this.horizontalPadding,
    required this.child,
    super.key,
  });

  final double height;
  final double horizontalPadding;
  final Widget child;

  @override
  Size get preferredSize => Size.fromHeight(height);

  double heightIn(BuildContext context) => height;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: horizontalPadding,
    ),
    child: child,
  );
}
