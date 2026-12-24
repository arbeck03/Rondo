import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// What the keyboard can do from anywhere in the window.
enum DeskAction {
  playPause(typingSafe: false),
  previous(typingSafe: false),
  next(typingSafe: false),
  volumeUp(typingSafe: false),
  volumeDown(typingSafe: false),
  search,
  lyrics,
  queue,
  stage,

  /// Escape in Stage view; not shown in Settings › Desktop.
  leaveStage,
  mini,
  home,
  browse,
  favourites,
  downloads,
  stats,
  settings,
  newPlaylist,
  larger,
  smaller,
  usualSize,
  back,
  forward;

  const DeskAction({this.typingSafe = true});

  /// Whether it may fire while a text field has focus. The others would take
  /// keys the field needs.
  final bool typingSafe;
}

/// The bindings of Settings › Desktop; on Windows and Linux Ctrl stands in
/// for ⌘.
Map<DeskAction, SingleActivator> defaultShortcuts({required bool mac}) {
  SingleActivator cmd(LogicalKeyboardKey key, {bool shift = false}) =>
      SingleActivator(key, meta: mac, control: !mac, shift: shift);
  return {
    DeskAction.playPause: const SingleActivator(LogicalKeyboardKey.space),
    DeskAction.previous: cmd(LogicalKeyboardKey.arrowLeft),
    DeskAction.next: cmd(LogicalKeyboardKey.arrowRight),
    DeskAction.volumeUp: cmd(LogicalKeyboardKey.arrowUp),
    DeskAction.volumeDown: cmd(LogicalKeyboardKey.arrowDown),
    DeskAction.search: cmd(LogicalKeyboardKey.keyK),
    DeskAction.lyrics: cmd(LogicalKeyboardKey.keyL),
    DeskAction.queue: cmd(LogicalKeyboardKey.keyJ),
    DeskAction.stage: cmd(LogicalKeyboardKey.keyF, shift: true),
    DeskAction.mini: cmd(LogicalKeyboardKey.keyM, shift: true),
    DeskAction.leaveStage: const SingleActivator(LogicalKeyboardKey.escape),
    DeskAction.home: cmd(LogicalKeyboardKey.digit1),
    DeskAction.browse: cmd(LogicalKeyboardKey.digit2),
    DeskAction.favourites: cmd(LogicalKeyboardKey.digit3),
    DeskAction.downloads: cmd(LogicalKeyboardKey.digit4),
    DeskAction.stats: cmd(LogicalKeyboardKey.digit5),
    DeskAction.settings: cmd(LogicalKeyboardKey.comma),
    DeskAction.newPlaylist: cmd(LogicalKeyboardKey.keyN),
    DeskAction.larger: cmd(LogicalKeyboardKey.add),
    DeskAction.smaller: cmd(LogicalKeyboardKey.minus),
    DeskAction.usualSize: cmd(LogicalKeyboardKey.digit0),
    DeskAction.back: const SingleActivator(
      LogicalKeyboardKey.arrowLeft,
      alt: true,
    ),
    DeskAction.forward: const SingleActivator(
      LogicalKeyboardKey.arrowRight,
      alt: true,
    ),
  };
}

/// Other keys that do the same: where + sits differs between keyboards.
List<(DeskAction, SingleActivator)> extraShortcuts({required bool mac}) {
  SingleActivator cmd(LogicalKeyboardKey key, {bool shift = false}) =>
      SingleActivator(key, meta: mac, control: !mac, shift: shift);
  return [
    (DeskAction.larger, cmd(LogicalKeyboardKey.add, shift: true)),
    (DeskAction.larger, cmd(LogicalKeyboardKey.equal)),
    (DeskAction.larger, cmd(LogicalKeyboardKey.equal, shift: true)),
    (DeskAction.larger, cmd(LogicalKeyboardKey.numpadAdd)),
    (DeskAction.smaller, cmd(LogicalKeyboardKey.numpadSubtract)),
    (DeskAction.usualSize, cmd(LogicalKeyboardKey.numpad0)),
  ];
}

bool get isMacKeyboard => defaultTargetPlatform == TargetPlatform.macOS;

/// Runs [handlers] for the bound keys pressed anywhere below.
///
/// When the focused control goes away (a page change, a closed menu), Flutter
/// hands the focus to the route's scope, which sits above this widget, and the
/// keys would no longer reach it. So the focus is taken back whenever it lands
/// on one of this widget's ancestors.
class DeskShortcuts extends StatefulWidget {
  const DeskShortcuts({
    required this.bindings,
    required this.handlers,
    required this.child,
    super.key,
  });

  final Map<DeskAction, SingleActivator> bindings;
  final Map<DeskAction, VoidCallback> handlers;
  final Widget child;

  @override
  State<DeskShortcuts> createState() => _DeskShortcutsState();
}

class _DeskShortcutsState extends State<DeskShortcuts> {
  final _node = FocusNode(debugLabel: 'DeskShortcuts', skipTraversal: true);
  var _reclaimQueued = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocusChange);
    _node.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_reclaimQueued || !_lostAbove) return;
    _reclaimQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _reclaimQueued = false;
      if (mounted && _lostAbove) _node.requestFocus();
    });
  }

  /// The focus sits on a scope above this widget, so nothing below has it.
  bool get _lostAbove {
    final primary = FocusManager.instance.primaryFocus;
    if (primary == null || primary == _node || _node.context == null) {
      return false;
    }
    return _node.ancestors.contains(primary);
  }

  static bool get _typing {
    final context = FocusManager.instance.primaryFocus?.context;
    return context != null &&
        context.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    for (final (action, activator) in [
      for (final MapEntry(:key, :value) in widget.bindings.entries)
        (key, value),
      ...extraShortcuts(mac: isMacKeyboard),
    ]) {
      if (!activator.accepts(event, HardwareKeyboard.instance)) continue;
      final handler = widget.handlers[action];
      if (handler == null || !action.typingSafe && _typing) {
        return KeyEventResult.ignored;
      }
      handler();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _node,
    autofocus: true,
    onKeyEvent: _onKey,
    child: widget.child,
  );
}
