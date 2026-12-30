import 'dart:io';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_ludo/room.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Phone serves offline site and accepts only same-origin browser players',
    () async {
      HttpOverrides.global = null;
      final room = Room();
      addTearDown(room.dispose);
      await room.host();

      const base = '127.0.0.1:$port';
      final client = HttpClient();
      addTearDown(client.close);
      for (final path in [
        '/',
        '/main.dart.js',
        '/canvaskit/canvaskit.wasm',
        '/assets/fonts/Roboto-Regular.ttf',
        '/assets/sounds/win.wav',
      ]) {
        final request = await client.getUrl(Uri.parse('http://$base$path'));
        final response = await request.close();
        expect(response.statusCode, 200, reason: path);
        expect(response.contentLength, greaterThan(0));
        await response.drain<void>();
      }
      Future<WebSocket> connect(String origin) => WebSocket.connect(
        'ws://$base/play/open',
        headers: {'Origin': origin},
      );
      await expectLater(
        connect('http://elsewhere.invalid'),
        throwsA(isA<WebSocketException>()),
      );
      final guest = await connect('http://$base');
      addTearDown(guest.close);
      final frames = guest
          .map((data) => jsonDecode(data) as Map)
          .asBroadcastStream();
      final joined = await frames.first;
      expect(joined['seat'], 1);
      expect(joined['locked'], isFalse);
      expect(joined['colors'], [0, 2]);
      expect(joined.containsKey('code'), isFalse);
      expect(joined.containsKey('addresses'), isFalse);
      final started = frames.first;
      room.start();
      expect((await started)['game']['version'], 0);
      final rolled = frames.first;
      room.play(-1);
      expect((await rolled)['game'], room.state);
    },
    skip: !File('browser/index.html').existsSync()
        ? 'Run tool/build.sh to generate the browser client'
        : false,
  );
}
