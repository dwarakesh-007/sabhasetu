import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Plays MP3 clips one after another in the browser.
class AudioQueue {
  /// One player for the whole app, so a tap on "Join" can unlock it.
  static final _player = web.HTMLAudioElement();

  /// Clips waiting beyond this are dropped, so read-aloud stays live.
  static const _maxWaiting = 2;
  final _pending = <Future<Uint8List>>[];
  bool _playing = false;

  /// Unlocks audio playback. Call it from a tap, as browsers require.
  static void unlock() {
    _player.muted = true;
    _player.play().toDart.then((_) {}, onError: (_) {});
    _player.pause();
    _player.muted = false;
  }

  void add(Future<Uint8List> clip) {
    _pending.add(clip);
    while (_pending.length > _maxWaiting) {
      _pending.removeAt(0);
    }
    if (!_playing) unawaited(_drain());
  }

  void clear() {
    _pending.clear();
    _player.pause();
  }

  Future<void> _drain() async {
    _playing = true;
    while (_pending.isNotEmpty) {
      final next = _pending.removeAt(0);
      try {
        final bytes = await next;
        final blob = web.Blob(
          [bytes.toJS].toJS,
          web.BlobPropertyBag(type: 'audio/mpeg'),
        );
        final url = web.URL.createObjectURL(blob);
        final ended = Completer<void>();
        void done(web.Event _) {
          if (!ended.isCompleted) ended.complete();
        }

        _player.onended = done.toJS;
        _player.onerror = done.toJS;
        _player.src = url;
        await _player.play().toDart;
        await ended.future.timeout(const Duration(seconds: 60));
        web.URL.revokeObjectURL(url);
      } catch (_) {
        // Skip a clip that failed to load or play.
      }
    }
    _playing = false;
  }
}
