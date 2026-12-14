import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/desktop/system/desktop_settings.dart';
import 'package:jplayer/src/presentation/desktop/system/launch_at_login.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LaunchAtLogin on Linux', () {
    test('writes the autostart entry under the config folder', () {
      expect(
        LaunchAtLogin.linuxEntry('/home/a').path,
        '/home/a/.config/autostart/org.arbeck03.rondo.desktop',
      );
      expect(
        LaunchAtLogin.linuxEntry('/home/a', configHome: '/cfg').path,
        '/cfg/autostart/org.arbeck03.rondo.desktop',
      );
    });

    test('quotes the program and adds --minimised when asked', () {
      final entry = LaunchAtLogin.linuxDesktopEntry(
        '/opt/Rondo App/rondo',
        minimised: true,
      );
      expect(entry, contains('Exec="/opt/Rondo App/rondo" --minimised'));
      expect(entry, startsWith('[Desktop Entry]'));
      expect(
        LaunchAtLogin.linuxDesktopEntry('/x/rondo'),
        contains('Exec="/x/rondo"\n'),
      );
    });
  });

  group('DesktopSettings', () {
    test('defaults follow the board', () async {
      SharedPreferences.setMockInitialValues({});
      final settings = DesktopSettings.read(
        await SharedPreferences.getInstance(),
      );
      expect(settings.closeAction, CloseAction.tray);
      expect(settings.miniOnTop, isTrue);
      expect(settings.systemControls, isTrue);
      expect(settings.notifySongChange, isFalse);
      expect(settings.launchAtLogin, isFalse);
    });

    test('changes are saved and read back', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final notifier = DesktopSettingsNotifier(prefs);
      await notifier.setCloseAction(CloseAction.quit);
      await notifier.setNotifySongChange(value: true);
      await notifier.setTitleBar(LinuxTitleBar.system);
      final again = DesktopSettings.read(prefs);
      expect(again.closeAction, CloseAction.quit);
      expect(again.notifySongChange, isTrue);
      expect(again.titleBar, LinuxTitleBar.system);
      expect(notifier.state.closeAction, CloseAction.quit);
    });
  });
}
