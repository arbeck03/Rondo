import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/color_theme.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/desk_icons.dart';
import 'package:jplayer/src/presentation/desktop/design/fields.dart';
import 'package:jplayer/src/presentation/desktop/design/form_skin.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/labeled_text_field.dart';

void main() {
  final field = TextEditingController();

  Widget form(VoidCallback submit) => Column(
    children: [
      const ModalFormHeader('Connect'),
      LabeledTextField(
        controller: field,
        label: 'Token',
        autofocus: true,
        textInputAction: TextInputAction.done,
      ),
      ModalFormActions(submitLabel: 'Save', onSubmit: submit),
    ],
  );

  Widget app(Widget child) => ProviderScope(
    child: MaterialApp(
      theme: Themes.of(ColorTheme.blackIce),
      localizationsDelegates: const [S.delegate],
      home: Scaffold(body: child),
    ),
  );

  testWidgets('a shared form gets desktop parts, and Enter submits it', (
    tester,
  ) async {
    var submitted = 0;
    await tester.pumpWidget(
      app(DeskFormSkin(child: form(() => submitted++))),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DeskTextField), findsOneWidget);
    expect(find.widgetWithText(PillButton, 'Save'), findsOneWidget);
    expect(find.byIcon(Icons.close), findsNothing);
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(submitted, 1);
  });

  testWidgets('without the desktop around it the form is the phone one', (
    tester,
  ) async {
    await tester.pumpWidget(app(form(() {})));
    await tester.pumpAndSettle();
    expect(find.byType(DeskTextField), findsNothing);
    expect(find.byIcon(Icons.close), findsOneWidget);
  });

  testWidgets('a button that is on shows it without colour in Black & Bone', (
    tester,
  ) async {
    for (final scheme in ColorTheme.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: Themes.of(scheme),
          home: Scaffold(
            body: DeskIconButton(
              icon: DeskIcons.shuffle,
              label: 'Shuffle',
              toggled: true,
              onPressed: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(DeskIconButton.onDotKey),
        scheme == ColorTheme.blackBone ? findsOneWidget : findsNothing,
        reason: scheme.name,
      );
    }
  });
}
