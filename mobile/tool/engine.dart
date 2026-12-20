import 'dart:convert';
import 'dart:js_interop';
import 'package:pocket_ludo/game.dart';

@JS('globalThis.pocketLudo')
external set engine(JSFunction callback);

// Use the same validation, secure die and rule engine in the Node function.
String evaluate(String input) {
  final data = jsonDecode(input);
  if (data['state'] == null) {
    final colors = List<int>.from(data['colors']);
    return jsonEncode(Game(colors.length, colors: colors).snapshot());
  }
  final game = Game.restore(data['state']);
  if (!game.act(data['seat'], data['version'], data['action'])) return 'null';
  return jsonEncode(game.snapshot());
}

void main() {
  engine = evaluate.toJS;
}
