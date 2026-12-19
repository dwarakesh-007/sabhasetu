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

/// Someone in a live room, shown as an avatar.
abstract class Participant
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Participant._({
    required this.id,
    required this.name,
    required this.role,
    required this.language,
    required this.speaking,
  });

  factory Participant({
    required String id,
    required String name,
    required String role,
    required String language,
    required bool speaking,
  }) = _ParticipantImpl;

  factory Participant.fromJson(Map<String, dynamic> jsonSerialization) {
    return Participant(
      id: jsonSerialization['id'] as String,
      name: jsonSerialization['name'] as String,
      role: jsonSerialization['role'] as String,
      language: jsonSerialization['language'] as String,
      speaking: _isc.BoolJsonExtension.fromJson(jsonSerialization['speaking']),
    );
  }

  /// Random id the app picks for itself.
  String id;

  String name;

  /// `speaker` or `listener`.
  String role;

  String language;

  /// True while the speaker's mic hears speech.
  bool speaking;

  /// Returns a shallow copy of this [Participant]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Participant copyWith({
    String? id,
    String? name,
    String? role,
    String? language,
    bool? speaking,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Participant',
      'id': id,
      'name': name,
      'role': role,
      'language': language,
      'speaking': speaking,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Participant',
      'id': id,
      'name': name,
      'role': role,
      'language': language,
      'speaking': speaking,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ParticipantImpl extends Participant {
  _ParticipantImpl({
    required String id,
    required String name,
    required String role,
    required String language,
    required bool speaking,
  }) : super._(
         id: id,
         name: name,
         role: role,
         language: language,
         speaking: speaking,
       );

  /// Returns a shallow copy of this [Participant]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Participant copyWith({
    String? id,
    String? name,
    String? role,
    String? language,
    bool? speaking,
  }) {
    return Participant(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      language: language ?? this.language,
      speaking: speaking ?? this.speaking,
    );
  }
}
