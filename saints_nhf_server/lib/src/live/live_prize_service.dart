import 'dart:math';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import '../social/profile_service.dart';
import 'live_service.dart';

/// The physical prizes of the live trivia: handing them out when a game ends,
/// the winner claiming one, and the admins delivering them.
///
/// See [LivePrize] for the rules.
class LivePrizeService {
  /// How long a winner has to claim the prize.
  static const claimWindow = Duration(days: 7);

  static const maxPrizeNameLength = 80;
  static const maxEmailLength = 200;

  static const _codeLength = 6;

  /// Letters and digits that cannot be mistaken for one another when read
  /// out loud or copied by hand: no 0/O, 1/I/L.
  static const _codeAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  static final _random = Random.secure();
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static DateTime _now() =>
      (LiveService.clock?.call() ?? DateTime.now()).toUtc();

  /// Checks the prize settings of a game about to be announced and returns
  /// the trimmed name.
  static String? validate(int physicalPrizes, String? prizeName) {
    if (physicalPrizes < 0) {
      throw LiveException(message: 'Los premios no pueden ser negativos.');
    }
    if (physicalPrizes == 0) return null;
    final name = prizeName?.trim() ?? '';
    if (name.isEmpty) {
      throw LiveException(message: 'Escribí cuál es el premio físico.');
    }
    if (name.length > maxPrizeNameLength) {
      throw LiveException(
        message:
            'El nombre del premio puede tener hasta $maxPrizeNameLength '
            'letras.',
      );
    }
    return name;
  }

  /// Gives the physical prize of [game] to [winners], best first, inside the
  /// transaction that ends the game.
  static Future<void> award(
    Session session,
    LiveGame game,
    List<UuidValue> winners,
    Transaction tx,
  ) async {
    for (final (i, winner) in winners.indexed) {
      await _give(session, game, winner, i + 1, tx);
    }
  }

  static Future<LivePrize> _give(
    Session session,
    LiveGame game,
    UuidValue winner,
    int rank,
    Transaction tx,
  ) async => LivePrize.db.insertRow(
    session,
    LivePrize(
      gameId: game.id!,
      authUserId: winner,
      rank: rank,
      prizeName: game.physicalPrizeName ?? 'Premio',
      code: await _newCode(session, tx),
      expiresAt: _now().add(claimWindow),
    ),
    transaction: tx,
  );

  static Future<String> _newCode(Session session, Transaction tx) async {
    while (true) {
      final code =
          'NHF-${List.generate(_codeLength, (_) => _codeAlphabet[_random.nextInt(_codeAlphabet.length)]).join()}';
      final taken = await LivePrize.db.count(
        session,
        where: (t) => t.code.equals(code),
        transaction: tx,
      );
      if (taken == 0) return code;
    }
  }

  /// Normalizes a code as someone may type it: any case, with or without
  /// the prefix, with spaces.
  static String normalizeCode(String input) {
    final clean = input.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final body = clean.startsWith('NHF') ? clean.substring(3) : clean;
    return 'NHF-$body';
  }

  static bool _expired(LivePrize p, DateTime now) =>
      p.status == LivePrizeStatus.pending && !now.isBefore(p.expiresAt);

  // ---------------------------------------------------------------- winner

  static Future<MyPrizes> mine(Session session, UuidValue userId) async {
    final prizes = await LivePrize.db.find(
      session,
      where: (t) =>
          t.authUserId.equals(userId) &
          t.status.notEquals(LivePrizeStatus.forfeited),
      orderBy: (t) => t.createdAt.desc(),
      include: LivePrize.include(
        game: LiveGame.include(saint: Saint.include()),
      ),
    );
    final profile = await AuthServices.instance.userProfiles
        .maybeFindUserProfileByUserId(session, userId);
    final now = _now();
    return MyPrizes(
      accountEmail: profile?.email,
      prizes: [
        for (final p in prizes)
          MyPrize(
            id: p.id!,
            prizeName: p.prizeName,
            code: p.code,
            status: p.status,
            saintName: p.game?.saint?.name,
            wonAt: p.createdAt,
            expiresAt: p.expiresAt,
            expired: _expired(p, now),
            claimEmail: p.claimEmail,
          ),
      ],
    );
  }

  /// The winner claims the prize and shares [email] with the team for the
  /// delivery. Claiming again before the delivery changes the email.
  static Future<void> claim(
    Session session,
    UuidValue userId,
    int prizeId,
    String email,
  ) async {
    final clean = email.trim();
    if (clean.length > maxEmailLength || !_emailPattern.hasMatch(clean)) {
      throw LiveException(message: 'Revisá el email.');
    }
    await session.db.transaction((tx) async {
      final prize = await LivePrize.db.findById(
        session,
        prizeId,
        transaction: tx,
        lockMode: LockMode.forUpdate,
      );
      if (prize == null || prize.authUserId != userId) {
        throw LiveException(message: 'No encontramos ese premio.');
      }
      if (_expired(prize, _now())) {
        throw LiveException(message: 'Ya pasó el plazo para reclamarlo.');
      }
      if (prize.status != LivePrizeStatus.pending &&
          prize.status != LivePrizeStatus.claimed) {
        throw LiveException(message: 'Este premio ya no se puede reclamar.');
      }
      await LivePrize.db.updateRow(
        session,
        prize.copyWith(
          status: LivePrizeStatus.claimed,
          claimEmail: clean,
          claimedAt: prize.claimedAt ?? _now(),
        ),
        transaction: tx,
      );
    });
  }

  // ----------------------------------------------------------------- admin

