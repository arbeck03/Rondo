import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/presentation/desktop/design/controls.dart';
import 'package:jplayer/src/presentation/desktop/design/input_mode.dart';
import 'package:jplayer/src/presentation/desktop/design/menu.dart';
import 'package:jplayer/src/presentation/desktop/design/notices.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return ((la > lb ? la : lb) + 0.05) / ((la > lb ? lb : la) + 0.05);
}

Widget _app(Widget child) => MaterialApp(
  theme: Themes.of(ColorTheme.blackIce),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  test('text stays readable on menus and selected rows in every palette', () {
    for (final theme in ColorTheme.values) {
      final p = AppPalette.of(theme);
      for (final fill in [p.elevated, p.selection]) {
        expect(_contrast(p.text, fill), greaterThan(4.5), reason: p.name);
      }
    }
  });

  test('Black & Ice keeps the values of the desktop design', () {
    const p = AppPalette.blackIce;
    expect(p.elevated, const Color(0xFF171A1D));
    expect(p.dim, const Color(0xFF3A4047));
    expect(p.selection, const Color(0xFF14303D));
  });

  testWidgets('a toast is set in the app font, not unstyled', (tester) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showDeskToast(context, 'Deleted "Mix"'),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pump();

    final text = tester.widget<RichText>(
      find.descendant(
        of: find.text('Deleted "Mix"'),
        matching: find.byType(RichText),
      ),
    );
    final style = text.text.style!;
    expect(style.decoration, isNot(TextDecoration.underline));
    expect(style.fontFamily, isNot('monospace'));
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('a menu works from the keyboard, submenu included', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => PillButton(
            label: 'Open',
            onPressed: () => showDeskMenu(
              context,
              position: menuAnchorBelow(context),
              entries: [
                DeskMenuItem(label: 'Play', onSelected: () {}),
                DeskMenuItem(
                  label: 'Add to playlist',
                  children: [
                    DeskMenuItem(
                      label: 'Gym',
                      onSelected: () => chosen.add('gym'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Gym'), findsOneWidget);

    // The first row of the submenu has the focus.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, ['gym']);
    expect(find.text('Gym'), findsNothing);
  });

  testWidgets('the slider steps with the arrow keys', (tester) async {
    final values = <double>[];
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 200,
          child: DeskSlider(
            label: 'Volume',
            value: 0.5,
            onChanged: values.add,
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(values.last, closeTo(0.55, 0.001));
  });

  // Last in the file: once watched, the input mode stays watched.
  testWidgets('a menu opened with the mouse rings no row until a key', (
    tester,
  ) async {
    DeskInput.watch();
    final chosen = <String>[];
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => PillButton(
            label: 'Open',
            onPressed: () => showDeskMenu(
              context,
              position: menuAnchorBelow(context),
              entries: [
                DeskMenuItem(label: 'Play', onSelected: () => chosen.add('p')),
                DeskMenuItem(label: 'Next', onSelected: () => chosen.add('n')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    // The menu holds the focus, but no row has it.
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());

    // The first arrow key goes to the first row.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, ['p']);
  });
}
