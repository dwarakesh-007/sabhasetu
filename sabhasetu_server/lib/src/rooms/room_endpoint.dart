import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../gnani/gnani_client.dart';
import '../translate/translator.dart';

/// Live rooms: a speaker opens one, listeners join with its 4-digit code and
/// receive every line the speaker says, in the language they picked.
class RoomEndpoint extends Endpoint {
  static final _random = Random.secure();

  static final _audioCache = <String, Uint8List>{};

  static String _channel(String code) => 'room-$code';

  /// Languages listeners can choose, as code -> display name.
  Future<Map<String, String>> languages(Session session) async =>
      supportedLanguages;

  /// Opens a new live room and returns it with a fresh join code.
  Future<Room> createRoom(
    Session session,
    String title,
    String speakerLanguage,
  ) async {
    _checkLanguage(speakerLanguage);
    for (var attempt = 0; attempt < 20; attempt++) {
      final code = (1000 + _random.nextInt(9000)).toString();
      final taken = await Room.db.findFirstRow(
        session,
        where: (t) => t.code.equals(code) & t.active.equals(true),
      );
      if (taken != null) continue;
      return Room.db.insertRow(
        session,
        Room(
          code: code,
          title: title.trim().isEmpty ? 'Live talk' : title.trim(),
          speakerLanguage: speakerLanguage,
          active: true,
          createdAt: DateTime.now().toUtc(),
        ),
      );
    }
    throw Exception('No free room code, try again.');
  }

  /// Finds a live room by its join code, or returns null.
  Future<Room?> joinRoom(Session session, String code) => Room.db.findFirstRow(
    session,
    where: (t) => t.code.equals(code.trim()) & t.active.equals(true),
  );

  /// Adds one line the speaker said and pushes it to every listener.
  Future<CaptionLine> sendLine(
    Session session,
    String code,
    String text,
  ) async {
    final room = await _liveRoom(session, code);
    final last = await CaptionLine.db.findFirstRow(
      session,
      where: (t) => t.roomId.equals(room.id!),
      orderBy: (t) => t.seq.desc(),
    );
    final line = await CaptionLine.db.insertRow(
      session,
      CaptionLine(
        roomId: room.id!,
        seq: (last?.seq ?? 0) + 1,
        sourceLanguage: room.speakerLanguage,
        text: text.trim(),
        createdAt: DateTime.now().toUtc(),
      ),
    );
    await session.messages.postMessage(_channel(room.code), line);
    return line;
  }

  /// Whether Gnani voice and translation are switched on for this server.
  Future<bool> voiceEnabled(Session session) async =>
      Gnani.isConfigured(session);

  /// Takes a short WAV clip of the speaker (30 seconds or less), turns it into
  /// text with Gnani and sends it like a typed line. Returns null if the clip
  /// had no speech in it.
  Future<CaptionLine?> sendAudio(
    Session session,
    String code,
    ByteData wav,
  ) async {
    if (!Gnani.isConfigured(session)) {
      throw Exception('Voice is not set up on this server yet.');
    }
    final room = await _liveRoom(session, code);
    final bytes = wav.buffer.asUint8List(wav.offsetInBytes, wav.lengthInBytes);
    final text = await Gnani.transcribe(session, bytes, room.speakerLanguage);
    if (text.isEmpty) return null;
    return sendLine(session, code, text);
  }

  /// Returns line [seq] of a room spoken aloud in [language], as MP3 bytes.
  Future<ByteData> speak(
    Session session,
    String code,
    int seq,
    String language,
  ) async {
    _checkLanguage(language);
    if (!Gnani.isConfigured(session)) {
      throw Exception('Voice is not set up on this server yet.');
    }
    final room = await _liveRoom(session, code);
    final key = '${room.id}:$seq:$language';
    var audio = _audioCache[key];
    if (audio == null) {
      final line = await CaptionLine.db.findFirstRow(
        session,
        where: (t) => t.roomId.equals(room.id!) & t.seq.equals(seq),
      );
      if (line == null) throw Exception('No line $seq in room $code.');
      final caption = await _toCaption(session, line, language);
      audio = await Gnani.speak(session, caption.text, language);
      _audioCache[key] = audio;
      if (_audioCache.length > 500) _audioCache.remove(_audioCache.keys.first);
    }
    return ByteData.sublistView(audio);
  }

  /// Closes the room. Listeners stop receiving lines.
  Future<void> endRoom(Session session, String code) async {
    final room = await _liveRoom(session, code);
    await Room.db.updateRow(session, room.copyWith(active: false));
  }

  /// Streams captions for a room in [language]. Sends the last 20 lines
  /// first, so someone who joins late can catch up.
  Stream<Caption> listen(Session session, String code, String language) async* {
    _checkLanguage(language);
    final room = await _liveRoom(session, code);

    final recent = await CaptionLine.db.find(
      session,
      where: (t) => t.roomId.equals(room.id!),
      orderBy: (t) => t.seq.desc(),
      limit: 20,
    );
    var lastSeq = 0;
    for (final line in recent.reversed) {
      yield await _toCaption(session, line, language);
      lastSeq = line.seq;
    }

    final live = session.messages.createStream<CaptionLine>(
      _channel(room.code),
    );
    await for (final line in live) {
      if (line.seq <= lastSeq) continue;
      lastSeq = line.seq;
      yield await _toCaption(session, line, language);
    }
  }

  Future<Caption> _toCaption(
    Session session,
    CaptionLine line,
    String language,
  ) async {
    final text = await Translator.translate(
      session,
      text: line.text,
      from: line.sourceLanguage,
      to: language,
      cacheKey: '${line.roomId}:${line.seq}',
    );
    return Caption(
      seq: line.seq,
      language: language,
      text: text,
      sourceText: line.text,
      createdAt: line.createdAt,
    );
  }

  Future<Room> _liveRoom(Session session, String code) async {
    final room = await joinRoom(session, code);
    if (room == null) throw Exception('Room $code is not live.');
    return room;
  }

  void _checkLanguage(String code) {
    if (!supportedLanguages.containsKey(code)) {
      throw ArgumentError('Unsupported language: $code');
    }
  }
}
