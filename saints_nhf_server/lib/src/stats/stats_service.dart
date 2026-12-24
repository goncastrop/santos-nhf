import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../social/profile_service.dart';
import '../util/argentina_day.dart';

/// Computes [AppStats] from the tables the game already writes.
///
/// There is no event log: the history comes from the timestamps each table
/// keeps. Activity is the union of every trace a player leaves (see
/// [_activity]), so "active" means "did something", not "opened the app".
class StatsService {
  /// Days covered by [AppStats.days].
  static const seriesDays = 30;

  /// Weekly cohorts in [AppStats.cohorts].
  static const cohortWeeks = 8;

  /// Saints in [AppStats.topSaints].
  static const topSaintsCount = 10;

  /// An unfinished duel without a move for this long counts as stale.
  static const staleDuelAfter = Duration(days: 7);

  /// Argentina calendar day of a UTC `timestamp without time zone` column.
  static String _day(String column) => '($column - interval \'3 hours\')::date';

  /// Every trace of a player doing something, as `(u, d)`: who and which
  /// Argentina day.
  static final _activity =
      '''
    SELECT "authUserId" AS u, ${_day('"obtainedAt"')} AS d FROM user_saint_card
    UNION ALL
    SELECT "authUserId", ${_day('"seenAt"')} FROM question_seen
    UNION ALL
    SELECT "authUserId", ${_day('"receivedAt"')} FROM year_patron
    UNION ALL
    SELECT "authUserId", ${_day('"startedAt"')} FROM litany_run
    UNION ALL
    SELECT "challengerId", ${_day('"createdAt"')} FROM duel
    UNION ALL
    SELECT "authUserId", ${_day('"answeredAt"')} FROM live_answer
    UNION ALL
    SELECT "authUserId", ${_day('"createdAt"')} FROM unlock_redemption
    UNION ALL
    SELECT "authUserId", ${_day('"createdAt"')} FROM player_profile
      WHERE "authUserId" IS NOT NULL
    UNION ALL
    SELECT "authUserId", day::date FROM saint_event
      WHERE "authUserId" IS NOT NULL
  ''';

