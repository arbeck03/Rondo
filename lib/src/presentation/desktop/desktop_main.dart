import 'dart:io' show HttpOverrides, Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/diagnostics/device_log.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/core/errors/image_error_filter.dart';
import 'package:jplayer/src/core/network/certificate_trust.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/presentation/desktop/desktop_app.dart';
import 'package:jplayer/src/presentation/desktop/window/desktop_window.dart';
import 'package:jplayer/src/presentation/desktop/window/managed_window.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

bool get isDesktopPlatform =>
    Platform.isLinux || Platform.isMacOS || Platform.isWindows;

/// Starts Rondo on Linux, macOS and Windows.
Future<void> desktopMain(PackageInfo appInfo) async {
  // sqflite has no plugin of its own on Linux and Windows.
  if (Platform.isLinux || Platform.isWindows) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  final support = (await getApplicationSupportDirectory()).path;
  DownloadDatabase.databaseDirectory = support;
  // The download folder setting arrives with Downloads; until then keep out of
  // the user's documents.
  await DownloadPaths.init(parent: support);

  DeviceLog.configure(
    DeviceLog(directory: getApplicationSupportDirectory),
    header:
        'Rondo ${appInfo.version}+${appInfo.buildNumber} starting on '
        '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
  );
  DeviceLog.install();

  final prefs = await SharedPreferences.getInstance();
  await CertificateTrust.instance.load(prefs);
  HttpOverrides.global = TrustedCertificateHttpOverrides(
    CertificateTrust.instance,
  );

  // libmpv plays on all three systems.
  JustAudioMediaKit.title = 'Rondo';
  JustAudioMediaKit.prefetchPlaylist = true;
  JustAudioMediaKit.ensureInitialized(macOS: true);

  final window = await ManagedWindow.open(prefs);

  runApp(
    ProviderScope(
      overrides: [desktopWindowProvider.overrideWithValue(window)],
      // `--dart-define=RONDO_START=/gallery` opens the component page.
      child: const DesktopApp(
        initialLocation: String.fromEnvironment(
          'RONDO_START',
          defaultValue: '/home',
        ),
      ),
    ),
  );

  final report = FlutterError.onError;
  FlutterError.onError = (details) {
    if (isUnreachableImageFailure(details)) return;
    report?.call(details);
  };
}
