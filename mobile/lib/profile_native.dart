import 'package:flutter/services.dart';

const _channel = MethodChannel('pocket_ludo/profile');

Future<String?> read(String key) => _channel.invokeMethod<String>('read', key);
Future<void> write(String key, String value) =>
    _channel.invokeMethod<void>('write', {'key': key, 'value': value});
