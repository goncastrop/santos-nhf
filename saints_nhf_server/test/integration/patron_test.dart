import 'package:saints_nhf_server/src/generated/protocol.dart';
import 'package:saints_nhf_server/src/patron/patron_service.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'auth_test_helper.dart';
import 'test_tools/serverpod_test_tools.dart';

UuidValue _idOf(TestSessionBuilder b) => b.build().authenticated!.authUserId;

Saint _saint(String slug, {SaintStatus status = SaintStatus.published}) =>
    Saint(name: slug, slug: slug, bio: 'Bio', status: status);

final _june26 = DateTime.utc(2026, 6, 10);
final _december26 = DateTime.utc(2026, 12, 23);
final _june27 = DateTime.utc(2027, 6, 10);

void main() {
  test('the patron offered in December is the one of the next year', () {
    expect(PatronService.yearOffered(DateTime.utc(2026, 11, 30)), 2026);
    expect(PatronService.yearOffered(DateTime.utc(2026, 12, 1)), 2027);
    expect(PatronService.yearOffered(DateTime.utc(2027, 1, 1)), 2027);
  });

  withServerpod('Given three published saints and a draft', (
    sessionBuilder,
    endpoints,
  ) {
    final session = sessionBuilder.build();
    late TestSessionBuilder user;
    late UuidValue me;
    late List<Saint> saints;

    Future<int> cards() => UserSaintCard.db.count(
      session,
      where: (t) => t.authUserId.equals(me),
    );

    setUp(() async {
      user = await signedInUser(sessionBuilder);
      me = _idOf(user);
      saints = await Saint.db.insert(session, [
        for (var i = 1; i <= 3; i++) _saint('santo-$i'),
        _saint('borrador', status: SaintStatus.draft),
      ]);
    });

    test('when receiving a patron then it comes with its card and a second '
        'call returns the same saint', () async {
      final before = await endpoints.patron.status(user);
      expect(before.patrons, isEmpty);
      expect(before.receivableYear, isNotNull);

      final first = await endpoints.patron.receive(user);
      expect(first.year, before.receivableYear);
      expect(first.cardIsNew, isTrue);
      expect(first.card.saint.slug, isNot('borrador'));
      expect(first.status.receivableYear, isNull);

      final second = await endpoints.patron.receive(user);
      expect(second.card.saint.id, first.card.saint.id);
      expect(second.cardIsNew, isFalse);
      expect(await cards(), 1);
      expect(await YearPatron.db.count(session), 1);
    });

    test('when the card came with the patron then no call sends the apps a '
        'source that older builds cannot read', () async {
      final result = await endpoints.patron.receive(user);
      final saintId = result.card.saint.id;
      final row = await UserSaintCard.db.findFirstRow(
        session,
        where: (t) => t.authUserId.equals(me) & t.saintId.equals(saintId),
      );
      expect(row!.source, CardSource.patron);

      final overview = await endpoints.collection.overview(user);
      final detail = await endpoints.saint.detail(user, saintId);
      final sent = [
        result.card.source,
        detail.card!.source,
        for (final c in overview.cards) c.source,
      ];
      expect(overview.cards.map((c) => c.saint.id), contains(saintId));
      expect(sent, isNot(contains(CardSource.patron)));
    });

    test('when the card was already in the album then it is not given '
        'twice', () async {
      await UserSaintCard.db.insert(session, [
        for (final s in saints)
          UserSaintCard(
            authUserId: me,
            saintId: s.id!,
            source: CardSource.starter,
          ),
      ]);
      final result = await endpoints.patron.receive(user);
      expect(result.cardIsNew, isFalse);
      expect(result.card.source, CardSource.starter);
      expect(await cards(), saints.length);
    });

    test('when receiving one each year then none repeats until all of them '
        'came', () async {
      final seen = <int>{};
      for (var year = 2026; year < 2029; year++) {
        final r = await PatronService.receive(
          session,
          me,
          now: DateTime.utc(year, 3),
        );
        expect(r.year, year);
        expect(seen.add(r.card.saint.id), isTrue);
      }
      final again = await PatronService.receive(
        session,
        me,
        now: DateTime.utc(2029, 3),
      );
      expect(seen, contains(again.card.saint.id));
      expect(again.status.patrons.map((p) => p.year), [2029, 2028, 2027, 2026]);
    });

    test('when December comes then last year\'s patron can be kept', () async {
      final first = await PatronService.receive(session, me, now: _june26);
      final june = await PatronService.status(session, me, now: _june26);
      expect(june.receivableYear, isNull);
      expect(june.keepable, isNull);

      final december = await PatronService.status(
        session,
        me,
        now: _december26,
      );
      expect(december.receivableYear, 2027);
      expect(december.keepable!.id, first.card.saint.id);

      final kept = await PatronService.keep(session, me, now: _december26);
      expect(kept.year, 2027);
      expect(kept.card.saint.id, first.card.saint.id);
      expect(kept.cardIsNew, isFalse);
      final next = await PatronService.status(session, me, now: _june27);
      expect(next.receivableYear, isNull);
    });

    test('when there is no patron of last year then there is none to '
        'keep', () async {
      await expectLater(
        endpoints.patron.keep(user),
        throwsA(isA<CollectionException>()),
      );
      expect(await YearPatron.db.count(session), 0);
    });

    test('when the patron is withdrawn from the catalog then another one can '
        'be received', () async {
      final first = await endpoints.patron.receive(user);
      final saint = await Saint.db.findById(session, first.card.saint.id);
      await Saint.db.updateRow(
        session,
        saint!.copyWith(status: SaintStatus.draft),
      );
      final status = await endpoints.patron.status(user);
      expect(status.patrons, isEmpty);
      expect(status.receivableYear, first.year);

      final second = await endpoints.patron.receive(user);
      expect(second.card.saint.id, isNot(first.card.saint.id));
      expect(await YearPatron.db.count(session), 1);
    });

    test('when the account is deleted then its patrons go too', () async {
      await endpoints.patron.receive(user);
      await endpoints.account.deleteMyAccount(user, 'BORRAR');
      expect(await YearPatron.db.count(session), 0);
    });

    test('when unauthenticated then there is no patron', () async {
      await expectLater(
        endpoints.patron.status(
          sessionBuilder.copyWith(
            authentication: AuthenticationOverride.unauthenticated(),
          ),
        ),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });
  });

  withServerpod(
    'Given a player who taps twice',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      test('when both calls race then only one patron is given', () async {
        final session = sessionBuilder.build();
        final user = await signedInUser(sessionBuilder);
        final saints = await Saint.db.insert(session, [
          for (var i = 1; i <= 8; i++) _saint('carrera-$i'),
        ]);
        addTearDown(() async {
          await endpoints.account.deleteMyAccount(user, 'BORRAR');
          await Saint.db.delete(session, saints);
        });
        final results = await Future.wait([
          for (var i = 0; i < 4; i++) endpoints.patron.receive(user),
        ]);
        expect(results.map((r) => r.card.saint.id).toSet(), hasLength(1));
        expect(results.where((r) => r.cardIsNew), hasLength(1));
      });
    },
  );
}
