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

/// Where a physical prize of the live trivia stands.
enum LivePrizeStatus implements _isc.SerializableModel {
  /// Won and waiting for the winner to claim it.
  pending,

  /// The winner shared an email so the team can arrange the delivery.
  claimed,

  /// The team handed it over.
  delivered,

  /// Not claimed in time; the admin passed it to the next in the ranking.
  forfeited;

  static LivePrizeStatus fromJson(String name) {
    switch (name) {
      case 'pending':
        return LivePrizeStatus.pending;
      case 'claimed':
        return LivePrizeStatus.claimed;
      case 'delivered':
        return LivePrizeStatus.delivered;
      case 'forfeited':
        return LivePrizeStatus.forfeited;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "LivePrizeStatus"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
