import 'package:flutter/foundation.dart';

/// Where the session stands, for the router's redirect.
enum AuthGate {
  /// The saved session is still being restored.
  unknown,
  signedOut,

  /// Signed in, but no library chosen.
  noLibrary,
  ready;

  /// The path to send [location] to, or null to stay.
  String? redirect(String location, {required String start}) {
    const welcome = {'/', '/login', '/library'};
    return switch (this) {
      unknown => location == '/' ? null : '/',
      signedOut => location == '/login' ? null : '/login',
      noLibrary => location == '/library' ? null : '/library',
      ready => welcome.contains(location) ? start : null,
    };
  }
}

typedef AuthGateNotifier = ValueNotifier<AuthGate>;
