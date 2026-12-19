import 'dart:async';
import 'dart:math';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sabhasetu_client/sabhasetu_client.dart';

import '../client.dart';
import '../voice/mic_chunker.dart';
import '../widgets/brand.dart';
import '../widgets/impact.dart';
import '../widgets/people.dart';
import '../widgets/reactions.dart';
import '../widgets/transcript_sheet.dart';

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
  int _transcribing = 0;
  late final String _link = joinLink(widget.room.code);
  late final MicChunker _mic = MicChunker(
    onChunk: _sendAudio,
    onSpeaking: (v) => _presence.setSpeaking(v),
  );
  late final Presence _presence = Presence(
    code: widget.room.code,
    role: 'speaker',
    language: widget.room.speakerLanguage,
    onChange: (p) {
      if (!mounted) return;
      setState(() {
        _people = p;
        final listeners = p.where((x) => x.role != 'speaker');
        _peak = max(_peak, listeners.length);
        _langs.addAll(listeners.map((x) => x.language));
      });
    },
  );
  List<Participant> _people = const [];
  int _peak = 0;
  final _langs = <String>{};

  /// Listener questions, newest first.
  final _questions = <Question>[];
  StreamSubscription<Question>? _qSub;
  StreamSubscription<QuizStats>? _quizSub;
  QuizStats? _quizStats;

  void _listenQuiz() {
    _quizSub?.cancel();
    _quizSub = client.room.quizStats(widget.room.code).listen(
      (q) {
        if (mounted) setState(() => _quizStats = q);
      },
      onError: (_) => Future.delayed(const Duration(seconds: 3), () {
        if (mounted) _listenQuiz();
      }),
    );
  }

  void _listenQuestions() {
    _qSub?.cancel();
    _qSub = client.room.questions(widget.room.code).listen(
      (q) {
        if (!mounted || _questions.any((x) => x.id == q.id)) return;
        setState(() => _questions.insert(0, q));
      },
      onError: (_) => Future.delayed(const Duration(seconds: 3), () {
        if (mounted) _listenQuestions();
      }),
    );
  }

  @override
  void initState() {
    super.initState();
    _presence; // Join the people list now.
    _listenQuestions();
    _listenQuiz();
    client.room
        .voiceEnabled()
        .then((v) {
          if (!mounted) return;
          setState(() => _voice = v);
          // The speaker can talk straight away: the mic starts on its own.
          if (v) _toggleMic();
        })
        .catchError((Object _) {});
  }

  @override
  void dispose() {
    _qSub?.cancel();
    _quizSub?.cancel();
    _presence.close();
    _mic.dispose();
    super.dispose();
  }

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

  Future<void> _toggleMic() async {
    if (_mic.running) {
      await _mic.stop();
    } else if (!await _mic.start()) {
      setState(
        () => _error =
            'The microphone was blocked. Allow it in the browser and try again.',
      );
      return;
    }
    setState(() => _error = null);
  }

  Future<void> _sendAudio(Uint8List wav) async {
    if (mounted) setState(() => _transcribing++);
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
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _transcribing--);
    }
  }

  Future<void> _send() async {
    final text = _line.text.trim();
    if (text.isEmpty) return;
    _line.clear();
    try {
      final line = await client.room.sendLine(widget.room.code, text);
      if (!mounted) return;
      setState(() {
        _error = null;
        _sent.insert(0, line);
      });
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    }
  }

  Future<void> _end() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End this seminar?'),
        content: const Text(
          'Listeners will stop getting new lines. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep going'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('End seminar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _mic.stop();
    _presence.close();
    try {
      await client.room.endRoom(widget.room.code);
    } catch (_) {}
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final share = _SharePanel(
      code: widget.room.code,
      link: _link,
      onCopy: _copyLink,
      language: languageLabel(widget.languages, widget.room.speakerLanguage),
      live: _mic.running,
      compact: !wide,
      people: PeopleGrid(
        people: _people,
        languages: widget.languages,
        size: wide ? 52 : 40,
        textColor: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
    final talk = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: ImpactCard(
            startedAt: widget.room.createdAt,
            speakerLanguage: widget.room.speakerLanguage,
            peakListeners: _peak,
            languages: _langs,
            words: wordCount(_sent),
            quiz: _quizStats,
          ),
        ),
        if (_questions.isNotEmpty) _questionBanner(context),
        Expanded(child: _transcript(context)),
        _composer(context),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        // Leaving goes through "End talk", so listeners are told it ended.
        automaticallyImplyLeading: false,
        title: Text(widget.room.title),
        actions: [
          IconButton(
            tooltip: 'Talk notes and summary',
            onPressed: () => showTranscript(
              context,
              code: widget.room.code,
              title: widget.room.title,
              language: widget.room.speakerLanguage,
              languageName: languageLabel(
                widget.languages,
                widget.room.speakerLanguage,
              ),
            ),
            icon: const Icon(Icons.description_outlined),
          ),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: OutlinedButton.icon(
              onPressed: _end,
              icon: const Icon(Icons.stop_circle_outlined),
              label: const Text('End seminar'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ReactionLayer(
          code: widget.room.code,
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 380, child: share),
                    const VerticalDivider(width: 1),
                    Expanded(child: talk),
                  ],
                )
              : Column(
                  children: [
                    share,
                    Expanded(child: talk),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _questionCard(BuildContext context, Question q) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: const Color(0xFFFFF3E0),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.live_help_outlined, color: Color(0xFFE65100)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${q.name} asks (${nativeNames[q.language] ?? q.language})',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFBF360C),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    q.text,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFF3E2723),
                    ),
                  ),
                  if (q.original != q.text)
                    Text(
                      q.original,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: const Color(0xFF6D4C41),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _questionBanner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _questionCard(context, _questions.first),
          if (_questions.length > 1)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  builder: (_) => ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      for (final q in _questions) _questionCard(context, q),
                    ],
                  ),
                ),
                icon: const Icon(Icons.forum_outlined, size: 18),
                label: Text('All questions (${_questions.length})'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _transcript(BuildContext context) {
    final theme = Theme.of(context);
    if (_sent.isEmpty && _transcribing == 0) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _voice ? Icons.mic_none : Icons.chat_bubble_outline,
                size: 48,
                color: theme.colorScheme.outline,
              ),
              const SizedBox(height: 12),
              Text(
                _voice
                    ? 'Tap "Start speaking" and talk. Or type a line below.'
                    : 'Type a line below to send it to everyone.',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return ListView(
      reverse: true,
      padding: const EdgeInsets.all(16),
      children: [
        if (_transcribing > 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                Text(
                  'Turning your speech into text...',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        for (final l in _sent)
          Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                radius: 16,
                backgroundColor: theme.colorScheme.secondaryContainer,
                child: Text('${l.seq}', style: const TextStyle(fontSize: 12)),
              ),
              title: Text(l.text, style: theme.textTheme.bodyLarge),
              trailing: Text(
                TimeOfDay.fromDateTime(l.createdAt.toLocal()).format(context),
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
      ],
    );
  }

  Widget _composer(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) ErrorText(_error),
            const SizedBox(height: 8),
            if (_voice) ...[
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _mic.running
                      ? theme.colorScheme.error
                      : null,
                  foregroundColor: _mic.running
                      ? theme.colorScheme.onError
                      : null,
                ),
                onPressed: _toggleMic,
                icon: Icon(_mic.running ? Icons.stop : Icons.mic),
                label: Text(
                  _mic.running ? 'Stop speaking' : 'Start speaking',
                ),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _line,
                    // Keeps the box focused after Enter, so the speaker can keep typing.
                    onEditingComplete: _send,
                    decoration: const InputDecoration(
                      hintText: 'Or type a line for the audience',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Send',
                  onPressed: _send,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The join code, QR and link the speaker shows the audience.
class _SharePanel extends StatelessWidget {
  const _SharePanel({
    required this.code,
    required this.link,
    required this.onCopy,
    required this.language,
    required this.live,
    required this.compact,
    required this.people,
  });
  final Widget people;
  final String code;
  final String link;
  final VoidCallback onCopy;
  final String language;
  final bool live;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qr = Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(10),
      child: QrImageView(data: link, size: compact ? 112 : 220),
    );
    final details = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: compact
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          'Join code',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        Text(
          code,
          style:
              (compact
                      ? theme.textTheme.displaySmall
                      : theme.textTheme.displayLarge)
                  ?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 6,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (live) ...[const LiveBadge(), const SizedBox(width: 8)],
            Flexible(
              child: Text(
                'Speaking in $language',
                style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
          onPressed: onCopy,
          icon: const Icon(Icons.link, size: 18),
          label: const Text('Copy join link'),
        ),
      ],
    );
    return Container(
      width: double.infinity,
      color: theme.colorScheme.primaryContainer,
      padding: const EdgeInsets.all(20),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    qr,
                    const SizedBox(width: 20),
                    Expanded(child: details),
                  ],
                ),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 150),
                  child: SingleChildScrollView(child: people),
                ),
              ],
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Text(
                    'Scan to follow in your language',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 16),
                  qr,
                  const SizedBox(height: 20),
                  details,
                  const SizedBox(height: 24),
                  Align(alignment: Alignment.centerLeft, child: people),
                ],
              ),
            ),
    );
  }
}