  static Future<AppStats> compute(Session session, {DateTime? now}) async {
    final nowUtc = (now ?? DateTime.now()).toUtc();
    final todayDate = nowUtc.add(argentinaOffset);
    final today = dayKey(todayDate);
    final yesterday = dayKey(todayDate.subtract(const Duration(days: 1)));
    // Generated here, never from input: safe to put in the SQL.
    final t = "'$today'::date";
    final staleBefore =
        "'${nowUtc.subtract(staleDuelAfter).toIso8601String().replaceFirst('Z', '')}'::timestamp";
    final weekAgo =
        "'${nowUtc.subtract(const Duration(days: 7)).toIso8601String().replaceFirst('Z', '')}'::timestamp";

    Future<List<List<dynamic>>> q(String sql) async => [
      for (final row in await session.db.unsafeQuery(sql)) row.toList(),
    ];

    int n(Object? v) => switch (v) {
      null => 0,
      int i => i,
      num x => x.round(),
      _ => int.parse(v.toString()),
    };

    // Players.
    final players = (await q('''
      SELECT COUNT(*)::int,
        COUNT(*) FILTER (WHERE "starterGranted")::int,
        COUNT(*) FILTER (WHERE ${_day('"createdAt"')} = $t)::int,
        COUNT(*) FILTER (WHERE ${_day('"createdAt"')} > $t - 7)::int,
        COALESCE(SUM("totalAnswered"), 0)::int,
        COALESCE(SUM("totalCorrect"), 0)::int,
        COUNT(*) FILTER (WHERE streak > 0
          AND "lastCorrectDay" IN ('$today', '$yesterday'))::int,
        COALESCE(MAX("bestStreak"), 0)::int
      FROM player_profile WHERE "authUserId" IS NOT NULL
    ''')).single;

    final active = (await q('''
      WITH ev AS ($_activity)
      SELECT COUNT(DISTINCT u) FILTER (WHERE d = $t)::int,
        COUNT(DISTINCT u) FILTER (WHERE d > $t - 7 AND d <= $t)::int,
        COUNT(DISTINCT u) FILTER (WHERE d > $t - 30 AND d <= $t)::int
      FROM ev
    ''')).single;

    // Daily series.
    final from = '$t - ${seriesDays - 1}';
    Future<Map<String, int>> perDay(String sql) async => {
      for (final row in await q(sql)) row[0].toString(): n(row[1]),
    };
    final activeByDay = await perDay('''
      WITH ev AS ($_activity)
      SELECT d::text, COUNT(DISTINCT u)::int FROM ev
      WHERE d BETWEEN $from AND $t GROUP BY d
    ''');
    Future<Map<String, int>> countByDay(
      String table,
      String column, [
      String where = 'TRUE',
    ]) => perDay('''
      SELECT ${_day('"$column"')}::text AS d, COUNT(*)::int FROM $table
      WHERE $where AND ${_day('"$column"')} BETWEEN $from AND $t GROUP BY d
    ''');
    final newByDay = await countByDay(
      'player_profile',
      'createdAt',
      '"authUserId" IS NOT NULL',
    );
    final cardsByDay = await countByDay(
      'user_saint_card',
      'obtainedAt',
      "source = 'daily'",
    );
    final duelsByDay = await countByDay('duel', 'createdAt');
    final litanyByDay = await countByDay('litany_run', 'startedAt');
    final liveByDay = await countByDay('live_answer', 'answeredAt');
    // Saint events keep their Argentina day already.
    Future<Map<String, int>> eventsByDay(SaintEventKind kind) => perDay('''
      SELECT day, COUNT(*)::int FROM saint_event
      WHERE kind = '${kind.name}' AND day::date BETWEEN $from AND $t
      GROUP BY day
    ''');
    final viewsByDay = await eventsByDay(SaintEventKind.view);
    final youtubeByDay = await eventsByDay(SaintEventKind.youtube);
    final days = <DailyStat>[
      for (var i = seriesDays - 1; i >= 0; i--)
        () {
          final key = dayKey(todayDate.subtract(Duration(days: i)));
          return DailyStat(
            day: key,
            active: activeByDay[key] ?? 0,
            newPlayers: newByDay[key] ?? 0,
            dailyCards: cardsByDay[key] ?? 0,
            duels: duelsByDay[key] ?? 0,
            litanyRuns: litanyByDay[key] ?? 0,
            liveAnswers: liveByDay[key] ?? 0,
            views: viewsByDay[key] ?? 0,
            youtube: youtubeByDay[key] ?? 0,
          );
        }(),
    ];

    // Weekly cohorts: back on days 1-7, and on days 8-30, once the window
    // is over.
    final cohortRows = await q('''
      WITH ev AS ($_activity),
      p AS (
        SELECT "authUserId" AS u, ${_day('"createdAt"')} AS s
        FROM player_profile WHERE "authUserId" IS NOT NULL
      )
      SELECT date_trunc('week', p.s::timestamp)::date::text AS w,
        COUNT(*)::int,
        COUNT(*) FILTER (WHERE p.s + 7 < $t)::int,
        COUNT(*) FILTER (WHERE p.s + 7 < $t AND EXISTS (
          SELECT 1 FROM ev WHERE ev.u = p.u
            AND ev.d BETWEEN p.s + 1 AND p.s + 7))::int,
        COUNT(*) FILTER (WHERE p.s + 30 < $t)::int,
        COUNT(*) FILTER (WHERE p.s + 30 < $t AND EXISTS (
          SELECT 1 FROM ev WHERE ev.u = p.u
            AND ev.d BETWEEN p.s + 8 AND p.s + 30))::int
      FROM p
      WHERE p.s >= date_trunc('week', ($t)::timestamp)::date - ${(cohortWeeks - 1) * 7}
      GROUP BY w ORDER BY w DESC
    ''');
    final cohorts = [
      for (final r in cohortRows)
        CohortStat(
          weekStart: r[0].toString(),
          size: n(r[1]),
          measured7: n(r[2]),
          back7: n(r[3]),
          measured30: n(r[4]),
          back30: n(r[5]),
        ),
    ];

    // Album.
    final published = await ProfileService.publishedCount(session);
    final cardCounts = [
      for (final r in await q('''
        SELECT COUNT(s.id)::int FROM player_profile p
        LEFT JOIN user_saint_card c ON c."authUserId" = p."authUserId"
        LEFT JOIN saint s ON s.id = c."saintId" AND s.status = 'published'
        WHERE p."authUserId" IS NOT NULL
        GROUP BY p."authUserId"
      '''))
        n(r[0]),
    ];
    final complete = published == 0
        ? 0
        : cardCounts.where((c) => c >= published).length;

    // Games and social.
    final duels = (await q('''
      SELECT COUNT(*)::int,
        COUNT(*) FILTER (WHERE "isVsMachine")::int,
        COUNT(*) FILTER (WHERE status = 'finished')::int,
        COUNT(*) FILTER (WHERE status = 'declined')::int,
        COUNT(*) FILTER (WHERE status IN ('pendingDeck', 'active')
          AND "updatedAt" < $staleBefore)::int
      FROM duel
    ''')).single;
    final litany = (await q('''
      SELECT COUNT(*)::int,
        COUNT(*) FILTER (WHERE finished)::int,
        COALESCE(ROUND(AVG(score) FILTER (WHERE finished)), 0)::int,
        COALESCE(MAX(score), 0)::int
      FROM litany_run
    ''')).single;
    final livePlayers = [
      for (final r in await q('''
        SELECT COUNT(DISTINCT "authUserId")::int FROM live_answer
        GROUP BY "gameId" ORDER BY "gameId" DESC
      '''))
        n(r[0]),
    ];
    // Most read saints in the series window.
    final topSaints = [
      for (final r in await q('''
        SELECT s.id, s.name,
          COUNT(*) FILTER (WHERE e.kind = 'view')::int AS v,
          COUNT(*) FILTER (WHERE e.kind = 'youtube')::int AS y
        FROM saint_event e JOIN saint s ON s.id = e."saintId"
        WHERE e.day::date BETWEEN $from AND $t
        GROUP BY s.id, s.name
        ORDER BY v DESC, y DESC, s.name
        LIMIT $topSaintsCount
      '''))
        SaintReads(
          saintId: n(r[0]),
          name: r[1].toString(),
          views: n(r[2]),
          youtube: n(r[3]),
        ),
    ];

    final social = (await q('''
      SELECT (SELECT COUNT(*) FROM friendship)::int,
        (SELECT COUNT(DISTINCT x) FROM (
          SELECT "playerA" AS x FROM friendship
          UNION SELECT "playerB" FROM friendship) f)::int,
        (SELECT COUNT(*) FROM unlock_redemption)::int,
        (SELECT COUNT(*) FROM unlock_redemption
          WHERE "createdAt" >= $weekAgo)::int,
        (SELECT COUNT(*) FROM push_device)::int
    ''')).single;

    return AppStats(
      generatedAt: nowUtc,
      today: today,
      totalPlayers: n(players[0]),
      starterOpened: n(players[1]),
      newToday: n(players[2]),
      new7d: n(players[3]),
      activeToday: n(active[0]),
      active7d: n(active[1]),
      active30d: n(active[2]),
      pushDevices: n(social[4]),
      days: days,
      cohorts: cohorts,
      publishedSaints: published,
      albumsComplete: complete,
      cardBuckets: cardBuckets(cardCounts, published),
      views30d: days.fold(0, (a, d) => a + d.views),
      youtube30d: days.fold(0, (a, d) => a + d.youtube),
      topSaints: topSaints,
      quizAnswered: n(players[4]),
      quizCorrect: n(players[5]),
      liveStreaks: n(players[6]),
      longestStreak: n(players[7]),
      duelsTotal: n(duels[0]),
      duelsVsMachine: n(duels[1]),
      duelsFinished: n(duels[2]),
      duelsDeclined: n(duels[3]),
      duelsStale: n(duels[4]),
      litanyRuns: n(litany[0]),
      litanyFinished: n(litany[1]),
      litanyAverage: n(litany[2]),
      litanyBest: n(litany[3]),
      liveGames: livePlayers.length,
      liveLastPlayers: livePlayers.isEmpty ? 0 : livePlayers.first,
      liveAveragePlayers: livePlayers.isEmpty
          ? 0
          : (livePlayers.reduce((a, b) => a + b) / livePlayers.length).round(),
      friendships: n(social[0]),
      playersWithFriends: n(social[1]),
      redemptions: n(social[2]),
      redemptions7d: n(social[3]),
    );
  }

  /// Groups players by number of cards: none, only the starter pack, then
  /// ranges up to one short of the album, and the complete album.
  static List<StatBucket> cardBuckets(List<int> counts, int published) {
    final ranges = <(String, bool Function(int))>[
      ('Sin cartas', (c) => c == 0),
      ('1 a 5', (c) => c >= 1 && c <= 5),
      ('6 a 15', (c) => c >= 6 && c <= 15),
      ('16 a 30', (c) => c >= 16 && c <= 30),
      ('Más de 30', (c) => c > 30),
    ];
    final complete = published > 0;
    return [
      for (final (label, test) in ranges)
        StatBucket(
          label: label,
          count: counts
              .where((c) => test(c) && !(complete && c >= published))
              .length,
        ),
      if (complete)
        StatBucket(
          label: 'Álbum completo',
          count: counts.where((c) => c >= published).length,
        ),
    ];
  }
}
