import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/widgets/server_address_settings.dart';
import 'package:jplayer/src/presentation/widgets/service_sheet.dart';
import 'package:jplayer/src/presentation/widgets/share_settings.dart';

import '../../app_wrapper.dart';
import '../../provider_container.dart';
import '../design/design_harness.dart';

void main() {
  testWidgets('ShareSheet stays above the on-screen keyboard', (tester) async {
    stubScreenPlugins();
    useWindow(tester, 400, 800);

    const keyboardHeight = 320.0;

    await tester.pumpWidget(
      createTestApp(
        providerContainer: createProviderContainer(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => ServiceSheet.show(context, const ShareSheet()),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: keyboardHeight);
    await tester.pumpAndSettle();

    const keyboardTop = 800.0 - keyboardHeight;
    final fieldRect = tester.getRect(find.byType(TextField));
    final buttonRect = tester.getRect(find.text('Save and test'));

    expect(fieldRect.bottom, lessThanOrEqualTo(keyboardTop));
    expect(buttonRect.bottom, lessThanOrEqualTo(keyboardTop));
  });

  testWidgets('AddressSheet stays above the on-screen keyboard', (
    tester,
  ) async {
    stubScreenPlugins();
    useWindow(tester, 400, 800);

    const keyboardHeight = 320.0;

    await tester.pumpWidget(
      createTestApp(
        providerContainer: createProviderContainer(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showAddressSheet(context, away: true),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: keyboardHeight);
    await tester.pumpAndSettle();

    const keyboardTop = 800.0 - keyboardHeight;
    final fieldRect = tester.getRect(find.byType(TextField));
    final buttonRect = tester.getRect(find.text('Save'));

    expect(fieldRect.bottom, lessThanOrEqualTo(keyboardTop));
    expect(buttonRect.bottom, lessThanOrEqualTo(keyboardTop));
  });
}
