import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jplayer/src/core/diagnostics/device_log.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:share_plus/share_plus.dart';

/// Shares the on-device app log through the Android share sheet. The user
/// picks where it goes; the app sends it nowhere by itself.
class SendLogButton extends StatelessWidget {
  const SendLogButton({super.key});

  Future<void> _send(BuildContext context) async {
    final log = DeviceLog.current;
    if (log == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final files = await log.files();
    if (files.isEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('There is no log yet')));
      return;
    }
    await SharePlus.instance.share(
      ShareParams(
        files: [
          for (final file in files) XFile(file.path, mimeType: 'text/plain'),
        ],
        subject: 'Rondo log',
        sharePositionOrigin: origin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextButton.icon(
        onPressed: () => unawaited(_send(context)),
        style: settingsButtonStyle(),
        icon: const Icon(Icons.description_outlined),
        label: const Text('Send the app log'),
      ),
      const SettingNote(
        'A record of playback, connections and errors from the last days. '
        'It contains your server addresses and song titles.',
      ),
    ],
  );
}
