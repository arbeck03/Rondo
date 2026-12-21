// Renders the app icons (Linux, macOS, Windows) and the tray and menu-bar
// icons from the app's own mark, so they are sharp at every size. Run on
// purpose only:
//
//   RONDO_RENDER_ICONS=1 flutter test test/tool/render_tray_icons_test.dart
//
// then build `assets/tray/tray.ico` and `windows/runner/resources/app_icon.ico`
// from the PNGs it leaves in `build/tray_icons/` and `build/app_icons/`
// (ImageMagick: `convert ico_*.png tray.ico`).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/design/brand.dart';

/// Black & Ice: the mark's ice on black.
const _ice = Color(0xFF7FD6FF);

/// The app icon's tile: black, 22 % corners, the ice mark at 62 %.
void _paintTile(Canvas canvas, double size) {
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Offset.zero & Size.square(size),
      Radius.circular(size * 0.22),
    ),
    Paint()..color = Colors.black,
  );
  canvas
    ..save()
    ..translate(size * 0.19, size * 0.19);
  const RondoMarkPainter(_ice).paint(canvas, Size.square(size * 0.62));
  canvas.restore();
}

/// The mark alone in black: a macOS template image, tinted by the system.
void _paintTemplate(Canvas canvas, double size) =>
    const RondoMarkPainter(Colors.black).paint(canvas, Size.square(size));

Future<void> _write(
  String path,
  int size,
  void Function(Canvas canvas, double size) paint,
) async {
  final recorder = ui.PictureRecorder();
  paint(Canvas(recorder), size.toDouble());
  final image = await recorder.endRecording().toImage(size, size);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  test(
    'render tray icons',
    skip: Platform.environment['RONDO_RENDER_ICONS'] != '1',
    () async {
      // Linux: AppIndicator scales the file to the panel.
      await _write('assets/tray/tray.png', 128, _paintTile);
      // macOS: shown at 18 pt, so 72 px is sharp up to 4×.
      await _write('assets/tray/tray_mac.png', 72, _paintTemplate);
      // Windows: one image per size the taskbar asks for.
      for (final size in [16, 20, 24, 32, 40, 48, 64, 256]) {
        await _write('build/tray_icons/ico_$size.png', size, _paintTile);
      }
      // The app icon itself.
      await _write('linux/packaging/org.arbeck03.rondo.png', 256, _paintTile);
      const macIcons = 'macos/Runner/Assets.xcassets/AppIcon.appiconset';
      for (final file in Directory(macIcons).listSync().whereType<File>()) {
        final name = file.uri.pathSegments.last;
        final size = int.tryParse(name.replaceAll('.png', ''));
        if (size != null) await _write(file.path, size, _paintTile);
      }
      for (final size in [16, 24, 32, 48, 64, 256]) {
        await _write('build/app_icons/ico_$size.png', size, _paintTile);
      }
    },
  );
}
