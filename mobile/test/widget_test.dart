import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_ludo/main.dart';
import 'package:pocket_ludo/board.dart';
import 'package:pocket_ludo/game.dart';

void main() {
  testWidgets('Small phone opens solo board and rolls', (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PocketLudo());
    await tester.tap(find.text('Single player'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      expect(find.byKey(ValueKey('die-$i')), findsOneWidget);
    }
    await tester.tap(find.byKey(const ValueKey('die-2')));
    await tester.pump();
    expect(find.textContaining('Roll to begin'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('die-0')));
    await tester.pump();
    expect(find.textContaining('Red rolled'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'Corner dice line up and a tap moves only the chosen legal piece',
    (tester) async {
      final game = Game(4)..roll = 6;
      final actions = <int>[];
      Future<void> draw() => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: PlayBoard(
                width: 300,
                pieces: game.pieces,
                faces: game.faces,
                active: game.turn,
                die: game.roll,
                onPlay: (action) {
                  actions.add(action);
                  game.act(game.turn, game.version, action);
                },
              ),
            ),
          ),
        ),
      );
      await draw();
      final board = tester.getRect(find.byKey(const ValueKey('track')));
      Rect die(int c) => tester.getRect(find.byKey(ValueKey('die-$c')));
      expect(die(0).left, board.left);
      expect(die(1).right, board.right);
      expect(die(2).top, greaterThan(board.bottom));
      expect(die(3).left, board.left);
      Future<void> tap(Offset grid) =>
          tester.tapAt(board.topLeft + (grid + const Offset(.5, .5)) * 20);
      await tester.tap(find.byKey(const ValueKey('die-0')));
      await tap(position(1, 0, -1));
      expect(actions, isEmpty);
      await tap(position(0, 2, -1));
      expect(game.row, [-1, -1, 0, -1]);
      game.roll = 3;
      await draw();
      await tap(position(0, 0, -1));
      expect(actions, [2]);
      await tap(position(0, 2, 0));
      expect(game.pieces[0], [-1, -1, 3, -1]);
      expect(actions, [2, 2]);
    },
  );
}