  /// Every prize, newest game first and by rank within a game.
  static Future<List<AdminPrize>> list(Session session) async {
    final prizes = await LivePrize.db.find(
      session,
      orderBy: (t) => t.createdAt.desc(),
      include: LivePrize.include(
        game: LiveGame.include(saint: Saint.include()),
      ),
    );
    prizes.sort((a, b) {
      final byGame = b.gameId.compareTo(a.gameId);
      if (byGame != 0) return byGame;
      final byRank = a.rank.compareTo(b.rank);
      return byRank != 0 ? byRank : a.createdAt.compareTo(b.createdAt);
    });
    return _views(session, prizes);
  }

  /// The prize with [code], however it was typed, or null.
  static Future<AdminPrize?> lookup(Session session, String code) async {
    final prize = await LivePrize.db.findFirstRow(
      session,
      where: (t) => t.code.equals(normalizeCode(code)),
      include: LivePrize.include(
        game: LiveGame.include(saint: Saint.include()),
      ),
    );
    if (prize == null) return null;
    return (await _views(session, [prize])).single;
  }

  static Future<AdminPrize> markDelivered(Session session, int prizeId) async {
    await session.db.transaction((tx) async {
      final prize = await _locked(session, prizeId, tx);
      if (prize.status == LivePrizeStatus.forfeited) {
        throw LiveException(message: 'Este premio pasó a otro jugador.');
      }
      if (prize.status == LivePrizeStatus.delivered) return;
      await LivePrize.db.updateRow(
        session,
        prize.copyWith(
          status: LivePrizeStatus.delivered,
          deliveredAt: _now(),
        ),
        transaction: tx,
      );
    });
    return (await lookupById(session, prizeId))!;
  }

  /// An expired prize goes to the next player in the ranking who has not
  /// had one in that game, with a fresh week to claim it. Returns the new
  /// prize.
  static Future<AdminPrize> passToNext(Session session, int prizeId) async {
    final newId = await session.db.transaction((tx) async {
      final prize = await _locked(session, prizeId, tx);
      if (!_expired(prize, _now())) {
        throw LiveException(
          message: 'Solo se puede pasar un premio que venció sin reclamar.',
        );
      }
      final game = await LiveGame.db.findById(
        session,
        prize.gameId,
        transaction: tx,
      );
      final next = await _next(session, prize.gameId, tx);
      if (game == null || next == null) {
        throw LiveException(
          message: 'No queda nadie más en el ranking de esa trivia.',
        );
      }
      await LivePrize.db.updateRow(
        session,
        prize.copyWith(status: LivePrizeStatus.forfeited),
        transaction: tx,
      );
      final given = await _give(
        session,
        game.copyWith(physicalPrizeName: prize.prizeName),
        next.$1,
        next.$2,
        tx,
      );
      return given.id!;
    });
    return (await lookupById(session, newId))!;
  }

  static Future<AdminPrize?> lookupById(Session session, int id) async {
    final prize = await LivePrize.db.findById(
      session,
      id,
      include: LivePrize.include(
        game: LiveGame.include(saint: Saint.include()),
      ),
    );
    if (prize == null) return null;
    return (await _views(session, [prize])).single;
  }

  static Future<LivePrize> _locked(
    Session session,
    int prizeId,
    Transaction tx,
  ) async {
    final prize = await LivePrize.db.findById(
      session,
      prizeId,
      transaction: tx,
      lockMode: LockMode.forUpdate,
    );
    if (prize == null) {
      throw LiveException(message: 'No encontramos ese premio.');
    }
    return prize;
  }

  /// The best-ranked scorer of [gameId] who never had a prize in it, and
  /// their place.
  static Future<(UuidValue, int)?> _next(
    Session session,
    int gameId, [
    Transaction? tx,
  ]) async {
    final ranking = await LiveService.ranking(session, gameId, transaction: tx);
    final had = {
      for (final p in await LivePrize.db.find(
        session,
        where: (t) => t.gameId.equals(gameId),
        transaction: tx,
      ))
        p.authUserId,
    };
    for (final (i, user) in ranking.indexed) {
      if (!had.contains(user)) return (user, i + 1);
    }
    return null;
  }

  static Future<List<AdminPrize>> _views(
    Session session,
    List<LivePrize> prizes,
  ) async {
    final now = _now();
    final nextByGame = <int, (UuidValue, int)?>{};
    for (final p in prizes) {
      if (_expired(p, now) && !nextByGame.containsKey(p.gameId)) {
        nextByGame[p.gameId] = await _next(session, p.gameId);
      }
    }
    final ids = {
      ...prizes.map((p) => p.authUserId),
      for (final n in nextByGame.values)
        if (n != null) n.$1,
    };
    final profiles = ids.isEmpty
        ? <PlayerProfile>[]
        : await PlayerProfile.db.find(
            session,
            where: (t) => t.authUserId.inSet(ids),
          );
    final names = {
      for (final p in profiles) p.authUserId: ProfileService.nameOf(p),
    };
    String nameOf(UuidValue id) => names[id] ?? ProfileService.nameOf(null);
    return [
      for (final p in prizes)
        () {
          final expired = _expired(p, now);
          final next = expired ? nextByGame[p.gameId] : null;
          return AdminPrize(
            id: p.id!,
            gameId: p.gameId,
            saintName: p.game?.saint?.name,
            wonAt: p.createdAt,
            prizeName: p.prizeName,
            rank: p.rank,
            winnerName: nameOf(p.authUserId),
            code: p.code,
            status: p.status,
            expiresAt: p.expiresAt,
            expired: expired,
            claimEmail: p.claimEmail,
            claimedAt: p.claimedAt,
            deliveredAt: p.deliveredAt,
            nextName: next == null ? null : nameOf(next.$1),
            nextRank: next?.$2,
          );
        }(),
    ];
  }
}
