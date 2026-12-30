import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'game.dart';

const colors = [
  Color(0xffdc405d),
  Color(0xff008762),
  Color(0xffefa71f),
  Color(0xff3476dc),
];
const ink = Color(0xff192644);

Offset rotate(Offset p, int n) {
  for (int i = 0; i < n; i++) {
    p = Offset(14 - p.dy, p.dx);
  }
  return p;
}

Offset track(int i) {
  final j = i % 13;
  return rotate(
    j < 5
        ? Offset(1.0 + j, 6)
        : j < 11
        ? Offset(6, 10.0 - j)
        : Offset(j - 4.0, 0),
    i ~/ 13,
  );
}

Offset position(int c, int i, int d) {
  if (d < 0) {
    return rotate(Offset(1.3 + 2.4 * (i % 2), 1.3 + 2.4 * (i ~/ 2)), c);
  }
  if (d < 51) return track(cell(c, d));
  return rotate(Offset(d - 50.0, 7), c);
}

// A transition uses the previous board until the moving piece lands.
// Captured pieces therefore stay visible throughout the approach.
class BoardMotion {
  final int piece, start, steps;
  final double progress;
  final List<({int seat, int index, int distance})> captured;
  const BoardMotion(
    this.piece,
    this.start,
    this.steps,
    this.progress, [
    this.captured = const [],
  ]);
  bool get rolling => piece < 0;
  int get hopMs => rolling
      ? 700
      : start < 0
      ? 360
      : steps * 185;
  int get slideMs => captured.isEmpty ? 0 : 650 + captured.first.distance * 28;
  Duration get duration => Duration(milliseconds: hopMs + slideMs);
  // Each hop lands at 87% of its interval, before the next bounce.
  int landedAt(double fraction) => rolling
      ? 0
      : (fraction * duration.inMilliseconds * steps / hopMs + .13)
            .floor()
            .clamp(0, steps);

  String landingSound(int landed, bool placed) {
    if (landed == steps && start + steps == 56) {
      return placed ? 'win' : 'home';
    }
    return 'move';
  }

  double get slideProgress => slideMs == 0
      ? 0
      : ((progress * duration.inMilliseconds - hopMs) / slideMs).clamp(
          0.0,
          1.0,
        );

  // Follow the track backwards without bouncing, then slide from the
  // starting star into this pawn's own yard slot at the same speed.
  Offset slide(int color, int index, int distance) {
    final yard = position(color, index, -1);
    final star = position(color, index, 0);
    final exit = (yard - star).distance;
    final travelled =
        Curves.easeInOutSine.transform(slideProgress) * (distance + exit);
    if (travelled >= distance) {
      return Offset.lerp(
        star,
        yard,
        ((travelled - distance) / exit).clamp(0.0, 1.0),
      )!;
    }
    final segment = travelled.floor();
    return Offset.lerp(
      position(color, index, distance - segment),
      position(color, index, distance - segment - 1),
      travelled - segment,
    )!;
  }

  factory BoardMotion.between(Map before, Map after, double progress) {
    final seat = before['turn'];
    if (before['roll'] != 0) {
      for (int i = 0; i < 4; i++) {
        final int from = before['pieces'][seat][i],
            to = after['pieces'][seat][i];
        if (to > from) {
          final old = before['pieces'] as List;
          return BoardMotion(i, from, to - from, progress, [
            for (int s = 0; s < old.length; s++)
              if (s != seat)
                for (int j = 0; j < 4; j++)
                  if (old[s][j] >= 0 && after['pieces'][s][j] == -1)
                    (seat: s, index: j, distance: old[s][j] as int),
          ]);
        }
      }
    }
    return BoardMotion(-1, 0, 0, progress);
  }

  (Offset, double) hop(int color) {
    final elapsed =
        steps *
        (slideMs == 0
            ? progress
            : math.min(1.0, progress * duration.inMilliseconds / hopMs));
    final index = math.min(steps - 1, elapsed.floor());
    final t = ((elapsed - index) / .87).clamp(0.0, 1.0);
    final from = position(color, piece, start + index);
    final to = position(color, piece, start + index + 1);
    return (Offset.lerp(from, to, t)!, 4 * t * (1 - t));
  }
}

