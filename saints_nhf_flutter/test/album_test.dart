import 'package:flutter_test/flutter_test.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';
import 'package:saints_nhf_flutter/utils/album.dart';

CollectedCard _card(int id) => CollectedCard(
  saint: SaintInfo(
    id: id,
    name: 'Santo $id',
    slug: 's$id',
    bio: 'bio',
    birthApprox: false,
    deathApprox: false,
  ),
  scores: SaintScores(
    catequesis: 1,
    escritos: 1,
    oracion: 1,
    patronazgos: 1,
    evangelizacion: 1,
    viajes: 1,
  ),
  obtainedAt: DateTime.utc(2026, 1, id),
  source: CardSource.daily,
);

void main() {
  test('el álbum está completo con todas las cartas y no con un catálogo '
      'vacío', () {
    expect(isAlbumComplete(61, 61), isTrue);
    expect(isAlbumComplete(60, 61), isFalse);
    expect(isAlbumComplete(0, 0), isFalse);
  });

  test('la carta para releer pasa por toda la colección antes de repetir', () {
    final cards = [_card(3), _card(1), _card(2)];
    final start = DateTime(2026, 12, 9);
    final seen = [
      for (var i = 0; i < 3; i++)
        cardToReread(cards, start.add(Duration(days: i)))!.saint.id,
    ];
    expect(seen.toSet(), {1, 2, 3});
    expect(
      cardToReread(cards, start.add(const Duration(days: 3)))!.saint.id,
      seen.first,
    );
  });

  test(
    'la carta para releer no depende de la hora ni del orden de llegada',
    () {
      final a = cardToReread([_card(1), _card(2)], DateTime(2026, 12, 9, 0, 5));
      final b = cardToReread([
        _card(2),
        _card(1),
      ], DateTime(2026, 12, 9, 23, 55));
      expect(a!.saint.id, b!.saint.id);
      expect(cardToReread(const [], DateTime(2026, 12, 9)), isNull);
    },
  );
}
