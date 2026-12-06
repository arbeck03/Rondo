import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// A heading inside a page ("Popular", "About"): the design's 18/800 section
/// title. [fontSize] stays for callers that set a larger desktop size, but
/// phones always get the design size.
class SectionHeading extends StatelessWidget {
  const SectionHeading({
    required this.label,
    required this.fontSize,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final String label;
  final double fontSize;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Semantics(
      header: true,
      child: Text(
        label,
        style: RondoText.sectionTitle.copyWith(
          color: AppPalette.from(context).text,
        ),
      ),
    ),
  );
}
