import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/app_font.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';

void main() {
  test('design survives a JSON round trip', () {
    const design = PlaylistCoverDesign(
      palette: CoverPalette(
        background: Color(0xFF102030),
        shapes: [Color(0xFFFF0000), Color(0x80FFFFFF)],
        text: Color(0xFF000000),
      ),
      shape: CoverShape.waves,
      seed: 42,
      title: 'Late night drive',
      placement: CoverTitlePlacement.center,
      font: AppFont.onest,
      icon: 'moonStars',
      titleScale: 1.4,
    );

    final decoded = PlaylistCoverDesign.fromJson(
      jsonDecode(jsonEncode(design.toJson())) as Map<String, dynamic>,
    );

    expect(decoded, design);
  });

  test('designs from before photos and signs still load', () {
    final before = PlaylistCoverDesign.initial('Mix', seed: 3);
    final decoded = PlaylistCoverDesign.fromJson({
      ...before.toJson(),
      'pictures': ['al-1'],
    });
    expect(decoded, before.copyWith(pictures: ['al-1']));
    expect(decoded.photo, isFalse);
    expect(decoded.hasPicture, isTrue);
    expect(before.toJson().keys, isNot(contains('photo')));

    final photo = before.copyWith(photo: true);
    expect(PlaylistCoverDesign.fromJson(photo.toJson()), photo);
  });

  test('unknown enum names fall back instead of failing', () {
    final design = PlaylistCoverDesign.fromJson({
      'palette': coverPalettes.first.toJson(),
      'shape': 'hexagons',
      'placement': 'left',
      'font': 'comicSans',
    });

    expect(design.shape, CoverShape.orbs);
    expect(design.placement, CoverTitlePlacement.bottom);
    expect(design.font, AppFont.manrope);
    expect(design.icon, isNull);
    expect(design.titleScale, 1);
  });

  test('title scale from JSON stays inside the slider range', () {
    PlaylistCoverDesign withScale(Object scale) =>
        PlaylistCoverDesign.fromJson({
          'palette': coverPalettes.first.toJson(),
          'titleScale': scale,
        });

    expect(withScale(9).titleScale, coverTitleScaleMax);
    expect(withScale(0).titleScale, coverTitleScaleMin);
    expect(withScale(1).titleScale, 1.0);
  });

  test('clearing the icon through copyWith', () {
    final design = PlaylistCoverDesign.initial('Mix').copyWith(
      icon: () => 'heart',
    );

    expect(design.copyWith(icon: () => null).icon, isNull);
    expect(design.copyWith(seed: 3).icon, 'heart');
  });
}
