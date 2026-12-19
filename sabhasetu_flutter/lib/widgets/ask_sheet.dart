import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:record/record.dart';

import '../client.dart';
import 'brand.dart';
import 'people.dart';

/// Lets a listener ask the speaker a question, by voice or typing, in their
/// own language. The speaker sees it in theirs.
Future<void> showAskSheet(
  BuildContext context, {
  required String code,
  required String language,
  required String languageName,
  required bool voice,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: _AskView(
        code: code,
        language: language,
        languageName: languageName,
        voice: voice,
      ),
    ),
  );
}

class _AskView extends StatefulWidget {
  const _AskView({
    required this.code,
    required this.language,
    required this.languageName,
    required this.voice,
  });
  final String code;
  final String language;
  final String languageName;
  final bool voice;

  @override
  State<_AskView> createState() => _AskViewState();
}

class _AskViewState extends State<_AskView> {
  final _text = TextEditingController();
  final _recorder = AudioRecorder();
  bool _recording = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _done(String asked) async {
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sent to the speaker: "$asked"')),
    );
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    setState(() => _busy = true);
    try {
      await client.room.askQuestion(
        widget.code,
        Me.name,
        widget.language,
        text,
      );
      await _done(text);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleRecord() async {
    if (!_recording) {
      if (!await _recorder.hasPermission()) {
        setState(() => _error = 'The microphone was blocked.');
        return;
      }
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: '',
      );
      setState(() {
        _recording = true;
        _error = null;
      });
      return;
    }
    final url = await _recorder.stop();
    setState(() {
      _recording = false;
      _busy = true;
    });
    try {
      if (url == null) return;
      final bytes = (await http.get(Uri.parse(url))).bodyBytes;
      final heard = await client.room.askQuestionByVoice(
        widget.code,
        Me.name,
        widget.language,
        ByteData.sublistView(Uint8List.fromList(bytes)),
      );
      if (heard.isEmpty) {
        if (mounted) {
          setState(() => _error = "Didn't catch that. Try again or type it.");
        }
      } else {
        await _done(heard);
      }
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Ask the speaker',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Ask in ${widget.languageName}. The speaker reads it in their language.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (widget.voice) ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: _recording ? theme.colorScheme.error : null,
              ),
              onPressed: _busy ? null : _toggleRecord,
              icon: Icon(_recording ? Icons.stop : Icons.mic),
              label: Text(
                _recording
                    ? 'Stop and send'
                    : (_busy ? 'Sending...' : 'Tap and speak your question'),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  enabled: !_busy && !_recording,
                  onSubmitted: (_) => _send(),
                  decoration: const InputDecoration(
                    hintText: 'Or type your question',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Send question',
                onPressed: _busy || _recording ? null : _send,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
          ErrorText(_error),
        ],
      ),
    );
  }
}
