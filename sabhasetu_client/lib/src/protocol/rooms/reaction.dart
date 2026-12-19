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

/// A quick emoji reaction that floats over the room.
abstract class Reaction
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Reaction._({
    required this.emoji,
    required this.name,
  });

  factory Reaction({
    required String emoji,
    required String name,
  }) = _ReactionImpl;

  factory Reaction.fromJson(Map<String, dynamic> jsonSerialization) {
    return Reaction(
      emoji: jsonSerialization['emoji'] as String,
      name: jsonSerialization['name'] as String,
    );
  }

  String emoji;

  String name;

  /// Returns a shallow copy of this [Reaction]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Reaction copyWith({
    String? emoji,
    String? name,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Reaction',
      'emoji': emoji,
      'name': name,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Reaction',
      'emoji': emoji,
      'name': name,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ReactionImpl extends Reaction {
  _ReactionImpl({
    required String emoji,
    required String name,
  }) : super._(
         emoji: emoji,
         name: name,
       );

  /// Returns a shallow copy of this [Reaction]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Reaction copyWith({
    String? emoji,
    String? name,
  }) {
    return Reaction(
      emoji: emoji ?? this.emoji,
      name: name ?? this.name,
    );
  }
}
