// Runs a short farm seminar and checks the quiz end to end.
// Usage: dart run tool/quiz_test.dart <server url>
import 'package:sabhasetu_client/sabhasetu_client.dart';

Future<void> main(List<String> args) async {
  final client = Client(args[0]);
  final room = await client.room.createRoom('Drip irrigation', 'en');
  print('room ${room.code}');
  for (final line in [
    'Drip irrigation gives water straight to the roots of each plant.',
    'It uses up to fifty percent less water than flooding the field.',
    'Clean the filter every week so the pipes do not block.',
    'The government gives a subsidy of up to ninety percent for small farmers.',
  ]) {
    await client.room.sendLine(room.code, line);
  }
  for (final lang in ['en', 'te']) {
    final quiz = await client.room.quiz(room.code, lang);
    print('quiz $lang: ${quiz.length} questions');
    for (final q in quiz) {
      print('  ${q.question} ${q.options} answer=${q.answer}');
    }
  }
  final stats = client.room.quizStats(room.code);
  await client.room.submitQuiz(room.code, 'test-farmer', 2, 3);
  print('stats: ${(await stats.first).toJson()}');
  final audio = await client.room.speakText('నీటిని ఆదా చేయండి', 'te');
  print('quiz audio bytes: ${audio.lengthInBytes}');
  await client.room.endRoom(room.code);
  client.close();
}
