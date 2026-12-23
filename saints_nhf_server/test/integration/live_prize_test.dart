import 'package:saints_nhf_server/src/account/account_service.dart';
import 'package:saints_nhf_server/src/generated/protocol.dart';
import 'package:saints_nhf_server/src/live/live_prize_service.dart';
import 'package:saints_nhf_server/src/live/live_service.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'auth_test_helper.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given a live game with a physical prize', (
    sessionBuilder,
    endpoints,
  ) {
    final session = sessionBuilder.build();
    late TestSessionBuilder admin;
    late Saint saint;
    late Question question;

    setUp(() async {
      LiveService.forgetSnapshot();
      admin = await signedInUser(sessionBuilder, scopes: {Scope.admin});
      saint = await Saint.db.insertRow(
        session,
        Saint(
          name: 'San Uno',
          slug: 'san-uno',
          bio: 'Bio',
          status: SaintStatus.published,
        ),
      );
      question = await Question.db.insertRow(
        session,
        Question(
          saintId: saint.id!,
          prompt: 'Pregunta',
          options: const ['A', 'B', 'C', 'D'],
          correctIndex: 0,
        ),
      );
    });

    tearDown(() => LiveService.clock = null);

    Future<int> announce({int physical = 1, String? name = 'Un libro'}) async {
      final view = await endpoints.adminLive.announce(
        admin,
        saint.id!,
        [question.id!],
        60,
        20,
        0,
        0,
        physicalPrizes: physical,
        physicalPrizeName: name,
      );
      return view.gameId!;
    }

    /// Plays the game with players answering right in order, each a few
    /// seconds after the one before, and one answering wrong. Returns the
    /// players best first; the wrong one is last.
    Future<List<TestSessionBuilder>> play(int gameId, {int right = 3}) async {
      await LiveService.openQuestion(session, gameId, 0);
      final players = <TestSessionBuilder>[];
      for (var i = 0; i < right; i++) {
        final game = await LiveGame.db.findById(session, gameId);
        final opened = DateTime.now().toUtc().subtract(
          Duration(seconds: 3 * i),
        );
        await LiveGame.db.updateRow(
          session,
          game!.copyWith(
            openedAt: opened,
            closesAt: opened.add(const Duration(seconds: 20)),
          ),
        );
        final player = await signedInUser(sessionBuilder);
        final view = await endpoints.live.state(sessionBuilder);
        await endpoints.live.answer(
          player,
          gameId,
          0,
          view.question!.options.indexOf('A'),
        );
        players.add(player);
      }
      final wrong = await signedInUser(sessionBuilder);
      final view = await endpoints.live.state(sessionBuilder);
      await endpoints.live.answer(
        wrong,
        gameId,
        0,
        view.question!.options.indexOf('B'),
      );
      players.add(wrong);
      await LiveService.closeQuestion(session, gameId, 0);
      await LiveService.finish(session, gameId);
      return players;
    }

    UuidValue idOf(TestSessionBuilder user) =>
        user.build().authenticated!.authUserId;

    test('when announcing a physical prize without saying what it is then '
        'it is refused', () async {
      expect(
        () => announce(name: '  '),
        throwsA(isA<LiveException>()),
      );
    });

    test('when the game ends then the best scores get the prize with a code '
        'and a week to claim it, even with no card prizes', () async {
      final gameId = await announce(physical: 2);
      final lobby = await LiveGame.db.findById(session, gameId);
      expect(lobby!.physicalPrizeName, 'Un libro');
      final players = await play(gameId);

      final prizes = await LivePrize.db.find(
        session,
        orderBy: (t) => t.rank,
      );
      expect(prizes.map((p) => p.authUserId), [
        idOf(players[0]),
        idOf(players[1]),
      ]);
      expect(prizes.map((p) => p.rank), [1, 2]);
      for (final p in prizes) {
        expect(p.code, matches(RegExp(r'^NHF-[A-Z2-9]{6}$')));
        expect(p.status, LivePrizeStatus.pending);
        expect(
          p.expiresAt.difference(DateTime.now().toUtc()).inHours,
          closeTo(LivePrizeService.claimWindow.inHours, 1),
        );
      }
      expect(prizes[0].code, isNot(prizes[1].code));

      final first = await endpoints.live.state(players[0]);
      expect(first.me!.wonPhysicalPrize, 'Un libro');
      final third = await endpoints.live.state(players[2]);
      expect(third.me!.wonPhysicalPrize, isNull);
    });

    test('when the winner claims with an email then the admin sees it, and '
        'nobody else can claim it', () async {
      final players = await play(await announce());
      final winner = players.first;

      final mine = await endpoints.livePrize.mine(winner);
      final prize = mine.prizes.single;
      expect(prize.prizeName, 'Un libro');
      expect(prize.saintName, 'San Uno');
      expect(prize.claimEmail, isNull);

      final before = await endpoints.adminPrize.list(admin);
      expect(before.single.claimEmail, isNull);

      await expectLater(
        endpoints.livePrize.claim(winner, prize.id, 'no es un mail'),
        throwsA(isA<LiveException>()),
      );
      await expectLater(
        endpoints.livePrize.claim(players[1], prize.id, 'otro@mail.com'),
        throwsA(isA<LiveException>()),
      );
      final claimed = await endpoints.livePrize.claim(
        winner,
        prize.id,
        ' ganador@mail.com ',
      );
      expect(claimed.prizes.single.status, LivePrizeStatus.claimed);
      expect(claimed.prizes.single.claimEmail, 'ganador@mail.com');

      final after = await endpoints.adminPrize.list(admin);
      expect(after.single.claimEmail, 'ganador@mail.com');
      expect(after.single.status, LivePrizeStatus.claimed);
    });

    test('when the admin types the code however then it is found, and it can '
        'be marked delivered', () async {
      await play(await announce());
      final code = (await LivePrize.db.find(session)).single.code;

      final sloppy = code.toLowerCase().replaceAll('-', ' ');
      final found = await endpoints.adminPrize.lookup(admin, sloppy);
      expect(found!.code, code);
      expect(await endpoints.adminPrize.lookup(admin, 'NHF-ZZZZZZ'), isNull);

      final delivered = await endpoints.adminPrize.markDelivered(
        admin,
        found.id,
      );
      expect(delivered.status, LivePrizeStatus.delivered);
      expect(delivered.deliveredAt, isNotNull);
    });

    test('when a week goes by unclaimed then it cannot be claimed, and the '
        'admin can pass it to the next in the ranking', () async {
      final players = await play(await announce());
      final prize = (await endpoints.livePrize.mine(players[0])).prizes.single;

      await expectLater(
        endpoints.adminPrize.passToNext(admin, prize.id),
        throwsA(isA<LiveException>()),
      );

      LiveService.clock = () => DateTime.now().add(const Duration(days: 8));
      final expired = (await endpoints.livePrize.mine(players[0])).prizes;
      expect(expired.single.expired, isTrue);
      await expectLater(
        endpoints.livePrize.claim(players[0], prize.id, 'tarde@mail.com'),
        throwsA(isA<LiveException>()),
      );

      final listed = (await endpoints.adminPrize.list(admin)).single;
      expect(listed.expired, isTrue);
      expect(listed.nextRank, 2);
      expect(listed.nextName, isNotNull);

      final passed = await endpoints.adminPrize.passToNext(admin, prize.id);
      expect(passed.rank, 2);
      expect(passed.status, LivePrizeStatus.pending);
      expect(passed.expired, isFalse);

      expect((await endpoints.livePrize.mine(players[0])).prizes, isEmpty);
      final second = await endpoints.livePrize.mine(players[1]);
      expect(second.prizes.single.prizeName, 'Un libro');

      // The one who answered wrong never scored, so after the third there
      // is nobody left.
      LiveService.clock = () => DateTime.now().add(const Duration(days: 16));
      final third = await endpoints.adminPrize.passToNext(admin, passed.id);
      expect(third.rank, 3);
      LiveService.clock = () => DateTime.now().add(const Duration(days: 24));
      await expectLater(
        endpoints.adminPrize.passToNext(admin, third.id),
        throwsA(isA<LiveException>()),
      );
    });

    test('when the winner deletes the account then the prize and the email '
        'they shared go with it', () async {
      final players = await play(await announce());
      final prize = (await endpoints.livePrize.mine(players[0])).prizes.single;
      await endpoints.livePrize.claim(players[0], prize.id, 'yo@mail.com');

      await AccountService.delete(
        session,
        idOf(players[0]),
        confirmation: AccountService.confirmationWord,
      );

      expect(await LivePrize.db.count(session), 0);
    });

    test('when a player without admin asks for the prizes then it is '
        'refused', () async {
      final player = await signedInUser(sessionBuilder);
      await expectLater(
        endpoints.adminPrize.list(player),
        throwsA(isA<ServerpodInsufficientAccessException>()),
      );
    });
  });
}
