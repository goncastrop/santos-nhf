import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../collection/collection_service.dart';
import '../generated/protocol.dart';
import '../saints/saint_mapper.dart';
import '../util/argentina_day.dart';

/// Rules of the patron saint of the year: one per player and calendar year,
/// at random among all the published saints, without a second draw.
class PatronService {
  static final _random = Random();

  /// The year a patron is received for at [now] (Argentina time): the current
  /// one, and in December already the next, since the year is about to end.
  static int yearOffered(DateTime now) =>
      now.month == DateTime.december ? now.year + 1 : now.year;

  /// [now] is only passed by the tests, in Argentina time.
  static Future<PatronStatus> status(
    Session session,
    UuidValue authUserId, {
    DateTime? now,
    Transaction? transaction,
  }) async {
    final rows = await _published(session, authUserId, transaction);
    final infos = await SaintMapper.toInfos(session, [
      for (final r in rows) r.saint!,
    ]);
    final patrons = [
      for (var i = 0; i < rows.length; i++)
        PatronView(
          year: rows[i].year,
          saint: infos[i],
          receivedAt: rows[i].receivedAt,
        ),
    ];
    final year = yearOffered(now ?? nowInArgentina());
    final received = patrons.any((p) => p.year == year);
    return PatronStatus(
      patrons: patrons,
      receivableYear: received ? null : year,
      keepable: received
          ? null
          : patrons.where((p) => p.year == year - 1).firstOrNull?.saint,
    );
  }

  static Future<PatronResult> receive(
    Session session,
    UuidValue authUserId, {
    DateTime? now,
  }) => _assign(session, authUserId, now, (tx, year) async {
    final pool = await Saint.db.find(
      session,
      where: (t) => t.status.equals(SaintStatus.published),
      transaction: tx,
    );
    if (pool.isEmpty) {
      throw CollectionException(
        message: 'Todavía no hay santos para recibir.',
        code: CollectionErrorCode.saintNotFound,
      );
    }
    final past = await YearPatron.db.find(
      session,
      where: (t) => t.authUserId.equals(authUserId),
      transaction: tx,
    );
    final had = past.map((p) => p.saintId).toSet();
    final fresh = pool.where((s) => !had.contains(s.id)).toList();
    // Someone who already had every saint starts over.
    final from = fresh.isEmpty ? pool : fresh;
    return from[_random.nextInt(from.length)];
  });

  static Future<PatronResult> keep(
    Session session,
    UuidValue authUserId, {
    DateTime? now,
  }) => _assign(session, authUserId, now, (tx, year) async {
    final rows = await _published(session, authUserId, tx);
    final last = rows.where((r) => r.year == year - 1).firstOrNull;
    if (last == null) {
      throw CollectionException(
        message: 'No tenés un santo patrono del año anterior para conservar.',
        code: CollectionErrorCode.saintNotFound,
      );
    }
    return last.saint!;
  });

  /// Saves the saint [choose] picks as the patron of the offered year, with
  /// its card if it was missing. A year that already has its patron keeps it.
  static Future<PatronResult> _assign(
    Session session,
    UuidValue authUserId,
    DateTime? now,
    Future<Saint> Function(Transaction tx, int year) choose,
  ) {
    return session.db.transaction((tx) async {
      // Two taps take turns: the second one finds the patron of the first.
      // The lock is the same the daily card takes, so the two cannot insert
      // the same card at once either.
      await CollectionService.lockedProfile(session, authUserId, tx);
      final year = yearOffered(now ?? nowInArgentina());
      final row = await YearPatron.db.findFirstRow(
        session,
        where: (t) => t.authUserId.equals(authUserId) & t.year.equals(year),
        include: YearPatron.include(saint: Saint.include()),
        transaction: tx,
      );
      Saint saint;
      if (row != null && row.saint!.status == SaintStatus.published) {
        saint = row.saint!;
      } else {
        saint = await choose(tx, year);
        if (row != null) {
          // The saint was withdrawn from the catalog: this one replaces it.
          await YearPatron.db.deleteRow(session, row, transaction: tx);
        }
        await YearPatron.db.insertRow(
          session,
          YearPatron(authUserId: authUserId, year: year, saintId: saint.id!),
          transaction: tx,
        );
      }

      var card = await _cardRow(session, authUserId, saint, tx);
      final cardIsNew = card == null;
      card ??= await UserSaintCard.db.insertRow(
        session,
        UserSaintCard(
          authUserId: authUserId,
          saintId: saint.id!,
          source: CardSource.patron,
        ),
        transaction: tx,
      );
      return PatronResult(
        year: year,
        card: CollectedCard(
          saint: await SaintMapper.toInfo(session, saint),
          scores: SaintMapper.toScores(saint),
          obtainedAt: card.obtainedAt,
          source: CollectionService.sourceForApp(card.source),
        ),
        cardIsNew: cardIsNew,
        status: await status(session, authUserId, now: now, transaction: tx),
      );
    });
  }

  static Future<UserSaintCard?> _cardRow(
    Session session,
    UuidValue authUserId,
    Saint saint,
    Transaction tx,
  ) => UserSaintCard.db.findFirstRow(
    session,
    where: (t) => t.authUserId.equals(authUserId) & t.saintId.equals(saint.id!),
    transaction: tx,
  );

  /// The player's patrons, newest year first. A saint withdrawn from the
  /// catalog is left out: its page can no longer be opened.
  static Future<List<YearPatron>> _published(
    Session session,
    UuidValue authUserId,
    Transaction? tx,
  ) => YearPatron.db.find(
    session,
    where: (t) =>
        t.authUserId.equals(authUserId) &
        t.saint.status.equals(SaintStatus.published),
    orderBy: (t) => t.year.desc(),
    include: YearPatron.include(saint: Saint.include()),
    transaction: tx,
  );
}
