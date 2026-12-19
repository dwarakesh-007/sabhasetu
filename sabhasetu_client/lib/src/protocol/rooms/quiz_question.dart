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
import 'package:sabhasetu_client/src/protocol/protocol.dart' as _ixdpachm;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// One multiple-choice question about the seminar.
abstract class QuizQuestion
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  QuizQuestion._({
    required this.question,
    required this.options,
    required this.answer,
  });

  factory QuizQuestion({
    required String question,
    required List<String> options,
    required int answer,
  }) = _QuizQuestionImpl;

  factory QuizQuestion.fromJson(Map<String, dynamic> jsonSerialization) {
    return QuizQuestion(
      question: jsonSerialization['question'] as String,
      options: _ixdpachm.Protocol().deserialize<List<String>>(
        jsonSerialization['options'],
      ),
      answer: jsonSerialization['answer'] as int,
    );
  }

  String question;

  List<String> options;

  /// Index of the right option.
  int answer;

  /// Returns a shallow copy of this [QuizQuestion]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  QuizQuestion copyWith({
    String? question,
    List<String>? options,
    int? answer,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'QuizQuestion',
      'question': question,
      'options': options.toJson(),
      'answer': answer,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'QuizQuestion',
      'question': question,
      'options': options.toJson(),
      'answer': answer,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _QuizQuestionImpl extends QuizQuestion {
  _QuizQuestionImpl({
    required String question,
    required List<String> options,
    required int answer,
  }) : super._(
         question: question,
         options: options,
         answer: answer,
       );

  /// Returns a shallow copy of this [QuizQuestion]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  QuizQuestion copyWith({
    String? question,
    List<String>? options,
    int? answer,
  }) {
    return QuizQuestion(
      question: question ?? this.question,
      options: options ?? this.options.map((e0) => e0).toList(),
      answer: answer ?? this.answer,
    );
  }
}
