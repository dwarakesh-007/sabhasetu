import 'dart:async';
import 'dart:math';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../client.dart';
import 'people.dart';

const reactionEmojis = ['👍', '👏', '❤️', '😂', '❓', '🙏'];

/// Shows everyone's emoji reactions floating up over [child].
class ReactionLayer extends StatefulWidget {
  const ReactionLayer({super.key, required this.code, required this.child});
  final String code;
  final Widget child;

  @override
  State<ReactionLayer> createState() => _ReactionLayerState();
}

class _Floater {
  _Floater(this.emoji, this.name, this.x);
  final String emoji;
  final String name;
  final double x;
  final key = UniqueKey();
}

class _ReactionLayerState extends State<ReactionLayer> {
  final _floaters = <_Floater>[];
  final _random = Random();
  StreamSubscription<Object>? _sub;
  Timer? _retry;

  @override
  void initState() {
    super.initState();
    _connect();
  }

  void _connect() {
    _sub?.cancel();
    _sub = client.room
        .reactions(widget.code)
        .listen(
          (r) => _show(r.emoji, r.name),
          onError: (_) => _again(),
          onDone: _again,
        );
  }

  void _again() {
    _retry?.cancel();
    _retry = Timer(const Duration(seconds: 3), () {
      if (mounted) _connect();
    });
  }

  void _show(String emoji, String name) {
    if (!mounted) return;
    final f = _Floater(emoji, name, 0.55 + _random.nextDouble() * 0.4);
    setState(() => _floaters.add(f));
    Timer(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _floaters.remove(f));
    });
  }

  @override
  void dispose() {
    _retry?.cancel();
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          widget.child,
          for (final f in _floaters)
            TweenAnimationBuilder<double>(
              key: f.key,
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 2500),
              builder: (_, t, child) => Positioned(
                left: box.maxWidth * f.x - 30,
                bottom: 80 + t * box.maxHeight * 0.55,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: t < 0.75 ? 1 : (1 - t) * 4,
                    child: child,
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(f.emoji, style: const TextStyle(fontSize: 38)),
                  if (f.name.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        f.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A row of emoji buttons that send a reaction to the room.
class ReactionBar extends StatelessWidget {
  const ReactionBar({super.key, required this.code});
  final String code;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      children: [
        for (final e in reactionEmojis)
          IconButton(
            tooltip: 'React $e',
            onPressed: () =>
                client.room.react(code, Me.name, e).catchError((_) {}),
            icon: Text(e, style: const TextStyle(fontSize: 22)),
          ),
      ],
    );
  }
}
