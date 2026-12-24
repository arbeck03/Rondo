import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/presentation/pages/settings/privacy_settings.dart';

void main() {
  test('- a service heard from earlier today shows the time', () async {
    // As in the running app, where loading the texts sets this.
    final s = await S.load(const Locale('en'));
    Intl.defaultLocale = 'en';
    expect(
      contactLabel(
        s,
        DateTime(2026, 12, 24, 9, 5),
        now: DateTime(2026, 12, 24, 20, 27),
      ),
      '09:05',
    );
  });

  test('- every date names its language: only en_US is loaded', () {
    final withoutLanguage = RegExp(r"DateFormat(\.\w+)?\((?![^;]*?'en_US')");
    for (final file in Directory('lib/src').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      expect(
        withoutLanguage.hasMatch(file.readAsStringSync()),
        isFalse,
        reason: file.path,
      );
    }
  });
}
