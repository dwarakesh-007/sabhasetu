import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sabhasetu_client/sabhasetu_client.dart';

import '../client.dart';
import '../voice/audio_queue.dart';
import 'brand.dart';
import 'people.dart';

/// A 3-question quiz on the seminar in the farmer's language. Each question
/// is read aloud, and answers are big buttons, so reading is not needed.
Future<void> showQuiz(
  BuildContext context, {
  required String code,
  required String language,
  required String languageName,
  required bool voice,
}) {
  AudioQueue.unlock();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.9,
      child: _QuizView(
        code: code,
        language: language,
        languageName: languageName,
        voice: voice,
      ),
    ),
  );
}

class _QuizView extends StatefulWidget {
  const _QuizView({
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
  State<_QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<_QuizView> {
  late Future<List<QuizQuestion>> _quiz = _load();
  final _audio = AudioQueue();
  int _index = 0;
  int _correct = 0;
  int? _picked;
  bool _sent = false;

  Future<List<QuizQuestion>> _load() async {
    final quiz = await client.room.quiz(widget.code, widget.language);
    if (quiz.isNotEmpty) _read(quiz.first);
    return quiz;
  }

  @override
  void dispose() {
    _audio.clear();
    super.dispose();
  }

  void _read(QuizQuestion q) {
    if (!widget.voice) return;
    _audio.clear();
    final options = [
      for (var i = 0; i < q.options.length; i++) '${i + 1}. ${q.options[i]}',
    ].join('. ');
    _audio.add(
      client.room
          .speakText('${q.question} $options', widget.language)
          .then((b) => Uint8List.sublistView(b)),
    );
  }

  void _pick(QuizQuestion q, int i) {
    if (_picked != null) return;
    setState(() {
      _picked = i;
      if (i == q.answer) _correct++;
    });
  }

  void _next(List<QuizQuestion> quiz) {
    setState(() {
      _index++;
      _picked = null;
    });
    if (_index < quiz.length) {
      _read(quiz[_index]);
    } else if (!_sent) {
      _sent = true;
      client.room
          .submitQuiz(widget.code, Me.id, _correct, quiz.length)
          .catchError((_) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: FutureBuilder<List<QuizQuestion>>(
        future: _quiz,
        builder: (context, snap) {
          if (snap.hasError) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ErrorText(friendlyError(snap.error!)),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => setState(() => _quiz = _load()),
                  child: const Text('Try again'),
                ),
              ],
            );
          }
          if (!snap.hasData) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Making your quiz from the seminar...'),
                ],
              ),
            );
          }
          final quiz = snap.data!;
          if (quiz.isEmpty) {
            return const Center(
              child: Text('The seminar has not said enough for a quiz yet.'),
            );
          }
          if (_index >= quiz.length) return _result(theme, quiz.length);
          final q = quiz[_index];
          return ListView(
            children: [
              Row(
                children: [
                  Text(
                    'Quiz · ${_index + 1} of ${quiz.length}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (widget.voice)
                    IconButton.filledTonal(
                      tooltip: 'Hear the question again',
                      onPressed: () => _read(q),
                      icon: const Icon(Icons.volume_up),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: (_index + 1) / quiz.length),
              const SizedBox(height: 20),
              Text(
                q.question,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 20),
              for (var i = 0; i < q.options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _OptionButton(
                    number: i + 1,
                    text: q.options[i],
                    state: _picked == null
                        ? _OptionState.open
                        : i == q.answer
                        ? _OptionState.right
                        : i == _picked
                        ? _OptionState.wrong
                        : _OptionState.faded,
                    onTap: () => _pick(q, i),
                  ),
                ),
              if (_picked != null) ...[
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => _next(quiz),
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(
                    _index + 1 < quiz.length ? 'Next question' : 'See my score',
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _result(ThemeData theme, int total) {
    final percent = (_correct / total * 100).round();
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            percent >= 67 ? '🌾' : '🌱',
            style: const TextStyle(fontSize: 64),
          ),
          const SizedBox(height: 12),
          Text(
            '$_correct / $total',
            style: theme.textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            percent >= 67 ? 'Well done!' : 'Good try! Check the notes.',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}

enum _OptionState { open, right, wrong, faded }

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.number,
    required this.text,
    required this.state,
    required this.onTap,
  });
  final int number;
  final String text;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (Color bg, Color fg, IconData? icon) = switch (state) {
      _OptionState.open => (
        theme.colorScheme.surfaceContainerHigh,
        theme.colorScheme.onSurface,
        null,
      ),
      _OptionState.right => (
        const Color(0xFFC8E6C9),
        const Color(0xFF1B5E20),
        Icons.check_circle,
      ),
      _OptionState.wrong => (
        const Color(0xFFFFCDD2),
        const Color(0xFFB71C1C),
        Icons.cancel,
      ),
      _OptionState.faded => (
        theme.colorScheme.surfaceContainerLow,
        theme.colorScheme.outline,
        null,
      ),
    };
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: state == _OptionState.open ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: fg.withValues(alpha: 0.15),
                child: Text(
                  '$number',
                  style: TextStyle(color: fg, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.titleMedium?.copyWith(color: fg),
                ),
              ),
              if (icon != null) Icon(icon, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}
