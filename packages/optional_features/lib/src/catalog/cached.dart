import 'dart:convert';

import 'package:optional_features/src/catalog/cache.dart';

/// Reads and writes one catalogue source's JSON in a [CatalogCacheStore].
///
/// The cache is an optimisation: a failed read loads again, a failed write is
/// ignored, and an entry in an older format is treated as missing.
class CatalogCacheAccess {
  CatalogCacheAccess(this.sourceId, this.store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final String sourceId;
  final CatalogCacheStore? store;
  final DateTime Function() _clock;

  Future<List<T>> list<T>(
    String key,
    Duration ttl,
    T Function(Map<String, dynamic>) decode,
    Map<String, Object?> Function(T) encode,
    Future<List<T>> Function() load,
  ) async {
    final cached = await _read(key);
    if (cached is List) {
      try {
        return [
          for (final item in cached) decode(item as Map<String, dynamic>),
        ];
      } on Object {
        // A cache entry from an older format: load it again.
      }
    }
    final value = await load();
    await _write(key, [for (final item in value) encode(item)], ttl);
    return value;
  }

  /// The list kept under [key], however old, and whether it is younger than
  /// [ttl]; null without one. For a list written with a longer life than it
  /// is fresh.
  Future<({List<T> items, bool fresh})?> saved<T>(
    String key,
    Duration ttl,
    T Function(Map<String, dynamic>) decode,
  ) async {
    try {
      final entry = await store?.read(sourceId, key);
      if (entry == null || !entry.expires.isAfter(_clock())) return null;
      final items = jsonDecode(entry.json) as List;
      return (
        items: [for (final item in items) decode(item as Map<String, dynamic>)],
        fresh: entry.fetchedAt.add(ttl).isAfter(_clock()),
      );
    } on Object {
      return null;
    }
  }

  /// Keeps [items] under [key] for [life].
  Future<void> keep<T>(
    String key,
    List<T> items,
    Map<String, Object?> Function(T) encode,
    Duration life,
  ) => _write(key, [for (final item in items) encode(item)], life);

  Future<T?> one<T>(
    String key,
    Duration ttl,
    T Function(Map<String, dynamic>) decode,
    Map<String, Object?> Function(T) encode,
    Future<T?> Function() load,
  ) async {
    final cached = await _read(key);
    if (cached is Map<String, dynamic>) {
      try {
        return decode(cached);
      } on Object {
        // A cache entry from an older format: load it again.
      }
    }
    final value = await load();
    if (value != null) await _write(key, encode(value), ttl);
    return value;
  }

  /// A cached string, such as a resolved id; `''` stands for "no match".
  Future<String?> text(
    String key,
    Duration ttl,
    Future<String?> Function() load, {
    Duration? missTtl,
  }) async {
    final cached = await _read(key);
    if (cached is String) return cached.isEmpty ? null : cached;
    final value = await load();
    await _write(key, value ?? '', value == null ? (missTtl ?? ttl) : ttl);
    return value;
  }

  Future<Object?> _read(String key) async {
    final store = this.store;
    if (store == null) return null;
    try {
      final entry = await store.read(sourceId, key);
      if (entry == null || !entry.expires.isAfter(_clock())) return null;
      return jsonDecode(entry.json);
    } on Object {
      return null;
    }
  }

  Future<void> _write(String key, Object value, Duration ttl) async {
    final store = this.store;
    if (store == null) return;
    try {
      await store.write(
        sourceId,
        key,
        jsonEncode(value),
        expires: _clock().add(ttl),
      );
    } on Object {
      // The cache is an optimisation; a failed write must not fail the call.
    }
  }
}
