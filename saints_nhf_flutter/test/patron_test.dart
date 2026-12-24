import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';
import 'package:saints_nhf_flutter/patron_content.dart';
import 'package:saints_nhf_flutter/screens/patron_screen.dart';
import 'package:saints_nhf_flutter/screens/saint_detail_screen.dart';
import 'package:saints_nhf_flutter/state/app_state.dart';
import 'package:saints_nhf_flutter/theme.dart';
import 'package:saints_nhf_flutter/utils/patron.dart';
import 'package:saints_nhf_flutter/widgets/patron_card.dart';
import 'package:saints_nhf_flutter/widgets/saint_card.dart';
import 'package:saints_nhf_flutter/widgets/share_card.dart';

SaintInfo _saint(int id, String name) => SaintInfo(
  id: id,
  name: name,
  slug: 's$id',
  bio: 'bio',
  feastMonth: 10,
  feastDay: 4,
  birthApprox: false,
  deathApprox: false,
);

PatronView _patron(int year, {int id = 1, String name = 'San Francisco'}) =>
    PatronView(
      year: year,
      saint: _saint(id, name),
      receivedAt: DateTime.utc(year),
    );

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(320, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(),
      home: Scaffold(body: child),
    ),
  );
  await tester.pump();
}

void main() {
  test('en diciembre acompaña el de este año y el próximo espera', () {
    final status = PatronStatus(
      patrons: [_patron(2027, id: 2), _patron(2026), _patron(2025, id: 3)],
    );
    expect(patronFor(status, 2026)!.year, 2026);
    expect(nextPatron(status, 2026)!.year, 2027);
    expect(patronFor(status, 2027)!.year, 2027);
    expect(nextPatron(status, 2027), isNull);
  });

  test('sin patrono este año se muestra el que ya se recibió', () {
    final status = PatronStatus(patrons: [_patron(2027)]);
    expect(patronFor(status, 2026)!.year, 2027);
    expect(nextPatron(status, 2026), isNull);
    // Uno viejo no acompaña este año.
    expect(patronFor(status, 2028), isNull);
  });

  testWidgets('sin recibirlo, Hoy invita', (tester) async {
    await _pump(
      tester,
      PatronSection(
        status: PatronStatus(patrons: const [], receivableYear: 2027),
        today: DateTime(2026, 12, 23),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Recibí tu santo patrono para 2027'), findsOneWidget);
  });

  testWidgets('el día de su fiesta lo dice, y solo ese día', (tester) async {
    final status = PatronStatus(
      patrons: [_patron(2027, name: 'Santa Teresa Benedicta de la Cruz')],
    );
    await _pump(
      tester,
      PatronSection(status: status, today: DateTime(2027, 10, 4)),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('TU SANTA PATRONA 2027'), findsOneWidget);
    expect(find.text('¡Hoy es su fiesta!'), findsOneWidget);

    await _pump(
      tester,
      PatronSection(status: status, today: DateTime(2027, 10, 5)),
    );
    expect(find.text('¡Hoy es su fiesta!'), findsNothing);
  });

  testWidgets('la imagen para compartir entra con un nombre largo', (
    tester,
  ) async {
    await _pump(
      tester,
      PatronShareImage(
        saint: _saint(1, 'Santa Teresa Benedicta de la Cruz (Edith Stein)'),
        scores: null,
        year: 2027,
      ),
      size: shareImageSize,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('MI SANTA PATRONA 2027'), findsOneWidget);
  });

  for (final (size, wide) in [
    (const Size(1440, 900), true),
    (const Size(840, 900), true),
    (const Size(700, 900), false),
    (const Size(320, 700), false),
  ]) {
    testWidgets('las pantallas entran a ${size.width.round()} px', (
      tester,
    ) async {
      final patron = _patron(2027, name: 'Santa Teresa Benedicta de la Cruz');
      final state = AppState()
        ..patrons = PatronStatus(
          patrons: [
            patron.copyWith(
              saint: patron.saint.copyWith(prayer: 'Rogá por nosotros.'),
            ),
            _patron(2026, id: 2),
          ],
        );
      await _pump(
        tester,
        AppStateScope(state: state, child: const PatronScreen(year: 2027)),
        size: size,
      );
      expect(tester.takeException(), isNull);
      final card = tester.getRect(find.byType(SaintCard));
      final prayer = tester.getRect(find.byType(PrayerBlock));
      // Con lugar, la oración va al lado de la carta; si no, debajo.
      expect(prayer.left > card.right, wide);
      expect(prayer.top > card.bottom, !wide);

      await _pump(
        tester,
        AppStateScope(
          state: state,
          child: const ReceivePatronScreen(year: 2028),
        ),
        size: size,
      );
      expect(tester.takeException(), isNull);
      final tradition = tester.getRect(find.text(patronTradition));
      final text = tester.getRect(find.text(patronPrayer));
      expect(text.left > tradition.right, wide);
    });
  }
}
