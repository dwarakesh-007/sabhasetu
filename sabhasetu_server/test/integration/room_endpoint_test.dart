import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Room endpoint', (sessionBuilder, endpoints) {
    test('a created room gets a 4-digit code and can be joined', () async {
      final room = await endpoints.room.createRoom(
        sessionBuilder,
        'Keynote',
        'en',
      );
      expect(room.code, matches(RegExp(r'^\d{4}$')));

      final joined = await endpoints.room.joinRoom(sessionBuilder, room.code);
      expect(joined?.id, room.id);
    });

    test('lines are numbered and reach a listener in their language', () async {
      final room = await endpoints.room.createRoom(
        sessionBuilder,
        'Demo',
        'en',
      );
      await endpoints.room.sendLine(sessionBuilder, room.code, 'Hello');
      final second = await endpoints.room.sendLine(
        sessionBuilder,
        room.code,
        'Welcome',
      );
      expect(second.seq, 2);

      final captions = await endpoints.room
          .listen(sessionBuilder, room.code, 'te')
          .take(2)
          .toList();
      expect(captions.map((c) => c.seq), [1, 2]);
      expect(captions.every((c) => c.language == 'te'), isTrue);
      expect(captions.last.sourceText, 'Welcome');
    });

    test('an ended room can no longer be joined', () async {
      final room = await endpoints.room.createRoom(
        sessionBuilder,
        'Short',
        'hi',
      );
      await endpoints.room.endRoom(sessionBuilder, room.code);
      expect(await endpoints.room.joinRoom(sessionBuilder, room.code), isNull);
    });
  });
}
