import 'dart:convert';
import 'dart:js_interop';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sabhasetu_client/sabhasetu_client.dart';
import 'package:web/web.dart' as web;

import '../client.dart';
import 'brand.dart';

/// Opens the talk's summary and full transcript in [language], with a
/// download button. Replaces printed handouts.
Future<void> showTranscript(
  BuildContext context, {
  required String code,
  required String title,
  required String language,
  required String languageName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.85,
      child: _TranscriptView(
        code: code,
        title: title,
        language: language,
        languageName: languageName,
      ),
    ),
  );
}

class _TranscriptView extends StatefulWidget {
  const _TranscriptView({
    required this.code,
    required this.title,
    required this.language,
    required this.languageName,
  });
  final String code;
  final String title;
  final String language;
  final String languageName;

  @override
  State<_TranscriptView> createState() => _TranscriptViewState();
}

class _TranscriptViewState extends State<_TranscriptView> {
  late final Future<List<Caption>> _lines = client.room.transcript(
    widget.code,
    widget.language,
  );
  late final Future<String> _summary = client.room.summary(
    widget.code,
    widget.language,
  );

  Future<void> _download() async {
    final lines = await _lines;
    final summary = await _summary.catchError((_) => '');
    final text = StringBuffer()
      ..writeln('SabhaSetu · ${widget.title}')
      ..writeln('Talk ${widget.code} · ${widget.languageName}')
      ..writeln();
    if (summary.isNotEmpty) {
      text
        ..writeln('Summary')
        ..writeln(summary)
        ..writeln();
    }
    text.writeln('Transcript');
    for (final l in lines) {
      text.writeln(l.text);
    }
    final blob = web.Blob(
      [utf8.encode(text.toString()).toJS].toJS,
      web.BlobPropertyBag(type: 'text/plain;charset=utf-8'),
    );
    final url = web.URL.createObjectURL(blob);
    final a = web.HTMLAnchorElement()
      ..href = url
      ..download = 'sabhasetu-${widget.code}-${widget.language}.txt';
    web.document.body?.append(a);
    a.click();
    a.remove();
    web.URL.revokeObjectURL(url);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Talk notes · ${widget.languageName}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: _download,
                icon: const Icon(Icons.download),
                label: const Text('Download'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              children: [
                Card(
                  color: theme.colorScheme.primaryContainer.withValues(
                    alpha: 0.4,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FutureBuilder<String>(
                      future: _summary,
                      builder: (_, snap) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Key points',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (snap.hasError)
                            Text(friendlyError(snap.error!))
                          else if (!snap.hasData)
                            const Row(
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text('Writing a summary...'),
                              ],
                            )
                          else
                            Text(
                              snap.data!.isEmpty
                                  ? 'Nothing said yet.'
                                  : snap.data!,
                              style: theme.textTheme.bodyLarge,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Full transcript',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                FutureBuilder<List<Caption>>(
                  future: _lines,
                  builder: (_, snap) {
                    if (snap.hasError) return Text(friendlyError(snap.error!));
                    if (!snap.hasData) {
                      return const LinearProgressIndicator();
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final l in snap.data!)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              l.text,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
