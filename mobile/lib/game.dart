import 'dart:math';

const ordinals = ['1st', '2nd', '3rd', '4th'];
const names = ['Red', 'Green', 'Yellow', 'Blue'];
int colorOf(int seat, int count) => count == 2 ? seat * 2 : seat;
int cell(int color, int distance) => (13 * color + distance) % 52;
bool legal(int pos, int die) =>
    die > 0 && (pos < 0 ? die == 6 : pos + die <= 56);

String playerName(Object? input) {
  if (input is! String) return 'Nobbie';
  final clean = input.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (clean.isEmpty ||
      clean.runes.length > 20 ||
      !RegExp(r"^[\p{L}\p{M}\p{N} ’'_-]+$", unicode: true).hasMatch(clean)) {
    return 'Nobbie';
  }
  return clean;
}

class Game {
  Game(int count, {Random? random, List<int>? colors})
    : seatColors = List.unmodifiable(
        colors ?? List.generate(count, (s) => colorOf(s, count)),
      ),
      dice = random ?? Random.secure(),
      pieces = List.generate(count, (_) => List.filled(4, -1));
  final List<int> seatColors;
  final Random dice;
  factory Game.restore(Map state) {
    final colors = List<int>.from(state['colors']);
    final g = Game(colors.length, colors: colors);
    for (int i = 0; i < colors.length; i++) {
      g.pieces[i] = List<int>.from(state['pieces'][i]);
    }
    g.faces.setAll(0, List<int>.from(state['faces']));
    g.turn = state['turn'];
    g.roll = state['roll'];
    g.last = state['last'];
    g.places.addAll(List<int>.from(state['places'] ?? []));
    g.version = state['version'];
    g.event = state['event'];
    return g;
  }
  final faces = List<int>.filled(4, 0);
  final List<List<int>> pieces;
  int turn = 0, roll = 0, last = 0, version = 0;
  final places = <int>[];
  int get winner => places.firstOrNull ?? -1;
  bool get finished => places.length == pieces.length;
  String event = 'Roll to begin';
  int color(int s) => seatColors[s];
  String get player => names[color(turn)];
  List<int> get row => pieces[turn];

  // Pieces at the same distance are interchangeable, including in the yard.
  int? get forcedMove {
    int? choice;
    for (int i = 0; i < row.length; i++) {
      if (!legal(row[i], roll)) continue;
      if (choice != null && row[choice] != row[i]) return null;
      choice ??= i;
    }
    return choice;
  }

  bool act(int seat, int revision, int action) {
    if (finished || turn != seat || version != revision) return false;
    var bonus = false;
    if (roll == 0) {
      if (action != -1) return false;
      faces[color(turn)] = last = roll = dice.nextInt(6) + 1;
      event = '$player rolled $roll';
      if (row.any((p) => legal(p, roll))) {
        version++;
        return true;
      }
      event += ' · No move';
    } else {
      if (action < 0 || action >= 4 || !legal(row[action], roll)) return false;
      final d = row[action] = target(row[action]);
      final captured = hit(d, apply: true);
      bonus = captured || d == 56;
      event = captured
          ? '$player captured!'
          : d == 56
          ? '$player reached home!'
          : '$player moved · $roll';
      if (row.every((p) => p == 56)) {
        places.add(turn);
        event = '$player takes ${ordinals[places.length - 1]} place!';
        if (places.length == pieces.length - 1) {
          places.add(
            List.generate(
              pieces.length,
              (i) => i,
            ).firstWhere((s) => !places.contains(s)),
          );
        }
      } else if (d == 56) {
        event = '$player reached home! Roll again.';
      }
    }
    if (!finished && (places.contains(turn) || (!bonus && roll != 6))) {
      do {
        turn = (turn + 1) % pieces.length;
      } while (places.contains(turn));
    }
    roll = 0;
    version++;
    return true;
  }

  int target(int p) => p < 0 ? 0 : p + roll;
  bool hit(int d, {bool apply = false}) {
    if (d >= 51 || d % 13 == 0 || d % 13 == 8) return false;
    var found = false;
    for (var s = 0; s < pieces.length; s++) {
      if (s == turn) continue;
      for (var i = 0; i < 4; i++) {
        final p = pieces[s][i];
        if (p >= 0 && p < 51 && cell(color(s), p) == cell(color(turn), d)) {
          found = true;
          if (apply) pieces[s][i] = -1;
        }
      }
    }
    return found;
  }

  int bot() {
    if (roll == 0) return -1;
    int best = -1, score = -1;
    for (int i = 0; i < 4; i++) {
      if (!legal(row[i], roll)) continue;
      final d = target(row[i]);
      final value = d == 56
          ? 100
          : hit(d)
          ? 90
          : d == 0
          ? 70
          : d;
      if (value > score) {
        score = value;
        best = i;
      }
    }
    return best;
  }

  Map<String, dynamic> snapshot() => {
    'colors': seatColors,
    'pieces': [for (final row in pieces) List<int>.of(row)],
    'turn': turn,
    'roll': roll,
    'last': last,
    'forced': forcedMove,
    'faces': List<int>.of(faces),
    'winner': winner,
    'places': List<int>.of(places),
    'finished': finished,
    'version': version,
    'event': event,
  };
}
