import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';
import 'package:saints_nhf_flutter/routes.dart';
import 'package:saints_nhf_flutter/screens/saint_detail_screen.dart';
import 'package:saints_nhf_flutter/state/app_state.dart';
import 'package:saints_nhf_flutter/theme.dart';
import 'package:saints_nhf_flutter/widgets/saint_card.dart';
import 'package:saints_nhf_flutter/widgets/share_card.dart';

final _saint = SaintInfo(
  id: 1,
  name: 'Santa Teresa Benedicta de la Cruz (Edith Stein)',
  slug: 'edith-stein',
  title: 'Mártir y copatrona de Europa',
  bio: 'Una vida larga de contar. ' * 60,
  prayer: 'Rogá por nosotros.',
  youtubeUrl: 'https://youtu.be/x',
  feastMonth: 8,
  feastDay: 9,
  birthApprox: false,
  deathApprox: false,
);

void main() {
  for (final (size, wide) in [
    (const Size(1680, 950), true),
    (const Size(840, 900), true),
    (const Size(768, 1024), false),
    (const Size(320, 700), false),
  ]) {
    testWidgets('la ficha entra a ${size.width.round()} px', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        AppStateScope(
          state: AppState(),
          child: MaterialApp(
            theme: buildTheme(),
            home: Scaffold(
              body: SaintDetailBody(
                detail: SaintDetail(
                  saint: _saint,
                  books: const [],
                  metSaints: const [],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      if (wide) {
        final card = tester.getRect(find.byType(SaintCard));
        final title = tester.getRect(
          find.text(_saint.title!.toUpperCase()).last,
        );
        expect(title.left, greaterThan(card.right));
      } else {
        await tester.dragUntilVisible(
          find.text(_saint.bio),
          find.byType(CustomScrollView),
          const Offset(0, -200),
        );
      }
      // Ningún renglón más largo de lo que se lee cómodo.
      expect(
        tester.getSize(find.text(_saint.bio)).width,
        lessThanOrEqualTo(640),
      );
      expect(tester.takeException(), isNull);
    });
  }

  test('el link que se comparte abre la ficha', () {
    final link = saintUrl(_saint);
    expect(link, 'https://santos.nhf.com.ar/santos/edith-stein');
    expect(AppLocation.parse(link).path, '/santos/edith-stein');
  });
}
