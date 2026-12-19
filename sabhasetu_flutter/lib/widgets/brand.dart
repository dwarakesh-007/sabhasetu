// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Native names, so each listener can spot their language at a glance.
const nativeNames = {
  'en': 'English',
  'hi': 'हिन्दी',
  'te': 'తెలుగు',
  'ta': 'தமிழ்',
  'kn': 'ಕನ್ನಡ',
  'ml': 'മലയാളം',
  'mr': 'मराठी',
  'bn': 'বাংলা',
  'gu': 'ગુજરાતી',
  'pa': 'ਪੰਜਾਬੀ',
};

String languageLabel(Map<String, String> languages, String code) {
  final name = languages[code] ?? code;
  final native = nativeNames[code];
  return native == null || native == name ? name : '$name · $native';
}

/// The link listeners open to join a session.
String joinLink(String code) {
  final base = Uri.base;
  return Uri(
    scheme: base.scheme,
    host: base.host,
    port: base.hasPort ? base.port : null,
    path: '/',
    queryParameters: {'room': code},
  ).toString();
}

/// Logo and name used at the top of the screens.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, this.subtitle});
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            Icons.translate,
            size: 40,
            color: theme.colorScheme.onPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'SabhaSetu',
          style: theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle ?? 'Every talk, in your language, live.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// A small red "LIVE" pill.
class LiveBadge extends StatelessWidget {
  const LiveBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: Colors.white),
          SizedBox(width: 6),
          Text(
            'LIVE',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Language dropdown shared by the speaker and listener setup screens.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({
    super.key,
    required this.languages,
    required this.value,
    required this.onChanged,
    required this.label,
  });
  final Map<String, String> languages;
  final String value;
  final ValueChanged<String> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: languages.containsKey(value) ? value : languages.keys.first,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final code in languages.keys)
          DropdownMenuItem(
            value: code,
            child: Text(languageLabel(languages, code)),
          ),
      ],
      onChanged: (v) => onChanged(v!),
    );
  }
}
