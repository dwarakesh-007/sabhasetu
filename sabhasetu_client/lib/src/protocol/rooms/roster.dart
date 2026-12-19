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
import '../rooms/participant.dart' as _ik6ssupp;

/// Everyone in a live room right now.
abstract class Roster
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Roster._({required this.participants});

  factory Roster({required List<_ik6ssupp.Participant> participants}) =
      _RosterImpl;

  factory Roster.fromJson(Map<String, dynamic> jsonSerialization) {
    return Roster(
      participants: _ixdpachm.Protocol()
          .deserialize<List<_ik6ssupp.Participant>>(
            jsonSerialization['participants'],
          ),
    );
  }

  List<_ik6ssupp.Participant> participants;

  /// Returns a shallow copy of this [Roster]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Roster copyWith({List<_ik6ssupp.Participant>? participants});
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Roster',
      'participants': participants.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Roster',
      'participants': participants.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _RosterImpl extends Roster {
  _RosterImpl({required List<_ik6ssupp.Participant> participants})
    : super._(participants: participants);

  /// Returns a shallow copy of this [Roster]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Roster copyWith({List<_ik6ssupp.Participant>? participants}) {
    return Roster(
      participants:
          participants ?? this.participants.map((e0) => e0.copyWith()).toList(),
    );
  }
}
