import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/desktop/design/song_table.dart';
import 'package:jplayer/src/presentation/desktop/system/desktop_settings.dart';
import 'package:jplayer/src/presentation/desktop/system/window_scale.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('pages never get less room than in the smallest window', () {
    expect(WindowScale.fit(1.5, const Size(1920, 1200)), 1.5);
    expect(WindowScale.fit(1.5, const Size(1400, 1050)), 1.25);
    expect(WindowScale.fit(1.5, const Size(1120, 700)), 1);
    expect(WindowScale.fit(0.8, const Size(1120, 700)), 0.8);
  });

  test('the mini player keeps its size', () {
    expect(WindowScale.fit(0.8, const Size(380, 120)), 1);
    expect(WindowScale.fit(1.5, const Size(380, 120)), 1);
  });

  test('pages are told about the room there is', () {
    const window = MediaQueryData(size: Size(1920, 1200), devicePixelRatio: 2);

    final scaled = scaledMediaQuery(window, 1.25);

    expect(scaled.size, const Size(1536, 960));
    expect(scaled.devicePixelRatio, 2.5);
  });

  test('the size steps through the choices and is remembered', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = DesktopSettingsNotifier(prefs);

    await settings.stepScale(1);
    expect(settings.state.scale, 110);
    await settings.stepScale(5);
    expect(settings.state.scale, 150);
    expect(DesktopSettings.read(prefs).scale, 150);

    await prefs.setInt('desktop.scale', 7);
    expect(DesktopSettings.read(prefs).scale, 100);
  });

  testWidgets('compact rows are a quarter lower and take one line', (
    tester,
  ) async {
    Future<void> show({required bool dense}) => tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SongRowSize(
          dense: dense,
          child: Builder(
            builder: (context) => Text('${SongRow.heightOf(context)}'),
          ),
        ),
      ),
    );

    await show(dense: false);
    expect(find.text('50.0'), findsOneWidget);
    await show(dense: true);
    expect(find.text('38.0'), findsOneWidget);
  });
}
