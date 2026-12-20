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

class Board extends CustomPainter {
  final List pieces;
  final int active, die;
  Board(this.pieces, this.active, this.die);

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
      final color = colors[c];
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
    final stacks = <Offset, List<(int, int, int)>>{};
    for (int s = 0; s < pieces.length; s++) {
      final c = colorOf(s, pieces.length);
      for (int i = 0; i < 4; i++) {
        final int d = pieces[s][i];
        (stacks[position(c, i, d)] ??= []).add((s, c, d));
      }
    }
    for (final entry in stacks.entries) {
      final group = entry.value;
      for (int j = 0; j < group.length; j++) {
        final (s, c, d) = group[j];
        final r = (d < 0 ? .68 : .44) * (group.length == 1 ? 1 : .69);
        final p =
            entry.key +
            (group.length == 1
                ? Offset.zero
                : Offset((j % 2 - .5) * .48, (j ~/ 2 - .5) * .43));
        if (s == active && legal(d, die)) {
          disc(p, r + .14, ink);
        }
        disc(p + const Offset(0, .06), r, ink);
        disc(p, r, Colors.white);
        disc(p, r * .83, colors[c]);
        disc(p - Offset(r * .22, r * .26), r * .29, Colors.white70);
      }
    }
  }

  @override
  bool shouldRepaint(Board old) => true;
}
