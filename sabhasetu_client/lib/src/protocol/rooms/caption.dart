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

/// A caption delivered to one listener, in the listener's language.
abstract class Caption
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Caption._({
    required this.seq,
    required this.language,
    required this.text,
    required this.sourceText,
    required this.createdAt,
  });

  factory Caption({
    required int seq,
    required String language,
    required String text,
    required String sourceText,
    required DateTime createdAt,
  }) = _CaptionImpl;

  factory Caption.fromJson(Map<String, dynamic> jsonSerialization) {
    return Caption(
      seq: jsonSerialization['seq'] as int,
      language: jsonSerialization['language'] as String,
      text: jsonSerialization['text'] as String,
      sourceText: jsonSerialization['sourceText'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  int seq;

  String language;

  String text;

  /// The original line, so listeners can check it.
  String sourceText;

  DateTime createdAt;

  /// Returns a shallow copy of this [Caption]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Caption copyWith({
    int? seq,
    String? language,
    String? text,
    String? sourceText,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Caption',
      'seq': seq,
      'language': language,
      'text': text,
      'sourceText': sourceText,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Caption',
      'seq': seq,
      'language': language,
      'text': text,
      'sourceText': sourceText,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CaptionImpl extends Caption {
  _CaptionImpl({
    required int seq,
    required String language,
    required String text,
    required String sourceText,
    required DateTime createdAt,
  }) : super._(
         seq: seq,
         language: language,
         text: text,
         sourceText: sourceText,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Caption]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Caption copyWith({
    int? seq,
    String? language,
    String? text,
    String? sourceText,
    DateTime? createdAt,
  }) {
    return Caption(
      seq: seq ?? this.seq,
      language: language ?? this.language,
      text: text ?? this.text,
      sourceText: sourceText ?? this.sourceText,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
