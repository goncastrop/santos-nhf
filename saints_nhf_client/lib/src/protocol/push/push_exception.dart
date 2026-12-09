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

abstract class PushException
    implements
        _isc.SerializableException,
        _isc.SerializableModel,
        _isc.ProtocolSerialization {
  PushException._({required this.message});

  factory PushException({required String message}) = _PushExceptionImpl;

  factory PushException.fromJson(Map<String, dynamic> jsonSerialization) {
    return PushException(message: jsonSerialization['message'] as String);
  }

  String message;

  /// Returns a shallow copy of this [PushException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PushException copyWith({String? message});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PushException',
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PushException',
      'message': message,
    };
  }

  @override
  String toString() {
    return 'PushException(message: $message)';
  }
}

class _PushExceptionImpl extends PushException {
  _PushExceptionImpl({required String message}) : super._(message: message);

  /// Returns a shallow copy of this [PushException]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PushException copyWith({String? message}) {
    return PushException(message: message ?? this.message);
  }
}
