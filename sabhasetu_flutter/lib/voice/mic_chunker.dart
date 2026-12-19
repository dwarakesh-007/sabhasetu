import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:record/record.dart';

/// Listens to the microphone all the time and sends a phrase as soon as the
/// speaker pauses, so captions follow speech closely instead of every few
/// seconds. Silence is never sent.
class MicChunker {
  MicChunker({required this.onChunk, this.onSpeaking});

  /// Gets one phrase as a 16 kHz mono WAV.
  final Future<void> Function(Uint8List wav) onChunk;

  /// Told when speech starts and stops, for the "speaking" ring.
  final void Function(bool speaking)? onSpeaking;

  static const _rate = 16000;
  static const _bytesPerSecond = _rate * 2;

  /// A pause this long ends a phrase.
  static const _pause = Duration(milliseconds: 550);

  /// Phrases are cut at this length even without a pause.
  static const _maxPhrase = Duration(milliseconds: 4500);

  /// Audio kept from just before speech starts, so first sounds aren't lost.
  static const _preRoll = Duration(milliseconds: 300);

  final _recorder = AudioRecorder();
  StreamSubscription<Uint8List>? _sub;
  final _buffer = BytesBuilder(copy: false);
  final _preBuffer = <Uint8List>[];
  int _preBytes = 0;
  bool _inSpeech = false;
  bool _speaking = false;
  DateTime _lastVoice = DateTime.fromMillisecondsSinceEpoch(0);
  int _voicedBytes = 0;
  double _noise = 0.004;

  bool get running => _sub != null;

  /// Asks for the microphone. Returns false if the browser refused.
  Future<bool> start() async {
    if (running) return true;
    if (!await _recorder.hasPermission()) return false;
    final stream = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: _rate,
        numChannels: 1,
        echoCancel: true,
        noiseSuppress: true,
        autoGain: true,
      ),
    );
    _sub = stream.listen(_onAudio);
    return true;
  }

  Future<void> stop() async {
    final sub = _sub;
    _sub = null;
    await sub?.cancel();
    await _recorder.stop();
    _flush();
    _setSpeaking(false);
  }

  Future<void> dispose() async {
    await stop();
    await _recorder.dispose();
  }

  void _onAudio(Uint8List data) {
    final level = _rms(data);
    final now = DateTime.now();
    // Track the room's background level slowly, so a fan or hum isn't speech.
    if (!_inSpeech) _noise = _noise * 0.95 + level * 0.05;
    final voiced = level > max(0.012, _noise * 2.5);

    if (voiced) {
      _lastVoice = now;
      if (!_inSpeech) {
        _inSpeech = true;
        for (final b in _preBuffer) {
          _buffer.add(b);
        }
        _preBuffer.clear();
        _preBytes = 0;
      }
      _voicedBytes += data.length;
    }

    if (_inSpeech) {
      _buffer.add(data);
      _setSpeaking(now.difference(_lastVoice) < _pause);
      final long =
          _buffer.length >= _maxPhrase.inMilliseconds * _bytesPerSecond ~/ 1000;
      final paused = now.difference(_lastVoice) >= _pause;
      if (paused || (long && !voiced)) {
        _flush();
      } else if (_buffer.length >=
          (_maxPhrase.inMilliseconds + 1500) * _bytesPerSecond ~/ 1000) {
        _flush(); // Non-stop speech: cut anyway.
      }
    } else {
      _preBuffer.add(data);
      _preBytes += data.length;
      final keep = _preRoll.inMilliseconds * _bytesPerSecond ~/ 1000;
      while (_preBytes > keep && _preBuffer.length > 1) {
        _preBytes -= _preBuffer.removeAt(0).length;
      }
    }
  }

  void _flush() {
    final pcm = _buffer.takeBytes();
    final voicedMs = _voicedBytes * 1000 ~/ _bytesPerSecond;
    _inSpeech = false;
    _voicedBytes = 0;
    // Skip coughs and clicks: need a bit of real speech.
    if (voicedMs >= 250 && pcm.length > 8000) {
      unawaited(onChunk(_wav(pcm)));
    }
    if (_sub != null) _setSpeaking(false);
  }

  void _setSpeaking(bool v) {
    if (v == _speaking) return;
    _speaking = v;
    onSpeaking?.call(v);
  }

  static double _rms(Uint8List data) {
    final samples = data.buffer.asByteData(data.offsetInBytes, data.length);
    final n = data.length ~/ 2;
    if (n == 0) return 0;
    var sum = 0.0;
    for (var i = 0; i < n; i++) {
      final s = samples.getInt16(i * 2, Endian.little) / 32768.0;
      sum += s * s;
    }
    return sqrt(sum / n);
  }

  /// Wraps raw 16-bit PCM in a WAV header.
  static Uint8List _wav(Uint8List pcm) {
    final header = ByteData(44);
    void ascii(int at, String s) {
      for (var i = 0; i < s.length; i++) {
        header.setUint8(at + i, s.codeUnitAt(i));
      }
    }

    ascii(0, 'RIFF');
    header.setUint32(4, 36 + pcm.length, Endian.little);
    ascii(8, 'WAVE');
    ascii(12, 'fmt ');
    header.setUint32(16, 16, Endian.little);
    header.setUint16(20, 1, Endian.little);
    header.setUint16(22, 1, Endian.little);
    header.setUint32(24, _rate, Endian.little);
    header.setUint32(28, _bytesPerSecond, Endian.little);
    header.setUint16(32, 2, Endian.little);
    header.setUint16(34, 16, Endian.little);
    ascii(36, 'data');
    header.setUint32(40, pcm.length, Endian.little);
    return (BytesBuilder()
          ..add(header.buffer.asUint8List())
          ..add(pcm))
        .takeBytes();
  }
}
