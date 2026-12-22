import 'dart:async';
import 'dart:convert';
import 'game.dart';
import 'lan.dart';
import 'peer_stub.dart' if (dart.library.js_interop) 'peer_web.dart';

export 'peer_stub.dart'
    if (dart.library.js_interop) 'peer_web.dart'
    show openAddress;

// Only navigate to an explicit, local IPv4 host on the game port.
String? guestUrl(String input) {
  final match = RegExp(
    r'^(?:http://)?([0-9.]+)(?::41862)?/?$',
  ).firstMatch(input.trim());
  if (match == null) return null;
  final ip = match[1]!;
  final parts = ip.split('.');
  if (parts.length != 4 ||
      parts.any(
        (s) =>
            s.isEmpty ||
            s.length > 3 ||
            int.parse(s) > 255 ||
            int.parse(s).toString() != s,
      )) {
    return null;
  }
  final second = int.parse(parts[1]);
  if (parts[0] == '10' ||
      ip.startsWith('192.168.') ||
      (parts[0] == '172' && second >= 16 && second <= 31)) {
    return 'http://$ip:$port/';
  }
  return null;
}

// Star topology. Only the host owns a Game and assigns seats to channels.
class Hotspot {
  Hotspot(
    this.host,
    this.name,
    this.color,
    this.receive,
    this.changed, {
    this.connect = Peer.new,
  });
  final bool host;
  final String name;
  final int color;
  final void Function(Packet) receive;
  final void Function() changed;
  final Peer Function(bool, void Function(String)) connect;
  final _players = <Peer, ({String name, int color})>{};
  Peer? _pending, _owner;
  bool get pairing => _pending != null;
  bool _closed = false;
  String? warning;
  Game? _game;
  Timer? _forced;
  List<int> get _colors => [color, for (final p in _players.values) p.color];

  void invite() {
    if (_closed ||
        pairing ||
        _owner != null ||
        _game != null ||
        _players.length >= 3) {
      return;
    }
    warning = null;
    late final Peer peer;
    peer = connect(host, (data) {
      if (_closed) return;
      if (data == 'close' || data == 'cancel') {
        if (peer == _pending) {
          _pending = null;
          if (data == 'close') {
            warning = 'Could not pair. Check your hotspot and try again.';
          }
          changed();
        } else if (peer == _owner || _players.remove(peer) != null) {
          if (host && _game == null) {
            publish();
          } else if ((_game?.winner ?? -1) < 0) {
            receive({'disconnected': true});
            close();
          }
        }
        return;
      }
      if (data == 'open') {
        if (!host) peer.send(jsonEncode({'name': name, 'color': color}));
        return;
      }
      final packet = decode(data);
      if (!host) {
        if (packet['seat'] is! int || packet['count'] is! int) return;
        _pending = null;
        _owner = peer;
        receive(packet);
      } else if (_pending == peer &&
          packet['name'] is String &&
          _game == null) {
        final preferred = packet['color'];
        final free = [
          for (final c in [2, 1, 3, 0])
            if (!_colors.contains(c)) c,
        ];
        _players[peer] = (
          name: playerName(packet['name']),
          color: preferred is int && free.contains(preferred)
              ? preferred
              : free.first,
        );
        _pending = null;
        publish();
      } else if (_players.containsKey(peer) &&
          packet['action'] is int &&
          packet['version'] is int) {
        _act(
          _players.keys.toList().indexOf(peer) + 1,
          packet['version'],
          packet['action'],
        );
      }
    });
    _pending = peer;
    changed();
  }

  void start() {
    if (!host || _closed || pairing || _players.isEmpty || _game != null) {
      return;
    }
    _game = Game(_colors.length, colors: _colors);
    publish();
  }

  void play(int version, int action) {
    if (host) {
      _act(0, version, action);
    } else {
      _owner?.send(jsonEncode({'version': version, 'action': action}));
    }
  }

  void _act(int seat, int version, int action) {
    if (!_closed && (_game?.act(seat, version, action) ?? false)) publish();
  }

  void publish() {
    final game = _game;
    final packet = {
      'names': [name, for (final p in _players.values) p.name],
      'colors': _colors,
      'count': _players.length + 1,
      'game': game?.snapshot(),
    };
    receive({...packet, 'seat': 0});
    int seat = 0;
    for (final peer in _players.keys) {
      peer.send(jsonEncode({...packet, 'seat': ++seat}));
    }
    _forced?.cancel();
    final action = game?.forcedMove;
    if (game != null && action != null && game.winner < 0) {
      final seat = game.turn, version = game.version;
      _forced = Timer(
        const Duration(milliseconds: 1050),
        () => _act(seat, version, action),
      );
    }
  }

  void close() {
    _closed = true;
    _forced?.cancel();
    _pending?.close();
    _owner?.close();
    for (final peer in _players.keys) {
      peer.close();
    }
  }
}
