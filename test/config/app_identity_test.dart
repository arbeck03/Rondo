import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/config/app_identity.dart';
import 'package:jplayer/src/core/home_widget/now_playing_widget_sync.dart';
import 'package:jplayer/src/core/media_notification/cover_art_uri.dart';
import 'package:jplayer/src/core/media_notification/media_notification_handler.dart';
import 'package:jplayer/src/core/update/update_platform.dart';

/// The Android side cannot import Dart constants, so these tests read the
/// Kotlin and Gradle sources and check that both sides use the same names.
void main() {
  const kotlin = 'android/app/src/main/kotlin/org/arbeck03/rondo';
  String read(String path) => File(path).readAsStringSync();

  test('- Gradle namespace and application id match the Dart identity', () {
    final gradle = read('android/app/build.gradle');

    expect(gradle, contains('id    : "${AppIdentity.androidPackage}"'));
    expect(gradle, contains('scheme: "${AppIdentity.scheme}"'));
    expect(gradle, contains('label : "${AppIdentity.name}"'));
  });

  test('- the widget sends the actions the notification handler serves', () {
    final widget = read('$kotlin/NowPlayingWidget.kt');

    expect(widget, contains('"${MediaNotificationHandler.shuffleAction}"'));
    expect(widget, contains('"${MediaNotificationHandler.repeatAction}"'));
    expect(widget, contains('"${MediaNotificationHandler.favouriteAction}"'));
  });

  test('- platform channels have the same names on both sides', () {
    expect(read('$kotlin/CoverArtProvider.kt'), contains('"$coverArtChannel"'));
    expect(
      read('$kotlin/MainActivity.kt'),
      contains('"${AppIdentity.androidPackage}/volume_keys"'),
    );
    expect(
      read('$kotlin/AppUpdate.kt'),
      contains('"${UpdatePlatform.channel.name}"'),
    );
  });

  test('- the widget provider is the Kotlin class', () {
    expect(File('$kotlin/NowPlayingWidget.kt').existsSync(), isTrue);
    expect(
      PluginWidgetHost.androidProvider,
      '${AppIdentity.androidPackage}.NowPlayingWidget',
    );
  });

  test('- the cover authority follows the running application id', () {
    addTearDown(() => AppIdentity.applicationId = AppIdentity.androidPackage);

    AppIdentity.applicationId = '${AppIdentity.androidPackage}.debug';

    expect(coverArtAuthority, '${AppIdentity.androidPackage}.debug.covers');
    expect(
      androidCoverArtUri(Uri.parse('asset:///images/built_in_liked.jpg'))?.host,
      '${AppIdentity.androidPackage}.debug.covers',
    );
  });
}
