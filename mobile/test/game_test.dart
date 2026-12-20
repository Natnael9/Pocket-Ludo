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
      while (g.winner < 0 && g.version < 5000) {
        expect(g.act(g.turn, g.version, g.bot()), true);
      }
      expect(g.winner, greaterThanOrEqualTo(0));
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
