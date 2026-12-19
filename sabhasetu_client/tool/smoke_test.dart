// Smoke test against a deployed server:
// dart run tool/smoke_test.dart https://sabhasetu.api.serverpod.space/
import 'dart:async';

import 'package:sabhasetu_client/sabhasetu_client.dart';

Future<void> main(List<String> args) async {
  final client = Client(args.isEmpty ? 'http://localhost:8080/' : args.first);
  final room = await client.room.createRoom('Smoke test', 'en');
  print('room ${room.code}');

  final got = <Caption>[];
  final done = Completer<void>();
  final sub = client.room.listen(room.code, 'te').listen((c) {
    got.add(c);
    print('te #${c.seq}: ${c.text}');
    if (got.length == 2) done.complete();
  });

  await Future<void>.delayed(const Duration(seconds: 2));
  final sent = DateTime.now();
  await client.room.sendLine(room.code, 'Hello everyone');
  await client.room.sendLine(room.code, 'Welcome to the talk');
  await done.future.timeout(const Duration(seconds: 15));
  print('both lines in ${DateTime.now().difference(sent).inMilliseconds} ms');

  await sub.cancel();
  await client.room.endRoom(room.code);
  print('ended, joinable: ${await client.room.joinRoom(room.code) != null}');
  client.close();
}
