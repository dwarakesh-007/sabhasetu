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

/// A question a listener asked, shown to the speaker in their language.
abstract class Question
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Question._({
    required this.id,
    required this.name,
    required this.language,
    required this.original,
    required this.text,
    required this.createdAt,
  });

  factory Question({
    required int id,
    required String name,
    required String language,
    required String original,
    required String text,
    required DateTime createdAt,
  }) = _QuestionImpl;

  factory Question.fromJson(Map<String, dynamic> jsonSerialization) {
    return Question(
      id: jsonSerialization['id'] as int,
      name: jsonSerialization['name'] as String,
      language: jsonSerialization['language'] as String,
      original: jsonSerialization['original'] as String,
      text: jsonSerialization['text'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  int id;

  String name;

  /// The listener's language.
  String language;

  /// What the listener said, in their language.
  String original;

  /// The question in the speaker's language.
  String text;

  DateTime createdAt;

  /// Returns a shallow copy of this [Question]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Question copyWith({
    int? id,
    String? name,
    String? language,
    String? original,
    String? text,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Question',
      'id': id,
      'name': name,
      'language': language,
      'original': original,
      'text': text,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Question',
      'id': id,
      'name': name,
      'language': language,
      'original': original,
      'text': text,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _QuestionImpl extends Question {
  _QuestionImpl({
    required int id,
    required String name,
    required String language,
    required String original,
    required String text,
    required DateTime createdAt,
  }) : super._(
         id: id,
         name: name,
         language: language,
         original: original,
         text: text,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Question]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Question copyWith({
    int? id,
    String? name,
    String? language,
    String? original,
    String? text,
    DateTime? createdAt,
  }) {
    return Question(
      id: id ?? this.id,
      name: name ?? this.name,
      language: language ?? this.language,
      original: original ?? this.original,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
