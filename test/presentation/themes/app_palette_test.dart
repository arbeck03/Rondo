import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

Color _hex(String value) =>
    Color(int.parse('FF${value.substring(1)}', radix: 16));

void main() {
  test('unknown or old theme names fall back to Black & Ice', () {
    expect(ColorTheme.byName('oxblood'), ColorTheme.blackIce);
    expect(ColorTheme.byName(null), ColorTheme.blackIce);
    expect(ColorTheme.byName('paperCobalt'), ColorTheme.paperCobalt);
  });

  test('unknown or removed fonts fall back to Manrope', () {
    expect(AppFont.byName('gilroy'), AppFont.manrope);
    expect(AppFont.byName('onest'), AppFont.onest);
  });

  test('the palettes match design/palettes.json', () {
    final json =
        jsonDecode(File('design/palettes.json').readAsStringSync())
            as Map<String, dynamic>;
    final designs = (json['palettes'] as List).cast<Map<String, dynamic>>();
    expect(designs, hasLength(ColorTheme.values.length));
    for (final (i, design) in designs.indexed) {
      final p = AppPalette.of(ColorTheme.values[i]);
      expect(p.name, design['name']);
      expect(p.isLight, design['brightness'] == 'light', reason: p.name);
      for (final key in [
        'background',
        'surface',
        'raised',
        'text',
        'muted',
        'accent',
      ]) {
        final actual = switch (key) {
          'background' => p.background,
          'surface' => p.surface,
          'raised' => p.raised,
          'text' => p.text,
          'muted' => p.muted,
          _ => p.accent,
        };
        expect(actual, _hex(design[key] as String), reason: '${p.name} $key');
      }
    }
  });

  for (final theme in ColorTheme.values) {
    final p = AppPalette.of(theme);
    group(p.name, () {
      test('text and muted text are readable on every surface', () {
        for (final surface in [p.background, p.surface, p.raised]) {
          expect(_contrast(p.text, surface), greaterThanOrEqualTo(4.5));
          expect(_contrast(p.muted, surface), greaterThanOrEqualTo(4.5));
        }
      });

      test('on-accent and error are readable', () {
        expect(_contrast(p.onAccent, p.accent), greaterThanOrEqualTo(4.5));
        expect(_contrast(p.error, p.background), greaterThanOrEqualTo(4.5));
        expect(_contrast(p.error, p.surface), greaterThanOrEqualTo(4.5));
      });

      test('state colours are visible on the background', () {
        for (final c in [p.shuffle, p.favourite, p.downloaded]) {
          expect(_contrast(c, p.background), greaterThanOrEqualTo(3));
        }
      });

      test('the theme carries the palette and a matching colour scheme', () {
        final data = Themes.of(theme);
        expect(data.extension<AppPalette>(), p);
        expect(data.colorScheme.primary, p.accent);
        expect(data.colorScheme.onPrimary, p.onAccent);
        expect(data.colorScheme.surface, p.background);
        expect(data.colorScheme.error, p.error);
        expect(data.brightness, p.brightness);
        expect(data.textTheme.bodyMedium?.fontFamily, 'Manrope');
      });
    });
  }
}
