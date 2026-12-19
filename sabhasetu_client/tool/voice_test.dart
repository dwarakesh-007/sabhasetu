// Voice check against a deployed server:
// dart run tool/voice_test.dart https://sabhasetu.api.serverpod.space/
import 'dart:io';
import 'dart:typed_data';

import 'package:sabhasetu_client/sabhasetu_client.dart';

Future<void> main(List<String> args) async {
  final client = Client(args.isEmpty ? 'http://localhost:8080/' : args.first);
  print('voice enabled: ${await client.room.voiceEnabled()}');
  final room = await client.room.createRoom('Voice test', 'en');
  await client.room.sendLine(room.code, 'Good morning, welcome to the talk.');

  final te = await client.room.listen(room.code, 'te').first;
  print('te: ${te.text}');
  final hi = await client.room.listen(room.code, 'hi').first;
  print('hi: ${hi.text}');

  final mp3 = await client.room.speak(room.code, 1, 'te');
  final out = File('${Directory.systemTemp.path}/sabhasetu_te.mp3');
  await out.writeAsBytes(mp3.buffer.asUint8List());
  print('speech: ${mp3.lengthInBytes} bytes -> ${out.path}');

  if (args.length > 1) {
    final wav = await File(args[1]).readAsBytes();
    final line = await client.room.sendAudio(
      room.code,
      ByteData.sublistView(Uint8List.fromList(wav)),
    );
    print('heard: ${line?.text}');
  }
  await client.room.endRoom(room.code);
  client.close();
}
