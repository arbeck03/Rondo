import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_chrome_cast/flutter_chrome_cast.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/cast/desktop/cast_channel.dart';
import 'package:jplayer/src/core/cast/desktop/desktop_cast.dart';
import 'package:jplayer/src/core/enums/enums.dart';

/// A receiver on a plain TCP socket that answers like a Chromecast with
/// the Default Media Receiver.
class _FakeReceiver {
  _FakeReceiver._(this._server) {
    _server.listen((socket) {
      _socket = socket;
      socket.listen(_onData);
    });
  }

  static Future<_FakeReceiver> start() async =>
      _FakeReceiver._(await ServerSocket.bind(InternetAddress.loopbackIPv4, 0));

  final ServerSocket _server;
  Socket? _socket;
  final _buffer = BytesBuilder();
  final received = <CastMessage>[];
  final _arrivals = StreamController<CastMessage>.broadcast();
  bool launched = false;

  int get port => _server.port;

  Future<CastMessage> next(String type) => _arrivals.stream.firstWhere(
    (message) => message.json?['type'] == type,
  );

  void send(String source, String namespace, Map<String, Object?> body) {
    final bytes = CastMessage(
      source: source,
      destination: CastChannel.sender,
      namespace: namespace,
      payload: jsonEncode(body),
    ).encode();
    _socket!
      ..add((ByteData(4)..setUint32(0, bytes.length)).buffer.asUint8List())
      ..add(bytes);
  }

  void _onData(Uint8List data) {
    _buffer.add(data);
    var bytes = _buffer.takeBytes();
    while (bytes.length >= 4) {
      final length = ByteData.sublistView(bytes, 0, 4).getUint32(0);
      if (bytes.length < 4 + length) break;
      final message = CastMessage.decode(
        Uint8List.sublistView(bytes, 4, 4 + length),
      )!;
      bytes = Uint8List.sublistView(bytes, 4 + length);
      received.add(message);
      _answer(message);
      _arrivals.add(message);
    }
    _buffer.add(bytes);
  }

  Map<String, Object?> _status(int id) => {
    'type': 'RECEIVER_STATUS',
    'requestId': id,
    'status': {
      'volume': {'level': 0.4, 'muted': false},
      'applications': [
        if (launched)
          {
            'appId': defaultReceiverAppId,
            'sessionId': 'session-1',
            'transportId': 'transport-1',
            'statusText': 'Default Media Receiver',
          },
      ],
    },
  };

  void _answer(CastMessage message) {
    final body = message.json!;
    final id = body['requestId'] as int? ?? 0;
    switch (body['type']) {
      case 'GET_STATUS' when message.namespace == CastChannel.receiverNamespace:
        send('receiver-0', CastChannel.receiverNamespace, _status(id));
      case 'LAUNCH':
        launched = true;
        send('receiver-0', CastChannel.receiverNamespace, _status(id));
      case 'PING':
        send(message.destination, CastChannel.heartbeatNamespace, {
          'type': 'PONG',
        });
    }
  }

  Future<void> close() async {
    await _socket?.close();
    await _server.close();
  }
}

GoogleCastDevice _device() => GoogleCastDevice(
  deviceID: 'living-room',
  friendlyName: 'Living room',
  modelName: 'Chromecast Audio',
  statusText: null,
  deviceVersion: '',
  isOnLocalNetwork: true,
  category: 'cast',
  uniqueID: 'living-room',
  ipAddress: '127.0.0.1',
);

