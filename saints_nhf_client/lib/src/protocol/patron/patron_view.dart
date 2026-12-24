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
import '../saints/saint_info.dart' as _i38p9z6b;

/// A player's patron saint of one year.
abstract class PatronView
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PatronView._({
    required this.year,
    required this.saint,
    required this.receivedAt,
  });

  factory PatronView({
    required int year,
    required _i38p9z6b.SaintInfo saint,
    required DateTime receivedAt,
  }) = _PatronViewImpl;

  factory PatronView.fromJson(Map<String, dynamic> jsonSerialization) {
    return PatronView(
      year: jsonSerialization['year'] as int,
      saint: _ipd1p8hh.Protocol().deserialize<_i38p9z6b.SaintInfo>(
        jsonSerialization['saint'],
      ),
      receivedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['receivedAt'],
      ),
    );
  }

  int year;

  _i38p9z6b.SaintInfo saint;

  DateTime receivedAt;

  /// Returns a shallow copy of this [PatronView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PatronView copyWith({
    int? year,
    _i38p9z6b.SaintInfo? saint,
    DateTime? receivedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PatronView',
      'year': year,
      'saint': saint.toJson(),
      'receivedAt': receivedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PatronView',
      'year': year,
      'saint': saint.toJsonForProtocol(),
      'receivedAt': receivedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PatronViewImpl extends PatronView {
  _PatronViewImpl({
    required int year,
    required _i38p9z6b.SaintInfo saint,
    required DateTime receivedAt,
  }) : super._(
         year: year,
         saint: saint,
         receivedAt: receivedAt,
       );

  /// Returns a shallow copy of this [PatronView]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PatronView copyWith({
    int? year,
    _i38p9z6b.SaintInfo? saint,
    DateTime? receivedAt,
  }) {
    return PatronView(
      year: year ?? this.year,
      saint: saint ?? this.saint.copyWith(),
      receivedAt: receivedAt ?? this.receivedAt,
    );
  }
}
