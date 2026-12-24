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
import '../collection/collected_card.dart' as _izrixkci;
import '../patron/patron_status.dart' as _iyjddlmg;

/// What receiving (or keeping) a patron saint left.
abstract class PatronResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PatronResult._({
    required this.year,
    required this.card,
    required this.cardIsNew,
    required this.status,
  });

  factory PatronResult({
    required int year,
    required _izrixkci.CollectedCard card,
    required bool cardIsNew,
    required _iyjddlmg.PatronStatus status,
  }) = _PatronResultImpl;

  factory PatronResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return PatronResult(
      year: jsonSerialization['year'] as int,
      card: _ipd1p8hh.Protocol().deserialize<_izrixkci.CollectedCard>(
        jsonSerialization['card'],
      ),
      cardIsNew: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['cardIsNew'],
      ),
      status: _ipd1p8hh.Protocol().deserialize<_iyjddlmg.PatronStatus>(
        jsonSerialization['status'],
      ),
    );
  }

  int year;

  _izrixkci.CollectedCard card;

  /// Whether the card was missing from the album and came with the patron.
  bool cardIsNew;

  _iyjddlmg.PatronStatus status;

  /// Returns a shallow copy of this [PatronResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PatronResult copyWith({
    int? year,
    _izrixkci.CollectedCard? card,
    bool? cardIsNew,
    _iyjddlmg.PatronStatus? status,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PatronResult',
      'year': year,
      'card': card.toJson(),
      'cardIsNew': cardIsNew,
      'status': status.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PatronResult',
      'year': year,
      'card': card.toJsonForProtocol(),
      'cardIsNew': cardIsNew,
      'status': status.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PatronResultImpl extends PatronResult {
  _PatronResultImpl({
    required int year,
    required _izrixkci.CollectedCard card,
    required bool cardIsNew,
    required _iyjddlmg.PatronStatus status,
  }) : super._(
         year: year,
         card: card,
         cardIsNew: cardIsNew,
         status: status,
       );

  /// Returns a shallow copy of this [PatronResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PatronResult copyWith({
    int? year,
    _izrixkci.CollectedCard? card,
    bool? cardIsNew,
    _iyjddlmg.PatronStatus? status,
  }) {
    return PatronResult(
      year: year ?? this.year,
      card: card ?? this.card.copyWith(),
      cardIsNew: cardIsNew ?? this.cardIsNew,
      status: status ?? this.status.copyWith(),
    );
  }
}
