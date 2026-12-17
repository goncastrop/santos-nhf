/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// One Argentina day of activity.
abstract class DailyStat
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DailyStat._({
    required this.day,
    required this.active,
    required this.newPlayers,
    required this.dailyCards,
    required this.duels,
    required this.litanyRuns,
    required this.liveAnswers,
  });

  factory DailyStat({
    required String day,
    required int active,
    required int newPlayers,
    required int dailyCards,
    required int duels,
    required int litanyRuns,
    required int liveAnswers,
  }) = _DailyStatImpl;

  factory DailyStat.fromJson(Map<String, dynamic> jsonSerialization) {
    return DailyStat(
      day: jsonSerialization['day'] as String,
      active: jsonSerialization['active'] as int,
      newPlayers: jsonSerialization['newPlayers'] as int,
      dailyCards: jsonSerialization['dailyCards'] as int,
      duels: jsonSerialization['duels'] as int,
      litanyRuns: jsonSerialization['litanyRuns'] as int,
      liveAnswers: jsonSerialization['liveAnswers'] as int,
    );
  }

  /// `yyyy-MM-dd`.
  String day;

  int active;

  int newPlayers;

  int dailyCards;

  int duels;

  int litanyRuns;

  int liveAnswers;

  /// Returns a shallow copy of this [DailyStat]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DailyStat copyWith({
    String? day,
    int? active,
    int? newPlayers,
    int? dailyCards,
    int? duels,
    int? litanyRuns,
    int? liveAnswers,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DailyStat',
      'day': day,
      'active': active,
      'newPlayers': newPlayers,
      'dailyCards': dailyCards,
      'duels': duels,
      'litanyRuns': litanyRuns,
      'liveAnswers': liveAnswers,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DailyStat',
      'day': day,
      'active': active,
      'newPlayers': newPlayers,
      'dailyCards': dailyCards,
      'duels': duels,
      'litanyRuns': litanyRuns,
      'liveAnswers': liveAnswers,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _DailyStatImpl extends DailyStat {
  _DailyStatImpl({
    required String day,
    required int active,
    required int newPlayers,
    required int dailyCards,
    required int duels,
    required int litanyRuns,
    required int liveAnswers,
  }) : super._(
         day: day,
         active: active,
         newPlayers: newPlayers,
         dailyCards: dailyCards,
         duels: duels,
         litanyRuns: litanyRuns,
         liveAnswers: liveAnswers,
       );

  /// Returns a shallow copy of this [DailyStat]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DailyStat copyWith({
    String? day,
    int? active,
    int? newPlayers,
    int? dailyCards,
    int? duels,
    int? litanyRuns,
    int? liveAnswers,
  }) {
    return DailyStat(
      day: day ?? this.day,
      active: active ?? this.active,
      newPlayers: newPlayers ?? this.newPlayers,
      dailyCards: dailyCards ?? this.dailyCards,
      duels: duels ?? this.duels,
      litanyRuns: litanyRuns ?? this.litanyRuns,
      liveAnswers: liveAnswers ?? this.liveAnswers,
    );
  }
}
