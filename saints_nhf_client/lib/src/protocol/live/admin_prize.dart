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
import '../live/live_prize_status.dart' as _iwg2scze;

/// A physical prize as the admin panel shows it.
abstract class AdminPrize
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AdminPrize._({
    required this.id,
    required this.gameId,
    this.saintName,
    required this.wonAt,
    required this.prizeName,
    required this.rank,
    required this.winnerName,
    required this.code,
    required this.status,
    required this.expiresAt,
    required this.expired,
    this.claimEmail,
    this.claimedAt,
    this.deliveredAt,
    this.nextName,
    this.nextRank,
  });

  factory AdminPrize({
    required int id,
    required int gameId,
    String? saintName,
    required DateTime wonAt,
    required String prizeName,
    required int rank,
    required String winnerName,
    required String code,
    required _iwg2scze.LivePrizeStatus status,
    required DateTime expiresAt,
    required bool expired,
    String? claimEmail,
    DateTime? claimedAt,
    DateTime? deliveredAt,
    String? nextName,
    int? nextRank,
  }) = _AdminPrizeImpl;

  factory AdminPrize.fromJson(Map<String, dynamic> jsonSerialization) {
    return AdminPrize(
      id: jsonSerialization['id'] as int,
      gameId: jsonSerialization['gameId'] as int,
      saintName: jsonSerialization['saintName'] as String?,
      wonAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['wonAt']),
      prizeName: jsonSerialization['prizeName'] as String,
      rank: jsonSerialization['rank'] as int,
      winnerName: jsonSerialization['winnerName'] as String,
      code: jsonSerialization['code'] as String,
      status: _iwg2scze.LivePrizeStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      expiresAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      expired: _isc.BoolJsonExtension.fromJson(jsonSerialization['expired']),
      claimEmail: jsonSerialization['claimEmail'] as String?,
      claimedAt: jsonSerialization['claimedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['claimedAt']),
      deliveredAt: jsonSerialization['deliveredAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['deliveredAt'],
            ),
      nextName: jsonSerialization['nextName'] as String?,
      nextRank: jsonSerialization['nextRank'] as int?,
    );
  }

  int id;

  int gameId;

  String? saintName;

  DateTime wonAt;

  String prizeName;

  int rank;

  /// The winner's public name.
  String winnerName;

  String code;

  _iwg2scze.LivePrizeStatus status;

  DateTime expiresAt;

  bool expired;

  /// Only once the winner claimed it.
  String? claimEmail;

  DateTime? claimedAt;

  DateTime? deliveredAt;

  /// For an expired one: who would get it next, and their place.
  String? nextName;

  int? nextRank;

  /// Returns a shallow copy of this [AdminPrize]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AdminPrize copyWith({
    int? id,
    int? gameId,
    String? saintName,
    DateTime? wonAt,
    String? prizeName,
    int? rank,
    String? winnerName,
    String? code,
    _iwg2scze.LivePrizeStatus? status,
    DateTime? expiresAt,
    bool? expired,
    String? claimEmail,
    DateTime? claimedAt = const _isc.$UndefinedDateTime(),
    DateTime? deliveredAt = const _isc.$UndefinedDateTime(),
    String? nextName,
    int? nextRank,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AdminPrize',
      'id': id,
      'gameId': gameId,
      if (saintName != null) 'saintName': saintName,
      'wonAt': wonAt.toJson(),
      'prizeName': prizeName,
      'rank': rank,
      'winnerName': winnerName,
      'code': code,
      'status': status.toJson(),
      'expiresAt': expiresAt.toJson(),
      'expired': expired,
      if (claimEmail != null) 'claimEmail': claimEmail,
      if (claimedAt != null) 'claimedAt': claimedAt?.toJson(),
      if (deliveredAt != null) 'deliveredAt': deliveredAt?.toJson(),
      if (nextName != null) 'nextName': nextName,
      if (nextRank != null) 'nextRank': nextRank,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AdminPrize',
      'id': id,
      'gameId': gameId,
      if (saintName != null) 'saintName': saintName,
      'wonAt': wonAt.toJson(),
      'prizeName': prizeName,
      'rank': rank,
      'winnerName': winnerName,
      'code': code,
      'status': status.toJson(),
      'expiresAt': expiresAt.toJson(),
      'expired': expired,
      if (claimEmail != null) 'claimEmail': claimEmail,
      if (claimedAt != null) 'claimedAt': claimedAt?.toJson(),
      if (deliveredAt != null) 'deliveredAt': deliveredAt?.toJson(),
      if (nextName != null) 'nextName': nextName,
      if (nextRank != null) 'nextRank': nextRank,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AdminPrizeImpl extends AdminPrize {
  _AdminPrizeImpl({
    required int id,
    required int gameId,
    String? saintName,
    required DateTime wonAt,
    required String prizeName,
    required int rank,
    required String winnerName,
    required String code,
    required _iwg2scze.LivePrizeStatus status,
    required DateTime expiresAt,
    required bool expired,
    String? claimEmail,
    DateTime? claimedAt,
    DateTime? deliveredAt,
    String? nextName,
    int? nextRank,
  }) : super._(
         id: id,
         gameId: gameId,
         saintName: saintName,
         wonAt: wonAt,
         prizeName: prizeName,
         rank: rank,
         winnerName: winnerName,
         code: code,
         status: status,
         expiresAt: expiresAt,
         expired: expired,
         claimEmail: claimEmail,
         claimedAt: claimedAt,
         deliveredAt: deliveredAt,
         nextName: nextName,
         nextRank: nextRank,
       );

  /// Returns a shallow copy of this [AdminPrize]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AdminPrize copyWith({
    int? id,
    int? gameId,
    Object? saintName = _Undefined,
    DateTime? wonAt,
    String? prizeName,
    int? rank,
    String? winnerName,
    String? code,
    _iwg2scze.LivePrizeStatus? status,
    DateTime? expiresAt,
    bool? expired,
    Object? claimEmail = _Undefined,
    DateTime? claimedAt = const _isc.$UndefinedDateTime(),
    DateTime? deliveredAt = const _isc.$UndefinedDateTime(),
    Object? nextName = _Undefined,
    Object? nextRank = _Undefined,
  }) {
    return AdminPrize(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      saintName: saintName is String? ? saintName : this.saintName,
      wonAt: wonAt ?? this.wonAt,
      prizeName: prizeName ?? this.prizeName,
      rank: rank ?? this.rank,
      winnerName: winnerName ?? this.winnerName,
      code: code ?? this.code,
      status: status ?? this.status,
      expiresAt: expiresAt ?? this.expiresAt,
      expired: expired ?? this.expired,
      claimEmail: claimEmail is String? ? claimEmail : this.claimEmail,
      claimedAt: claimedAt is _isc.UndefinedSentinel
          ? this.claimedAt
          : claimedAt,
      deliveredAt: deliveredAt is _isc.UndefinedSentinel
          ? this.deliveredAt
          : deliveredAt,
      nextName: nextName is String? ? nextName : this.nextName,
      nextRank: nextRank is int? ? nextRank : this.nextRank,
    );
  }
}
