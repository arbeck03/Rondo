import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/widgets/custom_scrollbar.dart';
import 'package:jplayer/src/presentation/widgets/gradient_background.dart';
import 'package:jplayer/src/presentation/widgets/scroll_title_fade.dart';

class FloatingPageLayout extends StatelessWidget {
  const FloatingPageLayout({
    required this.controller,
    required this.title,
    required this.titleFade,
    required this.slivers,
    this.previousPageTitle,
    this.edgePadding = 30,
    this.trailing,
    super.key,
  });

  static const _hardBorder = Border(
    bottom: BorderSide(color: Color(0x4D000000), width: 0),
  );

  final ScrollController controller;
  final Widget title;
  final ValueListenable<double> titleFade;
  final List<Widget> slivers;
  final String? previousPageTitle;
  final double edgePadding;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final bar = CupertinoNavigationBar(
      border: _hardBorder,
      previousPageTitle: previousPageTitle,
      backgroundColor: Colors.transparent,
      enableBackgroundFilterBlur: false,
      padding: EdgeInsetsDirectional.symmetric(horizontal: edgePadding),
      middle: FadingNavTitle(opacity: titleFade, child: title),
      trailing: switch (trailing) {
        final trailing? => FadingNavAction(fade: titleFade, child: trailing),
        null => null,
      },
    );
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bar,
              Expanded(child: _scrollView(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scrollView(BuildContext context) => CustomScrollbar(
    key: GlobalObjectKey(controller),
    controller: controller,
    child: CustomScrollView(
      controller: controller,
      slivers: [
        ...slivers,
        const SliverBarInset(),
      ],
    ),
  );
}
