import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

/// One message of the Cast v2 protocol: a JSON payload on a namespace,
/// between a sender and a receiver id.
@immutable
class CastMessage {
  const CastMessage({
    required this.source,
    required this.destination,
    required this.namespace,
    required this.payload,
  });

  final String source;
  final String destination;
  final String namespace;
  final String payload;

  Map<String, dynamic>? get json {
    try {
      final decoded = jsonDecode(payload);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  /// The protobuf `CastMessage` (protocol 0, string payload).
  Uint8List encode() {
    final out = BytesBuilder()
      ..add(const [0x08, 0x00]); // protocol_version = CASTV2_1_0
    void text(int field, String value) {
      final bytes = utf8.encode(value);
      out
        ..addByte(field << 3 | 2)
        ..add(_varint(bytes.length))
        ..add(bytes);
    }

    text(2, source);
    text(3, destination);
    text(4, namespace);
    out.add(const [0x28, 0x00]); // payload_type = STRING
    text(6, payload);
    return out.toBytes();
  }

  static CastMessage? decode(Uint8List bytes) {
    final strings = <int, String>{};
    var i = 0;
    int readVarint() {
      var result = 0;
      var shift = 0;
      while (i < bytes.length) {
        final byte = bytes[i++];
        result |= (byte & 0x7f) << shift;
        if (byte & 0x80 == 0) return result;
        shift += 7;
      }
      throw const FormatException('truncated varint');
    }

    try {
      while (i < bytes.length) {
        final tag = readVarint();
        final field = tag >> 3;
        switch (tag & 7) {
          case 0:
            readVarint();
          case 2:
            final length = readVarint();
            if (i + length > bytes.length) return null;
            if (field != 7) {
              strings[field] = utf8.decode(
                bytes.sublist(i, i + length),
                allowMalformed: true,
              );
            }
            i += length;
          default:
            return null;
        }
      }
    } on FormatException {
      return null;
    }
    return CastMessage(
      source: strings[2] ?? '',
      destination: strings[3] ?? '',
      namespace: strings[4] ?? '',
      payload: strings[6] ?? '',
    );
  }

  static List<int> _varint(int value) {
    final out = <int>[];
    var v = value;
    while (v >= 0x80) {
      out.add(v & 0x7f | 0x80);
      v >>= 7;
    }
    out.add(v);
    return out;
  }
}

/// A Cast v2 connection to a receiver: TLS on port 8009 (the receiver's
/// certificate is self-signed, as on every Cast device), length-prefixed
/// protobuf frames, and a heartbeat.
class CastChannel {
  CastChannel._(this._socket) {
    _subscription = _socket.listen(
      _onData,
      onDone: _onClosed,
      onError: (Object _) => _onClosed(),
      cancelOnError: true,
    );
    _heartbeat = Timer.periodic(const Duration(seconds: 5), (_) {
      send(platformReceiver, heartbeatNamespace, const {'type': 'PING'});
      if (DateTime.now().difference(_lastHeard) > const Duration(seconds: 20)) {
        unawaited(close());
      }
    });
  }

  /// A channel over [socket] without TLS, for tests.
  @visibleForTesting
  factory CastChannel.over(Socket socket) => CastChannel._(socket);

  static const sender = 'sender-rondo';
  static const platformReceiver = 'receiver-0';
  static const connectionNamespace = 'urn:x-cast:com.google.cast.tp.connection';
  static const heartbeatNamespace = 'urn:x-cast:com.google.cast.tp.heartbeat';
  static const receiverNamespace = 'urn:x-cast:com.google.cast.receiver';
  static const mediaNamespace = 'urn:x-cast:com.google.cast.media';

  static Future<CastChannel> connect(
    String host,
    int port, {
    Duration timeout = const Duration(seconds: 8),
  }) async {
    final socket = await SecureSocket.connect(
      host,
      port,
      timeout: timeout,
      onBadCertificate: (_) => true,
    );
    final channel = CastChannel._(socket)..open(platformReceiver);
    return channel;
  }

  final Socket _socket;
  late final StreamSubscription<Uint8List> _subscription;
  late final Timer _heartbeat;
  final _messages = StreamController<CastMessage>.broadcast();
  final _pending = <int, Completer<Map<String, dynamic>>>{};
  final _buffer = BytesBuilder();
  final _opened = <String>{};
  var _nextRequest = 1;
  var _closed = false;
  DateTime _lastHeard = DateTime.now();

  /// Messages from the receiver, heartbeats left out.
  Stream<CastMessage> get messages => _messages.stream;

  bool get isClosed => _closed;

  /// Opens a virtual connection to [destination] (the platform or an app's
  /// transport id) so it accepts messages.
  void open(String destination) {
    if (!_opened.add(destination)) return;
    send(destination, connectionNamespace, const {'type': 'CONNECT'});
  }

  void send(String destination, String namespace, Map<String, Object?> body) {
    if (_closed) return;
    final bytes = CastMessage(
      source: sender,
      destination: destination,
      namespace: namespace,
      payload: jsonEncode(body),
    ).encode();
    final length = ByteData(4)..setUint32(0, bytes.length);
    _socket
      ..add(length.buffer.asUint8List())
      ..add(bytes);
  }

  /// Sends [body] with a request id and waits for the reply carrying it.
  Future<Map<String, dynamic>> request(
    String destination,
    String namespace,
    Map<String, Object?> body, {
    Duration timeout = const Duration(seconds: 10),
  }) {
    final id = _nextRequest++;
    final reply = Completer<Map<String, dynamic>>();
    _pending[id] = reply;
    send(destination, namespace, {...body, 'requestId': id});
    return reply.future.timeout(
      timeout,
      onTimeout: () {
        _pending.remove(id);
        throw TimeoutException('${body['type']} got no reply', timeout);
      },
    );
  }

  void _onData(Uint8List data) {
    _lastHeard = DateTime.now();
    _buffer.add(data);
    var bytes = _buffer.takeBytes();
    var offset = 0;
    while (bytes.length - offset >= 4) {
      final length = ByteData.sublistView(
        bytes,
        offset,
        offset + 4,
      ).getUint32(0);
      if (bytes.length - offset - 4 < length) break;
      final frame = Uint8List.sublistView(
        bytes,
        offset + 4,
        offset + 4 + length,
      );
      offset += 4 + length;
      final message = CastMessage.decode(frame);
      if (message != null) _onMessage(message);
    }
    if (offset < bytes.length) {
      bytes = Uint8List.sublistView(bytes, offset);
      _buffer.add(bytes);
    }
  }

  void _onMessage(CastMessage message) {
    final body = message.json;
    if (body == null) return;
    switch (message.namespace) {
      case heartbeatNamespace:
        if (body['type'] == 'PING') {
          send(message.source, heartbeatNamespace, const {'type': 'PONG'});
        }
        return;
      case connectionNamespace:
        if (body['type'] == 'CLOSE') _opened.remove(message.source);
    }
    final id = (body['requestId'] as num?)?.toInt();
    final reply = id == null ? null : _pending.remove(id);
    if (reply != null && !reply.isCompleted) reply.complete(body);
    _messages.add(message);
  }

  void _onClosed() {
    if (_closed) return;
    _closed = true;
    _heartbeat.cancel();
    for (final reply in _pending.values) {
      if (!reply.isCompleted) {
        reply.completeError(const SocketException('Cast connection closed'));
      }
    }
    _pending.clear();
    unawaited(_messages.close());
  }

  Future<void> close() async {
    if (_closed) return;
    for (final destination in _opened.toList()) {
      send(destination, connectionNamespace, const {'type': 'CLOSE'});
    }
    _onClosed();
    await _subscription.cancel();
    try {
      await _socket.close();
    } on Object {
      // Already gone.
    }
  }
}
