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
import '../live/my_prize.dart' as _i6jeeeng;

/// The viewer's physical prizes, newest first, and the email to offer when
/// claiming one.
abstract class MyPrizes
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MyPrizes._({
    required this.prizes,
    this.accountEmail,
  });

  factory MyPrizes({
    required List<_i6jeeeng.MyPrize> prizes,
    String? accountEmail,
  }) = _MyPrizesImpl;

  factory MyPrizes.fromJson(Map<String, dynamic> jsonSerialization) {
    return MyPrizes(
      prizes: _ipd1p8hh.Protocol().deserialize<List<_i6jeeeng.MyPrize>>(
        jsonSerialization['prizes'],
      ),
      accountEmail: jsonSerialization['accountEmail'] as String?,
    );
  }

  List<_i6jeeeng.MyPrize> prizes;

  String? accountEmail;

  /// Returns a shallow copy of this [MyPrizes]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MyPrizes copyWith({
    List<_i6jeeeng.MyPrize>? prizes,
    String? accountEmail,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MyPrizes',
      'prizes': prizes.toJson(valueToJson: (v) => v.toJson()),
      if (accountEmail != null) 'accountEmail': accountEmail,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MyPrizes',
      'prizes': prizes.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (accountEmail != null) 'accountEmail': accountEmail,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MyPrizesImpl extends MyPrizes {
  _MyPrizesImpl({
    required List<_i6jeeeng.MyPrize> prizes,
    String? accountEmail,
  }) : super._(
         prizes: prizes,
         accountEmail: accountEmail,
       );

  /// Returns a shallow copy of this [MyPrizes]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MyPrizes copyWith({
    List<_i6jeeeng.MyPrize>? prizes,
    Object? accountEmail = _Undefined,
  }) {
    return MyPrizes(
      prizes: prizes ?? this.prizes.map((e0) => e0.copyWith()).toList(),
      accountEmail: accountEmail is String? ? accountEmail : this.accountEmail,
    );
  }
}
