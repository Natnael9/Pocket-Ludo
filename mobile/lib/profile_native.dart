import 'package:flutter/services.dart';

const _channel = MethodChannel('pocket_ludo/profile');

Future<String?> read(String key) => _channel.invokeMethod<String>('read', key);
Future<void> write(String key, String value) =>
    _channel.invokeMethod<void>('write', {'key': key, 'value': value});

Future<void> _signal(String method, Object value) async {
  try {
    await _channel.invokeMethod<void>(method, value);
  } on MissingPluginException {
    // No Android activity in widget tests or on other platforms.
  } on PlatformException {
    // A device may restrict background services or audio.
  }
}

void sound(String name) => _signal('sound', name);
void background(bool active) => _signal('background', active);
