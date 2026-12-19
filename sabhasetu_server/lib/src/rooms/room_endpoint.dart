import 'dart:convert';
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

  /// Spoken lines, shared while they are still being made, so many
  /// listeners of one language cause one Gnani call.
  static final _audioCache = <String, Future<Uint8List>>{};

  /// Who is in each live room, by room code and participant id.
  static final _people = <String, Map<String, Participant>>{};

  static String _presenceChannel(String code) => 'presence-$code';
  static String _questionChannel(String code) => 'questions-$code';
  static String _reactionChannel(String code) => 'reactions-$code';

  /// Questions asked in each room, newest last.
  static final _questions = <String, List<Question>>{};
  static int _questionId = 0;

  /// Quizzes per room id, line count and language.
  static final _quizzes = <String, Future<List<QuizQuestion>>>{};

  /// Quiz scores per room code, by participant id, as a 0-1 fraction.
  static final _scores = <String, Map<String, double>>{};
  static String _quizChannel(String code) => 'quiz-$code';

  /// Spoken quiz text, by language and text.
  static final _spoken = <String, Future<Uint8List>>{};

  /// Summaries per room id and language.
  static final _summaries = <String, Future<String>>{};

  static Roster _roster(String code) {
    final people = _people[code]?.values.toList() ?? <Participant>[];
    people.sort((a, b) {
      if (a.role != b.role) return a.role == 'speaker' ? -1 : 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return Roster(participants: people);
  }

  static void _broadcastRoster(Session session, String code) {
    session.messages.postMessage(_presenceChannel(code), _roster(code));
  }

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
      audio = () async {
        final line = await CaptionLine.db.findFirstRow(
          session,
          where: (t) => t.roomId.equals(room.id!) & t.seq.equals(seq),
        );
        if (line == null) throw Exception('No line $seq in room $code.');
        final caption = await _toCaption(session, line, language);
        return Gnani.speak(session, caption.text, language);
      }();
      _audioCache[key] = audio;
      audio.catchError((Object _) {
        _audioCache.remove(key);
        return Uint8List(0);
      });
      if (_audioCache.length > 500) _audioCache.remove(_audioCache.keys.first);
    }
    return ByteData.sublistView(await audio);
  }

  /// Joins the room's people list as [name] and streams the list whenever
  /// someone joins, leaves or starts speaking. Leaving the stream leaves the
  /// room.
  Stream<Roster> presence(
    Session session,
    String code,
    String id,
    String name,
    String role,
    String language,
  ) async* {
    final room = await _liveRoom(session, code);
    final updates = session.messages.createStream<Roster>(
      _presenceChannel(room.code),
    );
    final clean = name.trim().isEmpty ? 'Guest' : name.trim();
    (_people[room.code] ??= {})[id] = Participant(
      id: id,
      name: clean.length > 32 ? clean.substring(0, 32) : clean,
      role: role == 'speaker' ? 'speaker' : 'listener',
      language: language,
      speaking: false,
    );
    _broadcastRoster(session, room.code);
    try {
      yield _roster(room.code);
      await for (final roster in updates) {
        yield roster;
      }
    } finally {
      _people[room.code]?.remove(id);
      if (_people[room.code]?.isEmpty ?? false) _people.remove(room.code);
      _broadcastRoster(session, room.code);
    }
  }

  /// Turns the green "speaking" ring on or off for participant [id].
  Future<void> setSpeaking(
    Session session,
    String code,
    String id,
    bool speaking,
  ) async {
    final person = _people[code]?[id];
    if (person == null || person.speaking == speaking) return;
    _people[code]![id] = person.copyWith(speaking: speaking);
    _broadcastRoster(session, code);
  }

  /// A listener asks the speaker a question by typing it. It reaches the
  /// speaker in the speaker's language.
  Future<void> askQuestion(
    Session session,
    String code,
    String name,
    String language,
    String text,
  ) async {
    _checkLanguage(language);
    final room = await _liveRoom(session, code);
    final original = text.trim();
    if (original.isEmpty) return;
    final translated = await Translator.translate(
      session,
      text: original,
      from: language,
      to: room.speakerLanguage,
      cacheKey: 'q${++_questionId}',
    );
    final q = Question(
      id: _questionId,
      name: name.trim().isEmpty ? 'Guest' : name.trim(),
      language: language,
      original: original,
      text: translated,
      createdAt: DateTime.now().toUtc(),
    );
    (_questions[room.code] ??= []).add(q);
    await session.messages.postMessage(_questionChannel(room.code), q);
  }

  /// A listener asks a question by voice (a short WAV, 30 s or less).
  /// Returns what was heard, or an empty string if nothing was.
  Future<String> askQuestionByVoice(
    Session session,
    String code,
    String name,
    String language,
    ByteData wav,
  ) async {
    if (!Gnani.isConfigured(session)) {
      throw Exception('Voice is not set up on this server yet.');
    }
    _checkLanguage(language);
    await _liveRoom(session, code);
    final bytes = wav.buffer.asUint8List(wav.offsetInBytes, wav.lengthInBytes);
    final text = await Gnani.transcribe(session, bytes, language);
    if (text.isNotEmpty) {
      await askQuestion(session, code, name, language, text);
    }
    return text;
  }

  /// Streams every question for the speaker: earlier ones first, then live.
  Stream<Question> questions(Session session, String code) async* {
    final room = await _liveRoom(session, code);
    final live = session.messages.createStream<Question>(
      _questionChannel(room.code),
    );
    var last = 0;
    for (final q in List.of(_questions[room.code] ?? const <Question>[])) {
      last = q.id;
      yield q;
    }
    await for (final q in live) {
      if (q.id <= last) continue;
      yield q;
    }
  }

  /// Sends a quick emoji reaction to everyone in the room.
  Future<void> react(
    Session session,
    String code,
    String name,
    String emoji,
  ) async {
    const allowed = {'👍', '👏', '❤️', '😂', '❓', '🙏'};
    if (!allowed.contains(emoji)) return;
    await session.messages.postMessage(
      _reactionChannel(code),
      Reaction(emoji: emoji, name: name.trim()),
    );
  }

  /// Streams reactions as they happen.
  Stream<Reaction> reactions(Session session, String code) async* {
    final live = session.messages.createStream<Reaction>(
      _reactionChannel(code),
    );
    await for (final r in live) {
      yield r;
    }
  }

  /// The whole talk in [language], oldest line first. Works after the talk
  /// has ended too, so people can download it later.
  Future<List<Caption>> transcript(
    Session session,
    String code,
    String language,
  ) async {
    _checkLanguage(language);
    final room = await _anyRoom(session, code);
    final lines = await CaptionLine.db.find(
      session,
      where: (t) => t.roomId.equals(room.id!),
      orderBy: (t) => t.seq,
    );
    return [for (final l in lines) await _toCaption(session, l, language)];
  }

  /// A few key points of the talk in [language].
  Future<String> summary(Session session, String code, String language) async {
    _checkLanguage(language);
    final room = await _anyRoom(session, code);
    final lines = await CaptionLine.db.find(
      session,
      where: (t) => t.roomId.equals(room.id!),
      orderBy: (t) => t.seq,
    );
    if (lines.isEmpty) return '';
    if (!Gnani.isConfigured(session)) {
      return lines.take(5).map((l) => '• ${l.text}').join('\n');
    }
    final key = '${room.id}:${lines.length}:$language';
    return _summaries[key] ??=
        Gnani.summarize(
          session,
          lines.map((l) => l.text).join('\n'),
          language,
        ).catchError((Object e) {
          _summaries.remove(key);
          throw e;
        });
  }

  /// Three simple multiple-choice questions about the seminar so far, in
  /// [language]. Everyone gets the same questions and answers.
  Future<List<QuizQuestion>> quiz(
    Session session,
    String code,
    String language,
  ) async {
    _checkLanguage(language);
    final room = await _anyRoom(session, code);
    final lines = await CaptionLine.db.find(
      session,
      where: (t) => t.roomId.equals(room.id!),
      orderBy: (t) => t.seq,
    );
    if (lines.isEmpty) return [];
    if (!Gnani.isConfigured(session)) {
      throw Exception('Voice is not set up on this server yet.');
    }
    final base = '${room.id}:${lines.length}';
    final english = _quizzes['$base:en'] ??=
        _makeQuiz(
          session,
          lines.map((l) => l.text).join('\n'),
        )..catchError((Object _) {
          _quizzes.remove('$base:en');
          return <QuizQuestion>[];
        });
    if (language == 'en') return english;
    final key = '$base:$language';
    return _quizzes[key] ??=
        () async {
          final quiz = await english;
          final name = supportedLanguages[language] ?? language;
          final raw = await Gnani.chat(
            session,
            'Translate every "question" and "options" string in this JSON into '
            '$name, in $name script, in simple words a farmer understands. '
            'Keep the JSON structure and "answer" numbers exactly. Output '
            'only the JSON.',
            jsonEncode([for (final q in quiz) q.toJson()]),
            maxTokens: 1200,
          );
          final translated = _parseQuiz(raw);
          // Fall back to English if the translation lost its shape.
          return translated.length == quiz.length ? translated : quiz;
        }()..catchError((Object _) {
          _quizzes.remove(key);
          return <QuizQuestion>[];
        });
  }

  static Future<List<QuizQuestion>> _makeQuiz(
    Session session,
    String transcript,
  ) async {
    final raw = await Gnani.chat(
      session,
      'You write a short quiz for farmers who just attended a seminar. '
      'Write 3 multiple-choice questions in simple English about the '
      'most useful advice in the transcript. Each has 3 short options. '
      'Ask about one fact per question. Exactly one option is true; '
      'the other two must be clearly false (wrong numbers, wrong '
      'actions, or the opposite advice), never other true facts from '
      'the seminar. Do not mention "the transcript" or "the seminar" '
      'in questions. Output only JSON: a list of '
      '{"question": string, "options": [string, string, string], '
      '"answer": index of the right option}.',
      transcript,
    );
    final quiz = _parseQuiz(raw);
    if (quiz.isEmpty) throw Exception('Could not make a quiz, try again.');
    // Models tend to put the right answer first; shuffle so it moves around.
    final random = Random(transcript.hashCode);
    return [
      for (final q in quiz)
        () {
          final order = List.generate(q.options.length, (i) => i)
            ..shuffle(random);
          return QuizQuestion(
            question: q.question
                .replaceAll(
                  RegExp(
                    r',?\s*(according to|in|mentioned in) the transcript',
                    caseSensitive: false,
                  ),
                  '',
                )
                .replaceAll(
                  RegExp('transcript', caseSensitive: false),
                  'seminar',
                ),
            options: [for (final i in order) q.options[i]],
            answer: order.indexOf(q.answer),
          );
        }(),
    ];
  }

  static List<QuizQuestion> _parseQuiz(String raw) {
    final start = raw.indexOf('[');
    final end = raw.lastIndexOf(']');
    if (start < 0 || end <= start) return [];
    try {
      final list = jsonDecode(raw.substring(start, end + 1)) as List;
      return [
        for (final item in list.cast<Map<String, dynamic>>())
          if ((item['options'] as List?)?.length case final n? when n >= 2)
            QuizQuestion(
              question: '${item['question']}',
              options: [for (final o in item['options'] as List) '$o'],
              answer: ((item['answer'] as num?)?.toInt() ?? 0).clamp(0, n - 1),
            ),
      ];
    } catch (_) {
      return [];
    }
  }

  /// Saves one farmer's quiz score and tells the expert the new average.
  Future<void> submitQuiz(
    Session session,
    String code,
    String id,
    int correct,
    int total,
  ) async {
    if (total <= 0) return;
    final scores = _scores[code] ??= {};
    scores[id] = (correct / total).clamp(0, 1).toDouble();
    await session.messages.postMessage(_quizChannel(code), _stats(code));
  }

  static QuizStats _stats(String code) {
    final scores = _scores[code]?.values ?? const <double>[];
    return QuizStats(
      taken: scores.length,
      averagePercent: scores.isEmpty
          ? 0
          : scores.reduce((a, b) => a + b) / scores.length * 100,
    );
  }

  /// Streams quiz results for the expert as farmers finish.
  Stream<QuizStats> quizStats(Session session, String code) async* {
    final live = session.messages.createStream<QuizStats>(_quizChannel(code));
    yield _stats(code);
    await for (final s in live) {
      yield s;
    }
  }

  /// Reads a short quiz text aloud in [language], as MP3 bytes.
  Future<ByteData> speakText(
    Session session,
    String text,
    String language,
  ) async {
    _checkLanguage(language);
    if (!Gnani.isConfigured(session)) {
      throw Exception('Voice is not set up on this server yet.');
    }
    final clean = text.trim();
    if (clean.isEmpty || clean.length > 400) {
      throw ArgumentError('Text must be 1 to 400 characters.');
    }
    final key = '$language:$clean';
    final audio = _spoken[key] ??= Gnani.speak(session, clean, language)
      ..catchError((Object _) {
        _spoken.remove(key);
        return Uint8List(0);
      });
    if (_spoken.length > 300) _spoken.remove(_spoken.keys.first);
    return ByteData.sublistView(await audio);
  }

  /// The latest room with [code], live or ended.
  Future<Room> _anyRoom(Session session, String code) async {
    final room = await Room.db.findFirstRow(
      session,
      where: (t) => t.code.equals(code.trim()),
      orderBy: (t) => t.id.desc(),
    );
    if (room == null) throw Exception('No talk with code $code.');
    return room;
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
