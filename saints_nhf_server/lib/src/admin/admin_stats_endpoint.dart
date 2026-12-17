import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../stats/stats_service.dart';
import 'admin_scope.dart';

/// Usage metrics for the admin panel.
class AdminStatsEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  @override
  Set<Scope> get requiredScopes => {AppScope.admin};

  Future<AppStats> overview(Session session) => StatsService.compute(session);
}
