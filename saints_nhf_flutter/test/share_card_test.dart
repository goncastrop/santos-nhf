import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';
import 'package:saints_nhf_flutter/theme.dart';
import 'package:saints_nhf_flutter/widgets/common.dart';
import 'package:saints_nhf_flutter/widgets/saint_card.dart';
import 'package:saints_nhf_flutter/widgets/share_card.dart';

SaintInfo _saint({int? feastMonth, int? feastDay}) => SaintInfo(
  id: 1,
  name: 'San Francisco de Asís',
  slug: 'san-francisco-de-asis',
  bio: 'bio',
  title: 'El pobre de Asís',
  feastMonth: feastMonth,
  feastDay: feastDay,
  birthYear: 1181,
  birthApprox: true,
  deathYear: 1226,
  deathApprox: false,
);

final _scores = SaintScores(
  catequesis: 8,
  escritos: 6,
  oracion: 9,
  patronazgos: 7,
  evangelizacion: 9,
  viajes: 5,
);

Future<void> _pump(WidgetTester tester, Widget child) async {
  // El lienzo es de tamaño fijo: la pantalla de prueba tiene que darle lugar
  // para que un desborde se vea como desborde y no como recorte.
  tester.view.physicalSize = shareImageSize;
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
  group('ShareCardImage', () {
    testWidgets('arma el lienzo con la tarjeta, la fiesta y el programa', (
      tester,
    ) async {
      await _pump(
        tester,
        ShareCardImage(
          saint: _saint(feastMonth: 10, feastDay: 4),
          scores: _scores,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('EL SANTO DEL DÍA'), findsOneWidget);
      expect(find.text('4 DE OCTUBRE'), findsOneWidget);
      expect(find.byType(ProgramLogo), findsOneWidget);

      final size = tester.getSize(find.byType(ShareCardImage));
      expect(size, shareImageSize);
    });

    testWidgets('sin fecha de fiesta no deja el renglón vacío ni desborda', (
      tester,
    ) async {
      await _pump(tester, ShareCardImage(saint: _saint(), scores: _scores));

      expect(tester.takeException(), isNull);
      expect(find.textContaining('DE OCTUBRE'), findsNothing);
      expect(find.byType(ProgramLogo), findsOneWidget);
    });
  });

  group('AlbumCompleteShareImage', () {
    CollectedCard card(int id) => CollectedCard(
      saint: _saint().copyWith(id: id, slug: 's$id', name: 'Santo $id'),
      scores: _scores,
      obtainedAt: DateTime.utc(2026, 1, id),
      source: CardSource.daily,
    );

    testWidgets('arma el lienzo con el abanico, la cuenta y el programa', (
      tester,
    ) async {
      final cards = fanCards([card(1), card(2), card(3), card(4)]);
      expect(cards.map((c) => c.saint.id), [4, 3, 2]);

      await _pump(tester, AlbumCompleteShareImage(cards: cards, total: 61));

      expect(tester.takeException(), isNull);
      expect(find.text('ÁLBUM COMPLETO'), findsOneWidget);
      expect(find.text('61 de 61'), findsOneWidget);
      expect(find.byType(SaintCard), findsNWidgets(3));
      expect(find.byType(ProgramLogo), findsOneWidget);
      expect(
        tester.getSize(find.byType(AlbumCompleteShareImage)),
        shareImageSize,
      );
    });

    testWidgets('con una sola carta tampoco desborda', (tester) async {
      await _pump(
        tester,
        AlbumCompleteShareImage(cards: [card(1)], total: 1),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(SaintCard), findsOneWidget);
    });
  });
}
