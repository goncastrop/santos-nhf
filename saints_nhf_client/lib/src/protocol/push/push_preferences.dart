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
import '../push/push_topic.dart' as _ijlob31z;

/// The kinds of notification the player turned off. Everything else is on;
/// the phone's own permission is asked for separately.
abstract class PushPreferences
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PushPreferences._({required this.muted});

  factory PushPreferences({required List<_ijlob31z.PushTopic> muted}) =
      _PushPreferencesImpl;

  factory PushPreferences.fromJson(Map<String, dynamic> jsonSerialization) {
    return PushPreferences(
      muted: _ipd1p8hh.Protocol().deserialize<List<_ijlob31z.PushTopic>>(
        jsonSerialization['muted'],
      ),
    );
  }

  List<_ijlob31z.PushTopic> muted;

  /// Returns a shallow copy of this [PushPreferences]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PushPreferences copyWith({List<_ijlob31z.PushTopic>? muted});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PushPreferences',
      'muted': muted.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PushPreferences',
      'muted': muted.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PushPreferencesImpl extends PushPreferences {
  _PushPreferencesImpl({required List<_ijlob31z.PushTopic> muted})
    : super._(muted: muted);

  /// Returns a shallow copy of this [PushPreferences]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PushPreferences copyWith({List<_ijlob31z.PushTopic>? muted}) {
    return PushPreferences(muted: muted ?? this.muted.map((e0) => e0).toList());
  }
}
