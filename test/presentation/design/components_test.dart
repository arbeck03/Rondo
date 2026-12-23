import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

import 'design_harness.dart';

void main() {
  const ice = AppPalette.blackIce;

  group('ListRow', () {
    testWidgets('is at least 62 px high and its ⋯ button opens the menu', (
      tester,
    ) async {
      var opened = 0;
      await tester.pumpWidget(
        designApp(
          ListRow(
            title: 'Track one',
            subtitle: 'Artist · 3:42',
            onMore: () => opened++,
          ),
        ),
      );
      expect(tester.getSize(find.byType(ListRow)).height, 62);
      await tester.tap(find.byTooltip('Options for Track one'));
      expect(opened, 1);
    });

    testWidgets('long press opens the menu too', (tester) async {
      var opened = 0;
      await tester.pumpWidget(
        designApp(ListRow(title: 'Track one', onMore: () => opened++)),
      );
      await tester.longPress(find.text('Track one'));
      expect(opened, 1);
    });

    testWidgets('marks the playing row in the accent colour', (tester) async {
      await tester.pumpWidget(
        designApp(const ListRow(title: 'Track one', highlighted: true)),
      );
      final text = tester.widget<Text>(find.text('Track one'));
      expect(text.style?.color, ice.accent);
      expect(text.style?.fontWeight, FontWeight.w600);
    });

    testWidgets('grows with large text instead of clipping', (tester) async {
      await tester.pumpWidget(
        designApp(
          const ListRow(title: 'Track one', subtitle: 'Artist'),
          textScale: 2,
        ),
      );
      expect(tester.getSize(find.byType(ListRow)).height, greaterThan(62));
      expect(tester.takeException(), isNull);
    });
  });

  group('SettingsSwitch', () {
    testWidgets('the whole row toggles', (tester) async {
      bool? changed;
      await tester.pumpWidget(
        designApp(
          SettingsSwitch(
            title: 'Find missing lyrics',
            value: false,
            onChanged: (v) => changed = v,
          ),
        ),
      );
      await tester.tap(find.text('Find missing lyrics'));
      expect(changed, isTrue);
    });

    testWidgets('the switch is 50×30 and exposes its state', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        designApp(RondoSwitch(value: true, onChanged: (_) {})),
      );
      final track = find.descendant(
        of: find.byType(RondoSwitch),
        matching: find.byType(AnimatedContainer),
      );
      expect(tester.getSize(track), const Size(50, 30));
      expect(
        tester.getSemantics(find.byType(RondoSwitch)),
        matchesSemantics(
          hasToggledState: true,
          isToggled: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });
  });

  testWidgets('SettingsTile shows the current value and opens', (tester) async {
    var opened = false;
    await tester.pumpWidget(
      designApp(
        SettingsTile(
          icon: RondoIcons.sliders,
          title: 'Interface',
          subtitle: 'Start page, colours',
          value: 'Home',
          onTap: () => opened = true,
        ),
      ),
    );
    expect(find.text('Home'), findsOneWidget);
    await tester.tap(find.text('Interface'));
    expect(opened, isTrue);
  });

  testWidgets('SegmentedTabs selects one value', (tester) async {
    String? picked;
    await tester.pumpWidget(
      designApp(
        SegmentedTabs<String>(
          values: const ['a', 'b', 'c'],
          selected: 'a',
          labelOf: (v) => v.toUpperCase(),
          onSelected: (v) => picked = v,
        ),
      ),
    );
    await tester.tap(find.text('C'));
    expect(picked, 'c');
    final chips = tester.widgetList<RondoChip>(find.byType(RondoChip));
    expect(chips.where((c) => c.selected).map((c) => c.label), ['A']);
  });

  testWidgets('ActionSheet closes before running the action', (tester) async {
    final log = <String>[];
    await tester.pumpWidget(
      designApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showActionSheet(
              context,
              header: const SheetItemHeader(title: 'Track one'),
              actions: [
                SheetAction(
                  icon: RondoIcons.queue,
                  label: 'Play next',
                  onTap: () => log.add('next'),
                ),
                SheetAction(
                  icon: RondoIcons.trash,
                  label: 'Delete',
                  destructive: true,
                  onTap: () => log.add('delete'),
                ),
              ],
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text('Delete')).style?.color,
      ice.error,
    );
    await tester.tap(find.text('Play next'));
    await tester.pumpAndSettle();
    expect(log, ['next']);
    expect(find.text('Play next'), findsNothing);
  });

  testWidgets('PickerSheet returns the picked option', (tester) async {
    String? result;
    await tester.pumpWidget(
      designApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showPickerSheet<String>(
              context,
              title: 'Sort',
              selected: 'name',
              options: const [
                PickerOption('name', 'Name'),
                PickerOption('year', 'Year'),
              ],
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Name')),
      containsSemantics(isChecked: true),
    );
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    expect(result, 'year');
  });

  testWidgets('the sheet close button dismisses it', (tester) async {
    await tester.pumpWidget(
      designApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showPickerSheet<int>(
              context,
              title: 'Quality',
              selected: 1,
              options: const [PickerOption(1, 'Original')],
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Quality'), findsNothing);
  });

  group('ConfirmDialog', () {
    Future<bool?> run(WidgetTester tester, String button) async {
      bool? result;
      await tester.pumpWidget(
        designApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await showConfirmDialog(
                context,
                title: 'Delete playlist',
                message: 'Delete "Mix"?',
                confirmLabel: 'Delete',
                destructive: true,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('confirm returns true', (tester) async {
      expect(await run(tester, 'Delete'), isTrue);
    });

    testWidgets('cancel returns false', (tester) async {
      expect(await run(tester, 'Cancel'), isFalse);
    });
  });

  testWidgets('PrimaryButton is disabled and shows a spinner while busy', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      designApp(
        PrimaryButton(label: 'Sign in', busy: true, onPressed: () => taps++),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(PrimaryButton));
    expect(taps, 0);
    expect(tester.getSize(find.byType(FilledButton)).height, 48);
  });

  testWidgets('RondoTextField shows its error in the error colour', (
    tester,
  ) async {
    await tester.pumpWidget(
      designApp(
        const RondoTextField(label: 'Server URL', error: 'Server not found'),
      ),
    );
    expect(
      tester.widget<Text>(find.text('Server not found')).style?.color,
      ice.error,
    );
    expect(
      tester.getSize(find.byType(TextField)).height,
      greaterThanOrEqualTo(46),
    );
  });

  testWidgets('StateMessage runs its action', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      designApp(
        StateMessage(
          icon: RondoIcons.cloudOff,
          title: "You're offline.",
          actionLabel: 'Retry',
          onAction: () => retried = true,
        ),
      ),
    );
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);
  });

  testWidgets('ProgressLine is 2 px and clamps its value', (tester) async {
    await tester.pumpWidget(designApp(const ProgressLine(value: 1.7)));
    expect(tester.getSize(find.byType(ProgressLine)).height, 2);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 1);
    expect(bar.color, ice.text);
  });

  testWidgets('SectionHeader action is a 44 px target', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      designApp(
        SectionHeader(
          'Recently added',
          actionLabel: 'See all',
          onAction: () => tapped = true,
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(TextButton)).height,
      greaterThanOrEqualTo(44),
    );
    await tester.tap(find.text('See all'));
    expect(tapped, isTrue);
  });

  testWidgets('CoverArt falls back to a placeholder without an image', (
    tester,
  ) async {
    await tester.pumpWidget(
      designApp(const CoverTile(title: 'Album', subtitle: 'Artist')),
    );
    expect(find.byIcon(Icons.album_outlined), findsOneWidget);
    expect(tester.getSize(find.byType(CoverArt)), const Size(140, 140));
  });
}
