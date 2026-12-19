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

/// How the farmers did on the quiz so far.
abstract class QuizStats
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  QuizStats._({
    required this.taken,
    required this.averagePercent,
  });

  factory QuizStats({
    required int taken,
    required double averagePercent,
  }) = _QuizStatsImpl;

  factory QuizStats.fromJson(Map<String, dynamic> jsonSerialization) {
    return QuizStats(
      taken: jsonSerialization['taken'] as int,
      averagePercent: (jsonSerialization['averagePercent'] as num).toDouble(),
    );
  }

  int taken;

  double averagePercent;

  /// Returns a shallow copy of this [QuizStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  QuizStats copyWith({
    int? taken,
    double? averagePercent,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'QuizStats',
      'taken': taken,
      'averagePercent': averagePercent,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'QuizStats',
      'taken': taken,
      'averagePercent': averagePercent,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _QuizStatsImpl extends QuizStats {
  _QuizStatsImpl({
    required int taken,
    required double averagePercent,
  }) : super._(
         taken: taken,
         averagePercent: averagePercent,
       );

  /// Returns a shallow copy of this [QuizStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  QuizStats copyWith({
    int? taken,
    double? averagePercent,
  }) {
    return QuizStats(
      taken: taken ?? this.taken,
      averagePercent: averagePercent ?? this.averagePercent,
    );
  }
}
