import 'package:saints_nhf_client/saints_nhf_client.dart';

/// Si el jugador tiene todos los santos publicados. Un catálogo vacío no
/// cuenta como álbum completo.
bool isAlbumComplete(int owned, int total) => total > 0 && owned >= total;

/// La carta que la pestaña Hoy muestra para releer cuando el álbum está
/// completo y la Iglesia no celebra hoy a ninguno del catálogo.
///
/// Recorre la colección en orden fijo, una por día, así que pasa por todas
/// antes de repetir y es la misma en todos los dispositivos ese día.
CollectedCard? cardToReread(List<CollectedCard> cards, DateTime day) {
  if (cards.isEmpty) return null;
  final sorted = [...cards]..sort((a, b) => a.saint.id.compareTo(b.saint.id));
  final dayNumber =
      DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  return sorted[dayNumber % sorted.length];
}
