import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import 'push_service.dart';

/// The player's devices and notification preferences.
class PushEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  UuidValue _me(Session session) => session.authenticated!.authUserId;

  /// Called by the app after signing in and whenever Firebase hands it a new
  /// token.
  Future<void> registerDevice(
    Session session,
    String token,
    PushPlatform platform,
  ) {
    return PushService.register(session, _me(session), token, platform);
  }

  /// Called by the app right before signing out on this device.
  Future<void> unregisterDevice(Session session, String token) {
    return PushService.unregister(session, _me(session), token);
  }

  Future<PushPreferences> preferences(Session session) {
    return PushService.preferences(session, _me(session));
  }

  Future<PushPreferences> setTopicEnabled(
    Session session,
    PushTopic topic,
    bool enabled,
  ) {
    return PushService.setEnabled(session, _me(session), topic, enabled);
  }
}
