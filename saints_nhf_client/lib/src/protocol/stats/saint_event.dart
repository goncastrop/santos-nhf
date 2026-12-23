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
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../saints/saint.dart' as _iz4se2fa;
import '../stats/saint_event_kind.dart' as _innhg4ck;

/// A saint page opened, or its YouTube link tapped, for the admin metrics.
///
/// With an account it is counted once per player, saint, kind and Argentina
/// day (the unique index), so reopening a page does not inflate it. Without
/// an account there is nothing to tell readers apart and every one counts;
/// nothing that identifies the reader is stored. Admins are not counted.
abstract class SaintEvent
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SaintEvent._({
    this.id,
    required this.saintId,
    this.saint,
    required this.kind,
    this.authUserId,
    required this.day,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory SaintEvent({
    int? id,
    required int saintId,
    _iz4se2fa.Saint? saint,
    required _innhg4ck.SaintEventKind kind,
    _isc.UuidValue? authUserId,
    required String day,
    DateTime? createdAt,
  }) = _SaintEventImpl;

  factory SaintEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return SaintEvent(
      id: jsonSerialization['id'] as int?,
      saintId: jsonSerialization['saintId'] as int,
      saint: jsonSerialization['saint'] == null
          ? null
          : _ipd1p8hh.Protocol().deserialize<_iz4se2fa.Saint>(
              jsonSerialization['saint'],
            ),
      kind: _innhg4ck.SaintEventKind.fromJson(
        (jsonSerialization['kind'] as String),
      ),
      authUserId: jsonSerialization['authUserId'] == null
          ? null
          : _isc.UuidValueJsonExtension.fromJson(
              jsonSerialization['authUserId'],
            ),
      day: jsonSerialization['day'] as String,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int saintId;

  _iz4se2fa.Saint? saint;

  _innhg4ck.SaintEventKind kind;

  _isc.UuidValue? authUserId;

  /// Argentina day, `yyyy-MM-dd`.
  String day;

  DateTime createdAt;

  /// Returns a shallow copy of this [SaintEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SaintEvent copyWith({
    int? id,
    int? saintId,
    _iz4se2fa.Saint? saint = const _UndefinedSaintEvent$saint(),
    _innhg4ck.SaintEventKind? kind,
    _isc.UuidValue? authUserId = const _isc.$UndefinedUuidValue(),
    String? day,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SaintEvent',
      if (id != null) 'id': id,
      'saintId': saintId,
      if (saint != null) 'saint': saint?.toJson(),
      'kind': kind.toJson(),
      if (authUserId != null) 'authUserId': authUserId?.toJson(),
      'day': day,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SaintEvent',
      if (id != null) 'id': id,
      'saintId': saintId,
      if (saint != null) 'saint': saint?.toJsonForProtocol(),
      'kind': kind.toJson(),
      if (authUserId != null) 'authUserId': authUserId?.toJson(),
      'day': day,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedSaintEvent$saint extends _isc.UndefinedSentinel
    implements _iz4se2fa.Saint {
  const _UndefinedSaintEvent$saint();
}

class _SaintEventImpl extends SaintEvent {
  _SaintEventImpl({
    int? id,
    required int saintId,
    _iz4se2fa.Saint? saint,
    required _innhg4ck.SaintEventKind kind,
    _isc.UuidValue? authUserId,
    required String day,
    DateTime? createdAt,
  }) : super._(
         id: id,
         saintId: saintId,
         saint: saint,
         kind: kind,
         authUserId: authUserId,
         day: day,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [SaintEvent]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SaintEvent copyWith({
    Object? id = _Undefined,
    int? saintId,
    _iz4se2fa.Saint? saint = const _UndefinedSaintEvent$saint(),
    _innhg4ck.SaintEventKind? kind,
    _isc.UuidValue? authUserId = const _isc.$UndefinedUuidValue(),
    String? day,
    DateTime? createdAt,
  }) {
    return SaintEvent(
      id: id is int? ? id : this.id,
      saintId: saintId ?? this.saintId,
      saint: saint is _isc.UndefinedSentinel ? this.saint?.copyWith() : saint,
      kind: kind ?? this.kind,
      authUserId: authUserId is _isc.UndefinedSentinel
          ? this.authUserId
          : authUserId,
      day: day ?? this.day,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
