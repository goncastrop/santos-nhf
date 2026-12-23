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

/// A saint and how much it was read in the last 30 days.
abstract class SaintReads
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SaintReads._({
    required this.saintId,
    required this.name,
    required this.views,
    required this.youtube,
  });

  factory SaintReads({
    required int saintId,
    required String name,
    required int views,
    required int youtube,
  }) = _SaintReadsImpl;

  factory SaintReads.fromJson(Map<String, dynamic> jsonSerialization) {
    return SaintReads(
      saintId: jsonSerialization['saintId'] as int,
      name: jsonSerialization['name'] as String,
      views: jsonSerialization['views'] as int,
      youtube: jsonSerialization['youtube'] as int,
    );
  }

  int saintId;

  String name;

  int views;

  int youtube;

  /// Returns a shallow copy of this [SaintReads]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SaintReads copyWith({
    int? saintId,
    String? name,
    int? views,
    int? youtube,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SaintReads',
      'saintId': saintId,
      'name': name,
      'views': views,
      'youtube': youtube,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SaintReads',
      'saintId': saintId,
      'name': name,
      'views': views,
      'youtube': youtube,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SaintReadsImpl extends SaintReads {
  _SaintReadsImpl({
    required int saintId,
    required String name,
    required int views,
    required int youtube,
  }) : super._(
         saintId: saintId,
         name: name,
         views: views,
         youtube: youtube,
       );

  /// Returns a shallow copy of this [SaintReads]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SaintReads copyWith({
    int? saintId,
    String? name,
    int? views,
    int? youtube,
  }) {
    return SaintReads(
      saintId: saintId ?? this.saintId,
      name: name ?? this.name,
      views: views ?? this.views,
      youtube: youtube ?? this.youtube,
    );
  }
}
