import 'package:saints_nhf_client/saints_nhf_client.dart';

import 'titles.dart';

/// El patrono que acompaña en [year] o, si ese año no tuvo, el que ya se
/// recibió para el siguiente (en diciembre se recibe el del año que viene).
PatronView? patronFor(PatronStatus? status, int year) {
  final patrons = status?.patrons ?? const <PatronView>[];
  return patrons.where((p) => p.year == year).firstOrNull ??
      patrons.where((p) => p.year > year).lastOrNull;
}

/// El que ya espera para después de [year], cuando además hay uno de [year].
PatronView? nextPatron(PatronStatus? status, int year) {
  final next = status?.patrons.where((p) => p.year > year).lastOrNull;
  return next?.year == patronFor(status, year)?.year ? null : next;
}

/// "santo patrono" o "santa patrona", según el nombre.
String patronWord(String saintName) =>
    isFeminineName(saintName) ? 'santa patrona' : 'santo patrono';

/// "San José, rogá por mí".
String patronInvocation(String saintName) => '$saintName, rogá por mí';

bool isFeastOn(SaintInfo saint, DateTime day) =>
    saint.feastMonth == day.month && saint.feastDay == day.day;
