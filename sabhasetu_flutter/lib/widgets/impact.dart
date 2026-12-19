import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sabhasetu_client/sabhasetu_client.dart';

/// Live SDG 12 numbers for the talk: what SabhaSetu saves compared with
/// interpreters and printed handouts.
///
/// - Interpreter-hours: one interpreter per listener language, for as long as
///   the talk has run.
/// - Pages: one printed handout per listener, at about 250 words a page.
class ImpactCard extends StatefulWidget {
  const ImpactCard({
    super.key,
    required this.startedAt,
    required this.speakerLanguage,
    required this.peakListeners,
    required this.languages,
    required this.words,
    this.quiz,
    this.textColor,
  });
  final QuizStats? quiz;
  final DateTime startedAt;
  final String speakerLanguage;
  final int peakListeners;

  /// Every listener language seen so far.
  final Set<String> languages;
  final int words;
  final Color? textColor;

  @override
  State<ImpactCard> createState() => _ImpactCardState();
}

class _ImpactCardState extends State<ImpactCard> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final minutes =
        DateTime.now()
            .toUtc()
            .difference(widget.startedAt.toUtc())
            .inSeconds
            .clamp(60, 1 << 30) /
        60;
    final foreign = widget.languages
        .where((l) => l != widget.speakerLanguage)
        .length;
    final hours = foreign * minutes / 60;
    final pagesEach = (widget.words / 250).ceil().clamp(1, 1 << 30);
    final pages = widget.peakListeners * pagesEach;
    final fg = widget.textColor ?? theme.colorScheme.onSurface;

    Widget stat(String value, String label) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1B5E20),
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: const Color(0xFF2E7D32),
            ),
          ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.eco, size: 18, color: Color(0xFF2E7D32)),
              const SizedBox(width: 6),
              Text(
                'SDG 12 impact, live',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1B5E20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              stat('${widget.peakListeners}', 'farmers reached'),
              stat('${widget.languages.length}', 'languages'),
              stat(hours.toStringAsFixed(1), 'interpreter-hours saved'),
              stat('$pages', 'printed pages saved'),
            ],
          ),
          if ((widget.quiz?.taken ?? 0) > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.quiz, size: 16, color: Color(0xFF2E7D32)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${widget.quiz!.taken} farmers took the quiz · average '
                    'score ${widget.quiz!.averagePercent.round()}%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: const Color(0xFF1B5E20),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (foreign == 0 && widget.peakListeners == 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Numbers grow as people join in other languages.',
                style: theme.textTheme.bodySmall?.copyWith(color: fg),
              ),
            ),
        ],
      ),
    );
  }
}

/// Counts words in the lines sent so far.
int wordCount(Iterable<CaptionLine> lines) => lines.fold(
  0,
  (n, l) => n + l.text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length,
);
