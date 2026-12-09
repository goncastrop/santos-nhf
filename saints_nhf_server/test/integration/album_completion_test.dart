import 'package:saints_nhf_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'auth_test_helper.dart';
import 'test_tools/serverpod_test_tools.dart';

UuidValue _idOf(TestSessionBuilder b) => b.build().authenticated!.authUserId;

void main() {
  withServerpod('Given a catalog of three published saints', (
    sessionBuilder,
    endpoints,
  ) {
    final session = sessionBuilder.build();
    late List<Saint> saints;
    late TestSessionBuilder early;
    late TestSessionBuilder late_;
    late TestSessionBuilder partial;

    /// Gives [player] the first [count] saints, the newest at [last].
    Future<void> give(
      TestSessionBuilder player,
      int count,
      DateTime last,
    ) async {
      final id = _idOf(player);
      await PlayerProfile.db.insertRow(
        session,
        PlayerProfile(authUserId: id, starterGranted: true),
      );
      await UserSaintCard.db.insert(session, [
        for (var i = 0; i < count; i++)
          UserSaintCard(
            authUserId: id,
            saintId: saints[i].id!,
            source: CardSource.daily,
            obtainedAt: last.subtract(Duration(days: count - 1 - i)),
          ),
      ]);
    }

    setUp(() async {
      saints = await Saint.db.insert(session, [
        for (var i = 1; i <= 3; i++)
          Saint(
            name: 'Santo $i',
            slug: 'santo-$i',
            bio: 'Bio',
            status: SaintStatus.published,
          ),
      ]);
      early = await signedInUser(sessionBuilder);
      late_ = await signedInUser(sessionBuilder);
      partial = await signedInUser(sessionBuilder);
      // late_ is given its cards first, so insertion order cannot be what
      // puts early ahead.
      await give(late_, 3, DateTime.utc(2026, 12, 5));
      await give(early, 3, DateTime.utc(2026, 12, 1));
      await give(partial, 2, DateTime.utc(2026, 11, 1));
    });

    test(
      'when the album is complete then the overview says since when',
      () async {
        final overview = await endpoints.collection.overview(early);
        expect(overview.albumCompletedAt, DateTime.utc(2026, 12, 1));

        final incomplete = await endpoints.collection.overview(partial);
        expect(incomplete.albumCompletedAt, isNull);
      },
    );

    test('when two players tie on cards then the one who completed first '
        'ranks higher and both carry the date', () async {
      final board = await endpoints.leaderboard.top(early);
      expect(board.byCards.map((e) => e.authUserId), [
        _idOf(early),
        _idOf(late_),
        _idOf(partial),
      ]);
      expect(board.byCards[0].completedAt, DateTime.utc(2026, 12, 1));
      expect(board.byCards[1].completedAt, DateTime.utc(2026, 12, 5));
      expect(board.byCards[2].completedAt, isNull);
    });

    test('when a new saint is published then nobody has the album complete '
        'until they get it', () async {
      await Saint.db.insertRow(
        session,
        Saint(
          name: 'Santo 4',
          slug: 'santo-4',
          bio: 'Bio',
          status: SaintStatus.published,
        ),
      );

      final overview = await endpoints.collection.overview(early);
      expect(overview.albumCompletedAt, isNull);
      expect(overview.canClaimToday, isTrue);

      final claimed = await endpoints.collection.claimDaily(early);
      final after = await endpoints.collection.overview(early);
      expect(after.albumCompletedAt, claimed.card.obtainedAt);
    });

    test(
      'when a friend has the album complete then their summary says so',
      () async {
        final mine = await endpoints.friends.me(early);
        final theirs = await endpoints.friends.me(late_);
        await endpoints.friends.addByCode(early, theirs.friendCode);

        final friends = await endpoints.friends.list(early);
        expect(friends.single.albumCompletedAt, DateTime.utc(2026, 12, 5));
        expect(mine.albumCompletedAt, DateTime.utc(2026, 12, 1));
      },
    );
  });
}
