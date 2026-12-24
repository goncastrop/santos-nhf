import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import 'patron_service.dart';

/// The signed-in user's patron saint of the year.
class PatronEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  UuidValue _userId(Session session) => session.authenticated!.authUserId;

  /// The patrons received so far and whether one is waiting.
  Future<PatronStatus> status(Session session) =>
      PatronService.status(session, _userId(session));

  /// Receives a random patron. Once received it cannot be drawn again:
  /// another call returns the same saint.
  Future<PatronResult> receive(Session session) =>
      PatronService.receive(session, _userId(session));

  /// Keeps last year's patron for another year instead of a new one.
  Future<PatronResult> keep(Session session) =>
      PatronService.keep(session, _userId(session));
}
