import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

/// Whether the pages show only what is on this computer: the server is away,
/// or the listener switched Offline mode on. The phone goes on listing the
/// whole library in its offline mode, so [isOfflineProvider] knows only the
/// first.
final deskOfflineProvider = Provider<bool>(
  (ref) => ref.watch(isOfflineProvider) || ref.watch(manualOfflineProvider),
);
