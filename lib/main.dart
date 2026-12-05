import 'dart:async';
import 'dart:io' show HttpOverrides, Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_udid/flutter_udid.dart';
import 'package:jplayer/src/app.dart';
import 'package:jplayer/src/core/cast/cast_runtime.dart';
import 'package:jplayer/src/core/diagnostics/device_log.dart';
import 'package:jplayer/src/core/home_widget/now_playing_widget_sync.dart';
import 'package:jplayer/src/core/lastfm/lastfm_scrobbler.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_scrobbler.dart';
import 'package:jplayer/src/core/remote_output/remote_output_session.dart';
import 'package:jplayer/src/core/scrobbling/play_history_scrobbler.dart';
import 'package:jplayer/src/core/scrobbling/scrobble_handler.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/core/media_notification/media_notification_handler.dart';
import 'package:jplayer/src/core/errors/image_error_filter.dart';
import 'package:jplayer/src/core/network/certificate_trust.dart';
import 'package:jplayer/src/core/telemetry/telemetry.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/pending_media_play_provider.dart';
import 'package:jplayer/src/screen_factory.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

late String deviceId;
late PackageInfo appInfo;

Future<void> main() async {
  SentryWidgetsFlutterBinding.ensureInitialized();

  deviceId = (await FlutterUdid.udid).trim();
  appInfo = await PackageInfo.fromPlatform();

  DeviceLog.configure(
    DeviceLog(
      directory: () async =>
          await getExternalStorageDirectory() ??
          await getApplicationSupportDirectory(),
      adoptFrom: getApplicationSupportDirectory,
    ),
    header:
        'JellyBox ${appInfo.version}+${appInfo.buildNumber} starting on '
        '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
  );
  DeviceLog.install();

  await DownloadPaths.init();

  ResponsiveSizingConfig.instance.setCustomBreakpoints(
    const ScreenBreakpoints(desktop: 1025, tablet: 600, watch: 200),
    customRefinedBreakpoints: const RefinedBreakpoints(),
  );

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.ryanheise.bg_demo.channel.audio',
    androidNotificationChannelName: 'Audio playback',
    androidStopForegroundOnPause: false,
    androidNotificationIcon: 'drawable/ic_stat_music',
  );

  unawaited(initializeCast());

  final prefs = await SharedPreferences.getInstance();
  await AppSettingsNotifier.pinColorTheme(prefs);
  await CertificateTrust.instance.load(prefs);
  HttpOverrides.global = TrustedCertificateHttpOverrides(
    CertificateTrust.instance,
  );

  final container = ProviderContainer(
    overrides: [
      pendingMediaPlayProvider.overrideWithValue(
        JustAudioBackground.takePendingPlay,
      ),
    ],
  );
  Telemetry.watch(container);
  MediaNotificationHandler.initialize(container);
  RemoteOutputSession.initialize(container);
  NowPlayingWidgetSync.initialize(container);

  container.read(cloudProvider.notifier);

  ScrobbleHandler.initialize(
    container,
    scrobblers: [
      ListenBrainzScrobbler(container, clientVersion: appInfo.version),
      LastFmScrobbler(container),
      PlayHistoryScrobbler(container),
    ],
  );

  await Telemetry.start(
    optedOut: Telemetry.optedOutIn(prefs),
    appRunner: () => runApp(
      UncontrolledProviderScope(
        container: container,
        child: App(
          screenFactory: const ScreenFactory(),
        ),
      ),
    ),
  );

  _silenceUnreachableImageErrors();
}

void _silenceUnreachableImageErrors() {
  final reportError = FlutterError.onError;
  FlutterError.onError = (details) {
    if (isUnreachableImageFailure(details)) {
      debugPrint('[Images] unreachable: ${details.exception}');
      return;
    }
    reportError?.call(details);
  };
}
