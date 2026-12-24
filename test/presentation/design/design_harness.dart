import 'dart:async';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Loads Manrope, Onest and the Material icon font so goldens show real glyphs
/// instead of the test font's boxes.
Future<void> loadDesignFonts() async {
  final manrope = FontLoader('Manrope');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    manrope.addFont(
      rootBundle.load('assets/fonts/Manrope/Manrope-$weight.ttf'),
    );
  }
  await manrope.load();
  final onest = FontLoader('Onest');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    onest.addFont(rootBundle.load('assets/fonts/Onest/Onest-$weight.ttf'));
  }
  await onest.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

/// Decodes [assets] before a golden so the first golden test in a file does
/// not depend on another test having warmed the image cache.
Future<void> precacheDesignAssets(
  WidgetTester tester,
  List<String> assets,
) async {
  await tester.runAsync(() async {
    for (final asset in assets) {
      final stream = AssetImage(asset).resolve(ImageConfiguration.empty);
      final done = Completer<void>();
      late ImageStreamListener listener;
      void finish() {
        stream.removeListener(listener);
        if (!done.isCompleted) done.complete();
      }

      listener = ImageStreamListener(
        (_, _) => finish(),
        onError: (_, _) => finish(),
      );
      stream.addListener(listener);
      await done.future;
    }
  });
}

/// A themed, localised app around [child].
Widget designApp(
  Widget child, {
  ColorTheme theme = ColorTheme.blackIce,
  double textScale = 1,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: Themes.of(theme),
  localizationsDelegates: const [
    DefaultWidgetsLocalizations.delegate,
    DefaultMaterialLocalizations.delegate,
    DefaultCupertinoLocalizations.delegate,
    S.delegate,
  ],
  supportedLocales: S.delegate.supportedLocales,
  builder: (context, page) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(textScaler: TextScaler.linear(textScale)),
    child: page!,
  ),
  home: Scaffold(body: child),
);

/// Sets the test window to [width]×[height] logical pixels at 1×.
void useWindow(WidgetTester tester, double width, double height) {
  tester.view
    ..physicalSize = Size(width, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Answers the platform calls a full screen makes in a golden test: the
/// image cache's folders, connectivity and shared preferences.
void stubScreenPlugins([Map<String, Object> prefs = const {}]) {
  SharedPreferences.setMockInitialValues(prefs);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
  messenger.setMockMethodCallHandler(
    pathProvider,
    (_) async => Directory.systemTemp.path,
  );
  addTearDown(() => messenger.setMockMethodCallHandler(pathProvider, null));
  const wakelock =
      'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi'
      '.toggle';
  messenger.setMockMessageHandler(
    wakelock,
    (_) async => const StandardMessageCodec().encodeMessage([null]),
  );
  addTearDown(() => messenger.setMockMessageHandler(wakelock, null));
  for (final name in [
    'dev.fluttercommunity.plus/connectivity',
    'dev.fluttercommunity.plus/connectivity_status',
  ]) {
    final channel = MethodChannel(name);
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'check' ? ['wifi'] : null,
    );
    // Not taken away again: the stream is cancelled when the providers are
    // disposed, which is only answered after the tear-downs have run.
  }
}

/// Lets goldens of this file differ in up to [fraction] of their pixels. For
/// a playing song, whose line moves with the real clock.
void allowTinyGoldenDifference(String testFile, {double fraction = 0.0002}) {
  final before = goldenFileComparator;
  goldenFileComparator = _TolerantComparator(
    (before as LocalFileComparator).basedir.resolve(testFile),
    fraction,
  );
  addTearDown(() => goldenFileComparator = before);
}

class _TolerantComparator extends LocalFileComparator {
  _TolerantComparator(super.testFile, this.fraction);

  final double fraction;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= fraction) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
