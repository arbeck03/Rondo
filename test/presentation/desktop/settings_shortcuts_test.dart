import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/presentation/desktop/navigation/shortcuts.dart';
import 'package:jplayer/src/presentation/desktop/pages/settings/desktop_section.dart';

void main() {
  test('Windows and Linux show Ctrl where the Mac shows ⌘', () {
    final pc = defaultShortcuts(mac: false);
    final mac = defaultShortcuts(mac: true);
    expect(shortcutKeys(pc[DeskAction.search]!, mac: false), ['Ctrl', 'K']);
    expect(shortcutKeys(mac[DeskAction.search]!, mac: true), ['⌘', 'K']);
    expect(shortcutKeys(pc[DeskAction.stage]!, mac: false), [
      'Ctrl',
      'Shift',
      'F',
    ]);
    expect(shortcutKeys(mac[DeskAction.stage]!, mac: true), ['⌘', '⇧', 'F']);
  });

  test('named keys read as on the board', () {
    expect(
      shortcutKeys(const SingleActivator(LogicalKeyboardKey.space), mac: true),
      ['Space'],
    );
    final pc = defaultShortcuts(mac: false);
    expect(shortcutKeys(pc[DeskAction.next]!, mac: false), ['Ctrl', '→']);
    expect(shortcutKeys(pc[DeskAction.settings]!, mac: false), ['Ctrl', ',']);
  });
}
