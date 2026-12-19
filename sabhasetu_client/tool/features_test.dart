// Checks questions, reactions, transcript and summary on a live room.
// Usage: dart run tool/features_test.dart <server url> <room code>
import 'package:sabhasetu_client/sabhasetu_client.dart';

Future<void> main(List<String> args) async {
  final client = Client(args[0]);
  final code = args[1];
  await client.room.askQuestion(
    code,
    'Krishna',
    'hi',
    'पाइप ठीक करने में कितना खर्च आएगा?',
  );
  print('question sent');
  await client.room.react(code, 'Krishna', '👏');
  print('reaction sent');
  final lines = await client.room.transcript(code, 'hi');
  print('transcript (${lines.length} lines):');
  for (final l in lines) {
    print('  ${l.text}');
  }
  print('summary:\n${await client.room.summary(code, 'te')}');
  client.close();
}
