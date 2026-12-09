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

abstract class LeaderboardEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LeaderboardEntry._({
    required this.authUserId,
    required this.displayName,
    required this.value,
    required this.isMe,
    required this.isFriend,
    this.completedAt,
  });

  factory LeaderboardEntry({
    required _isc.UuidValue authUserId,
    required String displayName,
    required int value,
    required bool isMe,
    required bool isFriend,
    DateTime? completedAt,
  }) = _LeaderboardEntryImpl;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return LeaderboardEntry(
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      displayName: jsonSerialization['displayName'] as String,
      value: jsonSerialization['value'] as int,
      isMe: _isc.BoolJsonExtension.fromJson(jsonSerialization['isMe']),
      isFriend: _isc.BoolJsonExtension.fromJson(jsonSerialization['isFriend']),
      completedAt: jsonSerialization['completedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['completedAt'],
            ),
    );
  }

  _isc.UuidValue authUserId;

  String displayName;

  int value;

  bool isMe;

  bool isFriend;

  /// Only in byCards: when the player completed the album, if they did.
  DateTime? completedAt;

  /// Returns a shallow copy of this [LeaderboardEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LeaderboardEntry copyWith({
    _isc.UuidValue? authUserId,
    String? displayName,
    int? value,
    bool? isMe,
    bool? isFriend,
    DateTime? completedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LeaderboardEntry',
      'authUserId': authUserId.toJson(),
      'displayName': displayName,
      'value': value,
      'isMe': isMe,
      'isFriend': isFriend,
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LeaderboardEntry',
      'authUserId': authUserId.toJson(),
      'displayName': displayName,
      'value': value,
      'isMe': isMe,
      'isFriend': isFriend,
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _LeaderboardEntryImpl extends LeaderboardEntry {
  _LeaderboardEntryImpl({
    required _isc.UuidValue authUserId,
    required String displayName,
    required int value,
    required bool isMe,
    required bool isFriend,
    DateTime? completedAt,
  }) : super._(
         authUserId: authUserId,
         displayName: displayName,
         value: value,
         isMe: isMe,
         isFriend: isFriend,
         completedAt: completedAt,
       );

  /// Returns a shallow copy of this [LeaderboardEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LeaderboardEntry copyWith({
    _isc.UuidValue? authUserId,
    String? displayName,
    int? value,
    bool? isMe,
    bool? isFriend,
    DateTime? completedAt = const _isc.$UndefinedDateTime(),
  }) {
    return LeaderboardEntry(
      authUserId: authUserId ?? this.authUserId,
      displayName: displayName ?? this.displayName,
      value: value ?? this.value,
      isMe: isMe ?? this.isMe,
      isFriend: isFriend ?? this.isFriend,
      completedAt: completedAt is _isc.UndefinedSentinel
          ? this.completedAt
          : completedAt,
    );
  }
}