// Fit every token inside one square, even when all 16 share a safe star.
(Offset, double) tokenSlot(int index, int count) {
  if (count == 1) return (Offset.zero, .42);
  final columns = math.sqrt(count).ceil();
  final rows = (count / columns).ceil();
  final row = index ~/ columns;
  final inRow = math.min(columns, count - row * columns);
  final spacing = .94 / columns;
  return (
    Offset(index % columns - (inRow - 1) / 2, row - (rows - 1) / 2) * spacing,
    spacing * .46,
  );
}

// A slightly elevated viewpoint keeps the round base visible behind the head.
// Cache the lighting for each color in unit coordinates so it scales with stacks.
final _pawnPaints = [
  for (final color in colors)
    (
      base: Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(color, Colors.white, .55)!,
            color,
            Color.lerp(color, ink, .62)!,
          ],
        ).createShader(const Rect.fromLTRB(-.92, -.92, .92, .92)),
      collar: Paint()..color = Color.lerp(color, ink, .48)!,
      head: Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.36, -.42),
          radius: .85,
          colors: [
            Color.lerp(color, Colors.white, .75)!,
            color,
            Color.lerp(color, ink, .68)!,
          ],
          stops: const [0, .55, 1],
        ).createShader(const Rect.fromLTRB(-.5, -.5, .5, .5)),
    ),
];

void _drawPawn(
  Canvas canvas,
  Offset center,
  double radius,
  int color, {
  bool selected = false,
}) {
  final pawn = _pawnPaints[color];
  final paint = Paint();
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(radius);
  final rim = selected ? const Color(0xffffef50) : Colors.white;
  // Wide elliptical foot, tapered stem, collar and spherical head.
  canvas.save();
  canvas.translate(0, .59);
  canvas.scale(.78, .40);
  canvas.drawCircle(Offset.zero, 1, paint..color = rim);
  canvas.drawCircle(Offset.zero, .94, paint..color = ink);
  canvas.drawCircle(Offset.zero, .84, pawn.base);
  canvas.restore();
  final stem = Path()
    ..moveTo(-.22, -.15)
    ..cubicTo(-.17, .05, -.22, .28, -.51, .51)
    ..quadraticBezierTo(0, .78, .51, .51)
    ..cubicTo(.22, .28, .17, .05, .22, -.15)
    ..close();
  canvas.drawPath(
    stem,
    paint
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = .10,
  );
  canvas.drawPath(stem, pawn.base);
  canvas.drawOval(const Rect.fromLTRB(-.46, -.25, .46, .01), pawn.collar);
  canvas.drawOval(const Rect.fromLTRB(-.41, -.24, .41, -.06), pawn.base);
  const head = Offset(0, -.53);
  paint.style = PaintingStyle.fill;
  canvas.drawCircle(head, .47, paint..color = rim);
  canvas.drawCircle(head, .44, paint..color = ink);
  canvas.save();
  canvas.translate(0, -.53);
  canvas.drawCircle(Offset.zero, .38, pawn.head);
  if (radius > .2) {
    canvas.drawCircle(
      const Offset(-.14, -.17),
      .09,
      paint..color = Colors.white70,
    );
  }
  canvas.restore();
  canvas.restore();
}

