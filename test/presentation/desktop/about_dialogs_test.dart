import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/color_theme.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/about_dialogs.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

void main() {
  testWidgets('the licences list every package and show the chosen one', (
    tester,
  ) async {
    LicenseRegistry.reset();
    addTearDown(LicenseRegistry.reset);
    LicenseRegistry.addLicense(
      () => Stream.fromIterable([
        const LicenseEntryWithLineBreaks(['zebra'], 'Zebra words'),
        const LicenseEntryWithLineBreaks(['Apple tree'], 'Apple words'),
      ]),
    );
    tester.view.physicalSize = const Size(1120, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: Themes.of(ColorTheme.blackIce),
          localizationsDelegates: const [S.delegate],
          home: const LicencesDialog(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Apple words'), findsOneWidget);
    expect(find.text('Zebra words'), findsNothing);
    await tester.tap(find.text('zebra'));
    await tester.pumpAndSettle();
    expect(find.text('Zebra words'), findsOneWidget);
  });
}
