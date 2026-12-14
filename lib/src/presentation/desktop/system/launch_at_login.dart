import 'dart:io';

import 'package:flutter/foundation.dart';

/// Opens Rondo when the user signs in, the way each system expects: an
/// autostart entry on Linux, the Run key on Windows, a launch agent on the
/// Mac. Minimised adds `--minimised`, which starts Rondo in the tray.
abstract final class LaunchAtLogin {
  static const _id = 'org.arbeck03.rondo';

  /// Flatpak apps can't write the host's autostart folder.
  static bool get supported =>
      (Platform.isLinux && !Platform.environment.containsKey('FLATPAK_ID')) ||
      Platform.isWindows ||
      Platform.isMacOS;

  static String get _executable =>
      Platform.environment['APPIMAGE'] ?? Platform.resolvedExecutable;

  static Future<void> set({required bool on, bool minimised = false}) async {
    try {
      if (Platform.isLinux) return await _linux(on, minimised);
      if (Platform.isWindows) return await _windows(on, minimised);
      if (Platform.isMacOS) return await _mac(on, minimised);
    } on Object catch (error) {
      debugPrint('[Login] could not change launch at login: $error');
    }
  }

  @visibleForTesting
  static File linuxEntry(String home, {String? configHome}) => File(
    '${configHome ?? '$home/.config'}/autostart/$_id.desktop',
  );

  @visibleForTesting
  static String linuxDesktopEntry(
    String executable, {
    bool minimised = false,
  }) => [
    '[Desktop Entry]',
    'Type=Application',
    'Name=Rondo',
    'Exec="$executable"${minimised ? ' --minimised' : ''}',
    'Icon=$_id',
    'X-GNOME-Autostart-enabled=true',
    '',
  ].join('\n');

  static Future<void> _linux(bool on, bool minimised) async {
    final env = Platform.environment;
    final file = linuxEntry(
      env['HOME'] ?? '',
      configHome: env['XDG_CONFIG_HOME'],
    );
    if (!on) {
      if (file.existsSync()) await file.delete();
      return;
    }
    await file.parent.create(recursive: true);
    await file.writeAsString(
      linuxDesktopEntry(_executable, minimised: minimised),
    );
  }

  static Future<void> _windows(bool on, bool minimised) async {
    const key = r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run';
    final result = on
        ? await Process.run('reg', [
            'add',
            key,
            '/v',
            'Rondo',
            '/t',
            'REG_SZ',
            '/d',
            '"$_executable"${minimised ? ' --minimised' : ''}',
            '/f',
          ])
        : await Process.run('reg', ['delete', key, '/v', 'Rondo', '/f']);
    if (result.exitCode != 0 && on) {
      debugPrint('[Login] reg add failed: ${result.stderr}');
    }
  }

  static Future<void> _mac(bool on, bool minimised) async {
    final home = Platform.environment['HOME'] ?? '';
    final file = File('$home/Library/LaunchAgents/$_id.plist');
    if (!on) {
      if (file.existsSync()) await file.delete();
      return;
    }
    // The executable sits in Rondo.app/Contents/MacOS; open the bundle so
    // macOS treats it as the app.
    final bundle = _executable.split('/Contents/MacOS/').first;
    await file.parent.create(recursive: true);
    await file.writeAsString('''
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>$_id</string>
  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/open</string>
    <string>$bundle</string>${minimised ? '''
    <string>--args</string>
    <string>--minimised</string>''' : ''}
  </array>
  <key>RunAtLoad</key>
  <true/>
</dict>
</plist>
''');
  }
}
