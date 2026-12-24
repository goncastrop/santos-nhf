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
import 'package:saints_nhf_server/src/generated/protocol.dart' as _itw3ru38;
import 'package:serverpod/serverpod.dart' as _is;
import '../patron/patron_view.dart' as _i49n7sj8;
import '../saints/saint_info.dart' as _i38p9z6b;

/// The player's patron saints, and whether one is waiting to be received.
abstract class PatronStatus
    implements _is.SerializableModel, _is.ProtocolSerialization {
  PatronStatus._({
    required this.patrons,
    this.receivableYear,
    this.keepable,
  });

  factory PatronStatus({
    required List<_i49n7sj8.PatronView> patrons,
    int? receivableYear,
    _i38p9z6b.SaintInfo? keepable,
  }) = _PatronStatusImpl;

  factory PatronStatus.fromJson(Map<String, dynamic> jsonSerialization) {
    return PatronStatus(
      patrons: _itw3ru38.Protocol().deserialize<List<_i49n7sj8.PatronView>>(
        jsonSerialization['patrons'],
      ),
      receivableYear: jsonSerialization['receivableYear'] as int?,
      keepable: jsonSerialization['keepable'] == null
          ? null
          : _itw3ru38.Protocol().deserialize<_i38p9z6b.SaintInfo>(
              jsonSerialization['keepable'],
            ),
    );
  }

  /// Newest year first. In December it can start with next year's.
  List<_i49n7sj8.PatronView> patrons;

  /// The year a patron can be received for now, null when already received.
  int? receivableYear;

  /// Last year's patron, when the player may keep it for [receivableYear].
  _i38p9z6b.SaintInfo? keepable;

  /// Returns a shallow copy of this [PatronStatus]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PatronStatus copyWith({
    List<_i49n7sj8.PatronView>? patrons,
    int? receivableYear,
    _i38p9z6b.SaintInfo? keepable = const _UndefinedPatronStatus$keepable(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PatronStatus',
      'patrons': patrons.toJson(valueToJson: (v) => v.toJson()),
      if (receivableYear != null) 'receivableYear': receivableYear,
      if (keepable != null) 'keepable': keepable?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PatronStatus',
      'patrons': patrons.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (receivableYear != null) 'receivableYear': receivableYear,
      if (keepable != null) 'keepable': keepable?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedPatronStatus$keepable extends _is.UndefinedSentinel
    implements _i38p9z6b.SaintInfo {
  const _UndefinedPatronStatus$keepable();
}

class _PatronStatusImpl extends PatronStatus {
  _PatronStatusImpl({
    required List<_i49n7sj8.PatronView> patrons,
    int? receivableYear,
    _i38p9z6b.SaintInfo? keepable,
  }) : super._(
         patrons: patrons,
         receivableYear: receivableYear,
         keepable: keepable,
       );

  /// Returns a shallow copy of this [PatronStatus]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  PatronStatus copyWith({
    List<_i49n7sj8.PatronView>? patrons,
    Object? receivableYear = _Undefined,
    _i38p9z6b.SaintInfo? keepable = const _UndefinedPatronStatus$keepable(),
  }) {
    return PatronStatus(
      patrons: patrons ?? this.patrons.map((e0) => e0.copyWith()).toList(),
      receivableYear: receivableYear is int?
          ? receivableYear
          : this.receivableYear,
      keepable: keepable is _is.UndefinedSentinel
          ? this.keepable?.copyWith()
          : keepable,
    );
  }
}
