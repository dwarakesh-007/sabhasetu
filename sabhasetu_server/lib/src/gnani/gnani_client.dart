import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

import '../translate/translator.dart';

/// Thin client for Gnani's speech and language APIs (api.vachana.ai).
///
/// Gnani allows one active request per key, so every call goes through a
/// single queue. The key is read from Serverpod passwords as `gnaniApiKey`.
class Gnani {
  static const _host = 'https://api.vachana.ai';
  static final _waiting = <_Job>[];
  static bool _busy = false;

  /// Voices from Timbre v3.0, picked per language from Gnani's suggestions.
  static const _voices = {
    'en': 'Mahendra',
    'hi': 'Shivani',
    'te': 'Lakshmi',
    'ta': 'Kalpana',
    'kn': 'Prakash',
    'ml': 'Rajni',
    'mr': 'Neelam',
    'pa': 'Neelam',
    'bn': 'Sohini',
    'gu': 'Rekha',
  };

  static String? apiKey(Session session) {
    final key = session.passwords['gnaniApiKey']?.trim();
    return (key == null || key.isEmpty) ? null : key;
  }

  static bool isConfigured(Session session) => apiKey(session) != null;

  static String _locale(String code) => '$code-IN';

  /// Runs [task] when Gnani is free. Lower [priority] runs first, so the
  /// speaker's speech-to-text (0) never waits behind translation (1) or
  /// read-aloud audio (2).
  static Future<T> _serial<T>(Future<T> Function() task, {int priority = 1}) {
    final done = Completer<T>();
    _waiting.add(
      _Job(priority, () async {
        try {
          done.complete(await task());
        } catch (e, st) {
          done.completeError(e, st);
        }
      }),
    );
    // Stable sort: same priority keeps arrival order.
    _sortJobs(_waiting);
    unawaited(_pump());
    return done.future;
  }

  static Future<void> _pump() async {
    if (_busy) return;
    _busy = true;
    while (_waiting.isNotEmpty) {
      await _waiting.removeAt(0).run();
    }
    _busy = false;
  }

  static Map<String, String> _headers(Session session) => {
    'X-API-Key-ID': apiKey(session)!,
  };

  /// Speech to text with Prisma. [wav] must be 30 seconds or shorter.
  static Future<String> transcribe(
    Session session,
    Uint8List wav,
    String language,
  ) => _serial(priority: 0, () async {
    final request = http.MultipartRequest('POST', Uri.parse('$_host/stt/v3'))
      ..headers.addAll(_headers(session))
      ..fields['language_code'] = _locale(language)
      ..fields['model'] = 'prisma-v3.0'
      ..fields['format'] = 'transcribe'
      ..files.add(
        http.MultipartFile.fromBytes(
          'audio_file',
          wav,
          filename: 'speech.wav',
        ),
      );
    final response = await http.Response.fromStream(
      await request.send().timeout(const Duration(seconds: 20)),
    );
    final body = _json(response, 'speech-to-text');
    return (body['transcript'] as String? ?? '').trim();
  });

  /// Translates with Gnani's Evon model.
  static Future<String> translate(
    Session session,
    String text,
    String from,
    String to,
  ) => _serial(() async {
    final fromName = supportedLanguages[from] ?? from;
    final toName = supportedLanguages[to] ?? to;
    final response = await http
        .post(
          Uri.parse('$_host/v1/chat/completions'),
          headers: {
            ..._headers(session),
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': 'evon-v3.5',
            'temperature': 0.2,
            'max_tokens': 400,
            'reasoning_effort': 'none',
            'messages': [
              {
                'role': 'system',
                'content':
                    'You translate live speech for an audience. '
                    'Translate the user text from $fromName to $toName, '
                    'written in $toName script. Keep names and numbers. '
                    'Output only the translation, nothing else.',
              },
              {'role': 'user', 'content': text},
            ],
          }),
        )
        .timeout(const Duration(seconds: 20));
    final body = _json(response, 'translation');
    final choices = body['choices'] as List?;
    final content = (choices?.first as Map?)?['message']?['content'];
    return (content as String? ?? '').trim();
  });

  /// One chat completion with Evon: [system] instructions, [user] text.
  static Future<String> chat(
    Session session,
    String system,
    String user, {
    int maxTokens = 800,
  }) => _serial(() async {
    final response = await http
        .post(
          Uri.parse('$_host/v1/chat/completions'),
          headers: {
            ..._headers(session),
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': 'evon-v3.5',
            'temperature': 0.3,
            'max_tokens': maxTokens,
            'reasoning_effort': 'none',
            'messages': [
              {'role': 'system', 'content': system},
              {'role': 'user', 'content': user},
            ],
          }),
        )
        .timeout(const Duration(seconds: 45));
    final body = _json(response, 'chat');
    final choices = body['choices'] as List?;
    final content = (choices?.first as Map?)?['message']?['content'];
    return (content as String? ?? '').trim();
  });

  /// Summarises a talk transcript into short points in [language].
  static Future<String> summarize(
    Session session,
    String transcript,
    String language,
  ) => _serial(() async {
    final name = supportedLanguages[language] ?? language;
    final response = await http
        .post(
          Uri.parse('$_host/v1/chat/completions'),
          headers: {
            ..._headers(session),
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': 'evon-v3.5',
            'temperature': 0.3,
            'max_tokens': 600,
            'reasoning_effort': 'none',
            'messages': [
              {
                'role': 'system',
                'content':
                    'You summarise a live talk for people who attended. '
                    'Write 3 to 6 short bullet points in $name, in $name '
                    'script, starting each with "• ". Keep names and '
                    'numbers. Output only the bullet points.',
              },
              {'role': 'user', 'content': transcript},
            ],
          }),
        )
        .timeout(const Duration(seconds: 40));
    final body = _json(response, 'summary');
    final choices = body['choices'] as List?;
    final content = (choices?.first as Map?)?['message']?['content'];
    return (content as String? ?? '').trim();
  });

  /// Text to speech with Timbre. Returns MP3 bytes.
  static Future<Uint8List> speak(
    Session session,
    String text,
    String language,
  ) => _serial(priority: 2, () async {
    final response = await http
        .post(
          Uri.parse('$_host/api/v1/tts/inference'),
          headers: {
            ..._headers(session),
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'text': text,
            'model': 'timbre-v3.0',
            'voice': _voices[language] ?? 'Shivani',
            'language': _locale(language),
            'audio_config': {
              'container': 'mp3',
              'sample_rate': 24000,
              'bitrate': '64k',
            },
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) _json(response, 'text-to-speech');
    return response.bodyBytes;
  });

  static Map<String, dynamic> _json(http.Response response, String what) {
    Map<String, dynamic>? body;
    try {
      body =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {}
    if (response.statusCode != 200 || body == null) {
      throw Exception(
        'Gnani $what failed (${response.statusCode}): '
        '${utf8.decode(response.bodyBytes, allowMalformed: true)}',
      );
    }
    return body;
  }
}

class _Job {
  _Job(this.priority, this.run);
  final int priority;
  final Future<void> Function() run;
  static int _next = 0;
  final int order = _next++;
}

/// Sorts jobs by priority, then by arrival.
void _sortJobs(List<_Job> jobs) => jobs.sort(
  (a, b) => a.priority != b.priority
      ? a.priority.compareTo(b.priority)
      : a.order.compareTo(b.order),
);
