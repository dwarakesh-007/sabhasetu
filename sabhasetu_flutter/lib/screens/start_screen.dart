// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../client.dart';
import '../widgets/brand.dart';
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
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final room = await client.room.createRoom(_title.text, _language);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => SpeakerScreen(room: room, languages: _languages),
        ),
      );
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Start a talk')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(24),
            shrinkWrap: true,
            children: [
              const Icon(Icons.record_voice_over, size: 48),
              const SizedBox(height: 12),
              Text(
                'You get a code and a link to share with the audience.',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _title,
                decoration: const InputDecoration(
                  labelText: 'Talk title',
                  hintText: 'e.g. Water saving in our ward',
                  border: OutlineInputBorder(),
                ),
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
                label: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Start talk'),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
