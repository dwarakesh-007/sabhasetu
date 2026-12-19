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
  static Future<void> _queue = Future.value();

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

  /// Runs [task] after every earlier Gnani call has finished.
  static Future<T> _serial<T>(Future<T> Function() task) {
    final result = _queue.then((_) => task());
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  static Map<String, String> _headers(Session session) => {
    'X-API-Key-ID': apiKey(session)!,
  };

  /// Speech to text with Prisma. [wav] must be 30 seconds or shorter.
  static Future<String> transcribe(
    Session session,
    Uint8List wav,
    String language,
  ) => _serial(() async {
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

  /// Text to speech with Timbre. Returns MP3 bytes.
  static Future<Uint8List> speak(
    Session session,
    String text,
    String language,
  ) => _serial(() async {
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
