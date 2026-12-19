// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sabhasetu_client/sabhasetu_client.dart';

import '../client.dart';

/// The speaker's view: shows the join code and sends each line live.
/// Lines are typed for now; voice input via Gnani comes next.
class SpeakerScreen extends StatefulWidget {
  const SpeakerScreen({super.key, required this.room, required this.languages});
  final Room room;
  final Map<String, String> languages;

  @override
  State<SpeakerScreen> createState() => _SpeakerScreenState();
}

class _SpeakerScreenState extends State<SpeakerScreen> {
  final _line = TextEditingController();
  final _sent = <CaptionLine>[];
  String? _error;

  Future<void> _send() async {
    final text = _line.text.trim();
    if (text.isEmpty) return;
    _line.clear();
    try {
      final line = await client.room.sendLine(widget.room.code, text);
      setState(() {
        _error = null;
        _sent.insert(0, line);
      });
    } catch (e) {
      setState(() => _error = '$e');
    }
  }

  Future<void> _end() async {
    try {
      await client.room.endRoom(widget.room.code);
    } catch (_) {}
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.room.title),
        actions: [TextButton(onPressed: _end, child: const Text('End talk'))],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: theme.colorScheme.primaryContainer,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text('Audience joins with code'),
                Text(
                  widget.room.code,
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8,
                  ),
                ),
                Text(
                  'Speaking in '
                  '${widget.languages[widget.room.speakerLanguage] ?? widget.room.speakerLanguage}',
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              reverse: true,
              padding: const EdgeInsets.all(16),
              children: [
                for (final l in _sent)
                  ListTile(
                    leading: Text('#${l.seq}'),
                    title: Text(l.text),
                  ),
              ],
            ),
          ),
          if (_error != null)
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _line,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                      hintText: 'Say something to the audience',
                    ),
                  ),
                ),
                IconButton.filled(
                  onPressed: _send,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
