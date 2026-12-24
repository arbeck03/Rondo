import 'package:flutter/material.dart';

/// The top of a list of songs: the [cover] with the [text] to its right, their
/// bottom edges in line (boards `Playlist` and `CatAlbum`). Text higher than
/// the cover makes the header higher.
class CoverHeader extends StatelessWidget {
  const CoverHeader({
    required this.text,
    this.cover,
    this.beside = true,
    super.key,
  });

  /// The width and height of the cover on a phone.
  static const double coverSize = 148;

  /// Letters this large need the whole width: the text goes under the cover.
  static bool fitsBeside(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(16) <= 24;

  final Widget? cover;
  final Widget text;
  final bool beside;

  @override
  Widget build(BuildContext context) {
    final cover = this.cover;
    if (cover == null) return text;
    if (beside) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          cover,
          const SizedBox(width: 18),
          Expanded(child: text),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(alignment: Alignment.centerLeft, child: cover),
        const SizedBox(height: 18),
        text,
      ],
    );
  }
}
