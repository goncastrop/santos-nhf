import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'credits.dart';
import 'notifications.dart';
import 'routes.dart';
import 'screens/home_shell.dart';
import 'state/app_state.dart';
import 'state/live_state.dart';
import 'theme.dart';
import 'url_reporter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Addresses like /santos/<slug>, without the #. Nothing outside the web.
  usePathUrlStrategy();
  await initializeClient();
  runApp(const SantosApp());
}

class SantosApp extends StatefulWidget {
  const SantosApp({super.key});

  @override
  State<SantosApp> createState() => _SantosAppState();
}

class _SantosAppState extends State<SantosApp> with WidgetsBindingObserver {
  final _state = AppState();
  final _live = LiveState();

  /// The game whose physical prize was already fetched.
  int? _prizeGameId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _live.addListener(_onLiveChanged);
  }

  /// An address typed while the app is open. Registered before MaterialApp, so
  /// it takes the address before the Navigator, which would stack a second
  /// shell for a tab.
  @override
  Future<bool> didPushRouteInformation(RouteInformation info) async {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return false;
    final location = AppLocation.parse(info.uri.toString());
    navigator.popUntil((route) => route.isFirst);
    location.showTab();
    if (location.route case final route?) unawaited(navigator.push(route));
    return true;
  }

  /// A physical prize just won: fetches it, so Hoy and Perfil offer to claim
  /// it without waiting for a reload.
  void _onLiveChanged() {
    final view = _live.view;
    if (view?.me?.wonPhysicalPrize == null || view!.gameId == _prizeGameId) {
      return;
    }
    _prizeGameId = view.gameId;
    unawaited(_state.refreshPrizes());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _live.removeListener(_onLiveChanged);
    _state.dispose();
    _live.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _state,
      child: LiveStateScope(
        state: _live,
        child: MaterialApp(
          title: 'Santos NHF',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          // Serverpod's sign-in screen, and other packages not migrated yet,
          // still read the theme of `package:flutter/material.dart`, a
          // different type since Flutter 3.50. The bridge hands them ours.
          // Drop it once they import material_ui.
          builder: (context, child) =>
              // ignore: deprecated_member_use
              MaterialUiCompatibilityBridge(child: child!),
          // Let the mouse drag lists too, so pull-to-refresh works on web and
          // desktop, not only on touch screens.
          scrollBehavior: const MaterialScrollBehavior().copyWith(
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
              PointerDeviceKind.stylus,
            },
          ),
          navigatorKey: navigatorKey,
          navigatorObservers: [urlReporter],
          // Required next to onGenerateInitialRoutes. Nothing pushes by name:
          // the first screen and typed addresses go through AppLocation.
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => const _AuthGate()),
          onGenerateInitialRoutes: (initial) {
            final location = AppLocation.parse(initial)..showTab();
            return [
              MaterialPageRoute<void>(builder: (_) => const _AuthGate()),
              ?location.route,
            ];
          },
        ),
      ),
    );
  }
}

/// Keeps the app state in sync with the session: reloads on sign-in and
/// clears everything on sign-out. The catalog is public, so the shell is
/// always shown; sections that need an account show a prompt instead.
class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> with WidgetsBindingObserver {
  bool _wasSignedIn = false;

  @override
  void initState() {
    super.initState();
    _wasSignedIn = client.auth.isAuthenticated;
    client.auth.authInfoListenable.addListener(_onAuthChanged);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppState.of(context).watchDayChange();
      LiveState.of(context).start();
      // El logo va en el dorso de todas las cartas: cargado de antemano, no
      // aparece tarde en la primera animación de carta nueva.
      precacheImage(const AssetImage(programLogoAsset), context);
      // Después del primer cuadro: si la app se abrió tocando el aviso de un
      // duelo, el navegador ya existe para abrirlo.
      unawaited(Notifications.instance.start());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    client.auth.authInfoListenable.removeListener(_onAuthChanged);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // A phone asleep or a background browser tab does not run timers, so the
    // rollover is also checked whenever the app comes back.
    if (state == AppLifecycleState.resumed) {
      AppState.of(context).checkDayChange();
      AppState.of(context).startDuelStream();
      LiveState.of(context).start();
    } else if (state == AppLifecycleState.paused) {
      // In the background nobody sees the banner or the turn count: no point
      // keeping the sockets open.
      AppState.of(context).stopDuelStream();
      LiveState.of(context).stop();
    }
  }

  void _onAuthChanged() {
    final signedIn = client.auth.isAuthenticated;
    if (signedIn == _wasSignedIn) return;
    _wasSignedIn = signedIn;
    final state = AppState.of(context);
    LiveState.of(context).restart();
    if (signedIn) {
      state.loadAll();
    } else {
      state.reset();
      state.loadAll();
    }
  }

  @override
  Widget build(BuildContext context) => const HomeShell();
}
