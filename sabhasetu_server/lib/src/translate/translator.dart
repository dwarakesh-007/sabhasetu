import 'package:serverpod/serverpod.dart';

import '../gnani/gnani_client.dart';

/// Languages a listener can pick. Codes follow ISO 639-1.
const supportedLanguages = {
  'en': 'English',
  'hi': 'Hindi',
  'te': 'Telugu',
  'ta': 'Tamil',
  'kn': 'Kannada',
  'ml': 'Malayalam',
  'mr': 'Marathi',
  'bn': 'Bengali',
  'gu': 'Gujarati',
  'pa': 'Punjabi',
};

/// Turns a caption line into the listener's language.
///
/// Results are cached per line and language, so a room with 200 listeners
/// translates each line once per language, not once per listener.
class Translator {
  /// Finished and in-flight translations, so listeners who ask at the same
  /// moment share one Gnani call.
  static final Map<String, Future<String>> _cache = {};

  static Future<String> translate(
    Session session, {
    required String text,
    required String from,
    required String to,
    required String cacheKey,
  }) async {
    if (from == to || text.trim().isEmpty) return text;

    final key = '$cacheKey:$to';
    final cached = _cache[key];
    if (cached != null) return cached;


    final result = _provider(session, text: text, from: from, to: to);
    _cache[key] = result;
    if (_cache.length > 5000) _cache.remove(_cache.keys.first);
    return result;
  }

  /// Uses Gnani when its key is set. Without a key, lines pass through with
  /// a language tag so the pipeline still works end to end.
  static Future<String> _provider(
    Session session, {
    required String text,
    required String from,
    required String to,
  }) async {
    if (!Gnani.isConfigured(session)) return '[$to] $text';
    try {
      final result = await Gnani.translate(session, text, from, to);
      return result.isEmpty ? text : result;
    } catch (e) {
      session.log(
        'Translation failed, showing original: $e',
        level: LogLevel.warning,
      );
      return text;
    }
  }
}
