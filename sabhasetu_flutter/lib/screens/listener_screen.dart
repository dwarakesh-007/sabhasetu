import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sabhasetu_client/sabhasetu_client.dart';

import '../client.dart';
import '../voice/audio_queue.dart';
import '../widgets/brand.dart';

/// The listener's view: live captions in the chosen language.
class ListenerScreen extends StatefulWidget {
  const ListenerScreen({
    super.key,
    required this.room,
    required this.language,
    required this.languageName,
  });
  final Room room;
  final String language;
  final String languageName;

  @override
  State<ListenerScreen> createState() => _ListenerScreenState();
}

class _ListenerScreenState extends State<ListenerScreen> {
  final _captions = <Caption>[];
  StreamSubscription<Caption>? _sub;
  String? _status = 'Connecting...';
  bool _showOriginal = false;
  bool _voice = false;
  bool _readAloud = false;
  final _audio = AudioQueue();

  @override
  void initState() {
    super.initState();
    _connect();
    client.room
        .voiceEnabled()
        .then((v) {
          if (mounted) setState(() => _voice = v);
        })
        .catchError((Object _) {});
  }

  void _toggleReadAloud() {
    if (!_readAloud) _audio.unlock();
    if (_readAloud) _audio.clear();
    setState(() => _readAloud = !_readAloud);
  }

  void _connect() {
    _sub?.cancel();
    _sub = client.room
        .listen(widget.room.code, widget.language)
        .listen(
          (c) => setState(() {
            _status = null;
            _captions.insert(0, c);
          }),
          onError: (Object e) => setState(() => _status = 'Disconnected: $e'),
          onDone: () => setState(() => _status = 'The talk has ended.'),
        );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && _status == 'Connecting...') {
        setState(() => _status = 'Live. Waiting for the speaker...');
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            if (_status == null || _status!.startsWith('Live')) ...[
              const LiveBadge(),
              const SizedBox(width: 10),
            ],
            Flexible(child: Text(widget.room.title)),
          ],
        ),
        actions: [
          Center(child: Text(widget.languageName)),
          if (_voice)
            IconButton(
              tooltip: _readAloud ? 'Stop reading aloud' : 'Read aloud',
              onPressed: _toggleReadAloud,
              icon: Icon(_readAloud ? Icons.volume_up : Icons.volume_off),
            ),
          IconButton(
            tooltip: 'Show original',
            onPressed: () => setState(() => _showOriginal = !_showOriginal),
            icon: Icon(_showOriginal ? Icons.translate : Icons.subtitles),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_status != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(child: Text(_status!)),
                  if (_status!.startsWith('Disconnected'))
                    TextButton(onPressed: _connect, child: const Text('Retry')),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(16),
              itemCount: _captions.length,
              itemBuilder: (_, i) {
                final c = _captions[i];
                final latest = i == 0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.text,
                        style: latest
                            ? theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              )
                            : theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                      ),
                      if (_showOriginal)
                        Text(c.sourceText, style: theme.textTheme.bodySmall),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
