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
import 'package:saints_nhf_client/src/protocol/protocol.dart' as _ipd1p8hh;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../push/push_platform.dart' as _iw2wzt61;

/// A phone (or browser) that can receive push notifications for a player.
/// The token is the one Firebase Cloud Messaging gives the app. It goes with
/// the user by cascade, so deleting the account forgets the devices.
abstract class PushDevice
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PushDevice._({
    this.id,
    required this.authUserId,
    this.authUser,
    required this.token,
    required this.platform,
    DateTime? createdAt,
    DateTime? lastSeenAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       lastSeenAt = lastSeenAt ?? DateTime.now();

  factory PushDevice({
    int? id,
    required _isc.UuidValue authUserId,
    _iacc.AuthUser? authUser,
    required String token,
    required _iw2wzt61.PushPlatform platform,
    DateTime? createdAt,
    DateTime? lastSeenAt,
  }) = _PushDeviceImpl;

  factory PushDevice.fromJson(Map<String, dynamic> jsonSerialization) {
    return PushDevice(
      id: jsonSerialization['id'] as int?,
      authUserId: _isc.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      authUser: jsonSerialization['authUser'] == null
          ? null
          : _ipd1p8hh.Protocol().deserialize<_iacc.AuthUser>(
              jsonSerialization['authUser'],
            ),
      token: jsonSerialization['token'] as String,
      platform: _iw2wzt61.PushPlatform.fromJson(
        (jsonSerialization['platform'] as String),
      ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      lastSeenAt: jsonSerialization['lastSeenAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['lastSeenAt'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _isc.UuidValue authUserId;

  _iacc.AuthUser? authUser;

  String token;

  _iw2wzt61.PushPlatform platform;

  DateTime createdAt;

  /// Last time the app registered it; tokens rotate, and one that is not
  /// seen for months is probably gone.
  DateTime lastSeenAt;

  /// Returns a shallow copy of this [PushDevice]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PushDevice copyWith({
    int? id,
    _isc.UuidValue? authUserId,
    _iacc.AuthUser? authUser = const _UndefinedPushDevice$authUser(),
    String? token,
    _iw2wzt61.PushPlatform? platform,
    DateTime? createdAt,
    DateTime? lastSeenAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PushDevice',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      if (authUser != null) 'authUser': authUser?.toJson(),
      'token': token,
      'platform': platform.toJson(),
      'createdAt': createdAt.toJson(),
      'lastSeenAt': lastSeenAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PushDevice',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      if (authUser != null) 'authUser': authUser?.toJson(),
      'token': token,
      'platform': platform.toJson(),
      'createdAt': createdAt.toJson(),
      'lastSeenAt': lastSeenAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedPushDevice$authUser extends _isc.UndefinedSentinel
    implements _iacc.AuthUser {
  const _UndefinedPushDevice$authUser();
}

class _PushDeviceImpl extends PushDevice {
  _PushDeviceImpl({
    int? id,
    required _isc.UuidValue authUserId,
    _iacc.AuthUser? authUser,
    required String token,
    required _iw2wzt61.PushPlatform platform,
    DateTime? createdAt,
    DateTime? lastSeenAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         authUser: authUser,
         token: token,
         platform: platform,
         createdAt: createdAt,
         lastSeenAt: lastSeenAt,
       );

  /// Returns a shallow copy of this [PushDevice]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PushDevice copyWith({
    Object? id = _Undefined,
    _isc.UuidValue? authUserId,
    _iacc.AuthUser? authUser = const _UndefinedPushDevice$authUser(),
    String? token,
    _iw2wzt61.PushPlatform? platform,
    DateTime? createdAt,
    DateTime? lastSeenAt,
  }) {
    return PushDevice(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      authUser: authUser is _isc.UndefinedSentinel
          ? this.authUser?.copyWith()
          : authUser,
      token: token ?? this.token,
      platform: platform ?? this.platform,
      createdAt: createdAt ?? this.createdAt,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
    );
  }
}
