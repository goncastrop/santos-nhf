import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../live/live_prize_service.dart';
import 'admin_scope.dart';

/// The physical prizes of the live trivia, for delivering them.
class AdminPrizeEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  @override
  Set<Scope> get requiredScopes => {AppScope.admin};

  Future<List<AdminPrize>> list(Session session) =>
      LivePrizeService.list(session);

  /// The prize with [code], for someone who writes to the show with it.
  /// Null when no prize has that code.
  Future<AdminPrize?> lookup(Session session, String code) =>
      LivePrizeService.lookup(session, code);

  Future<AdminPrize> markDelivered(Session session, int prizeId) =>
      LivePrizeService.markDelivered(session, prizeId);

  /// Gives an expired, unclaimed prize to the next in the ranking.
  Future<AdminPrize> passToNext(Session session, int prizeId) =>
      LivePrizeService.passToNext(session, prizeId);
}
