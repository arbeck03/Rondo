part of '../mediakit_player.dart';

/// The audio output every player uses, and the outputs the system offers.
///
/// mpv reports its outputs per player, so the list is empty until the first
/// player exists. A chosen output is applied to every player, including
/// players made later.
abstract final class MediaKitAudioOutput {
  static final _players = <Player, StreamSubscription<List<AudioDevice>>>{};
  static AudioDevice _device = AudioDevice.auto();
  static List<AudioDevice> _devices = const [];
  static final _changes = StreamController<void>.broadcast();

  /// The output in use; [AudioDevice.auto] follows the system's default.
  static AudioDevice get device => _device;

  /// The outputs the system offers, the automatic one first.
  static List<AudioDevice> get devices => _devices;

  /// Fires when [devices] or [device] change.
  static Stream<void> get changes => _changes.stream;

  /// Plays every player through [device].
  static Future<void> select(AudioDevice device) async {
    _device = device;
    _changes.add(null);
    for (final player in _players.keys.toList()) {
      await player.setAudioDevice(device);
    }
  }

  static void _attach(Player player) {
    _players[player] = player.stream.audioDevices.listen((devices) {
      _devices = devices;
      _changes.add(null);
    });
    if (_device != AudioDevice.auto()) unawaited(player.setAudioDevice(_device));
  }

  static void _detach(Player player) {
    unawaited(_players.remove(player)?.cancel());
  }
}
