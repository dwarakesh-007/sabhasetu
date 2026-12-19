import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:record/record.dart';

/// Records the microphone in short WAV chunks and hands each one over,
/// so the speaker can talk continuously while captions keep flowing.
class MicChunker {
  MicChunker({required this.onChunk, this.chunk = const Duration(seconds: 6)});

  final Future<void> Function(Uint8List wav) onChunk;
  final Duration chunk;
  final _recorder = AudioRecorder();
  bool _running = false;

  bool get running => _running;

  /// Asks for the microphone. Returns false if the browser refused.
  Future<bool> start() async {
    if (_running) return true;
    if (!await _recorder.hasPermission()) return false;
    _running = true;
    unawaited(_loop());
    return true;
  }

  Future<void> stop() async => _running = false;

  Future<void> _loop() async {
    while (_running) {
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: '',
      );
      final until = DateTime.now().add(chunk);
      while (_running && DateTime.now().isBefore(until)) {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
      final url = await _recorder.stop();
      if (url == null) continue;
      // On the web, stop() returns a blob URL for the recording.
      final bytes = (await http.get(Uri.parse(url))).bodyBytes;
      if (bytes.length > 4000) unawaited(onChunk(bytes));
    }
  }

  Future<void> dispose() async {
    _running = false;
    await _recorder.dispose();
  }
}
