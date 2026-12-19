// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../client.dart';
import '../widgets/brand.dart';
import '../widgets/people.dart';
import 'speaker_screen.dart';

/// Speaker setup: talk title and the language the speaker talks in.
class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  Map<String, String> _languages = const {'en': 'English'};
  final _title = TextEditingController();

  /// Common farm seminar topics, one tap to fill the title.
  static const _topics = [
    'Soil health card and fertiliser use',
    'Drip irrigation and saving water',
    'Safe pesticide use',
    'Stop burning crop stubble',
    'Storing grain to cut post-harvest loss',
    'PM-KISAN and crop insurance schemes',
  ];
  final _name = TextEditingController(text: Me.name);
  String _language = 'en';
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    client.room
        .languages()
        .then((l) {
          if (mounted) setState(() => _languages = l);
        })
        .catchError((Object e) {
          if (mounted) setState(() => _error = 'Cannot reach the server.');
        });
  }

  Future<void> _start() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Please enter your name.');
      return;
    }
    Me.name = _name.text;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final title = _title.text.trim();
      final room = await client.room.createRoom(
        title.isEmpty ? 'Farm seminar' : title,
        _language,
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => SpeakerScreen(room: room, languages: _languages),
        ),
      );
    } catch (e) {
      setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Start a seminar')),
      body: PageBody(
        children: [
          const _HeaderIcon(Icons.record_voice_over),
          const SizedBox(height: 12),
          Text(
            'You get a code and a link to share. Your mic turns on as soon as the seminar starts.',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _name,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.person_outline),
              labelText: 'Your name',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.title),
              labelText: 'Seminar topic',
              hintText: 'e.g. Drip irrigation for paddy',
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in _topics)
                ActionChip(
                  label: Text(t),
                  onPressed: () => setState(() => _title.text = t),
                ),
            ],
          ),
          const SizedBox(height: 16),
          LanguagePicker(
            languages: _languages,
            value: _language,
            label: 'I will speak in',
            onChanged: (v) => setState(() => _language = v),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy ? null : _start,
            icon: const Icon(Icons.play_arrow),
            label: Text(_busy ? 'Starting...' : 'Start seminar'),
          ),
          ErrorText(_error),
        ],
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 36, color: scheme.onPrimaryContainer),
      ),
    );
  }
}
