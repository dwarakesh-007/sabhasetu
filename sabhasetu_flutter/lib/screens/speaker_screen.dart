// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sabhasetu_client/sabhasetu_client.dart';

import '../client.dart';
import '../voice/mic_chunker.dart';
import '../widgets/brand.dart';

/// The speaker's view: shows the join code and sends each line live.
/// The speaker can type lines or turn on the live mic, which Gnani turns
/// into text every few seconds.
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
  bool _voice = false;
  late final String _link = joinLink(widget.room.code);

  Future<void> _copyLink() async {
    await Clipboard.setData(ClipboardData(text: _link));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link copied. Share it with the audience.'),
        ),
      );
    }
  }

  late final MicChunker _mic = MicChunker(onChunk: _sendAudio);

  @override
  void initState() {
    super.initState();
    client.room
        .voiceEnabled()
        .then((v) {
          if (mounted) setState(() => _voice = v);
        })
        .catchError((Object _) {});
  }

  @override
  void dispose() {
    _mic.dispose();
    super.dispose();
  }

  Future<void> _toggleMic() async {
    if (_mic.running) {
      await _mic.stop();
    } else if (!await _mic.start()) {
      setState(() => _error = 'Microphone permission was refused.');
      return;
    }
    setState(() {});
  }

  Future<void> _sendAudio(Uint8List wav) async {
    try {
      final line = await client.room.sendAudio(
        widget.room.code,
        ByteData.sublistView(wav),
      );
      if (line == null || !mounted) return;
      setState(() {
        _error = null;
        _sent.insert(0, line);
      });
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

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
    await _mic.stop();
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
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 24,
              runSpacing: 12,
              children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(8),
                  child: QrImageView(data: _link, size: 132),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Audience scans the QR or joins with code'),
                    Text(
                      widget.room.code,
                      style: theme.textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 8,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _copyLink,
                      icon: const Icon(Icons.link),
                      label: Text(_link),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_mic.running) ...[
                          const LiveBadge(),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          'Speaking in '
                          '${languageLabel(widget.languages, widget.room.speakerLanguage)}',
                        ),
                      ],
                    ),
                  ],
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
                if (_voice) ...[
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: _mic.running ? 'Stop the mic' : 'Talk live',
                    style: IconButton.styleFrom(
                      backgroundColor: _mic.running
                          ? theme.colorScheme.error
                          : null,
                    ),
                    onPressed: _toggleMic,
                    icon: Icon(_mic.running ? Icons.mic_off : Icons.mic),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
