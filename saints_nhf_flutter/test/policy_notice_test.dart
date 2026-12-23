import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saints_nhf_flutter/widgets/policy_notice.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _title = 'Cambió la política de privacidad';

Future<void> _open(
  WidgetTester tester,
  String user, {
  bool newAccount = false,
}) async {
  // Vacía primero, para que cada apertura empiece de cero.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: PolicyNotice(user: user, newAccount: newAccount),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('sigue saliendo hasta que se cierra, y después no vuelve', (
    tester,
  ) async {
    await _open(tester, 'ana');
    expect(find.text(_title), findsOneWidget);

    await _open(tester, 'ana');
    expect(find.text(_title), findsOneWidget);

    await tester.tap(find.text('Entendido'));
    await tester.pumpAndSettle();
    expect(find.text(_title), findsNothing);

    await _open(tester, 'ana');
    expect(find.text(_title), findsNothing);
  });

  testWidgets('cerrarlo en una cuenta no lo cierra en otra', (tester) async {
    await _open(tester, 'ana');
    await tester.tap(find.text('Entendido'));
    await tester.pumpAndSettle();

    await _open(tester, 'beto');
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('una cuenta nueva no lo ve, tampoco la próxima vez', (
    tester,
  ) async {
    await _open(tester, 'ana', newAccount: true);
    expect(find.text(_title), findsNothing);

    await _open(tester, 'ana');
    expect(find.text(_title), findsNothing);
  });
}
