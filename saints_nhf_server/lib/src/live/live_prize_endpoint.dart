import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import 'live_prize_service.dart';

/// The physical prizes of the live trivia, for the player who won them.
class LivePrizeEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<MyPrizes> mine(Session session) =>
      LivePrizeService.mine(session, session.authenticated!.authUserId);

  /// Claims the prize, sharing [email] with the team for the delivery.
  Future<MyPrizes> claim(Session session, int prizeId, String email) async {
    final me = session.authenticated!.authUserId;
    await LivePrizeService.claim(session, me, prizeId, email);
    return LivePrizeService.mine(session, me);
  }
}
