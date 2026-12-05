import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/diagnostics/diagnostics.dart';

void main() {
  late List<String> printed;
  late DebugPrintCallback original;

  setUp(() {
    printed = [];
    original = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      if (message != null) printed.add(message);
    };
  });

  tearDown(() => debugPrint = original);

  test('- a breadcrumb goes through the debugPrint hook, not past it', () {
    const Diagnostics().trail('queue: Play accepted', category: 'upnp');

    expect(printed, ['[upnp] queue: Play accepted']);
  });

  test('- a capture goes through the same hook', () async {
    await const Diagnostics().capture(
      StateError('boom'),
      operation: 'upnp.queue.load',
    );

    expect(printed, ['[upnp.queue.load] Bad state: boom']);
  });
}
