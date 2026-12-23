import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../admin/admin_scope.dart';
import '../generated/protocol.dart';
import '../util/argentina_day.dart';

/// Records [SaintEvent]s. Never throws: a lost count must not break the page.
class SaintEvents {
  static Future<void> record(
    Session session,
    int saintId,
    SaintEventKind kind,
  ) async {
    try {
      final auth = session.authenticated;
      if (auth != null && auth.scopes.contains(AppScope.admin)) return;
      final user = auth?.authUserId;
      // A signed-in reader counts once a day; the unique index drops the
      // rest without a round trip to check first. A tap on a saint that is
      // gone or unpublished inserts nothing.
      await session.db.unsafeExecute(
        'INSERT INTO saint_event ("saintId", kind, "authUserId", day) '
        r'SELECT id, $2, $3::uuid, $4 FROM saint '
        r"WHERE id = $1 AND status = 'published' "
        'ON CONFLICT DO NOTHING',
        parameters: QueryParameters.positional([
          saintId,
          kind.name,
          user?.uuid,
          todayKey(),
        ]),
      );
    } catch (e, stack) {
      session.log(
        'Could not record $kind of saint $saintId',
        level: LogLevel.warning,
        exception: e,
        stackTrace: stack,
      );
    }
  }
}
