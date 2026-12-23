import 'package:saints_nhf_server/src/generated/protocol.dart';
import 'package:saints_nhf_server/src/account/account_service.dart';
import 'package:saints_nhf_server/src/stats/stats_service.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'auth_test_helper.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given players with some activity', (
    sessionBuilder,
    endpoints,
  ) {
    final session = sessionBuilder.build();
    // Noon in Argentina on a Wednesday, so "today" is 2026-12-16.
    final now = DateTime.utc(2026, 12, 16, 15);
    DateTime daysAgo(int days) => now.subtract(Duration(days: days));

    late UuidValue veteran;
    late UuidValue newcomer;
    late List<Saint> saints;

    setUp(() async {
      final a = await signedInUser(sessionBuilder);
      final b = await signedInUser(sessionBuilder);
      veteran = a.build().authenticated!.authUserId;
      newcomer = b.build().authenticated!.authUserId;
      saints = await Saint.db.insert(session, [
        for (var i = 1; i <= 2; i++)
          Saint(
            name: 'Santo $i',
            slug: 'santo-$i',
            bio: 'Bio',
            status: SaintStatus.published,
          ),
      ]);
      await PlayerProfile.db.insert(session, [
        // Signed up 20 days ago, came back on day 3 and today.
        PlayerProfile(
          authUserId: veteran,
          starterGranted: true,
          createdAt: daysAgo(20),
          streak: 2,
          lastCorrectDay: '2026-12-16',
          bestStreak: 4,
          totalAnswered: 10,
          totalCorrect: 7,
        ),
        // Signed up today, never opened the starter pack.
        PlayerProfile(authUserId: newcomer, createdAt: now),
      ]);
      await UserSaintCard.db.insert(session, [
        UserSaintCard(
          authUserId: veteran,
          saintId: saints[0].id!,
          source: CardSource.starter,
          obtainedAt: daysAgo(20),
        ),
        UserSaintCard(
          authUserId: veteran,
          saintId: saints[1].id!,
          source: CardSource.daily,
          obtainedAt: daysAgo(17),
        ),
      ]);
      await LitanyRun.db.insertRow(
        session,
        LitanyRun(
          authUserId: veteran,
          score: 40,
          finished: true,
          startedAt: now,
        ),
      );
    });

    test('when computed then players, activity and the album add up', () async {
      final stats = await StatsService.compute(session, now: now);

      expect(stats.today, '2026-12-16');
      expect(stats.totalPlayers, 2);
      expect(stats.starterOpened, 1);
      expect(stats.newToday, 1);
      expect(stats.activeToday, 2);
      expect(stats.active7d, 2);
      expect(stats.active30d, 2);

      expect(stats.days, hasLength(StatsService.seriesDays));
      expect(stats.days.last.day, '2026-12-16');
      expect(stats.days.last.active, 2);
      expect(stats.days.last.litanyRuns, 1);
      final day17 = stats.days.firstWhere((d) => d.day == '2026-11-29');
      expect(day17.dailyCards, 1);

      expect(stats.albumsComplete, 1);
      expect(
        {for (final b in stats.cardBuckets) b.label: b.count},
        containsPair('Sin cartas', 1),
      );
      expect(stats.quizCorrect, 7);
      expect(stats.liveStreaks, 1);
      expect(stats.longestStreak, 4);
      expect(stats.litanyAverage, 40);
    });

    test('when computed then the veteran\'s cohort counts them back in '
        'week 1 but not later, and today\'s cohort is not measured', () async {
      final stats = await StatsService.compute(session, now: now);

      final old = stats.cohorts.firstWhere(
        (c) => c.size == 1 && c.measured7 == 1,
      );
      expect(old.back7, 1);
      expect(old.measured30, 0);
      final fresh = stats.cohorts.first;
      expect(fresh.weekStart, '2026-12-14');
      expect(fresh.measured7, 0);
    });

    test('when a player without admin asks then it is refused', () async {
      final user = await signedInUser(sessionBuilder);
      expect(
        () => endpoints.adminStats.overview(user),
        throwsA(isA<ServerpodInsufficientAccessException>()),
      );
    });

    test('when an admin asks then the numbers come back', () async {
      final admin = await signedInUser(sessionBuilder, scopes: {Scope.admin});
      final stats = await endpoints.adminStats.overview(admin);
      expect(stats.totalPlayers, 2);
    });
  });

  withServerpod('Given a published saint with a YouTube link', (
    sessionBuilder,
    endpoints,
  ) {
    final session = sessionBuilder.build();
    late Saint saint;
    final anonymous = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.unauthenticated(),
    );

    setUp(() async {
      saint = await Saint.db.insertRow(
        session,
        Saint(
          name: 'Santo leído',
          slug: 'santo-leido',
          bio: 'Bio',
          status: SaintStatus.published,
          youtubeUrl: 'https://youtube.com/watch?v=x',
        ),
      );
    });

    test('when a player opens the page twice the same day then it counts '
        'once, and every anonymous read counts', () async {
      final reader = await signedInUser(sessionBuilder);
      await endpoints.saint.detail(reader, saint.id!);
      await endpoints.saint.detail(reader, saint.id!);
      await endpoints.saint.detail(anonymous, saint.id!);
      await endpoints.saint.detail(anonymous, saint.id!);
      await endpoints.saint.trackYoutube(reader, saint.id!);
      await endpoints.saint.trackYoutube(anonymous, saint.id!);

      final stats = await StatsService.compute(session);
      expect(stats.days.last.views, 3);
      expect(stats.days.last.youtube, 2);
      expect(stats.views30d, 3);
      expect(stats.topSaints.single.name, 'Santo leído');
      expect(stats.topSaints.single.views, 3);
      expect(stats.topSaints.single.youtube, 2);
      // Reading counts as being active.
      expect(stats.activeToday, 1);
    });

    test('when an admin opens the page then it is not counted', () async {
      final admin = await signedInUser(sessionBuilder, scopes: {Scope.admin});
      await endpoints.saint.detail(admin, saint.id!);
      await endpoints.saint.trackYoutube(admin, saint.id!);

      expect(await SaintEvent.db.count(session), 0);
    });

    test('when the YouTube tap names a saint that does not exist then '
        'nothing breaks and nothing is counted', () async {
      await endpoints.saint.trackYoutube(anonymous, saint.id! + 999);

      expect(await SaintEvent.db.count(session), 0);
    });

    test('when the player deletes the account then their reads go with it, '
        'and anonymous ones stay', () async {
      final reader = await signedInUser(sessionBuilder);
      await endpoints.saint.detail(reader, saint.id!);
      await endpoints.saint.detail(anonymous, saint.id!);

      await AccountService.delete(
        session,
        reader.build().authenticated!.authUserId,
        confirmation: AccountService.confirmationWord,
      );

      final left = await SaintEvent.db.find(session);
      expect(left.single.authUserId, isNull);
    });
  });
}
