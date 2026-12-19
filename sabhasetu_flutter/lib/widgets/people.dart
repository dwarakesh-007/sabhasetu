import 'dart:async';
import 'dart:math';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sabhasetu_client/sabhasetu_client.dart';
import 'package:web/web.dart' as web;

import '../client.dart';
import 'brand.dart';

/// This browser's name and id, kept between visits.
class Me {
  static const _nameKey = 'sabhasetu.name';
  static const _idKey = 'sabhasetu.id';

  static String get name => web.window.localStorage.getItem(_nameKey) ?? '';
  static set name(String v) =>
      web.window.localStorage.setItem(_nameKey, v.trim());

  /// One id per browser tab, so two tabs show up as two people.
  static final String id = () {
    final saved = web.window.sessionStorage.getItem(_idKey);
    if (saved != null && saved.isNotEmpty) return saved;
    final r = Random.secure();
    final fresh = List.generate(
      12,
      (_) => r.nextInt(36).toRadixString(36),
    ).join();
    web.window.sessionStorage.setItem(_idKey, fresh);
    return fresh;
  }();
}

/// Keeps this person in the room's people list and tracks everyone else.
class Presence {
  Presence({
    required this.code,
    required this.role,
    required this.language,
    required this.onChange,
  }) {
    _connect();
  }

  final String code;
  final String role;
  final String language;
  final void Function(List<Participant>) onChange;
  StreamSubscription<Roster>? _sub;
  Timer? _retry;
  bool _closed = false;

  void _connect() {
    _sub?.cancel();
    _sub = client.room
        .presence(code, Me.id, Me.name, role, language)
        .listen(
          (r) => onChange(r.participants),
          onError: (_) => _again(),
          onDone: _again,
        );
  }

  void _again() {
    if (_closed) return;
    _retry?.cancel();
    _retry = Timer(const Duration(seconds: 3), _connect);
  }

  void setSpeaking(bool v) {
    client.room.setSpeaking(code, Me.id, v).catchError((_) {});
  }

  void close() {
    _closed = true;
    _retry?.cancel();
    _sub?.cancel();
  }
}

const _avatarColors = [
  Color(0xFF5865F2),
  Color(0xFFE65100),
  Color(0xFF2E7D32),
  Color(0xFFAD1457),
  Color(0xFF00838F),
  Color(0xFF6A1B9A),
  Color(0xFF795548),
  Color(0xFF1565C0),
];

/// A round avatar with the person's initial, ringed green while speaking.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.person, this.size = 64});
  final Participant person;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color =
        _avatarColors[person.name.codeUnits.fold(0, (a, b) => a + b) %
            _avatarColors.length];
    final initial = person.name.isEmpty
        ? '?'
        : String.fromCharCode(person.name.runes.first).toUpperCase();
    final speaker = person.role == 'speaker';
    return SizedBox(
      width: size + 8,
      height: size + 8,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: size + 8,
            height: size + 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: person.speaking
                    ? const Color(0xFF23A55A)
                    : Colors.transparent,
                width: 3,
              ),
              boxShadow: person.speaking
                  ? [
                      BoxShadow(
                        color: const Color(0xFF23A55A).withValues(alpha: 0.5),
                        blurRadius: 12,
                      ),
                    ]
                  : null,
            ),
          ),
          CircleAvatar(
            radius: size / 2,
            backgroundColor: color,
            child: Text(
              initial,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.4,
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: speaker
                    ? const Color(0xFF23A55A)
                    : const Color(0xFF4E5058),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.surface,
                  width: 2,
                ),
              ),
              child: Icon(
                speaker ? Icons.mic : Icons.headphones,
                size: size * 0.2,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Everyone in the room as a grid of avatars, Discord voice-channel style.
class PeopleGrid extends StatelessWidget {
  const PeopleGrid({
    super.key,
    required this.people,
    required this.languages,
    this.size = 56,
    this.textColor,
  });
  final Color? textColor;
  final List<Participant> people;
  final Map<String, String> languages;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final listeners = people.where((p) => p.role != 'speaker').length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'IN THE ROOM · ${people.length}'
          '${listeners > 0 ? '  ($listeners listening)' : ''}',
          style: theme.textTheme.labelMedium?.copyWith(
            letterSpacing: 0.8,
            fontWeight: FontWeight.w700,
            color: textColor ?? theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 12,
          children: [
            for (final p in people)
              Tooltip(
                message: '${p.name} · ${languageLabel(languages, p.language)}',
                child: SizedBox(
                  width: size + 24,
                  child: Column(
                    children: [
                      PersonAvatar(person: p, size: size),
                      const SizedBox(height: 4),
                      Text(
                        p.id == Me.id ? '${p.name} (you)' : p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: textColor,
                          fontWeight: p.role == 'speaker'
                              ? FontWeight.w700
                              : null,
                        ),
                      ),
                      Text(
                        nativeNames[p.language] ?? p.language,
                        maxLines: 1,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color:
                              textColor?.withValues(alpha: 0.8) ??
                              theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
