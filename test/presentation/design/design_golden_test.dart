import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/presentation/design/design.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

import 'design_harness.dart';

/// Every shared component on one 360 px page. The text is neutral filler,
/// not the mockups' sample data.
class _Gallery extends StatelessWidget {
  const _Gallery();

  static Widget _panel(BuildContext context, Widget child) {
    final p = AppPalette.from(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.surface,
          border: Border.all(color: p.divider),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Material(type: MaterialType.transparency, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenTitle(
          'Settings',
          actions: [
            IconButton(
              tooltip: 'Search',
              onPressed: () {},
              icon: const Icon(Icons.search_rounded),
            ),
          ],
        ),
        SegmentedTabs<int>(
          values: const [0, 1, 2, 3],
          selected: 1,
          labelOf: (i) => const ['Albums', 'Artists', 'Genres', 'Songs'][i],
          onSelected: (_) {},
        ),
        SectionHeader('Section title', actionLabel: 'See all', onAction: () {}),
        SizedBox(
          height: 260,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              CoverTile(title: 'Album title', subtitle: 'Artist', onTap: () {}),
              const SizedBox(width: 14),
              CoverTile(
                title: 'A much longer album title',
                subtitle: 'Artist',
                onTap: () {},
              ),
            ],
          ),
        ),
        ListRow(
          leading: const CoverArt(size: 44),
          title: 'Track title',
          subtitle: 'Artist · 3:42',
          onTap: () {},
          onMore: () {},
        ),
        ListRow(
          leading: const CoverArt(size: 44),
          title: 'Playing track',
          subtitle: 'Artist · 4:08',
          highlighted: true,
          onTap: () {},
          onMore: () {},
        ),
        SettingsTile(
          icon: RondoIcons.sliders,
          title: 'Interface',
          subtitle: 'Start page and colours',
          onTap: () {},
        ),
        SettingsSwitch(
          title: 'Switch on',
          subtitle: 'A setting that is on',
          value: true,
          onChanged: (_) {},
        ),
        SettingsSwitch(title: 'Switch off', value: false, onChanged: (_) {}),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: RondoTextField(label: 'Server URL', hint: 'https://'),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: RondoTextField(label: 'Password', error: 'Wrong password'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: PrimaryButton(label: 'Sign in', onPressed: () {}),
        ),
        NoticeBanner(
          icon: RondoIcons.cloudOff,
          title: 'You’re offline by choice',
          message: 'Only saved music plays',
          actions: [(label: 'Retry', onTap: () {})],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: ProgressLine(value: 0.38),
        ),
        SizedBox(
          height: 220,
          child: StateMessage(
            icon: RondoIcons.download,
            title: 'Nothing here yet',
            message: 'A line of explanation under the title.',
            actionLabel: 'Retry',
            onAction: () {},
          ),
        ),
        _panel(
          context,
          ActionSheet(
            header: const SheetItemHeader(
              leading: CoverArt(size: 48),
              title: 'Item title',
              subtitle: 'Artist · Album',
            ),
            actions: [
              SheetAction(
                icon: RondoIcons.plus,
                label: 'Add to playlist',
                onTap: () {},
              ),
              SheetAction(
                icon: RondoIcons.heart,
                label: 'Remove from favourites',
                highlighted: true,
                onTap: () {},
              ),
              SheetAction(
                icon: RondoIcons.trash,
                label: 'Delete',
                destructive: true,
                onTap: () {},
              ),
            ],
          ),
        ),
        _panel(
          context,
          const PickerSheet<int>(
            title: 'Sort',
            selected: 0,
            options: [PickerOption(0, 'Name'), PickerOption(1, 'Year')],
          ),
        ),
        const ConfirmDialog(
          title: 'Delete playlist',
          message: 'Delete this playlist?',
          confirmLabel: 'Delete',
          destructive: true,
        ),
      ],
    ),
  );
}

void main() {
  setUpAll(loadDesignFonts);

  for (final theme in [ColorTheme.blackIce, ColorTheme.paperCobalt]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('${theme.name} at text scale $scale', (tester) async {
        useWindow(tester, 360, scale == 1 ? 1960 : 2340);
        await tester.pumpWidget(
          designApp(const _Gallery(), theme: theme, textScale: scale),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(_Gallery),
          matchesGoldenFile('goldens/components_${theme.name}_x$scale.png'),
        );
      });
    }
  }

  for (final theme in ColorTheme.values) {
    testWidgets('${theme.name} meets the tap target and label guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      useWindow(tester, 360, 2300);
      await tester.pumpWidget(designApp(const _Gallery(), theme: theme));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // Measured at 200% text: at 13 px the strokes are so thin that the
      // guideline samples their blurred edges instead of the text colour. The
      // exact 4.5:1 of every text colour is checked in app_palette_test.
      useWindow(tester, 360, 3600);
      await tester.pumpWidget(
        designApp(const _Gallery(), theme: theme, textScale: 2),
      );
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }
}