class Board extends CustomPainter {
  final List pieces;
  final int active, die;
  final BoardMotion? motion;
  final List<int>? seatColors;
  int colorFor(int seat) => seatColors?[seat] ?? colorOf(seat, pieces.length);
  final int turns;
  Board(
    this.pieces,
    this.active,
    this.die,
    this.motion, [
    this.seatColors,
    this.turns = 0,
  ]);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 15;
    canvas.scale(unit);
    canvas.translate(.5, .5);
    final paint = Paint();
    void disc(Offset p, double radius, Color color) =>
        canvas.drawCircle(p, radius, paint..color = color);
    void square(Offset p, double side, double radius, Color color) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: p, width: side, height: side),
          Radius.circular(radius),
        ),
        paint..color = color,
      );
    }

    square(const Offset(7, 7), 15, .6, const Color(0xffd9e0ec));
    for (int c = 0; c < 4; c++) {
      final color = colors[(c - turns) % 4];
      final base = rotate(const Offset(2.5, 2.5), c);
      square(base, 5.9, .48, color);
      square(base, 4.55, .45, Colors.white);
      for (int i = 0; i < 4; i++) {
        disc(position(c, i, -1), .76, color.withAlpha(50));
      }
      for (int i = 0; i < 13; i++) {
        final p = track(13 * c + i);
        square(p, .94, .12, i == 0 ? color : Colors.white);
        if (i == 8 || i == 0) {
          final star = Path();
          for (final v in const [
            Offset(0, -.38),
            Offset(.11, -.12),
            Offset(.37, -.1),
            Offset(.17, .07),
            Offset(.23, .34),
            Offset(0, .2),
            Offset(-.23, .34),
            Offset(-.17, .07),
            Offset(-.37, -.1),
            Offset(-.11, -.12),
          ]) {
            if (v.dy == -.38) {
              star.moveTo(p.dx, p.dy + v.dy);
            } else {
              star.lineTo(p.dx + v.dx, p.dy + v.dy);
            }
          }
          canvas.drawPath(star, paint..color = i == 0 ? Colors.white : ink);
        }
      }
      for (int d = 51; d <= 55; d++) {
        square(position(c, 0, d), .94, .12, color);
      }
      canvas.drawPath(
        Path()..addPolygon([
          rotate(const Offset(5.5, 5.5), c),
          rotate(const Offset(5.5, 8.5), c),
          const Offset(7, 7),
        ], true),
        paint..color = color,
      );
    }
    final move = motion;
    final returning = move != null && move.slideProgress > 0;
    final stacks = <Offset, List<(int, int, int)>>{};
    for (int s = 0; s < pieces.length; s++) {
      final c = colorFor(s);
      for (int i = 0; i < 4; i++) {
        if (s == active && i == move?.piece) continue;
        if (returning &&
            move.captured.any((pawn) => pawn.seat == s && pawn.index == i)) {
          continue;
        }
        final int d = pieces[s][i];
        (stacks[position((c + turns) % 4, i, d)] ??= []).add((s, c, d));
      }
    }
    // Paint legal stacks last so a neighbouring piece cannot cover the halo.
    final entries = stacks.entries.toList();
    bool movable((int, int, int) token) =>
        token.$1 == active && legal(token.$3, die);
    for (final highlight in [false, true]) {
      for (final entry in entries) {
        final group = entry.value;
        if (group.any(movable) != highlight) continue;
        final center = entry.key;
        final home = group.first.$3 < 0;
        if (highlight) {
          final radius = home ? 1.07 : .68;
          disc(center, radius, ink);
          disc(center, radius - .085, const Color(0xffffef50));
        }
        for (int j = 0; j < group.length; j++) {
          final token = group[j];
          final (offset, radius) = tokenSlot(j, group.length);
          final p = center + offset;
          final r = home ? .68 : radius;
          _drawPawn(canvas, p, r, token.$2, selected: movable(token));
        }
      }
    }
    if (move != null && !move.rolling) {
      final color = colorFor(active);
      final (ground, height) = move.hop((color + turns) % 4);
      final p = ground - Offset(0, height * (move.start < 0 ? 1.45 : .56));
      final radius = .44 + .09 * height;
      canvas.drawCircle(
        ground + const Offset(.06, .08),
        .42 - .09 * height,
        paint..color = ink.withAlpha(95),
      );
      _drawPawn(canvas, p, radius, color);
      if (returning) {
        final t = move.slideProgress;
        for (int j = 0; j < move.captured.length; j++) {
          final pawn = move.captured[j];
          final c = colorFor(pawn.seat);
          final (offset, r) = tokenSlot(j, move.captured.length);
          final center =
              move.slide((c + turns) % 4, pawn.index, pawn.distance) +
              offset * (1 - t);
          _drawPawn(
            canvas,
            center,
            r + (.68 - r) * Curves.easeIn.transform(t),
            c,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(Board old) => true;
}

class PlayBoard extends StatelessWidget {
  const PlayBoard({
    super.key,
    required this.width,
    required this.pieces,
    required this.faces,
    required this.active,
    required this.die,
    required this.onPlay,
    this.seatColors,
    this.labels = const [],
    this.mySeat,
    this.rotation = 0,
    this.wide = false,
    this.motion,
    this.bots = const [],
  });
  final BoardMotion? motion;
  final List<int>? seatColors;
  final List<String> labels;
  final int? mySeat;
  final int rotation;
  int colorFor(int seat) => seatColors?[seat] ?? colorOf(seat, pieces.length);
  final bool wide;
  final List<bool> bots;
  final double width;
  final List pieces, faces;
  final int active, die;
  final ValueChanged<int>? onPlay;

  // Only coordinates rotate. Colors, seat IDs and moves stay in server order.
  int get turns =>
      (rotation + (mySeat == null ? 0 : 2 - colorFor(mySeat!))) % 4;

  Widget corner(int quadrant, bool right) {
    final color = (quadrant - turns) % 4;
    final seat = List.generate(
      pieces.length,
      (i) => colorFor(i),
    ).indexOf(color);
    final current = seat >= 0 && seat == active;
    final enabled = current && die == 0 && onPlay != null;
    final rolling = current && motion?.rolling == true;
    final t = rolling ? Curves.easeOutQuad.transform(motion!.progress) : 0.0;
    final value = rolling && t < .94
        ? (t * 11).floor() % 6 + 1
        : faces[color] as int;
    final tint = seat < 0 ? Colors.blueGrey.shade300 : colors[color];
    final score = seat < 0
        ? ''
        : '${pieces[seat].where((p) => p == 56).length}/4';
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: right ? TextDirection.rtl : TextDirection.ltr,
      children: [
        Semantics(
          button: true,
          enabled: enabled,
          label: '${names[color]} die, ${value == 0 ? "unrolled" : value}',
          child: GestureDetector(
            key: ValueKey('die-$color'),
            onTap: enabled ? () => onPlay!(-1) : null,
            behavior: HitTestBehavior.opaque,
            child: Transform.rotate(
              angle: t * math.pi * 2,
              child: Transform.scale(
                scale: 1 + .16 * math.sin(math.pi * t),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 48,
                  height: 48,
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: current ? tint : Colors.white,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: current ? ink : tint,
                      width: current ? 3 : 2,
                    ),
                    boxShadow: current
                        ? [
                            BoxShadow(
                              color: tint.withAlpha(120),
                              blurRadius: 9,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  child: CustomPaint(
                    painter: _Pips(
                      value == 0 ? 6 : value,
                      current ? Colors.white : tint,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 7),
        if (seat >= 0)
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 88 : width / 2 - 59),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${seat < labels.length ? labels[seat] : names[color]}${seat == mySeat ? " · You" : ""}\n$score${bots.isNotEmpty && bots[seat] ? ' · Bot' : ''}',
                textAlign: right ? TextAlign.right : TextAlign.left,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: current ? ink : Colors.blueGrey,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget ends(int left, int right) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [corner(left, false), corner(right, true)],
    );
    final board = GestureDetector(
      key: const ValueKey('track'),
      behavior: HitTestBehavior.opaque,
      onTapUp: (tap) {
        if (onPlay == null || active < 0 || die == 0) return;
        final point = tap.localPosition / (width / 15) - const Offset(.5, .5);
        final color = (colorFor(active) + turns) % 4;
        double best = 1.05;
        int? selected;
        for (int i = 0; i < 4; i++) {
          final int d = pieces[active][i];
          if (!legal(d, die)) continue;
          final distance = (point - position(color, i, d)).distance;
          if (distance < best) {
            best = distance;
            selected = i;
          }
        }
        if (selected != null) onPlay!(selected);
      },
      child: CustomPaint(
        size: Size.square(width),
        painter: Board(pieces, active, die, motion, seatColors, turns),
      ),
    );
    if (wide) {
      Widget side(int a, int b, bool right) => SizedBox(
        width: 146,
        height: width,
        child: Column(
          crossAxisAlignment: right
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [corner(a, right), corner(b, right)],
        ),
      );
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          side(0, 3, false),
          const SizedBox(width: 12),
          board,
          const SizedBox(width: 12),
          side(1, 2, true),
        ],
      );
    }
    return SizedBox(
      width: width,
      child: Column(
        children: [
          ends(0, 1),
          const SizedBox(height: 6),
          board,
          const SizedBox(height: 6),
          ends(3, 2),
        ],
      ),
    );
  }
}

class _Pips extends CustomPainter {
  const _Pips(this.value, this.color);
  final int value;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    void dot(double x, double y) => canvas.drawCircle(
      Offset(x * size.width, y * size.height),
      size.width * .109,
      paint,
    );
    if (value.isOdd) dot(.5, .5);
    if (value >= 2) {
      dot(.15, .85);
      dot(.85, .15);
    }
    if (value >= 4) {
      dot(.15, .15);
      dot(.85, .85);
    }
    if (value == 6) {
      dot(.15, .5);
      dot(.85, .5);
    }
  }

  @override
  bool shouldRepaint(_Pips old) => old.value != value || old.color != color;
}
