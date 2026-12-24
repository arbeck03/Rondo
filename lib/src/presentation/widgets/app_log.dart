import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/diagnostics/device_log.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:share_plus/share_plus.dart';

/// Hands the log files to the system's share sheet. Nothing leaves the phone
/// before somebody picks where it goes.
Future<void> sendAppLog(BuildContext context) async {
  final s = S.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final files = await DeviceLog.current?.files() ?? const [];
  if (files.isEmpty) {
    messenger?.showSnackBar(SnackBar(content: Text(s.logEmpty)));
    return;
  }
  await SharePlus.instance.share(
    ShareParams(
      files: [
        for (final file in files) XFile(file.path, mimeType: 'text/plain'),
      ],
    ),
  );
}

/// The end of the log, newest line first.
Future<void> showAppLog(BuildContext context) =>
    showRondoSheet<void>(context, builder: (_) => const _AppLogSheet());

class _AppLogSheet extends StatefulWidget {
  const _AppLogSheet();

  @override
  State<_AppLogSheet> createState() => _AppLogSheetState();
}

class _AppLogSheetState extends State<_AppLogSheet> {
  static const _shown = 300;

  late final Future<List<String>> _lines = _read();

  static Future<List<String>> _read() async {
    final files = await DeviceLog.current?.files() ?? const [];
    if (files.isEmpty) return const [];
    final lines = (await files.last.readAsString()).trimRight().split('\n');
    return lines.reversed.take(_shown).toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = AppPalette.from(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(s.appLog, subtitle: s.sendAppLogText),
        Flexible(
          child: FutureBuilder(
            future: _lines,
            builder: (context, answer) {
              final lines = answer.data ?? const <String>[];
              if (lines.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Text(
                    answer.connectionState == ConnectionState.done
                        ? s.logEmpty
                        : '',
                    style: RondoText.body.copyWith(color: p.muted),
                  ),
                );
              }
              return SelectionArea(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: lines.length,
                  itemBuilder: (_, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      lines[index],
                      style: RondoText.caption.copyWith(color: p.muted),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: PrimaryButton(
            icon: RondoIcons.share,
            label: s.sendAppLog,
            onPressed: () => unawaited(sendAppLog(context)),
          ),
        ),
      ],
    );
  }
}
