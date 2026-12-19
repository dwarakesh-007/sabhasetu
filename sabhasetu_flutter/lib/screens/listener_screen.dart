import 'dart:async';
import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sabhasetu_client/sabhasetu_client.dart';

import '../client.dart';
import '../voice/audio_queue.dart';
import '../widgets/brand.dart';
import '../widgets/ask_sheet.dart';
import '../widgets/people.dart';
import '../widgets/quiz_sheet.dart';
import '../widgets/reactions.dart';
import '../widgets/transcript_sheet.dart';

enum _Link { connecting, live, retrying, ended }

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
  /// Newest first.
  final _captions = <Caption>[];
  StreamSubscription<Caption>? _sub;
  Timer? _retry;
  var _link = _Link.connecting;
  int _attempts = 0;
  bool _showOriginal = false;
  bool _voice = false;

  /// On by default: the listener hears the talk live, no extra tap.
  bool _readAloud = true;

  /// Lines from before joining arrive first; only newer lines are read out.
  bool _caughtUp = false;
  List<Participant> _people = const [];
  late final Presence _presence = Presence(
    code: widget.room.code,
    role: 'listener',
    language: widget.language,
    onChange: (p) {
      if (mounted) setState(() => _people = p);
    },
  );
  double _scale = 1;
  final _audio = AudioQueue();

  @override
  void initState() {
    super.initState();
    _presence; // Join the people list now.
    _connect();
    Timer(const Duration(milliseconds: 1500), () => _caughtUp = true);
    client.room
        .voiceEnabled()
        .then((v) {
          if (mounted) setState(() => _voice = v);
        })
        .catchError((Object _) {});
  }

  @override
  void dispose() {
    _retry?.cancel();
    _sub?.cancel();
    _presence.close();
    _audio.clear();
    super.dispose();
  }

  void _toggleReadAloud() {
    if (_readAloud) {
      _audio.clear();
    } else {
      AudioQueue.unlock();
      // Read out the latest line straight away, so the listener knows it works.
      if (_captions.isNotEmpty) _queue(_captions.first);
    }
    setState(() => _readAloud = !_readAloud);
  }

  void _queue(Caption c) {
    _audio.add(
      client.room
          .speak(widget.room.code, c.seq, widget.language)
          .then((b) => Uint8List.sublistView(b)),
    );
  }

  void _onCaption(Caption c) {
    _attempts = 0;
    // A reconnect resends recent lines; keep each line once.
    if (_captions.any((x) => x.seq == c.seq)) {
      if (_link != _Link.live) setState(() => _link = _Link.live);
      return;
    }
    final isNew = _captions.isEmpty || c.seq > _captions.first.seq;
    setState(() {
      _link = _Link.live;
      _captions
        ..add(c)
        ..sort((a, b) => b.seq.compareTo(a.seq));
    });
    if (_readAloud && _voice && _caughtUp && isNew) _queue(c);
  }

  void _connect() {
    _retry?.cancel();
    _sub?.cancel();
    _sub = client.room
        .listen(widget.room.code, widget.language)
        .listen(
          _onCaption,
          onError: (Object e) => _scheduleRetry(e),
          onDone: () {
            if (mounted) setState(() => _link = _Link.ended);
          },
        );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && _link == _Link.connecting) {
        setState(() => _link = _Link.live);
      }
    });
  }

  void _scheduleRetry(Object e) {
    if (!mounted) return;
    if ('$e'.contains('is not live')) {
      setState(() => _link = _Link.ended);
      return;
    }
    _attempts++;
    setState(() => _link = _Link.retrying);
    final wait = Duration(seconds: (_attempts * 2).clamp(2, 15));
    _retry = Timer(wait, _connect);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            if (_link == _Link.live) ...[
              const LiveBadge(),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(widget.room.title, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Talk notes and summary',
            onPressed: _openNotes,
            icon: const Icon(Icons.description_outlined),
          ),
          IconButton(
            tooltip: 'Smaller text',
            onPressed: _scale > 0.8
                ? () => setState(() => _scale -= 0.15)
                : null,
            icon: const Icon(Icons.text_decrease),
          ),
          IconButton(
            tooltip: 'Bigger text',
            onPressed: _scale < 1.6
                ? () => setState(() => _scale += 0.15)
                : null,
            icon: const Icon(Icons.text_increase),
          ),
          IconButton(
            tooltip: _showOriginal ? 'Hide original' : 'Show original',
            isSelected: _showOriginal,
            onPressed: () => setState(() => _showOriginal = !_showOriginal),
            icon: const Icon(Icons.subtitles_outlined),
            selectedIcon: const Icon(Icons.subtitles),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: ReactionLayer(
          code: widget.room.code,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                children: [
                  _statusBar(theme),
                  if (_people.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 130),
                          child: SingleChildScrollView(
                            child: PeopleGrid(
                              people: _people,
                              languages: {
                                for (final e in nativeNames.entries)
                                  e.key: e.value,
                              },
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                    ),
                  Expanded(child: _captionList(theme)),
                  if (_link != _Link.ended) ReactionBar(code: widget.room.code),
                  _actionBar(theme),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openNotes() => showTranscript(
    context,
    code: widget.room.code,
    title: widget.room.title,
    language: widget.language,
    languageName: widget.languageName,
  );

  void _openQuiz() {
    _audio.clear();
    showQuiz(
      context,
      code: widget.room.code,
      language: widget.language,
      languageName: widget.languageName,
      voice: _voice,
    );
  }

  Widget _actionBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          if (_voice && _link != _Link.ended)
            Expanded(child: _readAloudBar(theme)),
          if (_voice && _link != _Link.ended) const SizedBox(width: 8),
          if (_link != _Link.ended)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 54)),
              onPressed: () => showAskSheet(
                context,
                code: widget.room.code,
                language: widget.language,
                languageName: widget.languageName,
                voice: _voice,
              ),
              icon: const Icon(Icons.live_help_outlined),
              label: const Text('Ask'),
            ),
          if (_link != _Link.ended && _captions.length >= 3) ...[
            const SizedBox(width: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 54)),
              onPressed: _openQuiz,
              icon: const Icon(Icons.quiz_outlined),
              label: const Text('Quiz'),
            ),
          ],
          if (_link == _Link.ended) ...[
            Expanded(
              child: FilledButton.icon(
                onPressed: _openQuiz,
                icon: const Icon(Icons.quiz),
                label: const Text('Take the quiz'),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 54)),
              onPressed: _openNotes,
              icon: const Icon(Icons.description_outlined),
              label: const Text('Notes'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusBar(ThemeData theme) {
    final (IconData icon, String text, Color bg, Color fg) = switch (_link) {
      _Link.connecting => (
        Icons.sync,
        'Connecting...',
        theme.colorScheme.surfaceContainerHigh,
        theme.colorScheme.onSurface,
      ),
      _Link.live => (
        Icons.translate,
        'Following in ${widget.languageName}',
        theme.colorScheme.secondaryContainer,
        theme.colorScheme.onSecondaryContainer,
      ),
      _Link.retrying => (
        Icons.wifi_off,
        'Connection lost. Reconnecting...',
        theme.colorScheme.errorContainer,
        theme.colorScheme.onErrorContainer,
      ),
      _Link.ended => (
        Icons.check_circle_outline,
        'The seminar has ended. Take the quiz below!',
        theme.colorScheme.tertiaryContainer,
        theme.colorScheme.onTertiaryContainer,
      ),
    };
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(color: fg)),
          ),
          if (_link == _Link.retrying)
            TextButton(onPressed: _connect, child: const Text('Retry now')),
          if (_link == _Link.ended)
            TextButton(
              onPressed: _openNotes,
              child: const Text('Talk notes'),
            ),
        ],
      ),
    );
  }

  Widget _captionList(ThemeData theme) {
    if (_captions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.hearing,
                size: 56,
                color: theme.colorScheme.outline,
              ),
              const SizedBox(height: 12),
              Text(
                'Waiting for the speaker...',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Lines appear here as soon as they speak.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.all(16),
      itemCount: _captions.length,
      itemBuilder: (_, i) {
        final c = _captions[i];
        final latest = i == 0;
        final style = latest
            ? theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                height: 1.35,
              )
            : theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.35,
              );
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: latest
                ? theme.colorScheme.primaryContainer.withValues(alpha: 0.45)
                : theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: latest
                ? Border.all(color: theme.colorScheme.primary, width: 1.5)
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.text,
                style: style?.copyWith(
                  fontSize: (style.fontSize ?? 16) * _scale,
                ),
              ),
              if (_showOriginal && c.sourceText != c.text) ...[
                const SizedBox(height: 6),
                Text(
                  c.sourceText,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: theme.colorScheme.outline,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _readAloudBar(ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      child: _readAloud
          ? FilledButton.tonalIcon(
              onPressed: _toggleReadAloud,
              icon: const Icon(Icons.volume_off),
              label: const Text('Stop reading aloud'),
            )
          : FilledButton.icon(
              onPressed: _toggleReadAloud,
              icon: const Icon(Icons.volume_up),
              label: Text(
                'Read aloud in ${widget.languageName}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
    );
  }
}
