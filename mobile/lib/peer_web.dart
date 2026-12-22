import 'dart:js_interop';
import 'package:web/web.dart' as web;

@JS('pocketPair')
external _Channel _pair(JSBoolean host, JSFunction event);

extension type _Channel(JSObject _) implements JSObject {
  external void send(JSString data);
  external void close();
}

class Peer {
  Peer(bool host, void Function(String) event)
    : _channel = _pair(host.toJS, ((JSString data) => event(data.toDart)).toJS);
  final _Channel _channel;
  void send(String data) => _channel.send(data.toJS);
  void close() => _channel.close();
}

void openAddress(String address) => web.window.location.assign(address);
