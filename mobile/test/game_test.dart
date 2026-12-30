import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:pocket_ludo/lan.dart' show LanServer;
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_ludo/game.dart';
import 'package:pocket_ludo/room.dart';

Future<void> until(bool Function() done) async {
  for (int i = 0; i < 200; i++) {
    if (done()) return;
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  fail('Timed out waiting for network state');
}

void main() {
  test('A dropped guest reclaims only their original seat and board', () async {
    final host = Room();
    addTearDown(host.dispose);
    await host.host();
    expect(host.locked, isFalse);
    final url = 'ws://127.0.0.1:$port';
    final guest = await WebSocket.connect('$url/play/open?name=Ada');
    final frames = StreamIterator(guest);
    expect(await frames.moveNext(), true);
    final ticket = jsonDecode(frames.current)['ticket'];
    host.start();
    expect(await frames.moveNext(), true);
    await guest.close();
    await until(() => host.away.contains('Ada'));
    expect(host.error, isNull);
    await expectLater(
      WebSocket.connect('$url/resume?resume=wrong'),
      throwsA(anything),
    );
    host.play(-1);
    final back = await WebSocket.connect('$url/resume?resume=$ticket');
    addTearDown(() => back.close());
    final snapshot = jsonDecode(await back.first);
    expect(snapshot['seat'], 1);
    expect(snapshot['names'][1], 'Ada');
    expect(snapshot['game'], host.state);
    expect(host.away, isEmpty);
  });
  test('Finishers stay pinned and never take another turn', () {
    final g = Game(4)..turn = 2;
    for (final seat in [2, 3, 0]) {
      expect(g.turn, seat);
      g.pieces[seat] = [56, 56, 56, 50];
      g.roll = 6;
      expect(g.act(seat, g.version, 3), isTrue);
      expect(g.winner, 2);
      expect(g.act(2, g.version, -1), isFalse);
    }
    expect(g.places, [2, 3, 0, 1]);
    expect(g.finished, isTrue);
  });
  test('Finishing a pawn keeps the turn until the last pawn wins', () {
    final game = Game(4)..turn = 2;
    game.pieces[2] = [53, 55, 56, 56];
    game.roll = 3;
    expect(game.act(2, 0, 0), isTrue);
    expect(game.winner, -1);
    expect(game.roll, 0);
    expect(game.turn, 2);
    expect(game.act(3, 1, -1), isFalse);
    expect(game.act(2, 1, -1), isTrue);

    final finish = Game(2)..roll = 1;
    finish.pieces[0] = [56, 56, 56, 55];
    expect(finish.act(0, 0, 3), isTrue);
    expect(finish.winner, 0);
    expect(finish.act(0, 1, -1), isFalse);
  });

  test('Only distinct legal origins require a choice', () {
    final g = Game(2);
    expect(g.forcedMove, isNull);
    g.roll = 6;
    expect(g.forcedMove, 0);
    g.pieces[0] = [0, -1, -1, -1];
    expect(g.forcedMove, isNull);
    g.roll = 3;
    expect(g.forcedMove, 0);
    g.pieces[0] = [56, 54, 8, 8];
    expect(g.forcedMove, 2);
    g.pieces[0][3] = 9;
    expect(g.forcedMove, isNull);
    g.pieces[0] = [54, 54, 55, 56];
    expect(g.forcedMove, isNull);
  });

  test('Dice use all six faces, including both endpoints', () {
    final g = Game(2, random: Random(123));
    final faces = <int>{};
    for (int i = 0; i < 120; i++) {
      expect(g.act(g.turn, g.version, -1), isTrue);
      faces.add(g.last);
      if (g.roll != 0) g.act(g.turn, g.version, g.bot());
    }
    expect(faces, {1, 2, 3, 4, 5, 6});
  });

  test('Local forced entry moves once after the roll without a tap', () async {
    final room = Room();
    addTearDown(room.dispose);
    room.local([false, false]);
    for (int i = 0; i < 200 && room.state!['roll'] == 0; i++) {
      room.play(-1);
    }
    final roll = room.state!;
    expect(roll['roll'], 6);
    await until(() => room.state!['version'] == roll['version'] + 1);
    expect(room.state!['pieces'][roll['turn']], [0, -1, -1, -1]);
    expect(room.state!['roll'], 0);
  });
  test('Entry, captures, safe spaces and exact finish', () {
    expect(legal(-1, 5), false);
    expect(legal(-1, 6), true);
    expect(legal(55, 2), false);
    final g = Game(2);
    g.pieces[0][0] = 27;
    g.pieces[1][0] = 2;
    g.roll = 1;
    expect(g.act(0, 0, 0), true);
    expect(g.pieces[1][0], -1);
    expect(g.turn, 0);
    g.pieces[1][0] = 8;
    g.roll = 6;
    g.act(0, 1, 0);
    expect(g.pieces[1][0], 8);
    g.pieces[0] = [56, 56, 56, 55];
    g.roll = 1;
    g.act(0, 2, 3);
    expect(g.winner, 0);
    expect(g.act(0, 3, -1), false);
  });

  test('Bots finish games with 2 to 4 seats', () {
    for (int seed = 0; seed < 60; seed++) {
      final g = Game(2 + seed % 3, random: Random(seed));
      while (!g.finished && g.version < 5000) {
        expect(g.act(g.turn, g.version, g.bot()), true);
      }
      expect(g.finished, isTrue);
      expect(
        g.places,
        unorderedEquals(List.generate(g.pieces.length, (i) => i)),
      );
      expect(g.winner, g.places.first);
      expect(Game.restore(g.snapshot()).places, g.places);
      expect(g.act(g.turn, g.version, -1), isFalse);
    }
  });

  test('Pass and play follows the human turn and blocks taps for bots', () {
    final room = Room();
    addTearDown(room.dispose);
    room.local([false, false, true]);
    for (int version = 0; version < 200; version++) {
      final state = room.state!;
      final int turn = state['turn'], die = state['roll'];
      if (turn == 2) {
        room.play(-1);
        expect(room.state!['version'], version);
        return;
      }
      final action = die == 0
          ? -1
          : (state['pieces'][turn] as List).indexWhere((p) => legal(p, die));
      room.play(action);
      expect(room.state!['version'], version + 1);
    }
    fail('Never reached the bot turn');
  });

  test(
    'PC host toggles code, accepts a native player and synchronizes turns',
    () async {
      final server = LanServer(desktop: true, asset: (_) async => Uint8List(0));
      await server.listen();
      addTearDown(server.close);
      const base = '127.0.0.1:$port';
      Future<WebSocket> open(String path) => WebSocket.connect(
        'ws://$base/$path',
        headers: {'Origin': 'http://$base'},
      );
      final scan = await open('scan');
      addTearDown(scan.close);
      // Other beacons, including the PC's own UDP echo, can refresh the list.
      final rooms = StreamIterator(
        scan
            .map((raw) => jsonDecode(raw) as Map)
            .distinct((a, b) => a['']?['locked'] == b['']?['locked']),
      );
      addTearDown(rooms.cancel);
      expect(await rooms.moveNext(), true);
      expect(rooms.current.containsKey(''), false);
      final host = await open('host?name=Mr%20X&color=3');
      addTearDown(host.close);
      final frames = <Map>[];
      host.listen((raw) => frames.add(jsonDecode(raw)));
      await until(() => frames.isNotEmpty);
      expect(frames.last['seat'], 0);
      expect(frames.last['addresses'], server.addresses);
      expect(frames.last['locked'], false);
      expect(await rooms.moveNext(), true);
      expect(rooms.current['']['locked'], false);
      host.add(jsonEncode({'locked': true}));
      await until(() => frames.last['locked'] == true);
      expect(await rooms.moveNext(), true);
      expect(rooms.current['']['locked'], true);
      await expectLater(open('host'), throwsA(isA<WebSocketException>()));
      await expectLater(open('play/open'), throwsA(isA<WebSocketException>()));
      host.add(jsonEncode({'locked': false}));
      await until(() => frames.last['locked'] == false);
      expect(await rooms.moveNext(), true);
      expect(rooms.current['']['locked'], false);
      expect(rooms.current['']['name'], 'Mr X');
      expect(rooms.current['']['taken'], [3]);
      await expectLater(
        open('play/open?name=Sam&color=3'),
        throwsA(isA<WebSocketException>()),
      );
      final phone = Room(name: 'Lina', preferred: 1);
      addTearDown(phone.dispose);
      await phone.join('127.0.0.1', '');
      await until(() => phone.count == 2 && frames.last['count'] == 2);
      expect(phone.labels, ['Mr X', 'Lina']);
      expect(phone.seatColors, [3, 1]);
      host.add(jsonEncode({'locked': true}));
      await until(() => phone.locked);
      await expectLater(open('play/open'), throwsA(isA<WebSocketException>()));
      host.add(jsonEncode({'start': true}));
      await until(() => phone.state != null);
      host.add(jsonEncode({'version': 0, 'action': -1}));
      await until(
        () =>
            phone.state!['version'] == 1 && frames.last['game']['version'] == 1,
      );
      expect(phone.state, frames.last['game']);
      await host.close();
      await until(() => phone.error != null);
    },
  );

  test('Nearby games update their lock state and expire', () async {
    final phone = Room()..scan();
    addTearDown(phone.dispose);
    final sender = await RawDatagramSocket.bind(
      InternetAddress.loopbackIPv4,
      0,
    );
    addTearDown(sender.close);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    void beacon(String name) =>
        sender.send(utf8.encode(name), InternetAddress.loopbackIPv4, port);
    beacon('ludo2:{"name":"Lina","locked":true,"taken":[0,3]}');
    await until(() => phone.nearby['127.0.0.1']?.name == 'Lina');
    expect(phone.nearby['127.0.0.1']!.taken, [0, 3]);
    phone.scan();
    expect(phone.nearby, isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(phone.discoveryFailed, isFalse);
    beacon('pocket-ludo-1');
    await until(() => phone.nearby['127.0.0.1']?.locked == true);
    beacon('pocket-ludo-open');
    await until(() => phone.nearby['127.0.0.1']?.locked == false);
    await Future<void>.delayed(const Duration(seconds: 6));
    expect(phone.nearby['127.0.0.1'], isNull);
  });

  test('Host validates guests and synchronizes four seats', () async {
    final host = Room();
    final guests = List.generate(3, (_) => Room());
    addTearDown(() {
      host.dispose();
      for (final r in guests) {
        if (!r.closed) r.dispose();
      }
    });
    await host.host();
    expect(host.locked, isFalse);
    host.setLocked(true);
    expect(host.locked, isTrue);
    await expectLater(guests.first.join('127.0.0.1', ''), throwsA(anything));
    await expectLater(
      guests.first.join('127.0.0.1', '000000'),
      throwsA(anything),
    );
    for (final r in guests) {
      await r.join('127.0.0.1', host.code);
    }
    await until(() => guests.every((r) => r.count == 4));
    host.start();
    await until(() => guests.every((r) => r.state != null));
    guests.first.play(-1);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(host.state!['version'], 0);
    for (int i = 0; i < 24; i++) {
      if (host.state!['forced'] != null) {
        await until(() => guests.every((r) => r.state!['version'] == i + 1));
        for (final r in guests) {
          expect(r.state, host.state);
        }
        continue;
      }
      final s = host.state!;
      final int turn = s['turn'], die = s['roll'];
      final player = [host, ...guests][turn];
      final a = die == 0
          ? -1
          : (s['pieces'][turn] as List).indexWhere((p) => legal(p, die));
      player.play(a);
      if (turn != 0) player.play(a);
      await until(() => guests.every((r) => r.state!['version'] == i + 1));
      for (final r in guests) {
        expect(r.state, host.state);
      }
    }
    guests.last.dispose();
    await until(() => host.error != null && guests.first.error != null);
  });
}
