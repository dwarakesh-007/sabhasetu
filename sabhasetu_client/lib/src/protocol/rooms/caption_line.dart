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

/// One line the speaker said, in the speaker's language.
abstract class CaptionLine
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CaptionLine._({
    this.id,
    required this.roomId,
    required this.seq,
    required this.sourceLanguage,
    required this.text,
    required this.createdAt,
  });

  factory CaptionLine({
    int? id,
    required int roomId,
    required int seq,
    required String sourceLanguage,
    required String text,
    required DateTime createdAt,
  }) = _CaptionLineImpl;

  factory CaptionLine.fromJson(Map<String, dynamic> jsonSerialization) {
    return CaptionLine(
      id: jsonSerialization['id'] as int?,
      roomId: jsonSerialization['roomId'] as int,
      seq: jsonSerialization['seq'] as int,
      sourceLanguage: jsonSerialization['sourceLanguage'] as String,
      text: jsonSerialization['text'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int roomId;

  /// Order of the line inside the room, starting at 1.
  int seq;

  String sourceLanguage;

  String text;

  DateTime createdAt;

  /// Returns a shallow copy of this [CaptionLine]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CaptionLine copyWith({
    int? id,
    int? roomId,
    int? seq,
    String? sourceLanguage,
    String? text,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CaptionLine',
      if (id != null) 'id': id,
      'roomId': roomId,
      'seq': seq,
      'sourceLanguage': sourceLanguage,
      'text': text,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CaptionLine',
      if (id != null) 'id': id,
      'roomId': roomId,
      'seq': seq,
      'sourceLanguage': sourceLanguage,
      'text': text,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CaptionLineImpl extends CaptionLine {
  _CaptionLineImpl({
    int? id,
    required int roomId,
    required int seq,
    required String sourceLanguage,
    required String text,
    required DateTime createdAt,
  }) : super._(
         id: id,
         roomId: roomId,
         seq: seq,
         sourceLanguage: sourceLanguage,
         text: text,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [CaptionLine]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CaptionLine copyWith({
    Object? id = _Undefined,
    int? roomId,
    int? seq,
    String? sourceLanguage,
    String? text,
    DateTime? createdAt,
  }) {
    return CaptionLine(
      id: id is int? ? id : this.id,
      roomId: roomId ?? this.roomId,
      seq: seq ?? this.seq,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
