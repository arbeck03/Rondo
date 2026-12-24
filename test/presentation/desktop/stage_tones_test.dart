import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/presentation/desktop/design/tokens.dart';

void main() {
  const covers = {
    'white': Color(0xFFFFFFFF),
    'black': Color(0xFF000000),
    'yellow': Color(0xFFFFEE00),
    'cyan': Color(0xFF00FFFF),
    'pale pink': Color(0xFFFFDDEE),
    'green': Color(0xFF00FF44),
    'navy': Color(0xFF101840),
    'grey': Color(0xFF808080),
  };

  test('text reads on the full-window player, whatever the cover', () {
    for (final theme in ColorTheme.values) {
      for (final MapEntry(key: name, value: cover) in covers.entries) {
        final ground = StageTones.ground(cover);
        final palette = StageTones.palette(deskPalette(theme), ground);
        final where = '$name cover, ${theme.name}';
        expect(ground.computeLuminance(), lessThan(0.12), reason: where);
        expect(
          contrastOf(palette.text, ground),
          greaterThan(7),
          reason: where,
        );
        expect(
          contrastOf(palette.muted, ground),
          greaterThan(4.5),
          reason: where,
        );
        expect(
          contrastOf(palette.muted, palette.raised),
          greaterThan(4.5),
          reason: where,
        );
        expect(
          contrastOf(palette.accent, ground),
          greaterThanOrEqualTo(4.4),
          reason: where,
        );
      }
    }
  });
}
