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
  test('old theme names map to the nearest palette', () {
    expect(ColorTheme.byName('oxblood'), ColorTheme.deepSeaCoral);
    expect(ColorTheme.byName('leica'), ColorTheme.paperCobalt);
    expect(ColorTheme.byName('hermes'), ColorTheme.mistPlum);
    expect(ColorTheme.byName('original'), ColorTheme.blackIce);
    expect(ColorTheme.legacyNames, hasLength(11));
  });

  test('unknown theme names fall back to Black & Ice', () {
    expect(ColorTheme.byName(null), ColorTheme.blackIce);
    expect(ColorTheme.byName('nonsense'), ColorTheme.blackIce);
    expect(ColorTheme.byName('paperCobalt'), ColorTheme.paperCobalt);
  });

  test('unknown or removed fonts fall back to Onest', () {
    expect(AppFont.byName('gilroy'), AppFont.onest);
    expect(AppFont.byName('manrope'), AppFont.manrope);
    expect(AppFont.byName('onest'), AppFont.onest);
  });

  test('the scheme picker lists every scheme once', () {
    expect(ColorTheme.pickerOrder.toSet(), ColorTheme.values.toSet());
    expect(ColorTheme.pickerOrder, hasLength(ColorTheme.values.length));
    expect(ColorTheme.pickerOrder.first, ColorTheme.fallback);
  });

  test('true-black schemes are black, and Rose keeps errors apart', () {
    for (final theme in ColorTheme.values) {
      if (!theme.name.startsWith('black')) continue;
      expect(AppPalette.of(theme).background, const Color(0xFF000000));
    }
    expect(AppPalette.blackRose.error, const Color(0xFFFF5A5F));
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
        'onAccent',
        'divider',
      ]) {
        final actual = switch (key) {
          'background' => p.background,
          'surface' => p.surface,
          'raised' => p.raised,
          'text' => p.text,
          'muted' => p.muted,
          'onAccent' => p.onAccent,
          'divider' => p.divider,
          _ => p.accent,
        };
        expect(actual, _hex(design[key] as String), reason: '${p.name} $key');
      }
      final roles = (design['roles'] as Map<String, dynamic>?) ?? {};
      expect(
        p.favourite,
        _hex(roles['favourite'] as String? ?? design['accent'] as String),
        reason: p.name,
      );
      expect(
        p.downloaded,
        _hex(roles['downloaded'] as String? ?? design['accent'] as String),
        reason: p.name,
      );
      expect(
        p.shuffle,
        _hex(roles['shuffle'] as String? ?? design['accent'] as String),
        reason: p.name,
      );
      expect(
        p.onShuffle,
        _hex(roles['onShuffle'] as String? ?? design['onAccent'] as String),
        reason: p.name,
      );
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
        for (final c in [p.favourite, p.downloaded]) {
          expect(_contrast(c, p.background), greaterThanOrEqualTo(3));
        }
      });

      test('the shuffle icon is readable on its fill', () {
        expect(_contrast(p.onShuffle, p.shuffle), greaterThanOrEqualTo(4.5));
      });

      test('the theme carries the palette and a matching colour scheme', () {
        final data = Themes.of(theme);
        expect(data.extension<AppPalette>(), p);
        expect(data.colorScheme.primary, p.accent);
        expect(data.colorScheme.onPrimary, p.onAccent);
        expect(data.colorScheme.surface, p.background);
        expect(data.colorScheme.error, p.error);
        expect(data.brightness, p.brightness);
        expect(data.textTheme.bodyMedium?.fontFamily, 'Onest');
        expect(data.dividerTheme.color, p.divider);
      });

      test('surfaces are flat: no elevation, tint or shadow', () {
        final data = Themes.of(theme);
        expect(data.colorScheme.surfaceTint, Colors.transparent);
        expect(data.appBarTheme.elevation, 0);
        expect(data.appBarTheme.scrolledUnderElevation, 0);
        expect(data.bottomSheetTheme.elevation, 0);
        expect(data.bottomSheetTheme.modalElevation, 0);
        expect(data.dialogTheme.elevation, 0);
        expect(data.popupMenuTheme.elevation, 0);
        expect(data.navigationBarTheme.elevation, 0);
        expect(data.bottomNavigationBarTheme.elevation, 0);
        expect(data.snackBarTheme.elevation, 0);
        expect(data.cardTheme.elevation, 0);
        expect(data.menuTheme.style?.elevation?.resolve({}), 0);
      });
    });
  }
}
