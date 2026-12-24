import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_screen_widgets/home_screen_widgets.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/app_identity.dart';
import 'package:jplayer/src/core/history/comes_back.dart';
import 'package:jplayer/src/core/home_widget/widget_artwork.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/pages/home/comes_back_text.dart';
import 'package:jplayer/src/presentation/pages/home/left_off.dart';
import 'package:jplayer/src/presentation/utils/length_label.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';
import 'package:path/path.dart' as p;

/// What the widgets "Comes back" and "Left halfway" show, as Home has it now.
///
/// Comes back is written [days] ahead, one album a day with the reason that
/// is true on that day, so it stays right while the app isn't opened.
Map<String, Object?> homeWidgetContent({
  required S s,
  required DateTime now,
  required List<ComeBack> comesBack,
  required List<({String id, String title, double progress, String? left})>
  leftOff,
  required String? Function(String albumId) coverOf,
  int days = 7,
}) {
  // "With what's on now" is only true while it is on.
  final lasting = [
    for (final entry in comesBack)
      if (entry.kind != ComeBackKind.goesWith) entry,
  ];
  return {
    'comesBack': [
      if (lasting.isNotEmpty)
        for (var i = 0; i < days; i++)
          if (DateTime(now.year, now.month, now.day + i) case final day)
            if (lasting[i % lasting.length] case final entry)
              {
                'day':
                    '${day.year}-${'${day.month}'.padLeft(2, '0')}'
                    '-${'${day.day}'.padLeft(2, '0')}',
                'id': entry.album.id,
                'title': comeBackTitle(s, entry, short: true, now: day),
                'album': entry.album.name,
                'cover': coverOf(entry.album.id),
              },
    ],
    'leftOff': [
      for (final point in leftOff)
        {
          'id': point.id,
          'title': point.title,
          'progress': point.progress,
          'left': point.left,
          'cover': coverOf(point.id),
        },
    ],
  };
}

/// Writes them while one of the two is on the home screen: a while after the
/// start, and each time the app is left.
class HomeListsWidgetSync {
  HomeListsWidgetSync._(this._ref);

  static const _providers = [
    '${AppIdentity.androidPackage}.ComesBackWidget',
    '${AppIdentity.androidPackage}.LeftHalfwayWidget',
  ];
  static const _plugin = HomeScreenWidgets(
    appGroup: AppIdentity.androidPackage,
  );
  static const _leftOffCount = 4;

  final ProviderContainer _ref;
  var _busy = false;
  String? _published;

  static void initialize(ProviderContainer ref) {
    if (!Platform.isAndroid) return;
    final sync = HomeListsWidgetSync._(ref);
    Timer(const Duration(seconds: 15), sync.update);
    AppLifecycleListener(onHide: sync.update);
  }

  Future<void> update() async {
    if (_busy) return;
    _busy = true;
    try {
      if (await _plugin.installed(_providers)) await _write();
    } on Object catch (error) {
      debugPrint('[HomeWidget] lists failed: $error');
    } finally {
      _busy = false;
    }
  }

  Future<void> _write() async {
    final path = await _plugin.directory();
    if (path == null) return;
    final directory = await Directory(path).create(recursive: true);
    final comesBack = await _ref.read(comesBackProvider.future);
    final points = (await _ref.read(
      leftOffProvider.future,
    )).take(_leftOffCount).toList();
    final albums = await _ref.read(libraryAlbumsProvider.future);
    final s = S.current;

    final images = _ref.read(imageServiceProvider);
    final covers = <String, String>{};
    for (final item in {
      for (final entry in comesBack.take(7)) entry.album,
      for (final point in points) point.item,
    }) {
      final target = p.join(
        directory.path,
        'home_${base64Url.encode(utf8.encode(item.id))}.png',
      );
      if (File(target).existsSync()) {
        covers[item.id] = target;
        continue;
      }
      final source = await widgetArtworkSource(images.itemUri(item));
      if (source == null) continue;
      final written = await _plugin.artwork(
        source: source,
        target: target,
        size: widgetCoverSize,
      );
      if (written != null) covers[item.id] = target;
    }

    final encoded = jsonEncode(
      homeWidgetContent(
        s: s,
        now: _ref.read(clockProvider)(),
        comesBack: comesBack,
        leftOff: [
          for (final point in points)
            (
              id: point.item.id,
              title: point.item.name,
              progress: leftOffProgress(point),
              left: switch (timeLeft(point, albums)) {
                final left? => lengthLabel(s, left),
                null => null,
              },
            ),
        ],
        coverOf: (id) => covers[id],
      ),
    );
    if (encoded == _published) return;
    final file = File(p.join(directory.path, 'home.json'));
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(encoded, flush: true);
    await temp.rename(file.path);
    _published = encoded;
    for (final provider in _providers) {
      await _plugin.reload(androidProvider: provider, iosKind: '');
    }
    await _sweep(directory, covers.values.toSet());
  }

  /// Covers of albums that left the widgets.
  Future<void> _sweep(Directory directory, Set<String> used) async {
    await for (final file in directory.list()) {
      final name = p.basename(file.path);
      if (file is File &&
          name.startsWith('home_') &&
          name.endsWith('.png') &&
          !used.contains(file.path)) {
        await file.delete();
      }
    }
  }
}
