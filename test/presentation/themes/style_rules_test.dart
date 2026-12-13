import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Source rules for the Rondo design that a widget test can't easily catch.
void main() {
  final sources = Directory('lib/src/presentation')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  List<String> matches(RegExp pattern, {Set<String> allowed = const {}}) => [
    for (final file in sources)
      if (!allowed.any(file.path.endsWith))
        for (final (i, line) in file.readAsLinesSync().indexed)
          if (pattern.hasMatch(line)) '${file.path}:${i + 1}: ${line.trim()}',
  ];

  test('onPrimary is only used on accent fills, never as plain foreground', () {
    // In the Rondo palettes onPrimary is the dark on-accent colour; as text
    // or icon colour on the background it is unreadable. Use onSurface.
    expect(
      matches(
        RegExp(r'colorScheme\??\.onPrimary\b'),
        allowed: {
          'presentation/themes/themes.dart',
          'presentation/pages/color_pallete_page.dart',
        },
      ),
      isEmpty,
    );
  });

  test('no blur outside the lyrics overlay', () {
    expect(
      matches(
        RegExp(r'ImageFilter\.blur|BackdropFilter\(|MaskFilter\.blur'),
        allowed: {
          'widgets/lyrics_overlay.dart',
          // Blurs artwork for the aurora background, which is no longer shown.
          'widgets/aurora_background.dart',
        },
      ),
      isEmpty,
    );
  });

  test('no hard-coded dark field colours', () {
    expect(
      matches(RegExp(r'AppColors\.(onFieldFill|onFieldHint)\b')),
      isEmpty,
    );
  });

  test('desktop widgets take their colours from the palette', () {
    final hardCoded = RegExp(r'Color\(0x|Colors\.(?!transparent)\w+');
    expect([
      for (final line in matches(hardCoded, allowed: {'design/tokens.dart'}))
        if (line.startsWith('lib/src/presentation/desktop/')) line,
    ], isEmpty);
  });
}
