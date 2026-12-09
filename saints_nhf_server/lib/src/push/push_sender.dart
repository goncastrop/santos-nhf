import 'package:serverpod/serverpod.dart';

/// One notification, as the player sees it on the phone.
class PushMessage {
  const PushMessage({
    required this.title,
    required this.body,
    this.data = const {},
    this.collapseKey,
  });

  final String title;
  final String body;

  /// Read by the app when the notification is tapped, e.g. which duel to
  /// open. FCM only carries strings here.
  final Map<String, String> data;

  /// Notifications with the same key replace each other on the phone, so a
  /// duel shows only its latest news instead of a pile of them.
  final String? collapseKey;

  @override
  String toString() => '"$title" · "$body" $data';
}

/// What happened to a message sent to one device.
enum PushOutcome {
  sent,

  /// The token is no longer valid (the app was uninstalled, or the token
  /// rotated): the device is forgotten.
  invalidToken,

  /// Anything else: logged and dropped, the device stays.
  failed,
}

/// Delivers a message to one device. The real one talks to Firebase Cloud
/// Messaging; until it is configured, [LogPushSender] writes to the log, the
/// same way the email codes do in development.
abstract class PushSender {
  Future<PushOutcome> send(Session session, String token, PushMessage message);
}

class LogPushSender implements PushSender {
  const LogPushSender();

  @override
  Future<PushOutcome> send(
    Session session,
    String token,
    PushMessage message,
  ) async {
    session.log(
      'Push (not sent, no FCM configured) to ${_short(token)}: '
      '$message',
    );
    return PushOutcome.sent;
  }

  /// The token identifies a device: only its start goes to the log.
  static String _short(String token) =>
      token.length <= 8 ? token : '${token.substring(0, 8)}…';
}
