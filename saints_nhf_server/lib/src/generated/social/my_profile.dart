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
import 'package:serverpod/serverpod.dart' as _is;

/// The caller's public identity and stats.
abstract class MyProfile
    implements _is.SerializableModel, _is.ProtocolSerialization {
  MyProfile._({
    required this.authUserId,
    required this.displayName,
    required this.friendCode,
    required this.cards,
    required this.streak,
    required this.bestStreak,
    required this.duelsWon,
    required this.duelsPlayed,
    this.albumCompletedAt,
  });

  factory MyProfile({
    required _is.UuidValue authUserId,
    required String displayName,
    required String friendCode,
    required int cards,
    required int streak,
    required int bestStreak,
    required int duelsWon,
    required int duelsPlayed,
    DateTime? albumCompletedAt,
  }) = _MyProfileImpl;

  factory MyProfile.fromJson(Map<String, dynamic> jsonSerialization) {
    return MyProfile(
      authUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      displayName: jsonSerialization['displayName'] as String,
      friendCode: jsonSerialization['friendCode'] as String,
      cards: jsonSerialization['cards'] as int,
      streak: jsonSerialization['streak'] as int,
      bestStreak: jsonSerialization['bestStreak'] as int,
      duelsWon: jsonSerialization['duelsWon'] as int,
      duelsPlayed: jsonSerialization['duelsPlayed'] as int,
      albumCompletedAt: jsonSerialization['albumCompletedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['albumCompletedAt'],
            ),
    );
  }

  _is.UuidValue authUserId;

  String displayName;

  String friendCode;

  int cards;

  int streak;

  int bestStreak;

  int duelsWon;

  int duelsPlayed;

  /// See CollectionOverview.albumCompletedAt.
  DateTime? albumCompletedAt;

  /// Returns a shallow copy of this [MyProfile]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MyProfile copyWith({
    _is.UuidValue? authUserId,
    String? displayName,
    String? friendCode,
    int? cards,
    int? streak,
    int? bestStreak,
    int? duelsWon,
    int? duelsPlayed,
    DateTime? albumCompletedAt = const _is.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MyProfile',
      'authUserId': authUserId.toJson(),
      'displayName': displayName,
      'friendCode': friendCode,
      'cards': cards,
      'streak': streak,
      'bestStreak': bestStreak,
      'duelsWon': duelsWon,
      'duelsPlayed': duelsPlayed,
      if (albumCompletedAt != null)
        'albumCompletedAt': albumCompletedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MyProfile',
      'authUserId': authUserId.toJson(),
      'displayName': displayName,
      'friendCode': friendCode,
      'cards': cards,
      'streak': streak,
      'bestStreak': bestStreak,
      'duelsWon': duelsWon,
      'duelsPlayed': duelsPlayed,
      if (albumCompletedAt != null)
        'albumCompletedAt': albumCompletedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _MyProfileImpl extends MyProfile {
  _MyProfileImpl({
    required _is.UuidValue authUserId,
    required String displayName,
    required String friendCode,
    required int cards,
    required int streak,
    required int bestStreak,
    required int duelsWon,
    required int duelsPlayed,
    DateTime? albumCompletedAt,
  }) : super._(
         authUserId: authUserId,
         displayName: displayName,
         friendCode: friendCode,
         cards: cards,
         streak: streak,
         bestStreak: bestStreak,
         duelsWon: duelsWon,
         duelsPlayed: duelsPlayed,
         albumCompletedAt: albumCompletedAt,
       );

  /// Returns a shallow copy of this [MyProfile]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MyProfile copyWith({
    _is.UuidValue? authUserId,
    String? displayName,
    String? friendCode,
    int? cards,
    int? streak,
    int? bestStreak,
    int? duelsWon,
    int? duelsPlayed,
    DateTime? albumCompletedAt = const _is.$UndefinedDateTime(),
  }) {
    return MyProfile(
      authUserId: authUserId ?? this.authUserId,
      displayName: displayName ?? this.displayName,
      friendCode: friendCode ?? this.friendCode,
      cards: cards ?? this.cards,
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      duelsWon: duelsWon ?? this.duelsWon,
      duelsPlayed: duelsPlayed ?? this.duelsPlayed,
      albumCompletedAt: albumCompletedAt is _is.UndefinedSentinel
          ? this.albumCompletedAt
          : albumCompletedAt,
    );
  }
}
