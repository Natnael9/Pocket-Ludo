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
  const BoardMotion(this.piece, this.start, this.steps, this.progress);
  bool get rolling => piece < 0;
  Duration get duration => Duration(
    milliseconds: rolling
        ? 700
        : start < 0
        ? 360
        : steps * 185,
  );

  factory BoardMotion.between(Map before, Map after, double progress) {
    final seat = before['turn'];
    if (before['roll'] != 0) {
      for (int i = 0; i < 4; i++) {
        final int from = before['pieces'][seat][i],
            to = after['pieces'][seat][i];
        if (to > from) return BoardMotion(i, from, to - from, progress);
      }
    }
    return BoardMotion(-1, 0, 0, progress);
  }

  (Offset, double) hop(int color) {
    final elapsed = steps * progress;
    final index = math.min(steps - 1, elapsed.floor());
    final t = ((elapsed - index) / .87).clamp(0.0, 1.0);
    final from = position(color, piece, start + index);
    final to = position(color, piece, start + index + 1);
    return (Offset.lerp(from, to, t)!, 4 * t * (1 - t));
  }
}

class Board extends CustomPainter {
  final List pieces;
  final int active, die;
  final BoardMotion? motion;
  Board(this.pieces, this.active, this.die, this.motion);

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
        if (s == active && i == motion?.piece) continue;
        final int d = pieces[s][i];
        (stacks[position(c, i, d)] ??= []).add((s, c, d));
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
        // Tokens sharing a square have the same destination for a given color.
        final unique = group.map((t) => t.$2).toSet().toList();
        if (highlight) {
          final c = colorOf(active, pieces.length);
          unique.remove(c);
          unique.add(c);
        }
        for (int j = 0; j < unique.length; j++) {
          final c = unique[j];
          final moving = highlight && c == colorOf(active, pieces.length);
          final r = home
              ? .68
              : unique.length == 1
              ? .42
              : moving
              ? .32
              : .25;
          final p =
              center +
              (unique.length == 1
                  ? Offset.zero
                  : Offset(
                      (j % 2 - .5) * .46,
                      unique.length == 2 ? 0 : (j ~/ 2 - .5) * .46,
                    ));
          disc(p + const Offset(0, .055), r, ink);
          disc(p, r, Colors.white);
          disc(p, r * .83, colors[c]);
          final amount = group.where((t) => t.$2 == c).length;
          if (amount > 1) {
            final label = TextPainter(
              text: TextSpan(
                text: '$amount',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  fontSize: r * 1.35,
                  height: 1,
                ),
              ),
              textDirection: TextDirection.ltr,
            )..layout();
            label.paint(canvas, p - Offset(label.width / 2, label.height / 2));
          } else {
            disc(p - Offset(r * .22, r * .26), r * .29, Colors.white70);
          }
        }
      }
    }
    final move = motion;
    if (move != null && !move.rolling) {
      final color = colorOf(active, pieces.length);
      final (ground, height) = move.hop(color);
      final p = ground - Offset(0, height * (move.start < 0 ? 1.45 : .56));
      final radius = .44 + .09 * height;
      canvas.drawOval(
        Rect.fromCenter(
          center: ground + const Offset(0, .15),
          width: .83 - .2 * height,
          height: .36,
        ),
        paint..color = ink.withAlpha(95),
      );
      disc(p, radius + .08, ink);
      disc(p, radius, Colors.white);
      disc(p, radius * .82, colors[color]);
      disc(p - const Offset(.12, .13), .12, Colors.white70);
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
    this.motion,
    this.bots = const [],
  });
  final BoardMotion? motion;
  final List<bool> bots;
  final double width;
  final List pieces, faces;
  final int active, die;
  final ValueChanged<int>? onPlay;

  Widget corner(int color, bool right) {
    final seat = List.generate(
      pieces.length,
      (i) => colorOf(i, pieces.length),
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
            constraints: BoxConstraints(maxWidth: width / 2 - 59),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${names[color]}\n$score${bots.isNotEmpty && bots[seat] ? ' · Bot' : ''}',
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
    return SizedBox(
      width: width,
      child: Column(
        children: [
          ends(0, 1),
          const SizedBox(height: 6),
          GestureDetector(
            key: const ValueKey('track'),
            behavior: HitTestBehavior.opaque,
            onTapUp: (tap) {
              if (onPlay == null || active < 0 || die == 0) return;
              final point =
                  tap.localPosition / (width / 15) - const Offset(.5, .5);
              final color = colorOf(active, pieces.length);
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
              painter: Board(pieces, active, die, motion),
            ),
          ),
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
