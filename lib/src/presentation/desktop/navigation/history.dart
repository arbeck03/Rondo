import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

/// Back and forward through the visited pages, as in a browser. go_router has
/// no forward of its own.
class NavigationHistory extends ChangeNotifier {
  NavigationHistory(this._router) {
    _router.routerDelegate.addListener(_record);
    _record();
  }

  final GoRouter _router;
  final _entries = <String>[];
  var _index = -1;

  bool get canGoBack => _index > 0;
  bool get canGoForward => _index < _entries.length - 1;

  void back() {
    if (canGoBack) _go(_index - 1);
  }

  void forward() {
    if (canGoForward) _go(_index + 1);
  }

  void _go(int index) {
    _index = index;
    _router.go(_entries[index]);
    notifyListeners();
  }

  void _record() {
    final uri = _router.routerDelegate.currentConfiguration.uri.toString();
    if (uri.isEmpty || _index >= 0 && _entries[_index] == uri) return;
    _entries
      ..removeRange(_index + 1, _entries.length)
      ..add(uri);
    _index = _entries.length - 1;
    notifyListeners();
  }

  @override
  void dispose() {
    _router.routerDelegate.removeListener(_record);
    super.dispose();
  }
}
