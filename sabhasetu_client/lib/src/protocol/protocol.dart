/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:sabhasetu_client/src/protocol/rooms/caption.dart' as _idmj1fml;
import 'package:sabhasetu_client/src/protocol/rooms/quiz_question.dart'
    as _ir1kx2h2;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'rooms/caption.dart' as _ib8s9qfi;
import 'rooms/caption_line.dart' as _iyl9f96q;
import 'rooms/participant.dart' as _iz7iy81t;
import 'rooms/question.dart' as _ikzyj19i;
import 'rooms/quiz_question.dart' as _is6wm4t8;
import 'rooms/quiz_stats.dart' as _iqqqyv56;
import 'rooms/reaction.dart' as _iv234878;
import 'rooms/room.dart' as _ix383f3m;
import 'rooms/roster.dart' as _ijbvo85z;
export 'greetings/greeting.dart';
export 'rooms/caption.dart';
export 'rooms/caption_line.dart';
export 'rooms/participant.dart';
export 'rooms/question.dart';
export 'rooms/quiz_question.dart';
export 'rooms/quiz_stats.dart';
export 'rooms/reaction.dart';
export 'rooms/room.dart';
export 'rooms/roster.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_ib8s9qfi.Caption>,
          _isc.getType<_iyl9f96q.CaptionLine>,
          _isc.getType<_iz7iy81t.Participant>,
          _isc.getType<_ikzyj19i.Question>,
          _isc.getType<_is6wm4t8.QuizQuestion>,
          _isc.getType<_iqqqyv56.QuizStats>,
          _isc.getType<_iv234878.Reaction>,
          _isc.getType<_ix383f3m.Room>,
          _isc.getType<_ijbvo85z.Roster>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_ib8s9qfi.Caption?>,
          _isc.getType<_iyl9f96q.CaptionLine?>,
          _isc.getType<_iz7iy81t.Participant?>,
          _isc.getType<_ikzyj19i.Question?>,
          _isc.getType<_is6wm4t8.QuizQuestion?>,
          _isc.getType<_iqqqyv56.QuizStats?>,
          _isc.getType<_iv234878.Reaction?>,
          _isc.getType<_ix383f3m.Room?>,
          _isc.getType<_ijbvo85z.Roster?>,
          _isc.getType<List<String>>,
          _isc.getType<List<_iz7iy81t.Participant>>,
          _isc.getType<Map<String, String>>,
          _isc.getType<List<_idmj1fml.Caption>>,
          _isc.getType<List<_ir1kx2h2.QuizQuestion>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'Greeting',
          'Caption',
          'CaptionLine',
          'Participant',
          'Question',
          'QuizQuestion',
          'QuizStats',
          'Reaction',
          'Room',
          'Roster',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _ib8s9qfi.Caption) {
      return _ib8s9qfi.Caption.fromJson(data) as T;
    }
    if (t == _iyl9f96q.CaptionLine) {
      return _iyl9f96q.CaptionLine.fromJson(data) as T;
    }
    if (t == _iz7iy81t.Participant) {
      return _iz7iy81t.Participant.fromJson(data) as T;
    }
    if (t == _ikzyj19i.Question) {
      return _ikzyj19i.Question.fromJson(data) as T;
    }
    if (t == _is6wm4t8.QuizQuestion) {
      return _is6wm4t8.QuizQuestion.fromJson(data) as T;
    }
    if (t == _iqqqyv56.QuizStats) {
      return _iqqqyv56.QuizStats.fromJson(data) as T;
    }
    if (t == _iv234878.Reaction) {
      return _iv234878.Reaction.fromJson(data) as T;
    }
    if (t == _ix383f3m.Room) {
      return _ix383f3m.Room.fromJson(data) as T;
    }
    if (t == _ijbvo85z.Roster) {
      return _ijbvo85z.Roster.fromJson(data) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ib8s9qfi.Caption?>()) {
      return (data != null ? _ib8s9qfi.Caption.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iyl9f96q.CaptionLine?>()) {
      return (data != null ? _iyl9f96q.CaptionLine.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iz7iy81t.Participant?>()) {
      return (data != null ? _iz7iy81t.Participant.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ikzyj19i.Question?>()) {
      return (data != null ? _ikzyj19i.Question.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_is6wm4t8.QuizQuestion?>()) {
      return (data != null ? _is6wm4t8.QuizQuestion.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iqqqyv56.QuizStats?>()) {
      return (data != null ? _iqqqyv56.QuizStats.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iv234878.Reaction?>()) {
      return (data != null ? _iv234878.Reaction.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ix383f3m.Room?>()) {
      return (data != null ? _ix383f3m.Room.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ijbvo85z.Roster?>()) {
      return (data != null ? _ijbvo85z.Roster.fromJson(data) : null) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_iz7iy81t.Participant>) {
      return (data as List)
              .map((e) => deserialize<_iz7iy81t.Participant>(e))
              .toList()
          as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
          )
          as T;
    }
    if (t == List<_idmj1fml.Caption>) {
      return (data as List)
              .map((e) => deserialize<_idmj1fml.Caption>(e))
              .toList()
          as T;
    }
    if (t == List<_ir1kx2h2.QuizQuestion>) {
      return (data as List)
              .map((e) => deserialize<_ir1kx2h2.QuizQuestion>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _izw8z7ou.Greeting => 'Greeting',
      _ib8s9qfi.Caption => 'Caption',
      _iyl9f96q.CaptionLine => 'CaptionLine',
      _iz7iy81t.Participant => 'Participant',
      _ikzyj19i.Question => 'Question',
      _is6wm4t8.QuizQuestion => 'QuizQuestion',
      _iqqqyv56.QuizStats => 'QuizStats',
      _iv234878.Reaction => 'Reaction',
      _ix383f3m.Room => 'Room',
      _ijbvo85z.Roster => 'Roster',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('sabhasetu.', '');
    }

    switch (data) {
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _ib8s9qfi.Caption():
        return 'Caption';
      case _iyl9f96q.CaptionLine():
        return 'CaptionLine';
      case _iz7iy81t.Participant():
        return 'Participant';
      case _ikzyj19i.Question():
        return 'Question';
      case _is6wm4t8.QuizQuestion():
        return 'QuizQuestion';
      case _iqqqyv56.QuizStats():
        return 'QuizStats';
      case _iv234878.Reaction():
        return 'Reaction';
      case _ix383f3m.Room():
        return 'Room';
      case _ijbvo85z.Roster():
        return 'Roster';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'Caption') {
      return deserialize<_ib8s9qfi.Caption>(data['data']);
    }
    if (dataClassName == 'CaptionLine') {
      return deserialize<_iyl9f96q.CaptionLine>(data['data']);
    }
    if (dataClassName == 'Participant') {
      return deserialize<_iz7iy81t.Participant>(data['data']);
    }
    if (dataClassName == 'Question') {
      return deserialize<_ikzyj19i.Question>(data['data']);
    }
    if (dataClassName == 'QuizQuestion') {
      return deserialize<_is6wm4t8.QuizQuestion>(data['data']);
    }
    if (dataClassName == 'QuizStats') {
      return deserialize<_iqqqyv56.QuizStats>(data['data']);
    }
    if (dataClassName == 'Reaction') {
      return deserialize<_iv234878.Reaction>(data['data']);
    }
    if (dataClassName == 'Room') {
      return deserialize<_ix383f3m.Room>(data['data']);
    }
    if (dataClassName == 'Roster') {
      return deserialize<_ijbvo85z.Roster>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('sabhasetu', this);
    _iacc.Protocol().registerHostProtocol('sabhasetu', this);
  }

  @override
  String getModuleName() => 'sabhasetu';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
