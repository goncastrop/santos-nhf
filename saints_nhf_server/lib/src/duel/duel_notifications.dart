import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../push/push_sender.dart';
import '../push/push_service.dart';
import '../social/profile_service.dart';
import 'duel_service.dart';

/// The push notification a move causes for the other player, if any.
///
/// It comes from comparing the duel before and after the move, not from the
/// move itself: the phone hears about a change of turn, not about every step,
/// so a round of attack, defense and answers rings once and not three times.
class DuelNotifications {
  /// What mattered of the duel before the move; null for a new duel.
  static DuelMark? mark(Duel? duel) =>
      duel == null ? null : DuelMark(duel.status, duel.turnOf);

  static Future<DuelMark?> markOf(Session session, int duelId) async =>
      mark(await Duel.db.findById(session, duelId));

  /// Notifies the human in [duelId] who did not make the move. Never throws.
  static Future<void> afterMove(
    Session session,
    int duelId, {
    required UuidValue actor,
    required DuelMark? before,
  }) async {
    try {
      final duel = await Duel.db.findById(session, duelId);
      if (duel == null || duel.isVsMachine) return;
      final other = duel.challengerId == actor
          ? duel.opponentId
          : duel.challengerId;
      if (other == DuelService.machineId) return;
      final name = ProfileService.nameOf(
        await ProfileService.byUserId(session, actor),
      );
      final body = _bodyFor(duel, other, name, before);
      if (body == null) return;
      await PushService.notify(
        session,
        other,
        PushTopic.duels,
        PushMessage(
          title: 'Duelo con $name',
          body: body,
          data: {'duelId': '$duelId'},
          collapseKey: 'duel-$duelId',
        ),
      );
    } catch (e, stack) {
      session.log(
        'Could not work out the duel notification for $duelId',
        level: LogLevel.error,
        exception: e,
        stackTrace: stack,
      );
    }
  }

  static String? _bodyFor(
    Duel duel,
    UuidValue other,
    String name,
    DuelMark? before,
  ) {
    switch (duel.status) {
      case DuelStatus.pendingDeck:
        return before == null ? '$name te desafió a un duelo.' : null;
      case DuelStatus.declined:
        return before?.status == DuelStatus.declined
            ? null
            : '$name no aceptó el duelo.';
      case DuelStatus.finished:
        if (before?.status == DuelStatus.finished) return null;
        final mine = duel.challengerId == other
            ? duel.challengerScore
            : duel.opponentScore;
        final theirs = duel.challengerId == other
            ? duel.opponentScore
            : duel.challengerScore;
        final score = '$mine a $theirs';
        if (duel.winnerId == null) return 'Terminó empatado, $score.';
        return duel.winnerId == other
            ? '¡Ganaste $score!'
            : 'Ganó $name, $score.';
      case DuelStatus.active:
        if (before?.status == DuelStatus.pendingDeck) {
          return duel.turnOf == other
              ? '$name aceptó el duelo. Te toca empezar.'
              : '$name aceptó el duelo. Empieza $name.';
        }
        if (duel.turnOf != other) return null;
        return before?.turnOf == other ? null : 'Te toca jugar.';
    }
  }
}

/// The part of a duel that decides the notification.
class DuelMark {
  const DuelMark(this.status, this.turnOf);

  final DuelStatus status;
  final UuidValue? turnOf;
}