void main() {
  test('CastMessage survives encoding', () {
    const message = CastMessage(
      source: 'sender-rondo',
      destination: 'receiver-0',
      namespace: CastChannel.receiverNamespace,
      payload: '{"type":"GET_STATUS","title":"Café ✓"}',
    );
    final decoded = CastMessage.decode(message.encode())!;
    expect(decoded.source, message.source);
    expect(decoded.destination, message.destination);
    expect(decoded.namespace, message.namespace);
    expect(decoded.json?['title'], 'Café ✓');
  });

  test('reads the TXT fields of a receiver', () {
    expect(
      castTxtFields('id=abc\nfn=Kitchen speaker\nmd=Google Home\nbad'),
      {'id': 'abc', 'fn': 'Kitchen speaker', 'md': 'Google Home'},
    );
  });

  group('session and media client', () {
    late _FakeReceiver receiver;
    late DesktopCastSessions sessions;
    late DesktopCastClient client;

    setUp(() async {
      receiver = await _FakeReceiver.start();
      sessions = DesktopCastSessions(
        connect: (host, _) async {
          final socket = await Socket.connect(host, receiver.port);
          return CastChannel.over(socket)..open(CastChannel.platformReceiver);
        },
      );
      client = DesktopCastClient(sessions);
    });

    tearDown(() async {
      await sessions.endSession();
      await receiver.close();
    });

    Future<void> connect() async {
      final connected = sessions.currentSessionStream.firstWhere(
        (session) =>
            session?.connectionState == GoogleCastConnectState.connected,
      );
      expect(await sessions.startSessionWithDevice(_device()), isTrue);
      await connected.timeout(const Duration(seconds: 5));
    }

    test('launches the media receiver and reads the volume', () async {
      await connect();
      expect(receiver.launched, isTrue);
      expect(sessions.hasConnectedSession, isTrue);
      expect(sessions.transportId, 'transport-1');
      expect(sessions.currentSession?.currentDeviceVolume, 0.4);
      expect(sessions.currentSession?.device?.friendlyName, 'Living room');
      bool opened() => receiver.received.any(
        (m) => m.destination == 'transport-1' && m.json?['type'] == 'CONNECT',
      );
      for (var i = 0; i < 50 && !opened(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(
        receiver.received.where(
          (m) =>
              m.destination == 'transport-1' &&
              m.json?['type'] == 'CONNECT',
        ),
        isNotEmpty,
      );
    });

    test('loads a queue and reports the receiver status', () async {
      await connect();
      final load = receiver.next('QUEUE_LOAD');
      await client.queueLoadItems(
        [
          GoogleCastQueueItem(
            mediaInformation: GoogleCastMediaInformation(
              contentId: 'song-1',
              contentUrl: Uri.parse('https://music.example/stream?id=song-1'),
              contentType: 'audio/mpeg',
              streamType: CastMediaStreamType.buffered,
              duration: const Duration(seconds: 200),
              metadata: GoogleCastMusicMediaMetadata(
                title: 'First',
                artist: 'Band',
              ),
            ),
          ),
          GoogleCastQueueItem(
            mediaInformation: GoogleCastMediaInformation(
              contentId: 'song-2',
              contentType: 'audio/flac',
              streamType: CastMediaStreamType.buffered,
            ),
          ),
        ],
        options: GoogleCastQueueLoadOptions(
          startIndex: 1,
          playPosition: const Duration(seconds: 30),
        ),
      );
      final sent = (await load.timeout(const Duration(seconds: 5))).json!;
      final items = sent['items']! as List;
      expect(items, hasLength(2));
      expect(sent['startIndex'], 1);
      final media = (items[0] as Map)['media'] as Map;
      expect((media['metadata'] as Map)['title'], 'First');
      expect(media['duration'], 200);
      expect((items[1] as Map)['startTime'], 30);
      final status = client.statuses.first;
      final queue = client.queue.first;
      receiver.send('transport-1', CastChannel.mediaNamespace, {
        'type': 'MEDIA_STATUS',
        'requestId': sent['requestId'],
        'status': [
          {
            'mediaSessionId': 7,
            'playerState': 'PLAYING',
            'currentTime': 30.5,
            'currentItemId': 2,
            'media': {'contentId': 'song-2', 'duration': 180},
          },
        ],
      });
      final got = await status.timeout(const Duration(seconds: 5));
      expect(got.status, PlaybackStatus.playing);
      expect(got.itemId, 2);
      expect(got.contentId, 'song-2');
      expect(got.duration, const Duration(seconds: 180));
      // A new media session makes the client ask for the queue.
      final ids = await receiver
          .next('QUEUE_GET_ITEM_IDS')
          .timeout(const Duration(seconds: 5));
      receiver.send('transport-1', CastChannel.mediaNamespace, {
        'type': 'QUEUE_ITEM_IDS',
        'requestId': ids.json!['requestId'],
        'itemIds': [1, 2],
      });
      final items2 = await receiver
          .next('QUEUE_GET_ITEMS')
          .timeout(const Duration(seconds: 5));
      receiver.send('transport-1', CastChannel.mediaNamespace, {
        'type': 'QUEUE_ITEMS',
        'requestId': items2.json!['requestId'],
        'items': [
          {
            'itemId': 1,
            'media': {'contentId': 'song-1'},
          },
          {
            'itemId': 2,
            'media': {'contentId': 'song-2'},
          },
        ],
      });
      final entries = await queue.timeout(const Duration(seconds: 5));
      expect([for (final e in entries) e.itemId], [1, 2]);
      expect(entries.last.contentId, 'song-2');

      // Commands carry the media session.
      final pause = receiver.next('PAUSE');
      await client.pause();
      expect((await pause).json!['mediaSessionId'], 7);
      final jump = receiver.next('QUEUE_UPDATE');
      await client.queueJumpToItemWithId(1);
      expect((await jump).json!['currentItemId'], 1);
    });

    test('reports a failed load', () async {
      await connect();
      final failure = client.failures.first;
      final load = receiver.next('QUEUE_LOAD');
      await client.queueLoadItems([
        GoogleCastQueueItem(
          mediaInformation: GoogleCastMediaInformation(
            contentId: 'song-1',
            contentType: 'audio/mpeg',
            streamType: CastMediaStreamType.buffered,
          ),
        ),
      ]);
      final id = (await load).json!['requestId'];
      receiver.send('transport-1', CastChannel.mediaNamespace, {
        'type': 'LOAD_FAILED',
        'requestId': id,
        'detailedErrorCode': 104,
      });
      final got = await failure.timeout(const Duration(seconds: 5));
      expect(got.operation, 'QUEUE_LOAD');
      expect(got.code, 104);
    });

    test('drops the session when another app takes the receiver', () async {
      await connect();
      final lost = sessions.currentSessionStream.firstWhere(
        (session) =>
            session?.connectionState == GoogleCastConnectState.disconnected,
      );
      receiver
        ..launched = false
        ..send('receiver-0', CastChannel.receiverNamespace, {
          'type': 'RECEIVER_STATUS',
          'requestId': 0,
          'status': {
            'applications': [
              {'appId': 'OTHER', 'transportId': 'other'},
            ],
          },
        });
      await lost.timeout(const Duration(seconds: 5));
      expect(sessions.hasConnectedSession, isFalse);
    });

    test('a stopped receiver reads as stopped', () async {
      await connect();
      final status = client.statuses.first;
      receiver.send('transport-1', CastChannel.mediaNamespace, {
        'type': 'MEDIA_STATUS',
        'requestId': 0,
        'status': <Object>[],
      });
      expect(
        (await status.timeout(const Duration(seconds: 5))).status,
        PlaybackStatus.stopped,
      );
    });
  });
}
