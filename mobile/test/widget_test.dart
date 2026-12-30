import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:pocket_ludo/profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_ludo/main.dart';
import 'package:pocket_ludo/board.dart';
import 'package:pocket_ludo/game.dart';

void main() {
  testWidgets('Rotate cycles through four views without changing the game', (
    tester,
  ) async {
    await tester.pumpWidget(const PocketLudo());
    await tester.tap(find.text('Single player'));
    await tester.pumpAndSettle();
    PlayBoard board() => tester.widget<PlayBoard>(find.byType(PlayBoard));
    final before = board().pieces;
    final center = tester.getCenter(find.byKey(const ValueKey('track')));
    for (final corner in [2, 3, 0, 1, 2]) {
      final die = tester.getCenter(find.byKey(const ValueKey('die-0')));
      expect(die.dx > center.dx, corner == 1 || corner == 2);
      expect(die.dy > center.dy, corner >= 2);
      expect(board().pieces, same(before));
      expect(board().turns, corner);
      await tester.tap(find.byTooltip('Rotate board'));
      await tester.pumpAndSettle();
    }
    expect(board().rotation, 1);
    expect(find.text('Roll to begin'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Manual rotation keeps yard and track hit testing aligned', (
    tester,
  ) async {
    final g = Game(2, colors: [1, 3])..pieces[1][0] = 9;
    final choices = <int>[];
    for (int i = 0; i < 4; i++) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: PlayBoard(
                width: 300,
                mySeat: 1,
                rotation: i,
                seatColors: g.seatColors,
                pieces: g.pieces,
                faces: g.faces,
                active: 1,
                die: 6,
                onPlay: choices.add,
              ),
            ),
          ),
        ),
      );
      final rect = tester.getRect(find.byKey(const ValueKey('track')));
      for (final piece in [3, 0]) {
        final grid = rotate(position(2, piece, g.pieces[1][piece]), i);
        await tester.tapAt(rect.topLeft + (grid + const Offset(.5, .5)) * 20);
      }
    }
    expect(choices, [3, 0, 3, 0, 3, 0, 3, 0]);
  });

  test('Each hop taps on landing and only the last can chime', () {
    const roll = BoardMotion(-1, 0, 0, 0);
    expect(roll.landedAt(1), 0);
    const move = BoardMotion(1, 53, 3, 0);
    expect(move.landedAt(.25), 0);
    expect(move.landedAt(.30), 1);
    expect(move.landedAt(.65), 2);
    expect(move.landedAt(1), 3);
    expect(move.landingSound(2, true), 'move');
    expect(move.landingSound(3, false), 'home');
    expect(move.landingSound(3, true), 'win');
    const capture = BoardMotion(2, 4, 2, 0, [
      (seat: 1, index: 1, distance: 29),
    ]);
    expect(
      capture.landedAt(capture.hopMs / capture.duration.inMilliseconds),
      2,
    );
    expect(capture.landedAt(1), 2);
    expect(capture.landingSound(2, false), 'move');
  });

  testWidgets(
    'Each player has their own yard and working die at bottom right',
    (tester) async {
      const palette = [3, 0, 2, 1];
      for (final wide in [false, true]) {
        for (var seat = 0; seat < 4; seat++) {
          final game = Game(4, colors: palette);
          final actions = <int>[];
          Future<void> draw(int die) => tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: PlayBoard(
                    width: 300,
                    wide: wide,
                    mySeat: seat,
                    seatColors: palette,
                    pieces: game.pieces,
                    faces: game.faces,
                    active: seat,
                    die: die,
                    onPlay: actions.add,
                  ),
                ),
              ),
            ),
          );
          await draw(0);
          final board = tester.getRect(find.byKey(const ValueKey('track')));
          final die = find.byKey(ValueKey('die-${palette[seat]}'));
          expect(tester.getCenter(die).dx, greaterThan(board.center.dx));
          expect(tester.getCenter(die).dy, greaterThan(board.center.dy));
          await tester.tap(die);
          await draw(6);
          Future<void> tap(Offset point) =>
              tester.tapAt(board.topLeft + (point + const Offset(.5, .5)) * 20);
          await tap(position(2, 3, -1));
          game.pieces[seat][1] = 19;
          await draw(2);
          await tap(position(2, 1, 19));
          game.pieces[seat][2] = 53;
          await draw(2);
          await tap(position(2, 2, 53));
          expect(actions, [-1, 3, 1, 2]);
        }
      }
    },
  );

  testWidgets('Sound toggle mutes immediately and saves the choice', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    const channel = MethodChannel('pocket_ludo/profile');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      muted = false;
    });
    await tester.pumpWidget(const PocketLudo());
    await tester.tap(find.text('Single player'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mute sound'));
    await tester.pump();
    expect(calls.any((c) => c.method == 'sound' && c.arguments == ''), isTrue);
    expect(calls.last.arguments, {'key': 'mute', 'value': 'yes'});
    await tester.tap(find.byTooltip('Unmute sound'));
    await tester.pump();
    expect(calls.last.arguments, {'key': 'mute', 'value': 'no'});
  });
  testWidgets(
    'Android opens and refreshes Nearby devices without a camera',
    (tester) async {
      await tester.pumpWidget(const PocketLudo());
      final nearby = find.text('Nearby devices');
      await tester.ensureVisible(nearby);
      await tester.pumpAndSettle();
      await tester.tap(nearby);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Looking for nearby games…'), findsOneWidget);
      expect(find.text('Scan to join'), findsOneWidget);
      await tester.tap(find.text('Refresh'));
      await tester.pump();
      expect(find.text('Looking for nearby games…'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'Android scanner rejects unrelated QR codes and keeps discovery available',
    (tester) async {
      const channel = MethodChannel('pocket_ludo/qr');
      final messenger = tester.binding.defaultBinaryMessenger;
      var calls = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'scan');
        calls++;
        if (calls == 1) return 'https://example.org';
        if (calls == 2) throw PlatformException(code: 'permission');
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await tester.pumpWidget(const PocketLudo());
      final scan = find.text('Scan to join');
      await tester.ensureVisible(scan);
      await tester.pumpAndSettle();
      expect(calls, 0);
      await tester.tap(scan);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(
        find.textContaining('displayed in a Pocket Ludo lobby'),
        findsOneWidget,
      );
      await tester.tap(scan);
      await tester.pump();
      expect(find.textContaining('Allow camera access'), findsOneWidget);
      await tester.tap(scan);
      await tester.pump();
      expect(calls, 3);
      expect(find.textContaining('Allow camera access'), findsNothing);
      expect(find.text('Refresh'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('Nobbie profile saves name, color and seat across launches', (
    tester,
  ) async {
    const channel = MethodChannel('pocket_ludo/profile');
    final saved = <String, String>{};
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'read') return saved[call.arguments];
      saved[call.arguments['key']] = call.arguments['value'];
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(PocketLudo(prefs: await Profile.load()));
    expect(find.text('Nobbie'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('nickname')), 'Mr X');
    await tester.tap(find.byKey(const ValueKey('color-3')));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(PocketLudo(prefs: await Profile.load()));
    expect(find.text('Mr X'), findsOneWidget);
    expect(find.text('Your color · Blue'), findsOneWidget);
    await tester.tap(find.text('Single player'));
    await tester.pumpAndSettle();
    expect(find.text('You · Blue'), findsOneWidget);
    final board = tester.widget<PlayBoard>(find.byType(PlayBoard));
    expect(board.seatColors, [3, 1]);
    expect(board.labels.first, 'Mr X');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Wide board moves all dice alongside the track', (tester) async {
    tester.view.physicalSize = const Size(1440, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PlayBoard(
              width: 840,
              wide: true,
              pieces: Game(4).pieces,
              faces: const [1, 2, 3, 4],
              active: 0,
              die: 0,
              onPlay: (_) {},
            ),
          ),
        ),
      ),
    );
    final track = tester.getRect(find.byKey(const ValueKey('track')));
    expect(track.width, 840);
    expect(
      tester.getRect(find.byKey(const ValueKey('die-0'))).right,
      lessThan(track.left),
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('die-2'))).left,
      greaterThan(track.right),
    );
  });

  testWidgets('Back asks before leaving and Stay keeps the match', (
    tester,
  ) async {
    await tester.pumpWidget(const PocketLudo());
    await tester.tap(find.text('Single player'));
    await tester.pumpAndSettle();
    final before = tester.widget<PlayBoard>(find.byType(PlayBoard)).pieces;
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Leave game?'), findsOneWidget);
    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(tester.widget<PlayBoard>(find.byType(PlayBoard)).pieces, before);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(find.byType(PlayBoard), findsNothing);
    expect(find.text('Local game'), findsOneWidget);
  });

  test(
    'Captured stack slides backward after landing and separates into yard slots',
    () {
      final game = Game(2)..roll = 3;
      game.row[0] = 25;
      game.pieces[1] = [-1, 2, -1, 2];
      final before = game.snapshot();
      game.act(0, 0, 0);
      final after = game.snapshot();
      BoardMotion at(double progress) =>
          BoardMotion.between(before, after, progress);
      expect(at(0).captured.length, 2);
      expect(at(.2).slideProgress, 0);
      final move = at(0);
      final early = at(
        (move.hopMs + move.slideMs * .15) / move.duration.inMilliseconds,
      );
      expect(early.hop(0).$1, position(0, 0, 28));
      final p = early.slide(2, 1, 2);
      expect(p.dx, greaterThan(position(2, 1, 2).dx));
      expect(p.dx, lessThan(position(2, 1, 1).dx));
      expect(p.dy, position(2, 1, 2).dy);
      for (final i in [1, 3]) {
        expect(
          (at(1).slide(2, i, 2) - position(2, i, -1)).distance,
          lessThan(.00001),
        );
      }
    },
  );

  test('All shared-square layouts fit and keep every piece separate', () {
    for (int count = 1; count <= 16; count++) {
      for (int i = 0; i < count; i++) {
        final (p, r) = tokenSlot(i, count);
        expect(p.dx.abs() + r, lessThan(.5));
        expect(p.dy.abs() + r, lessThan(.5));
        if (count > 1) expect(r, lessThan(tokenSlot(0, 1).$2));
        for (int j = 0; j < i; j++) {
          expect((p - tokenSlot(j, count).$1).distance, greaterThan(2 * r));
        }
      }
    }
  });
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
    await tester.pump(const Duration(milliseconds: 300));
    final board = tester.widget<PlayBoard>(find.byType(PlayBoard));
    expect(board.motion!.rolling, true);
    expect(board.motion!.progress, inExclusiveRange(0, 1));
    expect(board.onPlay, isNull);
    await tester.pump(const Duration(milliseconds: 450));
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

  testWidgets('Local game mixes people and bots on a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PocketLudo());
    await tester.tap(find.text('Local game'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('4'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bot').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start game'));
    await tester.pump();
    PlayBoard board() => tester.widget<PlayBoard>(find.byType(PlayBoard));
    expect(board().bots, [true, false, true, true]);
    expect(board().onPlay, isNull);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(board().motion!.rolling, isTrue);
    await tester.pump(const Duration(milliseconds: 800));
    expect(board().faces[0], inInclusiveRange(1, 6));
    await tester.pumpWidget(const SizedBox());
  });

  test('A six lands on all six squares through a turn in the track', () {
    final game = Game(2)..roll = 6;
    game.row[0] = 2;
    final before = game.snapshot();
    game.act(0, 0, 0);
    final after = game.snapshot();
    expect(before['pieces'][0][0], 2);
    for (int i = 0; i <= 6; i++) {
      final move = BoardMotion.between(before, after, i / 6);
      final (where, height) = move.hop(0);
      expect(where, position(0, 0, 2 + i));
      expect(height, 0);
      if (i < 6) {
        expect(
          BoardMotion.between(before, after, (i + .5) / 6).hop(0).$2,
          greaterThan(.9),
        );
      }
    }
  });
}
