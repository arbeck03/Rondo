import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/letters/letters_platform.dart';
import 'package:jplayer/src/core/update/app_update.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A message to one listener, kept on the downloads host.
@immutable
class Letter {
  const Letter({
    required this.id,
    required this.title,
    required this.text,
    this.overline,
    this.clip,
  });

  /// Names this sending; sending a letter again gives a new one.
  final String id;
  final String title;
  final String text;
  final String? overline;

  /// A short silent video, shown in a loop below the text.
  final Uri? clip;
}

/// Who a letter can be for: a user of a server.
@immutable
class LetterAddress {
  LetterAddress({required String host, required String user})
    : host = host.trim().toLowerCase(),
      user = user.trim().toLowerCase();

  /// Everybody who uses the server at [host].
  LetterAddress.everyone(String host) : this(host: host, user: '*');

  final String host;
  final String user;

  /// The entry of this listener in the index. The phone reads the whole
  /// index and looks for it here, so nobody is told who is asking.
  String get slot => _hash('rondo-letter|slot|$host|$user');

  /// The letter's file name, which the index does not give away.
  String file(String id) => _hash('rondo-letter|file|$host|$user|$id');

  static String _hash(String of) => sha256.convert(utf8.encode(of)).toString();

  @override
  bool operator ==(Object other) =>
      other is LetterAddress && other.host == host && other.user == user;

  @override
  int get hashCode => Object.hash(host, user);
}

/// Looks for letters next to the update announcement. `Letters.kt` reads the
/// same index in the background and notifies.
class Letters {
  Letters({
    String url = appUpdateUrl,
    Dio? dio,
    LettersPlatform? platform,
    DateTime Function() now = DateTime.now,
  }) : _index = url.isEmpty ? null : Uri.parse(url).resolve('letters.json'),
       _dio = dio ?? Dio(),
       platform = platform ?? LettersPlatform(),
       _now = now;

  static const shownKey = 'letters.shown_ids';

  final Uri? _index;
  final Dio _dio;
  final LettersPlatform platform;
  final DateTime Function() _now;

  /// A letter is open or being fetched.
  bool busy = false;

  bool get enabled => _index != null && platform.supported;

  /// Lets Android look for letters to [addresses]; none stops that.
  Future<void> watch(Iterable<LetterAddress> addresses) async {
    if (!enabled) return;
    final slots = [for (final address in addresses) address.slot];
    await platform.watch(slots.isEmpty ? null : _index, slots);
  }

  /// The letter that is due for one of [addresses] and was not shown yet,
  /// or was with [again]. Throws when the host can't be reached.
  Future<Letter?> due(
    Iterable<LetterAddress> addresses, {
    bool again = false,
  }) async {
    if (!enabled || addresses.isEmpty) return null;
    final index = await _json(_index!);
    if (index == null) return null;
    final prefs = await SharedPreferences.getInstance();
    final shown = prefs.getStringList(shownKey) ?? const [];
    for (final address in addresses) {
      final entry = index[address.slot];
      if (entry is! Map<String, dynamic>) continue;
      final id = entry['id'] as String;
      if (shown.contains(id) && !again) continue;
      if (today(_now()).compareTo(entry['from'] as String) < 0) continue;
      final source = _index.resolve('letters/${address.file(id)}.json');
      final json = await _json(source);
      if (json == null) continue;
      final clip = json['clip'] as String?;
      return Letter(
        id: id,
        title: json['title'] as String,
        text: json['text'] as String,
        overline: json['overline'] as String?,
        // A name, not an address: always on the same host.
        clip: clip != null && RegExp(r'^[\w-]+\.mp4$').hasMatch(clip)
            ? source.resolve(clip)
            : null,
      );
    }
    return null;
  }

  /// The letter is on screen: it doesn't open by itself again.
  Future<void> shown(Letter letter) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(shownKey, [
      ...?prefs.getStringList(shownKey)?.where((id) => id != letter.id),
      letter.id,
    ]);
    await platform.seen(letter.id);
  }

  /// The date on the phone as `2026-12-31`, which sorts as text.
  static String today(DateTime now) =>
      '${now.year}-${'${now.month}'.padLeft(2, '0')}-'
      '${'${now.day}'.padLeft(2, '0')}';

  Future<Map<String, dynamic>?> _json(Uri uri) async {
    final response = await _dio.getUri<String>(
      uri,
      options: Options(
        responseType: ResponseType.plain,
        headers: {'Cache-Control': 'no-cache'},
        sendTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        // 404: no letters.
        validateStatus: (status) => status == 200 || status == 404,
      ),
    );
    return response.statusCode == 404
        ? null
        : jsonDecode(response.data!) as Map<String, dynamic>;
  }
}

final lettersProvider = Provider<Letters>((ref) => Letters());
