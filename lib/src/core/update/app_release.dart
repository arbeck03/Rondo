import 'package:flutter/foundation.dart';

/// A version of the app announced on the downloads host (`update.json`).
/// `AppUpdate.kt` reads the same file in the background.
@immutable
class AppRelease {
  const AppRelease({
    required this.id,
    required this.version,
    required this.versionCode,
    required this.url,
    required this.sha256,
    required this.size,
    this.notes = const [],
  });

  /// Reads the announcement found at [source]. The APK must be on the same
  /// host, so `file` is a name, not an address.
  factory AppRelease.fromJson(
    Map<String, dynamic> json, {
    required Uri source,
  }) {
    final file = json['file'] as String;
    if (!RegExp(r'^[\w.-]+\.apk$').hasMatch(file)) {
      throw FormatException('Not an APK name', file);
    }
    return AppRelease(
      id: json['id'] as String,
      version: json['version'] as String,
      versionCode: json['versionCode'] as int,
      url: source.resolve(file),
      sha256: (json['sha256'] as String).toLowerCase(),
      size: json['size'] as int,
      notes: [...?(json['notes'] as List<dynamic>?)?.cast<String>()],
    );
  }

  /// Names this announcement; announcing a version again gives a new one.
  final String id;
  final String version;
  final int versionCode;
  final Uri url;
  final String sha256;

  /// Bytes to download.
  final int size;
  final List<String> notes;

  String get sizeLabel => '${(size / 1e6).round()} MB';
}
