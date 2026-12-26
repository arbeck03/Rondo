import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_painter.dart';

void main() {
  testWidgets('a large photo is decoded to the size of a cover', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final recorder = PictureRecorder();
      Canvas(recorder).drawRect(
        const Rect.fromLTWH(0, 0, 3000, 2000),
        Paint()..color = const Color(0xFF336699),
      );
      final large = await recorder.endRecording().toImage(3000, 2000);
      final png = await large.toByteData(format: ImageByteFormat.png);
      final photo = await decodeCoverPicture(png!.buffer.asUint8List());
      expect((photo.width, photo.height), (1536, 1024));

      final background = await decodeCoverPicture(
        await renderCoverBackground([photo]),
      );
      expect((background.width, background.height), (1024, 1024));
      await expectLater(
        decodeCoverPicture(Uint8List.fromList([1, 2, 3])),
        throwsA(anything),
      );
    });
  });

  test('painting a titled cover at zero size finishes', () {
    final design = PlaylistCoverDesign.initial('Road trip');
    for (final size in const [Size.zero, Size(0, 120), Size(120, 0)]) {
      final recorder = PictureRecorder();
      PlaylistCoverPainter(design).paint(Canvas(recorder), size);
      recorder.endRecording().dispose();
    }
  });
}
