// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../client.dart';
import '../voice/audio_queue.dart';
import '../widgets/brand.dart';
import '../widgets/people.dart';
import 'listener_screen.dart';

/// Listener setup: the room code (filled in from a shared link) and language.
class JoinScreen extends StatefulWidget {
  const JoinScreen({super.key, this.code});
  final String? code;

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  Map<String, String> _languages = const {'te': 'Telugu'};
  late final _code = TextEditingController(text: widget.code ?? '');
  final _name = TextEditingController(text: Me.name);
  String _language = 'te';
  String? _title;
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
    if (widget.code != null) _lookUp(widget.code!);
  }

  Future<void> _lookUp(String code) async {
    final room = await client.room.joinRoom(code).catchError((_) => null);
    if (mounted) {
      setState(
        () => _title = room == null
            ? 'Talk $code has ended or the code is wrong.'
            : 'Joining "${room.title}"',
      );
    }
  }

  Future<void> _join() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Please enter your name.');
      return;
    }
    Me.name = _name.text;
    // This tap lets the browser play the talk aloud straight away.
    AudioQueue.unlock();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final room = await client.room.joinRoom(_code.text.trim());
      if (!mounted) return;
      if (room == null) {
        setState(() => _error = 'No live seminar with code ${_code.text}.');
        return;
      }
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ListenerScreen(
            room: room,
            language: _language,
            languageName: languageLabel(_languages, _language),
          ),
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
      appBar: AppBar(title: const Text('Join a seminar')),
      body: PageBody(
        children: [
          const _HeaderIcon(Icons.headphones),
          const SizedBox(height: 12),
          Text(
            _title ?? 'Enter the code on the speaker\'s screen',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            autofocus: widget.code == null,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (_code.text.length == 4 && !_busy) _join();
            },
            maxLength: 4,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              letterSpacing: 12,
            ),
            decoration: const InputDecoration(
              labelText: '4-digit code',
              counterText: '',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            onSubmitted: (_) {
              if (_code.text.length == 4 && !_busy) _join();
            },
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.person_outline),
              labelText: 'Your name',
            ),
          ),
          const SizedBox(height: 16),
          LanguagePicker(
            languages: _languages,
            value: _language,
            label: 'My language',
            onChanged: (v) => setState(() => _language = v),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy || _code.text.length != 4 ? null : _join,
            icon: const Icon(Icons.login),
            label: Text(_busy ? 'Joining...' : 'Join seminar'),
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
