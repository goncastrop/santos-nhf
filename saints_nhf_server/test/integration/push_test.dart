import 'package:saints_nhf_server/src/generated/protocol.dart';
import 'package:saints_nhf_server/src/push/push_sender.dart';
import 'package:saints_nhf_server/src/push/push_service.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import 'auth_test_helper.dart';
import 'test_tools/serverpod_test_tools.dart';

UuidValue _idOf(TestSessionBuilder b) => b.build().authenticated!.authUserId;

/// Keeps what would have gone to Firebase. Tokens in [invalid] answer as
/// FCM does for an uninstalled app.
class _RecordingSender implements PushSender {
  final sent = <(String, PushMessage)>[];
  final invalid = <String>{};

  @override
  Future<PushOutcome> send(
    Session session,
    String token,
    PushMessage message,
  ) async {
    if (invalid.contains(token)) return PushOutcome.invalidToken;
    sent.add((token, message));
    return PushOutcome.sent;
  }

  List<String> bodiesTo(String token) => [
    for (final (t, m) in sent)
      if (t == token) m.body,
  ];
}

void main() {
  late _RecordingSender sender;

  setUp(() {
    sender = _RecordingSender();
    PushService.sender = sender;
  });
  tearDown(() => PushService.sender = const LogPushSender());

  withServerpod('Given two players', (sessionBuilder, endpoints) {
    final session = sessionBuilder.build();
    late TestSessionBuilder alice;
    late TestSessionBuilder bob;

    setUp(() async {
      alice = await signedInUser(sessionBuilder);
      bob = await signedInUser(sessionBuilder);
    });

    Future<List<String>> tokensOf(TestSessionBuilder user) async => [
      for (final d in await PushDevice.db.find(
        session,
        where: (t) => t.authUserId.equals(_idOf(user)),
        orderBy: (t) => t.token,
      ))
        d.token,
    ];

    test('when a device registers twice then it is stored once, and when '
        'another account signs in on it then the token moves', () async {
      await endpoints.push.registerDevice(
        alice,
        'phone-1',
        PushPlatform.android,
      );
      await endpoints.push.registerDevice(
        alice,
        'phone-1',
        PushPlatform.android,
      );
      expect(await tokensOf(alice), ['phone-1']);

      await endpoints.push.registerDevice(bob, 'phone-1', PushPlatform.android);
      expect(await tokensOf(alice), isEmpty);
      expect(await tokensOf(bob), ['phone-1']);
    });

    test('when unregistering then only the caller\'s own token goes', () async {
      await endpoints.push.registerDevice(bob, 'phone-b', PushPlatform.android);
      await endpoints.push.unregisterDevice(alice, 'phone-b');
      expect(await tokensOf(bob), ['phone-b']);

      await endpoints.push.unregisterDevice(bob, 'phone-b');
      expect(await tokensOf(bob), isEmpty);
    });

    test('when the token is empty then it is refused', () async {
      await expectLater(
        endpoints.push.registerDevice(alice, '  ', PushPlatform.web),
        throwsA(isA<PushException>()),
      );
    });

    test('when a player has more devices than the limit then the least '
        'recently seen are dropped', () async {
      for (var i = 0; i <= PushService.maxDevicesPerPlayer; i++) {
        await endpoints.push.registerDevice(
          alice,
          'phone-${i.toString().padLeft(2, '0')}',
          PushPlatform.android,
        );
      }
      final tokens = await tokensOf(alice);
      expect(tokens, hasLength(PushService.maxDevicesPerPlayer));
      expect(tokens, isNot(contains('phone-00')));
    });

    test('when a topic is muted then nothing is sent for it, and turning it '
        'back on sends again', () async {
      await endpoints.push.registerDevice(bob, 'phone-b', PushPlatform.android);
      const message = PushMessage(title: 'T', body: 'B');

      final prefs = await endpoints.push.setTopicEnabled(
        bob,
        PushTopic.duels,
        false,
      );
      expect(prefs.muted, [PushTopic.duels]);
      expect((await endpoints.push.preferences(bob)).muted, [PushTopic.duels]);
      await PushService.notify(session, _idOf(bob), PushTopic.duels, message);
      expect(sender.sent, isEmpty);

      await endpoints.push.setTopicEnabled(bob, PushTopic.duels, true);
      await PushService.notify(session, _idOf(bob), PushTopic.duels, message);
      expect(sender.bodiesTo('phone-b'), ['B']);
    });

    test('when a token is no longer valid then the device is forgotten and '
        'the others still get the message', () async {
      await endpoints.push.registerDevice(bob, 'old', PushPlatform.android);
      await endpoints.push.registerDevice(bob, 'new', PushPlatform.android);
      sender.invalid.add('old');

      await PushService.notify(
        session,
        _idOf(bob),
        PushTopic.duels,
        const PushMessage(title: 'T', body: 'B'),
      );
      expect(sender.bodiesTo('new'), ['B']);
      expect(await tokensOf(bob), ['new']);
    });

    test('when the sender fails then notify does not throw', () async {
      PushService.sender = _ThrowingSender();
      await endpoints.push.registerDevice(bob, 'phone-b', PushPlatform.android);
      await PushService.notify(
        session,
        _idOf(bob),
        PushTopic.duels,
        const PushMessage(title: 'T', body: 'B'),
      );
      expect(await tokensOf(bob), ['phone-b']);
    });

    test('when the account is deleted then its devices go too', () async {
      await endpoints.push.registerDevice(bob, 'phone-b', PushPlatform.android);
      await endpoints.account.deleteMyAccount(bob, 'BORRAR');
      expect(await PushDevice.db.count(session), 0);
    });
  });

  withServerpod('Given two friends with cards and a phone each', (
    sessionBuilder,
    endpoints,
  ) {
    final session = sessionBuilder.build();
    late TestSessionBuilder alice;
    late TestSessionBuilder bob;
    late List<int> deck;

    setUp(() async {
      alice = await signedInUser(sessionBuilder);
      bob = await signedInUser(sessionBuilder);
      final saints = await Saint.db.insert(session, [
        for (var i = 1; i <= 5; i++)
          Saint(
            name: 'santo-$i',
            slug: 'santo-$i',
            bio: 'Bio',
            status: SaintStatus.published,
          ),
      ]);
      deck = saints.map((s) => s.id!).toList();
      await Question.db.insert(session, [
        for (final s in saints)
          Question(
            saintId: s.id!,
            prompt: 'Pregunta',
            options: const ['A', 'B', 'C', 'D'],
            correctIndex: 0,
          ),
      ]);
      for (final user in [alice, bob]) {
        await UserSaintCard.db.insert(session, [
          for (final s in saints)
            UserSaintCard(
              authUserId: _idOf(user),
              saintId: s.id!,
              source: CardSource.starter,
            ),
        ]);
      }
      final bobProfile = await endpoints.friends.me(bob);
      await endpoints.friends.addByCode(alice, bobProfile.friendCode);
      await endpoints.friends.setDisplayName(alice, 'Alicia');
      await endpoints.friends.setDisplayName(bob, 'Bruno');
      await endpoints.push.registerDevice(
        alice,
        'phone-a',
        PushPlatform.android,
      );
      await endpoints.push.registerDevice(bob, 'phone-b', PushPlatform.ios);
    });

    test('when challenged then the opponent hears about it, and when '
        'declined the challenger does', () async {
      await endpoints.duel.dealHand(alice);
      final duel = await endpoints.duel.challenge(alice, _idOf(bob), deck);
      expect(sender.bodiesTo('phone-b'), ['Alicia te desafió a un duelo.']);
      final (_, message) = sender.sent.single;
      expect(message.title, 'Duelo con Alicia');
      expect(message.data, {'duelId': '${duel.duelId}'});
      expect(message.collapseKey, 'duel-${duel.duelId}');

      await endpoints.duel.decline(bob, duel.duelId);
      expect(sender.bodiesTo('phone-a'), ['Bruno no aceptó el duelo.']);
    });

    test('when a round is played then each turn rings once on the phone of '
        'the player who has to move', () async {
      await endpoints.duel.dealHand(alice);
      final duel = await endpoints.duel.challenge(alice, _idOf(bob), deck);
      await endpoints.duel.dealHand(bob);
      final accepted = await endpoints.duel.accept(bob, duel.duelId, deck);
      expect(
        sender.bodiesTo('phone-a').last,
        accepted.attackerIsMe
            ? 'Bruno aceptó el duelo. Empieza Bruno.'
            : 'Bruno aceptó el duelo. Te toca empezar.',
      );

      final (attacker, defender, defenderPhone) = accepted.attackerIsMe
          ? (bob, alice, 'phone-a')
          : (alice, bob, 'phone-b');
      final before = sender.bodiesTo(defenderPhone).length;

      var v = await endpoints.duel.attack(
        attacker,
        duel.duelId,
        ScoreCategory.viajes,
        deck.last,
      );
      // Choosing the card is not the end of the turn: the answer is.
      expect(sender.bodiesTo(defenderPhone), hasLength(before));
      await endpoints.duel.answer(
        attacker,
        v.duelId,
        v.pendingQuestion!.options.indexOf('A'),
      );
      expect(sender.bodiesTo(defenderPhone).sublist(before), [
        'Te toca jugar.',
      ]);

      // The defender ends the round and attacks next: their own turn
      // rings nowhere, and the old attacker is only waiting.
      final count = sender.sent.length;
      v = await endpoints.duel.defend(defender, duel.duelId, deck.first);
      await endpoints.duel.answer(
        defender,
        v.duelId,
        v.pendingQuestion!.options.indexOf('A'),
      );
      expect(sender.sent, hasLength(count));
    });

    test('when playing the machine then nothing is sent', () async {
      await endpoints.duel.dealHand(alice);
      await endpoints.duel.createVsMachine(alice, deck);
      expect(sender.sent, isEmpty);
    });
  });
}

class _ThrowingSender implements PushSender {
  @override
  Future<PushOutcome> send(Session session, String token, PushMessage m) =>
      throw StateError('FCM is down');
}
