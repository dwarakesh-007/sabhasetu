// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../client.dart';
import 'listener_screen.dart';
import 'speaker_screen.dart';

/// First screen: start a talk as the speaker, or join one with a code.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, String> _languages = const {'en': 'English'};
  final _title = TextEditingController();
  final _code = TextEditingController();
  String _speakerLang = 'en';
  String _listenerLang = 'te';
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
          if (mounted) setState(() => _error = 'Cannot reach the server: $e');
        });
  }

  Future<void> _start() async {
    setState(() => _busy = true);
    try {
      final room = await client.room.createRoom(_title.text, _speakerLang);
      if (!mounted) return;
      await Navigator.of(context).push(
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

  Future<void> _join() async {
    setState(() => _busy = true);
    try {
      final room = await client.room.joinRoom(_code.text);
      if (!mounted) return;
      if (room == null) {
        setState(() => _error = 'No live talk with code ${_code.text}.');
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ListenerScreen(
            room: room,
            language: _listenerLang,
            languageName: _languages[_listenerLang] ?? _listenerLang,
          ),
        ),
      );
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _langPicker(String value, ValueChanged<String> onChanged) {
    return DropdownButtonFormField<String>(
      initialValue: _languages.containsKey(value)
          ? value
          : _languages.keys.first,
      decoration: const InputDecoration(labelText: 'Language'),
      items: [
        for (final e in _languages.entries)
          DropdownMenuItem(value: e.key, child: Text(e.value)),
      ],
      onChanged: (v) => onChanged(v!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(24),
            shrinkWrap: true,
            children: [
              Text('SabhaSetu', style: theme.textTheme.headlineLarge),
              const SizedBox(height: 4),
              Text(
                'Every talk, in your language, live.',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('Join a talk', style: theme.textTheme.titleMedium),
                      TextField(
                        controller: _code,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        decoration: const InputDecoration(
                          labelText: '4-digit code',
                        ),
                      ),
                      _langPicker(
                        _listenerLang,
                        (v) => setState(() => _listenerLang = v),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _busy ? null : _join,
                        child: const Text('Join'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('Start a talk', style: theme.textTheme.titleMedium),
                      TextField(
                        controller: _title,
                        decoration: const InputDecoration(
                          labelText: 'Talk title',
                        ),
                      ),
                      _langPicker(
                        _speakerLang,
                        (v) => setState(() => _speakerLang = v),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _busy ? null : _start,
                        child: const Text('Start as speaker'),
                      ),
                    ],
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
