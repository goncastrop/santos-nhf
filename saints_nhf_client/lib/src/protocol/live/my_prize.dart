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

/// A physical prize as its winner sees it.
abstract class MyPrize
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MyPrize._({
    required this.id,
    required this.prizeName,
    required this.code,
    required this.status,
    this.saintName,
    required this.wonAt,
    required this.expiresAt,
    required this.expired,
    this.claimEmail,
  });

  factory MyPrize({
    required int id,
    required String prizeName,
    required String code,
    required _iwg2scze.LivePrizeStatus status,
    String? saintName,
    required DateTime wonAt,
    required DateTime expiresAt,
    required bool expired,
    String? claimEmail,
  }) = _MyPrizeImpl;

  factory MyPrize.fromJson(Map<String, dynamic> jsonSerialization) {
    return MyPrize(
      id: jsonSerialization['id'] as int,
      prizeName: jsonSerialization['prizeName'] as String,
      code: jsonSerialization['code'] as String,
      status: _iwg2scze.LivePrizeStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      saintName: jsonSerialization['saintName'] as String?,
      wonAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['wonAt']),
      expiresAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      expired: _isc.BoolJsonExtension.fromJson(jsonSerialization['expired']),
      claimEmail: jsonSerialization['claimEmail'] as String?,
    );
  }

  int id;

  String prizeName;

  String code;

  _iwg2scze.LivePrizeStatus status;

  /// The game's saint and when it was played.
  String? saintName;

  DateTime wonAt;

  DateTime expiresAt;

  /// Pending and past [expiresAt]: it can no longer be claimed.
  bool expired;

  /// The email shared when claiming.
  String? claimEmail;

  /// Returns a shallow copy of this [MyPrize]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MyPrize copyWith({
    int? id,
    String? prizeName,
    String? code,
    _iwg2scze.LivePrizeStatus? status,
    String? saintName,
    DateTime? wonAt,
    DateTime? expiresAt,
    bool? expired,
    String? claimEmail,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MyPrize',
      'id': id,
      'prizeName': prizeName,
      'code': code,
      'status': status.toJson(),
      if (saintName != null) 'saintName': saintName,
      'wonAt': wonAt.toJson(),
      'expiresAt': expiresAt.toJson(),
      'expired': expired,
      if (claimEmail != null) 'claimEmail': claimEmail,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MyPrize',
      'id': id,
      'prizeName': prizeName,
      'code': code,
      'status': status.toJson(),
      if (saintName != null) 'saintName': saintName,
      'wonAt': wonAt.toJson(),
      'expiresAt': expiresAt.toJson(),
      'expired': expired,
      if (claimEmail != null) 'claimEmail': claimEmail,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MyPrizeImpl extends MyPrize {
  _MyPrizeImpl({
    required int id,
    required String prizeName,
    required String code,
    required _iwg2scze.LivePrizeStatus status,
    String? saintName,
    required DateTime wonAt,
    required DateTime expiresAt,
    required bool expired,
    String? claimEmail,
  }) : super._(
         id: id,
         prizeName: prizeName,
         code: code,
         status: status,
         saintName: saintName,
         wonAt: wonAt,
         expiresAt: expiresAt,
         expired: expired,
         claimEmail: claimEmail,
       );

  /// Returns a shallow copy of this [MyPrize]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MyPrize copyWith({
    int? id,
    String? prizeName,
    String? code,
    _iwg2scze.LivePrizeStatus? status,
    Object? saintName = _Undefined,
    DateTime? wonAt,
    DateTime? expiresAt,
    bool? expired,
    Object? claimEmail = _Undefined,
  }) {
    return MyPrize(
      id: id ?? this.id,
      prizeName: prizeName ?? this.prizeName,
      code: code ?? this.code,
      status: status ?? this.status,
      saintName: saintName is String? ? saintName : this.saintName,
      wonAt: wonAt ?? this.wonAt,
      expiresAt: expiresAt ?? this.expiresAt,
      expired: expired ?? this.expired,
      claimEmail: claimEmail is String? ? claimEmail : this.claimEmail,
    );
  }
}
