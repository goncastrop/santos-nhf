import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../social/profile_service.dart';
import 'push_sender.dart';

/// Push notifications: the devices of each player, what they turned off,
/// and sending.
///
/// Sending is best-effort and never throws, like the emails: a notification
/// that does not go out must not undo the move that caused it.
class PushService {
  /// Replaced by the Firebase sender once it is configured, and by a
  /// recording one in the tests.
  static PushSender sender = const LogPushSender();

  /// Longer than any FCM token, short enough not to be a way to store junk.
  static const maxTokenLength = 4096;

  /// A player rarely has more than a phone and a browser; past this many the
  /// least recently seen go, since tokens of reinstalled apps pile up.
  static const maxDevicesPerPlayer = 10;

  /// Remembers [token] as one of [authUserId]'s devices. A token that was
  /// someone else's (another account signed in on the same phone) moves to
  /// this player.
  static Future<void> register(
    Session session,
    UuidValue authUserId,
    String token,
    PushPlatform platform,
  ) async {
    final clean = token.trim();
    if (clean.isEmpty || clean.length > maxTokenLength) {
      throw PushException(message: 'El token de notificaciones no es válido.');
    }
    final now = DateTime.now().toUtc();
    await session.db.transaction((tx) async {
      await PushDevice.db.upsertRow(
        session,
        PushDevice(
          authUserId: authUserId,
          token: clean,
          platform: platform,
          createdAt: now,
          lastSeenAt: now,
        ),
        conflictColumns: (t) => [t.token],
        transaction: tx,
      );
      final devices = await PushDevice.db.find(
        session,
        where: (t) => t.authUserId.equals(authUserId),
        orderBy: (t) => t.lastSeenAt.desc(),
        transaction: tx,
      );
      if (devices.length > maxDevicesPerPlayer) {
        await PushDevice.db.delete(
          session,
          devices.sublist(maxDevicesPerPlayer),
          transaction: tx,
        );
      }
    });
  }

  /// Forgets [token] when the player signs out on that device. Only their
  /// own: a token is not a secret, so nobody can unregister someone else's.
  static Future<void> unregister(
    Session session,
    UuidValue authUserId,
    String token,
  ) async {
    await PushDevice.db.deleteWhere(
      session,
      where: (t) =>
          t.token.equals(token.trim()) & t.authUserId.equals(authUserId),
    );
  }

  static Future<PushPreferences> preferences(
    Session session,
    UuidValue authUserId,
  ) async {
    final profile = await ProfileService.byUserId(session, authUserId);
    return PushPreferences(muted: _mutedOf(profile));
  }

  /// Turns one kind of notification on or off.
  static Future<PushPreferences> setEnabled(
    Session session,
    UuidValue authUserId,
    PushTopic topic,
    bool enabled,
  ) async {
    return session.db.transaction((tx) async {
      final profile = await ProfileService.ensure(
        session,
        authUserId,
        transaction: tx,
      );
      final muted = _mutedOf(profile).toSet();
      enabled ? muted.remove(topic) : muted.add(topic);
      final ordered = [
        for (final t in PushTopic.values)
          if (muted.contains(t)) t,
      ];
      await PlayerProfile.db.updateRow(
        session,
        profile.copyWith(mutedPushTopics: ordered),
        columns: (t) => [t.mutedPushTopics],
        transaction: tx,
      );
      return PushPreferences(muted: ordered);
    });
  }

  /// Sends [message] to every device of [authUserId], unless they turned
  /// [topic] off. Devices whose token stopped working are forgotten.
  static Future<void> notify(
    Session session,
    UuidValue authUserId,
    PushTopic topic,
    PushMessage message,
  ) async {
    try {
      final profile = await ProfileService.byUserId(session, authUserId);
      if (_mutedOf(profile).contains(topic)) return;
      final devices = await PushDevice.db.find(
        session,
        where: (t) => t.authUserId.equals(authUserId),
      );
      final stale = <PushDevice>[];
      for (final device in devices) {
        final outcome = await _sendOne(session, device, message);
        if (outcome == PushOutcome.invalidToken) stale.add(device);
      }
      if (stale.isNotEmpty) await PushDevice.db.delete(session, stale);
    } catch (e, stack) {
      session.log(
        'Could not send a push notification to $authUserId',
        level: LogLevel.error,
        exception: e,
        stackTrace: stack,
      );
    }
  }

  static Future<PushOutcome> _sendOne(
    Session session,
    PushDevice device,
    PushMessage message,
  ) async {
    try {
      return await sender.send(session, device.token, message);
    } catch (e, stack) {
      session.log(
        'Push to one device failed',
        level: LogLevel.warning,
        exception: e,
        stackTrace: stack,
      );
      return PushOutcome.failed;
    }
  }

  static List<PushTopic> _mutedOf(PlayerProfile? profile) =>
      profile?.mutedPushTopics ?? const [];
}
