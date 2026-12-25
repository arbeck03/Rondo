import 'dart:async';
import 'dart:io' show Directory, HttpOverrides, Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/cast/cast_runtime.dart';
import 'package:jplayer/src/core/diagnostics/device_log.dart';
import 'package:jplayer/src/core/downloads/download_folder.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/core/errors/image_error_filter.dart';
import 'package:jplayer/src/core/lastfm/lastfm_scrobbler.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_scrobbler.dart';
import 'package:jplayer/src/core/network/certificate_trust.dart';
import 'package:jplayer/src/core/network/outside_contacts.dart';
import 'package:jplayer/src/core/scrobbling/play_history_scrobbler.dart';
import 'package:jplayer/src/core/scrobbling/scrobble_handler.dart';
import 'package:jplayer/src/data/services/download_service.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/presentation/desktop/desktop_app.dart';
import 'package:jplayer/src/presentation/desktop/system/desktop_settings.dart';
import 'package:jplayer/src/presentation/desktop/system/home_layout.dart';
import 'package:jplayer/src/presentation/desktop/window/desktop_window.dart';
import 'package:jplayer/src/presentation/desktop/window/managed_window.dart';
import 'package:jplayer/src/providers/player_provider.dart'
    show showInSystemControls;
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

bool get isDesktopPlatform =>
    Platform.isLinux || Platform.isMacOS || Platform.isWindows;

/// Counts what is played: for the journal, On Repeat and the mixes on this
/// computer, and for ListenBrainz and Last.fm when they are connected.
void recordPlays(ProviderContainer container, {required String version}) =>
    ScrobbleHandler.initialize(
      container,
      scrobblers: [
        ListenBrainzScrobbler(container, clientVersion: version),
        LastFmScrobbler(container),
        PlayHistoryScrobbler(container),
      ],
    );

/// Starts Rondo on Linux, macOS and Windows.
Future<void> desktopMain(PackageInfo appInfo) async {
  // sqflite has no plugin of its own on Linux and Windows.
  if (Platform.isLinux || Platform.isWindows) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  final support = (await getApplicationSupportDirectory()).path;
  DownloadDatabase.databaseDirectory = support;
  // The folder chosen in Downloads, else one in the app's own data, out of
  // the user's documents.
  final chosen = (await SharedPreferences.getInstance()).getString(
    DownloadFolder.preferenceKey,
  );
  if (chosen != null && Directory(chosen).existsSync()) {
    await DownloadPaths.useRoot(chosen);
  }
  await DownloadPaths.init(parent: support);
  DownloadService.useSystemDownloader = false;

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
    contacts: OutsideContacts.instance..load(prefs),
  );

  // libmpv plays on all three systems.
  JustAudioMediaKit.title = 'Rondo';
  JustAudioMediaKit.prefetchPlaylist = true;
  JustAudioMediaKit.ensureInitialized(macOS: true);

  final desktop = DesktopSettings.read(prefs);
  showInSystemControls = desktop.systemControls;
  ManagedWindow.systemTitleBar = desktop.systemTitleBar;
  // Chromecast through Rondo's own Cast sender.
  unawaited(initializeCast());

  final window = await ManagedWindow.open(
    prefs,
    visible: !desktop.startMinimised,
  );

  final container = ProviderContainer(
    overrides: [
      desktopWindowProvider.overrideWithValue(window),
      desktopSettingsProvider.overrideWith(
        (ref) => DesktopSettingsNotifier(prefs),
      ),
      homeLayoutProvider.overrideWith((ref) => HomeLayoutNotifier(prefs)),
    ],
  );
  recordPlays(container, version: appInfo.version);

  runApp(
    UncontrolledProviderScope(
      container: container,
      // `--dart-define=RONDO_START=/gallery` opens the component page.
      child: const DesktopApp(system: true),
    ),
  );

  final report = FlutterError.onError;
  FlutterError.onError = (details) {
    if (isUnreachableImageFailure(details)) return;
    report?.call(details);
  };
}
