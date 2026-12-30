import 'dart:js_interop';
import 'package:web/web.dart' as web;

Future<String?> read(String key) async =>
    web.window.localStorage.getItem('pocket_ludo.$key');

Future<void> write(String key, String value) async =>
    web.window.localStorage.setItem('pocket_ludo.$key', value);

@JS('pocketSound')
external void sound(String name);
void background(bool active) {}
