import 'dart:async';

import 'package:flutter/material.dart';

/// A [ScaffoldMessenger] that shows its messages at the top of the screen,
/// over whatever is open. Everything that asks for a `SnackBar` below it gets
/// one here. The returned controller is inert.
class TopMessenger extends ScaffoldMessenger {
  const TopMessenger({required super.child, super.key});

  @override
  ScaffoldMessengerState createState() => _TopMessengerState();
}

class _TopMessengerState extends ScaffoldMessengerState {
  SnackBar? _message;
  Timer? _timer;
  var _serial = 0;

  @override
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSnackBar(
    SnackBar snackBar, {
    AnimationStyle? snackBarAnimationStyle,
  }) {
    _timer?.cancel();
    _timer = Timer(snackBar.duration, _dismiss);
    setState(() {
      _message = snackBar;
      _serial++;
    });
    return _Inert();
  }

  void _dismiss() {
    _timer?.cancel();
    if (mounted && _message != null) setState(() => _message = null);
  }

  @override
  void hideCurrentSnackBar({
    SnackBarClosedReason reason = SnackBarClosedReason.hide,
  }) => _dismiss();

  @override
  void removeCurrentSnackBar({
    SnackBarClosedReason reason = SnackBarClosedReason.remove,
  }) => _dismiss();

  @override
  void clearSnackBars() => _dismiss();

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final message = _message;
    final theme = Theme.of(context);
    final style = theme.snackBarTheme;
    final action = message?.action;
    return Stack(
      textDirection: TextDirection.ltr,
      children: [
        Positioned.fill(child: super.build(context)),
        if (message != null)
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            left: 12,
            right: 12,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Dismissible(
                  key: ValueKey(_serial),
                  direction: DismissDirection.up,
                  onDismissed: (_) => _dismiss(),
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    child: Material(
                      color:
                          style.backgroundColor ??
                          theme.colorScheme.inverseSurface,
                      shape: style.shape,
                      elevation: 6,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          4,
                          action == null ? 16 : 4,
                          4,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: DefaultTextStyle(
                                  style:
                                      style.contentTextStyle ??
                                      theme.textTheme.bodyMedium!.copyWith(
                                        color:
                                            theme.colorScheme.onInverseSurface,
                                      ),
                                  child: message.content,
                                ),
                              ),
                            ),
                            if (action != null)
                              TextButton(
                                style: TextButton.styleFrom(
                                  foregroundColor: style.actionTextColor,
                                ),
                                onPressed: () {
                                  _dismiss();
                                  action.onPressed();
                                },
                                child: Text(action.label),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Inert
    implements ScaffoldFeatureController<SnackBar, SnackBarClosedReason> {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
