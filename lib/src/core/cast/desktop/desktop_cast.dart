import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_chrome_cast/flutter_chrome_cast.dart';
import 'package:jplayer/src/core/cast/cast_media_feed.dart';
import 'package:jplayer/src/core/cast/desktop/cast_channel.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:multicast_dns/multicast_dns.dart';

/// Google's Default Media Receiver, which the phone app uses too.
const defaultReceiverAppId = 'CC1AD845';

/// Opens a Cast channel; tests give one without TLS.
typedef CastConnector = Future<CastChannel> Function(String host, int port);

/// Where each discovered receiver listens.
typedef CastAddress = ({String host, int port});

/// Chromecast on Linux, Windows and macOS, where Google's sender SDK does
/// not exist: mDNS discovery and the Cast v2 protocol in Dart, behind the
/// same interfaces the phone's Cast target uses, so that target runs here
/// unchanged.
abstract final class DesktopCast {
  static final discovery = DesktopCastDiscovery();
  static final sessions = DesktopCastSessions();
  static final client = DesktopCastClient(sessions);

  static void install() {
    GoogleCastDiscoveryManager.useInstance(discovery);
    GoogleCastSessionManager.useInstance(sessions);
    GoogleCastRemoteMediaClient.useInstance(client);
  }
}

/// Finds Cast receivers (`_googlecast._tcp`) while discovery is held.
class DesktopCastDiscovery
    implements GoogleCastDiscoveryManagerPlatformInterface {
  DesktopCastDiscovery({this.interval = const Duration(seconds: 10)});

  static const _service = '_googlecast._tcp.local';

  final Duration interval;
  final _devices = <String, GoogleCastDevice>{};
  final _addresses = <String, CastAddress>{};
  final _stream = StreamController<List<GoogleCastDevice>>.broadcast();
  Timer? _timer;
  var _scanning = false;

  /// Where [device] listens, once discovery found it.
  CastAddress? addressOf(GoogleCastDevice device) =>
      _addresses[device.deviceID];

  @override
  List<GoogleCastDevice> get devices => _devices.values.toList();

  @override
  Stream<List<GoogleCastDevice>> get devicesStream => _stream.stream;

  @override
  Future<void> startDiscovery() async {
    _timer ??= Timer.periodic(interval, (_) => unawaited(_scan()));
    await _scan();
  }

  @override
  Future<void> stopDiscovery() async {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<bool> isDiscoveryActiveForDeviceCategory(String _) async =>
      _timer != null;

  Future<void> _scan() async {
    if (_scanning) return;
    _scanning = true;
    final client = MDnsClient();
    final seen = <String>{};
    try {
      await client.start();
      await for (final pointer in client.lookup<PtrResourceRecord>(
        ResourceRecordQuery.serverPointer(_service),
        timeout: const Duration(seconds: 3),
      )) {
        final found = await _resolve(client, pointer.domainName);
        if (found == null) continue;
        seen.add(found.deviceID);
        final changed =
            _devices[found.deviceID]?.friendlyName != found.friendlyName;
        _devices[found.deviceID] = found;
        if (changed) _stream.add(devices);
      }
    } on Object catch (error) {
      debugPrint('[Cast] discovery failed: $error');
    } finally {
      client.stop();
      _scanning = false;
    }
    // Receivers that stopped answering are dropped after a full scan.
    final gone = _devices.keys.where((id) => !seen.contains(id)).toList();
    if (gone.isNotEmpty) {
      gone.forEach(_devices.remove);
      _stream.add(devices);
    }
  }

  Future<GoogleCastDevice?> _resolve(MDnsClient client, String name) async {
    const wait = Duration(seconds: 2);
    final service = await client
        .lookup<SrvResourceRecord>(
          ResourceRecordQuery.service(name),
          timeout: wait,
        )
        .firstOrNull();
    if (service == null) return null;
    final address = await client
        .lookup<IPAddressResourceRecord>(
          ResourceRecordQuery.addressIPv4(service.target),
          timeout: wait,
        )
        .firstOrNull();
    if (address == null) return null;
    final text = await client
        .lookup<TxtResourceRecord>(
          ResourceRecordQuery.text(name),
          timeout: wait,
        )
        .firstOrNull();
    final fields = castTxtFields(text?.text ?? '');
    final id = fields['id'] ?? name;
    _addresses[id] = (host: address.address.address, port: service.port);
    return GoogleCastDevice(
      deviceID: id,
      friendlyName: fields['fn'] ?? name.split('.').first,
      modelName: fields['md'],
      statusText: fields['rs'],
      deviceVersion: fields['ve'] ?? '',
      isOnLocalNetwork: true,
      category: 'cast',
      uniqueID: id,
      ipAddress: address.address.address,
    );
  }
}

extension<T> on Stream<T> {
  Future<T?> firstOrNull() async {
    await for (final value in this) {
      return value;
    }
    return null;
  }
}

/// `id=…`, `fn=…` and the other TXT fields of a Cast receiver.
@visibleForTesting
Map<String, String> castTxtFields(String text) => {
  for (final line in text.split('\n'))
    if (line.indexOf('=') case final at when at > 0)
      line.substring(0, at): line.substring(at + 1),
};

class _Session extends GoogleCastSession {
  _Session({
    required super.device,
    required super.sessionID,
    required super.connectionState,
    required super.currentDeviceMuted,
    required super.currentDeviceVolume,
    required super.deviceStatusText,
  });
}

/// The session with one receiver: the Cast channel and the Default Media
/// Receiver running on it.
class DesktopCastSessions extends GoogleCastSessionManagerPlatformInterface {
  DesktopCastSessions({CastConnector? connect})
    : _connector = connect ?? CastChannel.connect,
      super(token: Object());

  final CastConnector _connector;

  final _sessions = StreamController<GoogleCastSession?>.broadcast();
  CastChannel? _channel;
  StreamSubscription<CastMessage>? _listening;
  GoogleCastDevice? _device;
  String? _sessionId;
  String? _transportId;
  GoogleCastConnectState _state = GoogleCastConnectState.disconnected;
  double _volume = 1;
  var _muted = false;
  String _statusText = '';

  /// The open channel and the media app's transport id, while connected.
  CastChannel? get channel => _channel;
  String? get transportId => _transportId;

  /// Every message of the session, for the media client.
  final _messages = StreamController<CastMessage>.broadcast();
  Stream<CastMessage> get messages => _messages.stream;

  @override
  bool get hasConnectedSession =>
      _state == GoogleCastConnectState.connected && _channel != null;

  @override
  GoogleCastSession? get currentSession => _device == null
      ? null
      : _Session(
          device: _device,
          sessionID: _sessionId,
          connectionState: _state,
          currentDeviceMuted: _muted,
          currentDeviceVolume: _volume,
          deviceStatusText: _statusText,
        );

  @override
  Stream<GoogleCastSession?> get currentSessionStream => _sessions.stream;

  @override
  GoogleCastConnectState get connectionState => _state;

  void _emit(GoogleCastConnectState state) {
    _state = state;
    _sessions.add(currentSession);
  }

  @override
  Future<bool> startSessionWithDevice(GoogleCastDevice device) async {
    final address =
        DesktopCast.discovery.addressOf(device) ??
        (device.ipAddress == null
            ? null
            : (host: device.ipAddress!, port: 8009));
    if (address == null) return false;
    await _close();
    _device = device;
    _emit(GoogleCastConnectState.connecting);
    unawaited(_connect(address));
    return true;
  }

  Future<void> _connect(CastAddress address) async {
    try {
      final channel = await _connector(address.host, address.port);
      _channel = channel;
      _listening = channel.messages.listen(
        _onMessage,
        onDone: () {
          if (_channel == channel) unawaited(_lost());
        },
      );
      var status = await channel.request(
        CastChannel.platformReceiver,
        CastChannel.receiverNamespace,
        const {'type': 'GET_STATUS'},
      );
      var app = _mediaApp(status);
      if (app == null) {
        status = await channel.request(
          CastChannel.platformReceiver,
          CastChannel.receiverNamespace,
          const {'type': 'LAUNCH', 'appId': defaultReceiverAppId},
          timeout: const Duration(seconds: 20),
        );
        app = _mediaApp(status);
      }
      if (app == null) throw StateError('the media receiver did not start');
      _sessionId = app['sessionId'] as String?;
      _transportId = app['transportId'] as String?;
      channel.open(_transportId!);
      _readVolume(status);
      _emit(GoogleCastConnectState.connected);
    } on Object catch (error) {
      debugPrint('[Cast] connecting failed: $error');
      await _close();
      _emit(GoogleCastConnectState.disconnected);
    }
  }

  Map<String, dynamic>? _mediaApp(Map<String, dynamic> status) {
    final apps = (status['status'] as Map?)?['applications'];
    if (apps is! List) return null;
    for (final app in apps) {
      if (app is Map<String, dynamic> &&
          app['appId'] == defaultReceiverAppId &&
          app['transportId'] is String) {
        return app;
      }
    }
    return null;
  }

  void _readVolume(Map<String, dynamic> status) {
    final volume = (status['status'] as Map?)?['volume'];
    if (volume is Map) {
      _volume = (volume['level'] as num?)?.toDouble() ?? _volume;
      _muted = volume['muted'] as bool? ?? _muted;
    }
    final apps = (status['status'] as Map?)?['applications'];
    if (apps is List && apps.isNotEmpty && apps.first is Map) {
      _statusText = '${(apps.first as Map)['statusText'] ?? ''}';
    }
  }

  void _onMessage(CastMessage message) {
    final body = message.json;
    if (body == null) return;
    if (message.namespace == CastChannel.receiverNamespace &&
        body['type'] == 'RECEIVER_STATUS') {
      _readVolume(body);
      // Another sender started a different app: the session has ended.
      if (_state == GoogleCastConnectState.connected &&
          _transportId != null &&
          _mediaApp(body)?['transportId'] != _transportId) {
        unawaited(_lost());
        return;
      }
      _sessions.add(currentSession);
    }
    if (message.namespace == CastChannel.connectionNamespace &&
        body['type'] == 'CLOSE' &&
        message.source == _transportId) {
      unawaited(_lost());
      return;
    }
    _messages.add(message);
  }

  Future<void> _lost() async {
    await _close();
    _emit(GoogleCastConnectState.disconnected);
  }

  Future<void> _close() async {
    await _listening?.cancel();
    _listening = null;
    final channel = _channel;
    _channel = null;
    _transportId = null;
    _sessionId = null;
    await channel?.close();
  }

  @override
  Future<bool> startSessionWithOpenURLOptions() async => false;

  @override
  Future<bool> suspendSessionWithReason() => endSession();

  /// Leaves the receiver playing; only this computer lets go.
  @override
  Future<bool> endSession() async {
    await _close();
    _emit(GoogleCastConnectState.disconnected);
    _device = null;
    return true;
  }

  @override
  Future<bool> endSessionAndStopCasting() async {
    final channel = _channel;
    final session = _sessionId;
    if (channel != null && session != null) {
      channel.send(
        CastChannel.platformReceiver,
        CastChannel.receiverNamespace,
        {'type': 'STOP', 'sessionId': session, 'requestId': 0},
      );
    }
    return endSession();
  }

  @override
  Future<void> setDefaultSessionOptions() async {}

  @override
  void setDeviceVolume(double value) {
    _volume = value.clamp(0, 1);
    _channel?.send(
      CastChannel.platformReceiver,
      CastChannel.receiverNamespace,
      {
        'type': 'SET_VOLUME',
        'volume': {'level': _volume},
        'requestId': 0,
      },
    );
    _sessions.add(currentSession);
  }

  @override
  Future<bool> resetSession() async {
    await _close();
    _emit(GoogleCastConnectState.disconnected);
    return true;
  }
}

/// The media commands of the Cast v2 media namespace, and the receiver's
/// state as a [CastMediaFeed].
class DesktopCastClient
    implements GoogleCastRemoteMediaClientPlatformInterface, CastMediaFeed {
  DesktopCastClient(this._sessions) {
    _sessions.messages.listen(_onMessage);
    _sessions.currentSessionStream.listen((session) {
      if (session?.connectionState != GoogleCastConnectState.connected) {
        _mediaSessionId = null;
        _ticker?.cancel();
        _ticker = null;
      } else {
        _sendMedia(const {'type': 'GET_STATUS'});
      }
    });
  }

  final DesktopCastSessions _sessions;
  final _statuses = StreamController<CastReceiverStatus>.broadcast();
  final _queue = StreamController<List<CastQueueEntry>>.broadcast();
  final _positions = StreamController<Duration>.broadcast();
  final _failures = StreamController<CastRequestFailure>.broadcast();
  final _mediaStatuses = StreamController<GoggleCastMediaStatus?>.broadcast();
  final _requests = <int, String>{};

  int? _mediaSessionId;
  var _nextRequest = 1000;
  Duration _position = Duration.zero;
  DateTime _positionAt = DateTime.now();
  var _playing = false;
  Timer? _ticker;

  // CastMediaFeed.
  @override
  Stream<CastReceiverStatus> get statuses => _statuses.stream;

  @override
  Stream<List<CastQueueEntry>> get queue => _queue.stream;

  @override
  Stream<Duration> get positions => _positions.stream;

  @override
  Stream<CastRequestFailure> get failures => _failures.stream;

  void _sendMedia(Map<String, Object?> body) {
    final channel = _sessions.channel;
    final transport = _sessions.transportId;
    if (channel == null || transport == null) return;
    final id = _nextRequest++;
    _requests[id] = '${body['type']}';
    channel.send(transport, CastChannel.mediaNamespace, {
      ...body,
      'requestId': id,
      if (_mediaSessionId != null &&
          body['type'] != 'LOAD' &&
          body['type'] != 'QUEUE_LOAD' &&
          body['type'] != 'GET_STATUS')
        'mediaSessionId': _mediaSessionId,
    });
  }

  void _onMessage(CastMessage message) {
    if (message.namespace != CastChannel.mediaNamespace) return;
    final body = message.json;
    if (body == null) return;
    final request = (body['requestId'] as num?)?.toInt();
    final operation = _requests.remove(request) ?? '${body['type']}';
    switch (body['type']) {
      case 'MEDIA_STATUS':
        final list = body['status'];
        if (list is! List || list.isEmpty) {
          _statuses.add(
            const CastReceiverStatus(status: PlaybackStatus.stopped),
          );
          return;
        }
        final status = Map<String, dynamic>.from(list.first as Map);
        _onStatus(status);
      case 'QUEUE_ITEM_IDS':
        final ids = body['itemIds'];
        if (ids is List && ids.isNotEmpty) {
          _sendMedia({'type': 'QUEUE_GET_ITEMS', 'itemIds': ids});
        } else {
          _queue.add(const []);
        }
      case 'QUEUE_ITEMS':
        final items = body['items'];
        _queue.add([
          if (items is List)
            for (final item in items.whereType<Map<String, dynamic>>())
              if ((item['itemId'] as num?)?.toInt() case final itemId?)
                CastQueueEntry(
                  itemId: itemId,
                  contentId: (item['media'] as Map?)?['contentId'] as String?,
                  contentUrl: (item['media'] as Map?)?['contentUrl'] as String?,
                ),
        ]);
      case 'QUEUE_CHANGE':
        _sendMedia(const {'type': 'QUEUE_GET_ITEM_IDS'});
      case 'LOAD_FAILED' || 'LOAD_CANCELLED' || 'INVALID_REQUEST' || 'ERROR':
        _failures.add(
          CastRequestFailure(
            operation: operation,
            code: (body['detailedErrorCode'] as num?)?.toInt() ?? 0,
            message: '${body['reason'] ?? body['type']}',
          ),
        );
    }
  }

  void _onStatus(Map<String, dynamic> status) {
    final known = _mediaSessionId;
    _mediaSessionId =
        (status['mediaSessionId'] as num?)?.toInt() ?? _mediaSessionId;
    if (status['currentTime'] case final num time) {
      _position = Duration(milliseconds: (time * 1000).round());
      _positionAt = DateTime.now();
      _positions.add(_position);
    }
    _playing = '${status['playerState']}'.toUpperCase() == 'PLAYING';
    _tick();
    _statuses.add(castStatusFromJson(status));
    if (status['items'] is List || known != _mediaSessionId) {
      _sendMedia(const {'type': 'QUEUE_GET_ITEM_IDS'});
    }
  }

  /// The receiver reports its position only on changes, so it is counted
  /// on from the last report while playing.
  void _tick() {
    if (!_playing) {
      _ticker?.cancel();
      _ticker = null;
      return;
    }
    _ticker ??= Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!_playing) return;
      _positions.add(_position + DateTime.now().difference(_positionAt));
    });
  }

  static Map<String, Object?> _item(GoogleCastQueueItem item) {
    final media = item.mediaInformation;
    final metadata = media.metadata;
    return {
      if (item.itemId != null) 'itemId': item.itemId,
      'autoplay': item.autoPlay,
      if (item.startTime != null)
        'startTime': item.startTime!.inMilliseconds / 1000,
      'media': {
        'contentId': media.contentId,
        if (media.contentUrl != null) 'contentUrl': '${media.contentUrl}',
        'contentType': media.contentType,
        'streamType': 'BUFFERED',
        if (media.duration != null)
          'duration': media.duration!.inMilliseconds / 1000,
        if (metadata is GoogleCastMusicMediaMetadata)
          'metadata': {
            'metadataType': 3,
            'title': ?metadata.title,
            'artist': ?metadata.artist,
            'albumArtist': ?metadata.albumArtist,
            'albumName': ?metadata.albumName,
            if (metadata.images case final images? when images.isNotEmpty)
              'images': [
                for (final image in images) {'url': '${image.url}'},
              ],
          },
      },
    };
  }

  // GoogleCastRemoteMediaClientPlatformInterface: the commands.

  @override
  Future<void> queueLoadItems(
    List<GoogleCastQueueItem> queueItems, {
    GoogleCastQueueLoadOptions? options,
  }) async {
    final start = options?.startIndex ?? 0;
    final items = [for (final item in queueItems) _item(item)];
    if (items.isNotEmpty) {
      final first = items[start.clamp(0, items.length - 1)];
      first['autoplay'] = options?.autoPlay ?? true;
      if (options != null && options.playPosition > Duration.zero) {
        first['startTime'] = options.playPosition.inMilliseconds / 1000;
      }
    }
    _sendMedia({
      'type': 'QUEUE_LOAD',
      'items': items,
      'startIndex': start,
      'repeatMode': 'REPEAT_OFF',
    });
  }

  @override
  Future<void> loadMedia(
    GoogleCastMediaInformation mediaInfo, {
    bool autoPlay = true,
    Duration playPosition = Duration.zero,
    double playbackRate = 1.0,
    List<int>? activeTrackIds,
    String? credentials,
    String? credentialsType,
    Map<String, dynamic>? customData,
  }) => queueLoadItems(
    [GoogleCastQueueItem(mediaInformation: mediaInfo, autoPlay: autoPlay)],
    options: GoogleCastQueueLoadOptions(
      playPosition: playPosition,
      autoPlay: autoPlay,
    ),
  );

  @override
  Future<void> play() async => _sendMedia(const {'type': 'PLAY'});

  @override
  Future<void> pause() async => _sendMedia(const {'type': 'PAUSE'});

  @override
  Future<void> stop() async => _sendMedia(const {'type': 'STOP'});

  @override
  Future<void> seek(GoogleCastMediaSeekOption option) async {
    final target = option.relative
        ? _position + option.position
        : option.position;
    _sendMedia({
      'type': 'SEEK',
      'currentTime': target.inMilliseconds / 1000,
      if (option.resumeState == GoogleCastMediaResumeState.play)
        'resumeState': 'PLAYBACK_START'
      else if (option.resumeState == GoogleCastMediaResumeState.pause)
        'resumeState': 'PLAYBACK_PAUSE',
    });
  }

  @override
  Future<void> queueNextItem() async =>
      _sendMedia(const {'type': 'QUEUE_UPDATE', 'jump': 1});

  @override
  Future<void> queuePrevItem() async =>
      _sendMedia(const {'type': 'QUEUE_UPDATE', 'jump': -1});

  @override
  Future<void> queueJumpToItemWithId(int itemId) async =>
      _sendMedia({'type': 'QUEUE_UPDATE', 'currentItemId': itemId});

  @override
  Future<void> queueInsertItems(
    List<GoogleCastQueueItem> items, {
    int? beforeItemWithId,
  }) async => _sendMedia({
    'type': 'QUEUE_INSERT',
    'items': [for (final item in items) _item(item)],
    'insertBefore': ?beforeItemWithId,
  });

  @override
  Future<void> queueInsertItemAndPlay(
    GoogleCastQueueItem item, {
    required int beforeItemWithId,
  }) async => _sendMedia({
    'type': 'QUEUE_INSERT',
    'items': [_item(item)],
    'insertBefore': beforeItemWithId,
    'currentItemIndex': 0,
  });

  @override
  Future<void> queueRemoveItemsWithIds(List<int> itemIds) async =>
      _sendMedia({'type': 'QUEUE_REMOVE', 'itemIds': itemIds});

  @override
  Future<void> queueReorderItems({
    required List<int> itemsIds,
    required int? beforeItemWithId,
  }) async => _sendMedia({
    'type': 'QUEUE_REORDER',
    'itemIds': itemsIds,
    'insertBefore': ?beforeItemWithId,
  });

  @override
  Future<void> setPlaybackRate(double rate) async =>
      _sendMedia({'type': 'SET_PLAYBACK_RATE', 'playbackRate': rate});

  @override
  Future<void> setActiveTrackIDs(List<int> activeTrackIDs) async {}

  @override
  Future<void> setTextTrackStyle(TextTrackStyle textTrackStyle) async {}

  // The SDK's own state, which the Cast target reads through the feed
  // instead.

  @override
  GoggleCastMediaStatus? get mediaStatus => null;

  @override
  Stream<GoggleCastMediaStatus?> get mediaStatusStream => _mediaStatuses.stream;

  @override
  Duration get playerPosition => _position;

  @override
  Stream<Duration> get playerPositionStream => _positions.stream;

  @override
  List<GoogleCastQueueItem> get queueItems => const [];

  @override
  Stream<List<GoogleCastQueueItem>> get queueItemsStream =>
      const Stream.empty();

  @override
  bool get queueHasNextItem => false;

  @override
  bool get queueHasPreviousItem => false;
}

/// Whether this system uses [DesktopCast].
bool get desktopCastPlatform =>
    Platform.isLinux || Platform.isWindows || Platform.isMacOS;
