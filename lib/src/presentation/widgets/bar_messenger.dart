import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/design/navigation.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';

/// A [ScaffoldMessenger] that shows its messages right above the bar (or the
/// keyboard), one at a time, over whatever is open. Everything that asks for a `SnackBar` below it gets
/// one here. The returned controller is inert.
class BarMessenger extends ScaffoldMessenger {
  const BarMessenger({required super.child, super.key});

  @override
  ScaffoldMessengerState createState() => _BarMessengerState();
}

class _BarMessengerState extends ScaffoldMessengerState {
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
    final action = message?.action;
    final p = AppPalette.from(context);
    return Stack(
      textDirection: TextDirection.ltr,
      children: [
        Positioned.fill(child: super.build(context)),
        if (message != null)
          ValueListenableBuilder(
            valueListenable: rondoBarExtent,
            builder: (context, bar, child) => Positioned(
              bottom:
                  max(
                    max(bar, MediaQuery.viewPaddingOf(context).bottom + 12),
                    MediaQuery.viewInsetsOf(context).bottom,
                  ) +
                  10,
              left: 16,
              right: 16,
              child: child!,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Dismissible(
                  key: ValueKey(_serial),
                  direction: DismissDirection.down,
                  onDismissed: (_) => _dismiss(),
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    child: Material(
                      color: p.text,
                      borderRadius: BorderRadius.circular(26),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 52),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            18,
                            2,
                            action == null ? 18 : 8,
                            2,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: DefaultTextStyle.merge(
                                    style: RondoText.button.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: p.background,
                                    ),
                                    child: message.content,
                                  ),
                                ),
                              ),
                              if (action != null)
                                TextButton(
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(48, 48),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    foregroundColor: p.background,
                                    textStyle: RondoText.button.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontFamily: Theme.of(
                                        context,
                                      ).textTheme.labelLarge?.fontFamily,
                                    ),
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
