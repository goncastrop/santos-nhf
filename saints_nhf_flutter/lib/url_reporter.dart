import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Keeps the browser's address bar on the page being read.
///
/// The Navigator already announces the name of a route, but the shell is a
/// single route with five tabs, and the Navigator skips a name equal to the
/// last one it announced. This reports both: the topmost route with a name, or
/// the tab when there is none. Dialogs and screens without an address of their
/// own keep the one below.
class UrlReporter extends NavigatorObserver {
  UrlReporter({void Function(String path)? report})
    : _report = report ?? _reportToBrowser;

  final void Function(String path) _report;
  final _routes = <Route<dynamic>>[];
  String _home = '/';

  static void _reportToBrowser(String path) {
    if (!kIsWeb) return;
    SystemNavigator.routeInformationUpdated(uri: Uri.parse(path));
  }

  /// The address of the shell: its current tab.
  set home(String path) {
    if (path == _home) return;
    _home = path;
    _announce();
  }

  void _announce() {
    for (final route in _routes.reversed) {
      final name = route.settings.name;
      if (name != null && name != '/') return _report(name);
    }
    _report(_home);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.add(route);
    _announce();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
    _announce();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
    _announce();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final i = oldRoute == null ? -1 : _routes.indexOf(oldRoute);
    if (i >= 0) _routes.removeAt(i);
    if (newRoute != null) _routes.insert(i >= 0 ? i : _routes.length, newRoute);
    _announce();
  }
}

/// The one the app uses.
final urlReporter = UrlReporter();
