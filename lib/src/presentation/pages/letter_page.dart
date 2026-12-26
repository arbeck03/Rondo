import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// A personal message: a full ring, a title, the text, and a moving picture
/// at the bottom. Long texts scroll; short ones leave the picture on screen.
class LetterPage extends StatelessWidget {
  const LetterPage({
    required this.title,
    required this.text,
    this.overline,
    this.picture,
    this.pictureRatio = 2,
    this.onBack,
    super.key,
  });

  final String title;

  /// Paragraphs are separated by an empty line, as in a text file.
  final String text;

  /// The small line above the title, such as a date.
  final String? overline;
  final Widget? picture;

  /// Width divided by height.
  final double pictureRatio;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.from(context);
    final safe = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: p.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: safe.top),
          BackHeader(onBack: onBack),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 12, 20, safe.bottom + 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ExcludeSemantics(
                          child: ProgressRing(
                            value: 1,
                            size: 58,
                            color: p.accent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      if (overline case final overline?) ...[
                        Text(
                          overline,
                          style: RondoText.label.copyWith(color: p.accent),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: RondoText.artistName.copyWith(color: p.text),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SelectableText(
                        text.trim(),
                        style: RondoText.body.copyWith(
                          color: p.text,
                          fontSize: 17,
                          height: 1.55,
                        ),
                      ),
                      if (picture case final picture?) ...[
                        const SizedBox(height: 32),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: ColoredBox(
                            color: p.surface,
                            child: AspectRatio(
                              aspectRatio: pictureRatio,
                              child: picture,
                            ),
                          ),
                        ),
                      ],
                    ],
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
