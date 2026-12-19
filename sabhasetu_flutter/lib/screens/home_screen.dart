// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../widgets/brand.dart';
import 'join_screen.dart';
import 'start_screen.dart';

/// Opening screen: the user says whether they are listening or speaking.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(24),
              shrinkWrap: true,
              children: [
                const BrandHeader(),
                const SizedBox(height: 40),
                Text(
                  'How are you joining?',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                _RoleCard(
                  icon: Icons.headphones,
                  title: "I'm a listener",
                  body:
                      'Join a talk with its code and follow it in your '
                      'language, as text or spoken aloud.',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const JoinScreen()),
                  ),
                ),
                const SizedBox(height: 12),
                _RoleCard(
                  icon: Icons.record_voice_over,
                  title: "I'm the speaker",
                  body:
                      'Start a talk, share the code, and speak. Everyone '
                      'gets you in their own language.',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const StartScreen()),
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  '10 Indian languages · Powered by Gnani and Serverpod',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(icon, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(body, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
