import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';
import 'package:saints_nhf_flutter/routes.dart';
import 'package:saints_nhf_flutter/screens/explore_screen.dart';
import 'package:saints_nhf_flutter/screens/home_shell.dart';
import 'package:saints_nhf_flutter/screens/linked_pages.dart';
import 'package:saints_nhf_flutter/state/app_state.dart';
import 'package:saints_nhf_flutter/theme.dart';
import 'package:saints_nhf_flutter/url_reporter.dart';
import 'package:saints_nhf_flutter/utils/app_paths.dart';

Route<void> _route(String? name) => MaterialPageRoute<void>(
  settings: RouteSettings(name: name),
  builder: (_) => Text(name ?? 'sin dirección'),
);

void main() {
  test('cada dirección que escribe la app vuelve a la misma página', () {
    for (final path in [
      AppPaths.saint('san-francisco'),
      AppPaths.litany,
      AppPaths.guess,
      AppPaths.duel(7),
      AppPaths.patron,
      AppPaths.patronOf(2027),
      AppPaths.profile,
      AppPaths.prizes,
      AppPaths.guide,
      AppPaths.live,
      AppPaths.credits,
    ]) {
      final location = AppLocation.parse(path);
      expect(location.page, isNotNull, reason: path);
      expect(location.path, path);
    }
    for (final (i, path) in AppPaths.tabs.indexed) {
      final location = AppLocation.parse(path);
      expect(location.tab, i, reason: path);
      expect(location.page, isNull, reason: path);
    }
    for (final view in ExploreView.values) {
      final location = AppLocation.parse(view.path);
      expect(location.tab, HomeShell.catalogTab);
      expect(location.view, view);
      expect(location.page, isNull);
    }
  });

  test('mayúsculas, barra final, parámetros y dominio no molestan', () {
    for (final text in [
      '/Santos/San-Francisco/',
      '/santos/san-francisco?utm_source=x',
      'https://santos.nhf.com.ar/santos/san-francisco',
    ]) {
      final page = AppLocation.parse(text).page;
      expect((page! as LinkedSaintPage).slug, 'san-francisco', reason: text);
    }
  });

  test('una dirección desconocida abre el inicio', () {
    for (final text in ['/', '', '/nada', '/jugar/duelo/x', '/santos/%ff']) {
      final location = AppLocation.parse(text);
      expect(location.tab, isNull, reason: text);
      expect(location.page, isNull, reason: text);
    }
  });

  testWidgets('la barra del navegador sigue a la página y a la pestaña', (
    tester,
  ) async {
    final reported = <String>[];
    final reporter = UrlReporter(report: reported.add);
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: key,
        navigatorObservers: [reporter],
        home: const Text('inicio'),
      ),
    );
    final navigator = key.currentState!;
    expect(reported.last, '/');
    reporter.home = '/album';
    expect(reported.last, '/album');

    navigator.push(_route('/santos/a'));
    await tester.pumpAndSettle();
    expect(reported.last, '/santos/a');
    // Lo que no tiene dirección propia conserva la de abajo.
    navigator.push(_route(null));
    await tester.pumpAndSettle();
    expect(reported.last, '/santos/a');
    navigator.pop();
    navigator.pop();
    await tester.pumpAndSettle();
    expect(reported.last, '/album');
    // La misma página otra vez, que el Navigator solo no volvería a anunciar.
    navigator.push(_route('/santos/a'));
    await tester.pumpAndSettle();
    expect(reported.last, '/santos/a');
    navigator.pushReplacement(_route('/santos/b'));
    await tester.pumpAndSettle();
    expect(reported.last, '/santos/b');
    navigator.popUntil((r) => r.isFirst);
    await tester.pumpAndSettle();
    expect(reported.last, '/album');
  });

  testWidgets('un santo que no existe lo dice, pero no antes de cargar', (
    tester,
  ) async {
    final state = AppState();
    await tester.pumpWidget(
      AppStateScope(
        state: state,
        child: MaterialApp(
          theme: buildTheme(),
          home: const LinkedSaintPage(slug: 'nadie'),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    state.catalog = <SaintInfo>[];
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    state.notifyListeners();
    await tester.pump();
    expect(find.text('No encontramos a este santo.'), findsOneWidget);
  });
}
