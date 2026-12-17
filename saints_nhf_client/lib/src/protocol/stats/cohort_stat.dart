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

/// Players who signed up in the same week and how many came back.
///
/// "Back in week 1" is any activity on days 1 to 7 after signing up, and
/// "back later" on days 8 to 30. Only players whose window is already over
/// are measured, so a recent cohort has no figure yet.
abstract class CohortStat
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CohortStat._({
    required this.weekStart,
    required this.size,
    required this.measured7,
    required this.back7,
    required this.measured30,
    required this.back30,
  });

  factory CohortStat({
    required String weekStart,
    required int size,
    required int measured7,
    required int back7,
    required int measured30,
    required int back30,
  }) = _CohortStatImpl;

  factory CohortStat.fromJson(Map<String, dynamic> jsonSerialization) {
    return CohortStat(
      weekStart: jsonSerialization['weekStart'] as String,
      size: jsonSerialization['size'] as int,
      measured7: jsonSerialization['measured7'] as int,
      back7: jsonSerialization['back7'] as int,
      measured30: jsonSerialization['measured30'] as int,
      back30: jsonSerialization['back30'] as int,
    );
  }

  /// Monday of the week, `yyyy-MM-dd`.
  String weekStart;

  int size;

  int measured7;

  int back7;

  int measured30;

  int back30;

  /// Returns a shallow copy of this [CohortStat]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CohortStat copyWith({
    String? weekStart,
    int? size,
    int? measured7,
    int? back7,
    int? measured30,
    int? back30,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CohortStat',
      'weekStart': weekStart,
      'size': size,
      'measured7': measured7,
      'back7': back7,
      'measured30': measured30,
      'back30': back30,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CohortStat',
      'weekStart': weekStart,
      'size': size,
      'measured7': measured7,
      'back7': back7,
      'measured30': measured30,
      'back30': back30,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CohortStatImpl extends CohortStat {
  _CohortStatImpl({
    required String weekStart,
    required int size,
    required int measured7,
    required int back7,
    required int measured30,
    required int back30,
  }) : super._(
         weekStart: weekStart,
         size: size,
         measured7: measured7,
         back7: back7,
         measured30: measured30,
         back30: back30,
       );

  /// Returns a shallow copy of this [CohortStat]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CohortStat copyWith({
    String? weekStart,
    int? size,
    int? measured7,
    int? back7,
    int? measured30,
    int? back30,
  }) {
    return CohortStat(
      weekStart: weekStart ?? this.weekStart,
      size: size ?? this.size,
      measured7: measured7 ?? this.measured7,
      back7: back7 ?? this.back7,
      measured30: measured30 ?? this.measured30,
      back30: back30 ?? this.back30,
    );
  }
}
